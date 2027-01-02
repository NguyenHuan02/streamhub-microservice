package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.*;
import com.ecomer.productmanagement.repository.*;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional(readOnly = true)
public class StayManagerService {

    private final PropertyRepository propertyRepository;
    private final com.ecomer.productmanagement.repository.RoomTypeRepository roomTypeRepository;
    private final RoomRepository roomRepository;
    private final CustomerRepository customerRepository;
    private final BookingRepository bookingRepository;
    private final InvoiceRepository invoiceRepository;
    private final ServiceItemRepository serviceItemRepository;
    private final ServiceOrderRepository serviceOrderRepository;
    private final MarketplaceListingRepository marketplaceListingRepository;
    private final PromotionVoucherRepository promotionVoucherRepository;
    private final DynamicPriceRuleRepository dynamicPriceRuleRepository;
    private final LedgerTransactionRepository ledgerTransactionRepository;
    private final LeaseContractRepository leaseContractRepository;
    private final MaintenanceTicketRepository maintenanceTicketRepository;
    private final HousekeepingTaskRepository housekeepingTaskRepository;
    private final AmenityRepository amenityRepository;
    private final PropertyAutomationService propertyAutomationService;
    private final RoomAuditLogService roomAuditLogService;
    private final AutomationNotificationPublisher automationNotificationPublisher;
    private final HomeFeedRankingService homeFeedRankingService;
    private final OtaBoostOrderRepository otaBoostOrderRepository;
    private final DirectNotificationDispatcher directNotificationDispatcher;
    private final SuspendedOwnerVisibilityService suspendedOwnerVisibilityService;
    private final MediaStorageService mediaStorageService;
    private final InvoiceReceiptArchiveService invoiceReceiptArchiveService;
    private final org.springframework.jdbc.core.JdbcTemplate jdbcTemplate;

    private BigDecimal getPlatformVatRate() {
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT vat_tax_rate FROM platform_system_settings WHERE status_flag = 1 ORDER BY id DESC LIMIT 1"
            );
            if (!rows.isEmpty() && rows.get(0).get("vat_tax_rate") != null) {
                return new BigDecimal(rows.get(0).get("vat_tax_rate").toString());
            }
        } catch (Exception ignored) {}
        return BigDecimal.valueOf(8);
    }

    private void syncVatInclusiveToListings(Long propertyId, Long roomTypeId, String roomTypeName, Boolean vatInclusive) {
        if (vatInclusive == null) return;
        try {
            List<MarketplaceListing> all = propertyId != null
                    ? marketplaceListingRepository.findByPropertyId(propertyId)
                    : marketplaceListingRepository.findAll();
            List<MarketplaceListing> changed = new ArrayList<>();
            for (MarketplaceListing ml : all) {
                boolean matchById = roomTypeId != null && roomTypeId.equals(ml.getRoomTypeId());
                boolean matchByName = roomTypeName != null && ml.getRoomTypeName() != null
                        && roomTypeName.equalsIgnoreCase(ml.getRoomTypeName());
                if (matchById || matchByName) {
                    ml.setVatInclusive(vatInclusive);
                    changed.add(ml);
                }
            }
            if (!changed.isEmpty()) {
                marketplaceListingRepository.saveAll(changed);
            }
        } catch (Exception e) {
            log.warn("Could not sync vatInclusive to marketplace_listings: {}", e.getMessage());
        }
    }

    @Value("${app.user-service-url:http://localhost:8081/api/v1}")
    private String userServiceUrl;

    @Value("${app.payment-service-url:http://localhost:8084/api/v1}")
    private String paymentServiceUrl;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String internalSecret;

    public Map<String, Object> getMonthlyVipDiscountUsage(String username) {
        YearMonth ym = YearMonth.now();
        int used = countMonthlyVipDiscountUsage(username, ym);
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("username", username);
        res.put("yearMonth", ym.toString());
        res.put("usedCount", used);
        return res;
    }

    private int countMonthlyVipDiscountUsage(String username, YearMonth ym) {
        if (username == null || username.isBlank()) return 0;
        String normUser = username.trim().toLowerCase();
        LocalDate monthStart = ym.atDay(1);
        LocalDate monthEnd = ym.atEndOfMonth();
        int count = 0;
        for (Booking b : bookingRepository.findAll()) {
            if (b.getCreatedByUser() == null || !b.getCreatedByUser().trim().toLowerCase().equals(normUser)) {
                continue;
            }
            if ("CANCELLED".equalsIgnoreCase(b.getStatus())) {
                continue;
            }
            LocalDate refDate = b.getCreatedAt() != null ? b.getCreatedAt().toLocalDate() : b.getCheckInDate();
            if (refDate == null || refDate.isBefore(monthStart) || refDate.isAfter(monthEnd)) {
                continue;
            }
            boolean hasVipDiscount = (b.getVipDiscountAmount() != null && b.getVipDiscountAmount().compareTo(BigDecimal.ZERO) > 0)
                    || (b.getVipDiscountAmount() == null && b.getPricingBreakdown() != null && b.getPricingBreakdown().contains("VIP "));
            if (hasVipDiscount) {
                count++;
            }
        }
        return count;
    }

    private Map<String, Object> fetchUserVipPolicy(String username) {
        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("vipTier", "MEMBER");
        fallback.put("tierName", "Thành Viên");
        fallback.put("autoDiscountPercent", 0);
        fallback.put("maxDiscountPerBookingVnd", 0L);
        fallback.put("monthlyVipDiscountLimit", 0);
        fallback.put("globalMaxDiscountPercent", 30);
        if (username == null || username.isBlank()) return fallback;
        try {
            SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
            factory.setConnectTimeout(3000);
            factory.setReadTimeout(4000);
            RestTemplate rt = new RestTemplate(factory);
            HttpHeaders headers = new HttpHeaders();
            headers.set("X-Internal-Secret", internalSecret);
            ResponseEntity<Map<String, Object>> resp = rt.exchange(
                    userServiceUrl + "/users/vip/internal/policy/" + username.trim(),
                    HttpMethod.GET,
                    new HttpEntity<>(headers),
                    new ParameterizedTypeReference<>() {}
            );
            return resp.getBody() != null ? resp.getBody() : fallback;
        } catch (Exception e) {
            log.warn("Could not fetch internal VIP policy for {}: {}", username, e.getMessage());
            return fallback;
        }
    }

    private Long resolveAuditPropertyId(Long propertyId, Long agentId, String roomNumber) {
        if (propertyId != null) return propertyId;
        if (roomNumber != null && !roomNumber.isBlank()) {
            List<Room> matched = roomRepository.findAll().stream()
                    .filter(r -> roomNumber.trim().equalsIgnoreCase(r.getRoomNumber()))
                    .collect(Collectors.toList());
            if (!matched.isEmpty() && matched.get(0).getPropertyId() != null) {
                return matched.get(0).getPropertyId();
            }
        }
        if (agentId != null) {
            List<Property> agentProps = propertyRepository.findAll().stream()
                    .filter(p -> agentId.equals(p.getAgentId()))
                    .collect(Collectors.toList());
            if (!agentProps.isEmpty()) {
                return agentProps.get(0).getId();
            }
        }
        List<Property> all = propertyRepository.findAll();
        return all.isEmpty() ? 1L : all.get(0).getId();
    }

    // ==========================================
    // 1. PROPERTIES & ROOMS
    // ==========================================
    public List<Property> getAllProperties() {
        return propertyRepository.findAll();
    }

    public Property getPropertyById(Long id) {
        return propertyRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Property not found with ID: " + id));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Property createProperty(Property property) {
        Property saved = propertyRepository.save(property);
        roomAuditLogService.recordManualEvent(
                saved.getId(), null, null, null,
                "PROPERTY_CREATE", null, null, null, null, null,
                "Khởi tạo cơ sở lưu trú mới: " + saved.getName() + " (" + (saved.getCity() != null ? saved.getCity() : "") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Property updateProperty(Long id, Property propertyDetails) {
        Property existing = getPropertyById(id);
        if (propertyDetails.getName() != null) existing.setName(propertyDetails.getName());
        if (propertyDetails.getPropertyType() != null) existing.setPropertyType(propertyDetails.getPropertyType());
        if (propertyDetails.getAddress() != null) existing.setAddress(propertyDetails.getAddress());
        if (propertyDetails.getCity() != null) existing.setCity(propertyDetails.getCity());
        if (propertyDetails.getPhone() != null) existing.setPhone(propertyDetails.getPhone());
        if (propertyDetails.getTotalRooms() != null) existing.setTotalRooms(propertyDetails.getTotalRooms());
        if (propertyDetails.getDescription() != null) existing.setDescription(propertyDetails.getDescription());
        Property saved = propertyRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                saved.getId(), null, null, null,
                "PROPERTY_UPDATE", null, null, null, null, null,
                "Cập nhật thông tin cơ sở: " + saved.getName() + " (" + (saved.getAddress() != null ? saved.getAddress() : "") + ")"
        );
        return saved;
    }

    public List<Room> getAllRooms() {
        return roomRepository.findAll();
    }

    public List<Room> getRoomsByProperty(Long propertyId) {
        return roomRepository.findByPropertyId(propertyId);
    }

    public Room getRoomById(Long roomId) {
        return roomRepository.findById(roomId)
                .orElseThrow(() -> new RuntimeException("Room not found with ID: " + roomId));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Room createRoom(Room room) {
        if (room.getStatus() == null) {
            room.setStatus("AVAILABLE");
        }
        if (room.getRoomTypeId() != null) {
            roomTypeRepository.findById(room.getRoomTypeId()).ifPresent(rt -> {
                if (room.getRoomType() == null || room.getRoomType().isBlank()) {
                    room.setRoomType(rt.getName());
                }
                if (room.getBasePrice() == null) {
                    room.setBasePrice(rt.getBasePrice());
                }
            });
        }
        Room saved = roomRepository.save(room);
        roomAuditLogService.recordManualEvent(
                saved.getPropertyId(), saved.getId(), saved.getRoomNumber(), null,
                "ROOM_CREATE", null, saved.getStatus(), null, null, null,
                "Thêm phòng mới #" + saved.getRoomNumber() + " (Tầng " + (saved.getFloor() != null ? saved.getFloor() : 1)
                        + " · Hạng: " + (saved.getRoomType() != null ? saved.getRoomType() : "Standard") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Room updateRoom(Long roomId, Room roomDetails) {
        Room existing = getRoomById(roomId);
        String prevStatus = existing.getStatus();
        if (roomDetails.getPropertyId() != null) {
            existing.setPropertyId(roomDetails.getPropertyId());
        }
        if (roomDetails.getRoomNumber() != null && !roomDetails.getRoomNumber().isBlank()) {
            existing.setRoomNumber(roomDetails.getRoomNumber());
        }
        if (roomDetails.getFloor() != null) {
            existing.setFloor(roomDetails.getFloor());
        }
        if (roomDetails.getRoomTypeId() != null) {
            existing.setRoomTypeId(roomDetails.getRoomTypeId());
            roomTypeRepository.findById(roomDetails.getRoomTypeId()).ifPresent(rt -> {
                existing.setRoomType(rt.getName());
                existing.setBasePrice(rt.getBasePrice());
            });
        }
        if (roomDetails.getStatus() != null) {
            existing.setStatus(roomDetails.getStatus());
        }
        if (roomDetails.getElectricityRate() != null) {
            existing.setElectricityRate(roomDetails.getElectricityRate());
        }
        if (roomDetails.getWaterRate() != null) {
            existing.setWaterRate(roomDetails.getWaterRate());
        }
        Room saved = roomRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                saved.getPropertyId(), saved.getId(), saved.getRoomNumber(), null,
                "ROOM_UPDATE", prevStatus, saved.getStatus(), null, null, null,
                "Cập nhật cấu hình Phòng #" + saved.getRoomNumber() + " (Tầng " + (saved.getFloor() != null ? saved.getFloor() : 1)
                        + " · Hạng: " + (saved.getRoomType() != null ? saved.getRoomType() : "") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteRoom(Long roomId) {
        Room room = getRoomById(roomId);
        room.setValidFlag(2);
        roomRepository.save(room);
        roomAuditLogService.recordManualEvent(
                room.getPropertyId(), room.getId(), room.getRoomNumber(), null,
                "ROOM_DELETE", room.getStatus(), "SOFT_DELETED", null, null, null,
                "Ẩn / khóa phòng vật lý #" + room.getRoomNumber() + " (valid_flag=2) khỏi kho phòng cơ sở"
        );
    }

    @Transactional(rollbackFor = Throwable.class)
    public Room updateRoomStatus(Long roomId, String newStatus) {
        Room room = getRoomById(roomId);
        String prevStatus = room.getStatus();
        room.setStatus(newStatus);
        Room saved = roomRepository.save(room);
        if ("CLEANING".equalsIgnoreCase(newStatus)) {
            ensureCleaningTaskForRoom(saved, "DAILY_CLEANING", "Yêu cầu dọn phòng từ Sơ đồ phòng");
        } else if ("AVAILABLE".equalsIgnoreCase(newStatus) && "CLEANING".equalsIgnoreCase(prevStatus)) {
            completeOpenHousekeepingTasksForRoom(saved.getPropertyId(), saved.getRoomNumber());
        }
        roomAuditLogService.recordManualEvent(
                saved.getPropertyId(), saved.getId(), saved.getRoomNumber(), null,
                "ROOM_STATUS_CHANGE", prevStatus, newStatus, null, null, null,
                "Thay đổi trạng thái phòng " + saved.getRoomNumber() + ": " + prevStatus + " -> " + newStatus
        );
        return saved;
    }

    // ==========================================
    // 2. CUSTOMERS CRM & POLICE REPORT
    // ==========================================
    public List<Customer> getAllCustomers(Long propertyId, Long agentId) {
        List<Customer> list;
        if (propertyId != null) {
            list = customerRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = customerRepository.findByAgentId(agentId);
        } else {
            list = customerRepository.findAll();
        }
        return list.stream()
                .sorted(Comparator.comparing(Customer::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    public Customer getCustomerById(Long id) {
        return customerRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Customer not found with ID: " + id));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Customer createCustomer(Customer customer) {
        if (customer.getStayDate() == null) {
            customer.setStayDate(LocalDate.now().toString());
        }
        if (customer.getTier() == null) {
            customer.setTier("REGULAR");
        }
        if (customer.getPoliceReported() == null) {
            customer.setPoliceReported(true);
        }
        if (customer.getTotalStays() == null) {
            customer.setTotalStays(1);
        }
        if (customer.getTotalSpend() == null) {
            customer.setTotalSpend(BigDecimal.ZERO);
        }
        Customer saved = customerRepository.save(customer);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                null, saved.getRoomNumber(), null,
                "CUSTOMER_CREATE", null, null, null, null, saved.getFullName(),
                "Thêm hồ sơ khách lưu trú mới: " + saved.getFullName() + " (SĐT: " + saved.getPhone()
                        + (saved.getIdentityCard() != null ? " · CCCD: " + saved.getIdentityCard() : "") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Customer updateCustomer(Long id, Customer details) {
        Customer existing = getCustomerById(id);
        existing.setFullName(details.getFullName());
        existing.setPhone(details.getPhone());
        existing.setEmail(details.getEmail());
        existing.setIdentityCard(details.getIdentityCard());
        existing.setAddress(details.getAddress());
        existing.setLicensePlate(details.getLicensePlate());
        existing.setNationality(details.getNationality());
        existing.setStayDate(details.getStayDate());
        existing.setTier(details.getTier());
        existing.setPoliceReported(details.getPoliceReported());
        existing.setNotes(details.getNotes());
        if (details.getPropertyId() != null) existing.setPropertyId(details.getPropertyId());
        if (details.getAgentId() != null) existing.setAgentId(details.getAgentId());
        Customer saved = customerRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                null, saved.getRoomNumber(), null,
                "CUSTOMER_UPDATE", null, null, null, null, saved.getFullName(),
                "Cập nhật hồ sơ khách lưu trú: " + saved.getFullName() + " (SĐT: " + saved.getPhone()
                        + " · Hạng: " + (saved.getTier() != null ? saved.getTier() : "REGULAR") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Customer toggleCustomerPoliceReport(Long id) {
        Customer existing = getCustomerById(id);
        existing.setPoliceReported(existing.getPoliceReported() == null || !existing.getPoliceReported());
        Customer saved = customerRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                null, saved.getRoomNumber(), null,
                "CUSTOMER_POLICE_REPORT", null, null, null, null, saved.getFullName(),
                (Boolean.TRUE.equals(saved.getPoliceReported())
                        ? "Xác nhận đã khai báo tạm trú Công an cho khách: "
                        : "Hủy đánh dấu khai báo tạm trú Công an cho khách: ") + saved.getFullName()
        );
        return saved;
    }

    // ==========================================
    // 3. BOOKINGS & CHECK-IN
    // ==========================================
    public List<Booking> getAllBookings(Long propertyId, Long agentId) {
        return getAllBookings(propertyId, agentId, null, null, null);
    }

    public List<Booking> getAllBookings(Long propertyId, Long agentId, String dateFrom, String dateTo, String dateField) {
        List<Booking> list;
        if (propertyId != null) {
            list = bookingRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = bookingRepository.findByAgentId(agentId);
        } else {
            list = bookingRepository.findAll();
        }
        String field = dateField != null ? dateField.trim().toUpperCase() : "CHECK_IN";
        boolean hasDateFilter = (dateFrom != null && !dateFrom.isBlank()) || (dateTo != null && !dateTo.isBlank());
        return list.stream()
                .filter(b -> {
                    if (!hasDateFilter) return true;
                    Object targetDate = switch (field) {
                        case "CREATED_AT" -> b.getCreatedAt() != null ? b.getCreatedAt() : b.getCheckInDate();
                        case "CHECK_OUT" -> b.getCheckOutDate();
                        default -> b.getCheckInDate();
                    };
                    return matchesIsoDateRange(targetDate, dateFrom, dateTo);
                })
                .sorted(Comparator.comparing(Booking::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    private static final java.util.regex.Pattern ISO_DATE_PATTERN = java.util.regex.Pattern.compile("(\\d{4}-\\d{2}-\\d{2})");
    private static final java.util.regex.Pattern VN_DATE_PATTERN = java.util.regex.Pattern.compile("(\\d{2})/(\\d{2})/(\\d{4})");
    private static final java.util.regex.Pattern YM_DATE_PATTERN = java.util.regex.Pattern.compile("^(\\d{4}-\\d{2})$");

    private static boolean matchesIsoDateRange(Object raw, String dateFrom, String dateTo) {
        String from = dateFrom != null ? dateFrom.trim() : "";
        String to = dateTo != null ? dateTo.trim() : "";
        if (from.isEmpty() && to.isEmpty()) return true;
        if (!from.isEmpty() && !to.isEmpty() && from.compareTo(to) > 0) {
            String tmp = from;
            from = to;
            to = tmp;
        }
        if (raw == null) return false;
        String rawStr;
        if (raw instanceof LocalDate ld) {
            rawStr = ld.toString();
        } else if (raw instanceof LocalDateTime ldt) {
            rawStr = ldt.toLocalDate().toString();
        } else {
            rawStr = raw.toString().trim();
        }
        if (rawStr.isEmpty()) return false;

        java.util.regex.Matcher isoM = ISO_DATE_PATTERN.matcher(rawStr);
        String iso = null;
        if (isoM.find()) {
            iso = isoM.group(1);
        } else {
            java.util.regex.Matcher vnM = VN_DATE_PATTERN.matcher(rawStr);
            if (vnM.find()) {
                iso = vnM.group(3) + "-" + vnM.group(2) + "-" + vnM.group(1);
            } else {
                java.util.regex.Matcher ymM = YM_DATE_PATTERN.matcher(rawStr);
                if (ymM.matches()) {
                    String ym = ymM.group(1);
                    String monthStart = ym + "-01";
                    String monthEnd = ym + "-31";
                    if (!from.isEmpty() && monthEnd.compareTo(from) < 0) return false;
                    if (!to.isEmpty() && monthStart.compareTo(to) > 0) return false;
                    return true;
                }
            }
        }
        if (iso == null) return false;
        if (!from.isEmpty() && iso.compareTo(from) < 0) return false;
        if (!to.isEmpty() && iso.compareTo(to) > 0) return false;
        return true;
    }

    public List<Booking> getMyBookings(String username, String phone) {
        java.util.LinkedHashMap<Long, Booking> merged = new java.util.LinkedHashMap<>();
        if (username != null && !username.isBlank()) {
            for (Booking b : bookingRepository.findByCreatedByUserIgnoreCaseOrderByIdDesc(username.trim())) {
                merged.put(b.getId(), b);
            }
        }
        if (phone != null && !phone.isBlank()) {
            for (Booking b : bookingRepository.findByCustomerPhoneOrderByIdDesc(phone.trim())) {
                merged.putIfAbsent(b.getId(), b);
            }
        }
        return new java.util.ArrayList<>(merged.values());
    }

    @Transactional(rollbackFor = Throwable.class)
    public Booking cancelMyBooking(Long id, String username, String phone, String reason) {
        Booking booking = getBookingById(id);
        boolean ownsByUser = username != null && booking.getCreatedByUser() != null
                && booking.getCreatedByUser().equalsIgnoreCase(username.trim());
        boolean ownsByPhone = phone != null && !phone.isBlank() && booking.getCustomerPhone() != null
                && booking.getCustomerPhone().trim().equals(phone.trim());
        if (!ownsByUser && !ownsByPhone) {
            throw new org.springframework.security.access.AccessDeniedException("Bạn không có quyền hủy đơn đặt phòng này.");
        }
        String st = booking.getStatus() != null ? booking.getStatus().toUpperCase() : "";
        if (!"PENDING".equals(st) && !"CONFIRMED".equals(st)) {
            throw new IllegalStateException("Chỉ có thể hủy đơn khi đang ở trạng thái Chờ xác nhận hoặc Đã xác nhận.");
        }
        String prevBookingStatus = booking.getStatus();
        booking.setStatus("CANCELLED");
        booking.setUpdatedByUser(username);
        if (reason != null && !reason.isBlank()) {
            booking.setCancellationReason(reason.trim());
            String prev = booking.getNotes() != null ? booking.getNotes() + " | " : "";
            booking.setNotes(prev + "Khách hủy: " + reason.trim());
        }
        String prevRoomStatus = null;
        if (booking.getRoomId() != null) {
            Room room = roomRepository.findById(booking.getRoomId()).orElse(null);
            if (room != null) {
                prevRoomStatus = room.getStatus();
                room.setStatus("AVAILABLE");
                roomRepository.save(room);
            }
        }
        Booking saved = bookingRepository.save(booking);
        roomAuditLogService.recordManualEvent(
                saved.getPropertyId(), saved.getRoomId(), saved.getRoomNumber(), saved.getId(),
                "MANUAL_CANCEL", prevRoomStatus, "AVAILABLE", prevBookingStatus, "CANCELLED",
                saved.getCustomerName(),
                "Khách hàng hủy đơn #" + saved.getId() + " & trả phòng " + saved.getRoomNumber() + " về trống."
                        + (reason != null && !reason.isBlank() ? " Lý do: " + reason.trim() : "")
        );

        String propName = directNotificationDispatcher.resolvePropertyName(saved.getPropertyId());
        String cancelNote = (reason != null && !reason.isBlank()) ? " Lý do: " + reason.trim() : "";
        directNotificationDispatcher.sendToHostByAgentOrProperty(
                saved.getAgentId(), saved.getPropertyId(), saved.getCreatedByUser(),
                "BOOKING_CANCELLED",
                "Khách đã hủy đơn #BK-" + saved.getId(),
                "Khách " + (saved.getCustomerName() != null ? saved.getCustomerName() : username)
                        + " đã hủy đặt phòng tại " + propName + " (nhận " + saved.getCheckInDate() + ")." + cancelNote,
                "/agent"
        );
        if (saved.getCreatedByUser() != null && !saved.getCreatedByUser().isBlank()) {
            directNotificationDispatcher.sendToUser(
                    saved.getCreatedByUser(), "SmartStay",
                    "BOOKING_CANCELLED",
                    "Đã hủy đơn đặt phòng #BK-" + saved.getId(),
                    "Đơn đặt phòng tại " + propName + " đã được hủy thành công." + cancelNote,
                    "/profile?tab=bookings"
            );
        }
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Booking createBooking(Booking booking) {
        String prevRoomStatus = null;
        String newRoomStatus = null;
        // Populate room information if available
        if (booking.getRoomId() != null) {
            Room room = roomRepository.findById(booking.getRoomId()).orElse(null);
            if (room != null) {
                prevRoomStatus = room.getStatus();
                if (booking.getRoomNumber() == null || booking.getRoomNumber().isBlank()) {
                    booking.setRoomNumber(room.getRoomNumber());
                }
                if (booking.getBasePrice() == null) {
                    booking.setBasePrice(room.getBasePrice());
                }
                if (booking.getPropertyId() == null) {
                    booking.setPropertyId(room.getPropertyId());
                }
                if ("CHECKED_IN".equalsIgnoreCase(booking.getStatus())) {
                    room.setStatus("OCCUPIED");
                } else if ("CONFIRMED".equalsIgnoreCase(booking.getStatus())
                        || "BOOKED".equalsIgnoreCase(booking.getStatus())
                        || "PENDING".equalsIgnoreCase(booking.getStatus())) {
                    if (!"OCCUPIED".equalsIgnoreCase(room.getStatus())) {
                        room.setStatus("BOOKED");
                    }
                }
                newRoomStatus = room.getStatus();
                roomRepository.save(room);
            }
        }

        // Populate or auto-create customer if customerId is missing (e.g. direct front-desk check-in)
        if (booking.getCustomerId() != null) {
            customerRepository.findById(booking.getCustomerId()).ifPresent(c -> {
                if (booking.getCustomerName() == null) booking.setCustomerName(c.getFullName());
                if (booking.getCustomerPhone() == null) booking.setCustomerPhone(c.getPhone());
                if (booking.getCustomerEmail() == null) booking.setCustomerEmail(c.getEmail());
                if (booking.getCustomerIdentity() == null) booking.setCustomerIdentity(c.getIdentityCard());
                if (booking.getRoomNumber() != null && (c.getRoomNumber() == null || c.getRoomNumber().isBlank())) {
                    c.setRoomNumber(booking.getRoomNumber());
                    customerRepository.save(c);
                }
            });
        } else {
            String phone = booking.getCustomerPhone() != null ? booking.getCustomerPhone().trim() : "";
            String idCard = booking.getCustomerIdentity() != null ? booking.getCustomerIdentity().trim() : "";
            Customer matched = customerRepository.findAll().stream()
                    .filter(c -> (booking.getPropertyId() == null || booking.getPropertyId().equals(c.getPropertyId()))
                            && ((!phone.isEmpty() && phone.equals(c.getPhone()))
                            || (!idCard.isEmpty() && idCard.equals(c.getIdentityCard()))))
                    .findFirst()
                    .orElse(null);

            if (matched != null) {
                booking.setCustomerId(matched.getId());
                if (booking.getRoomNumber() != null) {
                    matched.setRoomNumber(booking.getRoomNumber());
                    matched.setStayDate(LocalDate.now().toString());
                    customerRepository.save(matched);
                }
            } else {
                Customer createdCustomer = Customer.builder()
                        .fullName(booking.getCustomerName() != null && !booking.getCustomerName().isBlank()
                                ? booking.getCustomerName().trim() : "Khách vãng lai")
                        .phone(!phone.isEmpty() ? phone : "0900000000")
                        .email(booking.getCustomerEmail())
                        .identityCard(!idCard.isEmpty() ? idCard : null)
                        .nationality("Việt Nam")
                        .stayDate(LocalDate.now().toString())
                        .roomNumber(booking.getRoomNumber())
                        .tier("REGULAR")
                        .policeReported(true)
                        .totalStays(1)
                        .totalSpend(booking.getTotalAmount() != null ? booking.getTotalAmount() : BigDecimal.ZERO)
                        .agentId(booking.getAgentId())
                        .propertyId(booking.getPropertyId())
                        .build();
                Customer savedCust = customerRepository.save(createdCustomer);
                booking.setCustomerId(savedCust.getId());
            }
        }

        if (booking.getDepositPaid() == null && booking.getDeposit() != null) {
            booking.setDepositPaid(booking.getDeposit());
        }
        if (booking.getBookingSource() == null || booking.getBookingSource().isBlank()) {
            booking.setBookingSource("DIRECT_FRONT_DESK");
        }

        // Tăng usedCount của voucher nếu có apply
        if (booking.getVoucherCode() != null && !booking.getVoucherCode().isBlank()) {
            promotionVoucherRepository.findAll().stream()
                    .filter(v -> booking.getVoucherCode().equalsIgnoreCase(v.getCode()))
                    .findFirst()
                    .ifPresent(v -> {
                        v.setUsedCount((v.getUsedCount() != null ? v.getUsedCount() : 0) + 1);
                        if ("LIMITED".equalsIgnoreCase(v.getUsageLimitType()) && v.getMaxUsageCount() != null && v.getUsedCount() >= v.getMaxUsageCount()) {
                            v.setStatus("DEPLETED");
                        }
                        promotionVoucherRepository.save(v);
                    });
        }

        propertyAutomationService.applyCheckInOutTimes(booking);
        Booking saved = bookingRepository.save(booking);

        boolean isOnlineAuto = "ONLINE_MARKETPLACE".equalsIgnoreCase(saved.getBookingSource());
        if (isOnlineAuto) {
            roomAuditLogService.recordSystemJobEvent(
                    saved.getPropertyId(), saved.getRoomId(), saved.getRoomNumber(), saved.getId(),
                    "AUTO_ASSIGN_ONLINE_BOOKING",
                    prevRoomStatus != null ? prevRoomStatus : "AVAILABLE",
                    newRoomStatus != null ? newRoomStatus : ("CHECKED_IN".equalsIgnoreCase(saved.getStatus()) ? "OCCUPIED" : "BOOKED"),
                    null, saved.getStatus(), saved.getCustomerName(),
                    "[AUTO SÀN OTA] Tự động truy xuất phòng trống #" + saved.getRoomNumber()
                            + " & chuyển sang trạng thái "
                            + ("OCCUPIED".equalsIgnoreCase(newRoomStatus) ? "ĐANG Ở (OCCUPIED)" : "CHỜ NHẬN PHÒNG (BOOKED)")
                            + " cho khách đặt trên sàn: " + saved.getCustomerName()
                            + " (SĐT: " + (saved.getCustomerPhone() != null ? saved.getCustomerPhone() : "—")
                            + " · Check-in " + saved.getCheckInDate() + " " + saved.getCheckInTime()
                            + " -> Check-out " + saved.getCheckOutDate() + " " + saved.getCheckOutTime() + ")"
            );

            automationNotificationPublisher.notifyPropertyTeamAfterCommit(
                    saved.getPropertyId(),
                    saved.getAgentId(),
                    List.of(),
                    "NEW_ONLINE_BOOKING",
                    "🛎️ Đơn đặt phòng mới trên Sàn · Phòng #" + saved.getRoomNumber(),
                    String.format("Khách %s (SĐT: %s) vừa đặt Phòng #%s từ %s %s đến %s %s.",
                            saved.getCustomerName(),
                            saved.getCustomerPhone() != null ? saved.getCustomerPhone() : "—",
                            saved.getRoomNumber(),
                            saved.getCheckInDate(), saved.getCheckInTime(),
                            saved.getCheckOutDate(), saved.getCheckOutTime()),
                    "/smartstay/agent?module=bookings",
                    "fas fa-globe text-success",
                    "bg-success bg-opacity-20"
            );
        } else {
            roomAuditLogService.recordManualEvent(
                    saved.getPropertyId(), saved.getRoomId(), saved.getRoomNumber(), saved.getId(),
                    "MANUAL_BOOKING_CREATE", prevRoomStatus,
                    newRoomStatus != null ? newRoomStatus : ("CHECKED_IN".equalsIgnoreCase(saved.getStatus()) ? "OCCUPIED" : "BOOKED"),
                    null, saved.getStatus(), saved.getCustomerName(),
                    "Tạo đơn đặt phòng #" + saved.getId() + " (Phòng " + saved.getRoomNumber() + ", Check-in "
                            + saved.getCheckInDate() + " " + saved.getCheckInTime() + " -> Check-out "
                            + saved.getCheckOutDate() + " " + saved.getCheckOutTime() + ")"
            );
        }
        return saved;
    }

    public Booking getBookingById(Long id) {
        return bookingRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Booking not found with ID: " + id));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Booking updateBooking(Long id, Booking bookingDetails) {
        Booking existing = getBookingById(id);
        String prevBookingStatus = existing.getStatus();
        Long oldRoomId = existing.getRoomId();
        String oldRoomNumber = existing.getRoomNumber();
        boolean isRoomTransfer = bookingDetails.getRoomId() != null && !bookingDetails.getRoomId().equals(oldRoomId);

        if (bookingDetails.getStatus() != null) existing.setStatus(bookingDetails.getStatus());
        if (bookingDetails.getCheckInDate() != null) existing.setCheckInDate(bookingDetails.getCheckInDate());
        if (bookingDetails.getCheckOutDate() != null) existing.setCheckOutDate(bookingDetails.getCheckOutDate());
        if (bookingDetails.getCheckInTime() != null) existing.setCheckInTime(bookingDetails.getCheckInTime());
        if (bookingDetails.getCheckOutTime() != null) existing.setCheckOutTime(bookingDetails.getCheckOutTime());
        if (bookingDetails.getNightsCount() != null) existing.setNightsCount(bookingDetails.getNightsCount());
        if (bookingDetails.getTotalAmount() != null) existing.setTotalAmount(bookingDetails.getTotalAmount());
        if (bookingDetails.getOriginalStayAmount() != null) existing.setOriginalStayAmount(bookingDetails.getOriginalStayAmount());
        if (bookingDetails.getDiscountAmount() != null) existing.setDiscountAmount(bookingDetails.getDiscountAmount());
        if (bookingDetails.getVoucherCode() != null) existing.setVoucherCode(bookingDetails.getVoucherCode());
        if (bookingDetails.getPricingBreakdown() != null) existing.setPricingBreakdown(bookingDetails.getPricingBreakdown());
        if (bookingDetails.getDeposit() != null) existing.setDeposit(bookingDetails.getDeposit());
        if (bookingDetails.getDepositPaid() != null) existing.setDepositPaid(bookingDetails.getDepositPaid());
        if (bookingDetails.getCustomerName() != null) existing.setCustomerName(bookingDetails.getCustomerName());
        if (bookingDetails.getCustomerPhone() != null) existing.setCustomerPhone(bookingDetails.getCustomerPhone());
        if (bookingDetails.getCustomerEmail() != null) existing.setCustomerEmail(bookingDetails.getCustomerEmail());
        if (bookingDetails.getCustomerIdentity() != null) existing.setCustomerIdentity(bookingDetails.getCustomerIdentity());
        if (bookingDetails.getNotes() != null && !isRoomTransfer) existing.setNotes(bookingDetails.getNotes());

        if (isRoomTransfer) {
            Room oldRoom = oldRoomId != null ? roomRepository.findById(oldRoomId).orElse(null) : null;
            Room newRoom = roomRepository.findById(bookingDetails.getRoomId())
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy phòng chuyển đến #" + bookingDetails.getRoomId()));

            if (oldRoomNumber == null && oldRoom != null) {
                oldRoomNumber = oldRoom.getRoomNumber();
            }

            String oldRoomPrevStatus = oldRoom != null ? oldRoom.getStatus() : null;
            String oldRoomNextStatus = (bookingDetails.getPreviousRoomTargetStatus() != null && !bookingDetails.getPreviousRoomTargetStatus().isBlank())
                    ? bookingDetails.getPreviousRoomTargetStatus().trim().toUpperCase()
                    : "MAINTENANCE";

            if (oldRoom != null) {
                oldRoom.setStatus(oldRoomNextStatus);
                roomRepository.save(oldRoom);
            }

            String effectiveStatus = existing.getStatus() != null ? existing.getStatus().toUpperCase() : "CONFIRMED";
            String newRoomNextStatus = ("CHECKED_IN".equals(effectiveStatus) || "OCCUPIED".equals(effectiveStatus))
                    ? "OCCUPIED"
                    : "BOOKED";
            newRoom.setStatus(newRoomNextStatus);
            roomRepository.save(newRoom);

            existing.setRoomId(newRoom.getId());
            existing.setRoomNumber(newRoom.getRoomNumber());
            if (bookingDetails.getBasePrice() != null) {
                existing.setBasePrice(bookingDetails.getBasePrice());
            } else if (newRoom.getBasePrice() != null) {
                existing.setBasePrice(newRoom.getBasePrice());
            }

            String reason = (bookingDetails.getTransferReason() != null && !bookingDetails.getTransferReason().isBlank())
                    ? bookingDetails.getTransferReason().trim()
                    : "Sự cố phòng / Yêu cầu đổi phòng cùng hạng";
            String transferNote = "[ĐỔI PHÒNG #" + oldRoomNumber + " -> #" + newRoom.getRoomNumber() + "] " + reason;
            existing.setNotes(existing.getNotes() != null && !existing.getNotes().isBlank()
                    ? existing.getNotes() + " | " + transferNote
                    : transferNote);

            // Chuyển các đơn dịch vụ / minibar chưa thanh toán từ phòng cũ sang phòng mới
            int transferredOrdersCount = 0;
            if (oldRoomNumber != null && !oldRoomNumber.isBlank()) {
                List<ServiceOrder> oldRoomOrders = serviceOrderRepository.findByRoomNumber(oldRoomNumber);
                if (oldRoomOrders != null && !oldRoomOrders.isEmpty()) {
                    List<ServiceOrder> toMove = new ArrayList<>();
                    for (ServiceOrder ord : oldRoomOrders) {
                        boolean sameProp = existing.getPropertyId() == null || ord.getPropertyId() == null
                                || existing.getPropertyId().equals(ord.getPropertyId());
                        String ordSt = ord.getStatus() != null ? ord.getStatus().toUpperCase() : "DELIVERED";
                        if (sameProp && ("DELIVERED".equals(ordSt) || "PENDING".equals(ordSt))) {
                            ord.setRoomNumber(newRoom.getRoomNumber());
                            toMove.add(ord);
                        }
                    }
                    if (!toMove.isEmpty()) {
                        serviceOrderRepository.saveAll(toMove);
                        transferredOrdersCount = toMove.size();
                    }
                }
            }

            // Cập nhật số phòng mới trong hồ sơ khách hàng CRM
            if (existing.getCustomerId() != null) {
                customerRepository.findById(existing.getCustomerId()).ifPresent(c -> {
                    c.setRoomNumber(newRoom.getRoomNumber());
                    customerRepository.save(c);
                });
            }

            // Tự động tạo phiếu bảo trì nếu phòng cũ chuyển sang MAINTENANCE
            if ("MAINTENANCE".equalsIgnoreCase(oldRoomNextStatus)
                    && !Boolean.FALSE.equals(bookingDetails.getCreateMaintenanceTicket())
                    && oldRoomNumber != null) {
                MaintenanceTicket ticket = MaintenanceTicket.builder()
                        .propertyId(existing.getPropertyId() != null ? existing.getPropertyId() : newRoom.getPropertyId())
                        .agentId(existing.getAgentId())
                        .roomNumber(oldRoomNumber)
                        .issueTitle("Sự cố đổi phòng #" + oldRoomNumber + " -> #" + newRoom.getRoomNumber() + ": " + reason)
                        .priority("HIGH")
                        .status("PENDING")
                        .reportedDate(LocalDate.now().toString())
                        .estimatedCost(BigDecimal.ZERO)
                        .build();
                maintenanceTicketRepository.save(ticket);
            }

            propertyAutomationService.applyCheckInOutTimes(existing);
            Booking saved = bookingRepository.save(existing);

            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), newRoom.getRoomNumber()),
                    newRoom.getId(),
                    (oldRoomNumber != null ? oldRoomNumber : "?") + " → " + newRoom.getRoomNumber(),
                    saved.getId(),
                    "ROOM_TRANSFER",
                    oldRoomPrevStatus,
                    newRoomNextStatus,
                    prevBookingStatus,
                    saved.getStatus(),
                    saved.getCustomerName(),
                    "[ĐỔI PHÒNG LƯU TRÚ] Chuyển đơn #BK-" + saved.getId() + " của khách " + saved.getCustomerName()
                            + " từ Phòng #" + oldRoomNumber + " sang Phòng #" + newRoom.getRoomNumber()
                            + " (Phòng cũ #" + oldRoomNumber + " -> " + oldRoomNextStatus
                            + ", Phòng mới #" + newRoom.getRoomNumber() + " -> " + newRoomNextStatus
                            + (transferredOrdersCount > 0 ? " · Chuyển kèm " + transferredOrdersCount + " đơn Minibar/Dịch vụ" : "")
                            + " · Lý do: " + reason + ")"
            );
            return saved;
        }

        propertyAutomationService.applyCheckInOutTimes(existing);
        Booking saved = bookingRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                saved.getRoomId(), saved.getRoomNumber(), saved.getId(),
                "BOOKING_UPDATE", null, null, null, saved.getStatus(), saved.getCustomerName(),
                "Cập nhật thông tin đơn đặt phòng #BK-" + saved.getId() + " (Phòng #" + saved.getRoomNumber()
                        + " · Khách: " + saved.getCustomerName() + " · Tổng: " + saved.getTotalAmount() + "đ)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Booking updateBookingStatus(Long id, String status) {
        Booking existing = getBookingById(id);
        String prevBookingStatus = existing.getStatus();
        existing.setStatus(status);
        String prevRoomStatus = null;
        String newRoomStatus = null;

        if ("CHECKED_OUT".equalsIgnoreCase(status) || "CANCELLED".equalsIgnoreCase(status)) {
            if (existing.getRoomId() != null) {
                Room r = roomRepository.findById(existing.getRoomId()).orElse(null);
                if (r != null) {
                    prevRoomStatus = r.getStatus();
                    newRoomStatus = "CHECKED_OUT".equalsIgnoreCase(status) ? "CLEANING" : "AVAILABLE";
                    r.setStatus(newRoomStatus);
                    roomRepository.save(r);
                    if ("CLEANING".equalsIgnoreCase(newRoomStatus)) {
                        ensureCleaningTaskForRoom(r, "CHECK_OUT_CLEANING",
                                "Khách vừa trả phòng (#BK-" + existing.getId() + ") — cần dọn dẹp bàn giao");
                    }
                }
            }
        } else if ("CHECKED_IN".equalsIgnoreCase(status) || "OCCUPIED".equalsIgnoreCase(status)) {
            if (existing.getRoomId() != null) {
                Room r = roomRepository.findById(existing.getRoomId()).orElse(null);
                if (r != null) {
                    prevRoomStatus = r.getStatus();
                    newRoomStatus = "OCCUPIED";
                    r.setStatus(newRoomStatus);
                    roomRepository.save(r);
                }
            }
        }
        Booking saved = bookingRepository.save(existing);
        String evt = "CANCELLED".equalsIgnoreCase(status) ? "MANUAL_CANCEL"
                : ("CHECKED_IN".equalsIgnoreCase(status) ? "MANUAL_CHECKIN"
                : ("CHECKED_OUT".equalsIgnoreCase(status) ? "MANUAL_CHECKOUT" : "ROOM_STATUS_CHANGE"));
        roomAuditLogService.recordManualEvent(
                saved.getPropertyId(), saved.getRoomId(), saved.getRoomNumber(), saved.getId(),
                evt, prevRoomStatus, newRoomStatus, prevBookingStatus, status, saved.getCustomerName(),
                "Cập nhật đơn #" + saved.getId() + " (Phòng " + saved.getRoomNumber() + "): "
                        + prevBookingStatus + " -> " + status
                        + (newRoomStatus != null ? " (Phòng -> " + newRoomStatus + ")" : "")
        );

        if (saved.getCreatedByUser() != null && !saved.getCreatedByUser().isBlank()
                && !status.equalsIgnoreCase(prevBookingStatus)) {
            String propName = directNotificationDispatcher.resolvePropertyName(saved.getPropertyId());
            String normSt = status.toUpperCase();
            String uTitle = null;
            String uMsg = null;
            if ("CONFIRMED".equals(normSt)) {
                uTitle = "Đơn đặt phòng #BK-" + saved.getId() + " đã được xác nhận";
                uMsg = propName + " đã xác nhận đặt phòng của bạn (nhận phòng " + saved.getCheckInDate() + ").";
            } else if ("CHECKED_IN".equals(normSt)) {
                uTitle = "Đã nhận phòng đơn #BK-" + saved.getId();
                uMsg = "Chúc bạn có kỳ nghỉ tuyệt vời tại " + propName + "!";
            } else if ("CHECKED_OUT".equals(normSt)) {
                uTitle = "Hoàn tất lưu trú đơn #BK-" + saved.getId();
                uMsg = "Cảm ơn bạn đã lưu trú tại " + propName + ". Hãy viết đánh giá và đồng bộ điểm VIP trong Hồ sơ cá nhân!";
            } else if ("CANCELLED".equals(normSt)) {
                uTitle = "Đơn đặt phòng #BK-" + saved.getId() + " đã bị hủy";
                uMsg = "Đơn đặt phòng tại " + propName + " đã được chuyển sang trạng thái Đã hủy.";
            }
            if (uTitle != null) {
                directNotificationDispatcher.sendToUser(
                        saved.getCreatedByUser(), propName,
                        "BOOKING_STATUS",
                        uTitle, uMsg, "/profile?tab=bookings"
                );
            }
        }
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteBooking(Long id) {
        Booking existing = getBookingById(id);
        String prevRoomStatus = null;
        if (existing.getRoomId() != null) {
            Room r = roomRepository.findById(existing.getRoomId()).orElse(null);
            if (r != null) {
                prevRoomStatus = r.getStatus();
                r.setStatus("AVAILABLE");
                roomRepository.save(r);
            }
        }
        existing.setStatus("CANCELLED");
        existing.setValidFlag(2);
        bookingRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(existing.getPropertyId(), existing.getAgentId(), existing.getRoomNumber()),
                existing.getRoomId(), existing.getRoomNumber(), existing.getId(),
                "BOOKING_DELETE", prevRoomStatus, "AVAILABLE", existing.getStatus(), "SOFT_DELETED", existing.getCustomerName(),
                "Khóa / ẩn đơn đặt phòng #BK-" + existing.getId() + " (valid_flag=2) & trả Phòng #" + existing.getRoomNumber() + " về AVAILABLE"
        );
    }

    // ==========================================
    // 4. MINIBAR & SERVICES CATALOG (CRUD)
    // ==========================================
    public List<ServiceItem> getAllServiceItems(Long agentId, Long propertyId, String propertyName) {
        if (propertyId != null) {
            return serviceItemRepository.findByPropertyIdOrPropertyIdIsNull(propertyId);
        }
        if (agentId != null) {
            return serviceItemRepository.findByAgentId(agentId);
        }
        if (propertyName != null && !propertyName.isBlank()) {
            return serviceItemRepository.findByPropertyNameIgnoreCase(propertyName);
        }
        return serviceItemRepository.findAll();
    }

    public ServiceItem getServiceItemById(Long id) {
        return serviceItemRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Service item not found with ID: " + id));
    }

    @Transactional(rollbackFor = Throwable.class)
    public ServiceItem createServiceItem(ServiceItem item) {
        ServiceItem saved = serviceItemRepository.save(item);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), null),
                null, null, null,
                "SERVICE_ITEM_CREATE", null, null, null, null, null,
                "Thêm dịch vụ/minibar mới vào danh mục: " + saved.getName() + " (" + saved.getPrice() + "đ / " + (saved.getUnit() != null ? saved.getUnit() : "Lượt") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public ServiceItem updateServiceItem(Long id, ServiceItem details) {
        ServiceItem existing = getServiceItemById(id);
        existing.setName(details.getName());
        existing.setCategory(details.getCategory());
        existing.setPrice(details.getPrice());
        existing.setUnit(details.getUnit());
        existing.setIcon(details.getIcon());
        existing.setDescription(details.getDescription());
        if (details.getAgentId() != null) {
            existing.setAgentId(details.getAgentId());
        }
        if (details.getPropertyName() != null) {
            existing.setPropertyName(details.getPropertyName());
        }
        if (details.getPropertyId() != null) {
            existing.setPropertyId(details.getPropertyId());
        }
        ServiceItem saved = serviceItemRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), null),
                null, null, null,
                "SERVICE_ITEM_UPDATE", null, null, null, null, null,
                "Cập nhật dịch vụ/minibar: " + saved.getName() + " (Giá mới: " + saved.getPrice() + "đ / " + (saved.getUnit() != null ? saved.getUnit() : "Lượt") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteServiceItem(Long id) {
        serviceItemRepository.findById(id).ifPresent(existing -> {
            existing.setValidFlag(2);
            serviceItemRepository.save(existing);
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(existing.getPropertyId(), existing.getAgentId(), null),
                    null, null, null,
                    "SERVICE_ITEM_DELETE", null, null, null, "SOFT_DELETED", null,
                    "Ẩn / khóa dịch vụ/minibar khỏi danh mục (valid_flag=2): " + existing.getName()
            );
        });
    }

    // ==========================================
    // 5. SERVICE ORDERS
    // ==========================================
    public List<ServiceOrder> getAllServiceOrders(Long propertyId, Long agentId) {
        List<ServiceOrder> list;
        if (propertyId != null) {
            list = serviceOrderRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = serviceOrderRepository.findByAgentId(agentId);
        } else {
            list = serviceOrderRepository.findAll();
        }
        return list.stream()
                .sorted(Comparator.comparing(ServiceOrder::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    public List<ServiceOrder> getServiceOrdersByRoom(String roomNumber) {
        return serviceOrderRepository.findByRoomNumber(roomNumber);
    }

    @Transactional(rollbackFor = Throwable.class)
    public ServiceOrder createServiceOrder(ServiceOrder order) {
        if (order.getTotalPrice() == null && order.getUnitPrice() != null && order.getQuantity() != null) {
            order.setTotalPrice(order.getUnitPrice().multiply(BigDecimal.valueOf(order.getQuantity())));
        }
        if (order.getStatus() == null) {
            order.setStatus("DELIVERED");
        }
        ServiceOrder saved = serviceOrderRepository.save(order);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                null, saved.getRoomNumber(), null,
                "SERVICE_ORDER_CREATE", null, null, null, null, null,
                "Gọi món/dịch vụ cho Phòng #" + saved.getRoomNumber() + ": " + saved.getItemName()
                        + " (x" + saved.getQuantity() + " · " + saved.getTotalPrice() + "đ)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public List<ServiceOrder> createBatchServiceOrders(List<ServiceOrder> orders) {
        orders.forEach(o -> {
            if (o.getTotalPrice() == null && o.getUnitPrice() != null && o.getQuantity() != null) {
                o.setTotalPrice(o.getUnitPrice().multiply(BigDecimal.valueOf(o.getQuantity())));
            }
            if (o.getStatus() == null) {
                o.setStatus("DELIVERED");
            }
        });
        List<ServiceOrder> savedList = serviceOrderRepository.saveAll(orders);
        if (!savedList.isEmpty()) {
            ServiceOrder first = savedList.get(0);
            String itemsDesc = savedList.stream()
                    .map(o -> o.getItemName() + " x" + o.getQuantity())
                    .collect(Collectors.joining(", "));
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(first.getPropertyId(), first.getAgentId(), first.getRoomNumber()),
                    null, first.getRoomNumber(), null,
                    "SERVICE_ORDER_CREATE", null, null, null, null, null,
                    "Gọi dịch vụ/minibar cho Phòng #" + first.getRoomNumber() + ": " + itemsDesc
            );
        }
        return savedList;
    }

    @Transactional(rollbackFor = Throwable.class)
    public ServiceOrder updateServiceOrderStatus(Long id, String status) {
        ServiceOrder order = serviceOrderRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Service order not found with ID: " + id));
        order.setStatus(status);
        ServiceOrder saved = serviceOrderRepository.save(order);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                null, saved.getRoomNumber(), null,
                "SERVICE_ORDER_UPDATE", null, null, null, status, null,
                "Cập nhật trạng thái đơn dịch vụ Phòng #" + saved.getRoomNumber() + " (" + saved.getItemName() + ") -> " + status
        );
        return saved;
    }

    // ==========================================
    // 6. MARKETPLACE LISTINGS & OTA PRICING
    // ==========================================
    public List<MarketplaceListing> getAllMarketplaceListings(Long propertyId) {
        return getAllMarketplaceListings(propertyId, propertyId != null);
    }

    public List<MarketplaceListing> getAllMarketplaceListings(Long propertyId, boolean includeSuspended) {
        List<MarketplaceListing> listings;
        if (propertyId != null) {
            listings = marketplaceListingRepository.findByPropertyId(propertyId);
        } else {
            listings = marketplaceListingRepository.findAll();
        }

        if (!includeSuspended) {
            List<Property> propsForCheck = propertyId != null
                    ? propertyRepository.findById(propertyId).map(List::of).orElse(Collections.emptyList())
                    : propertyRepository.findAll();
            Set<Long> suspendedPropIds = suspendedOwnerVisibilityService.resolveSuspendedPropertyIds(propsForCheck);
            if (!suspendedPropIds.isEmpty()) {
                listings = listings.stream()
                        .filter(l -> l.getPropertyId() == null || !suspendedPropIds.contains(l.getPropertyId()))
                        .collect(Collectors.toList());
            }
        }

        List<com.ecomer.productmanagement.entity.RoomType> allRoomTypes = propertyId != null ? roomTypeRepository.findByPropertyId(propertyId) : roomTypeRepository.findAll();
        Map<Long, com.ecomer.productmanagement.entity.RoomType> rtMap = new HashMap<>();
        for (com.ecomer.productmanagement.entity.RoomType rt : allRoomTypes) {
            rtMap.put(rt.getId(), rt);
        }

        Map<Long, Property> propMap = new HashMap<>();
        if (propertyId != null) {
            propertyRepository.findById(propertyId).ifPresent(p -> propMap.put(p.getId(), p));
        }

        // Dynamically enrich prices and details in-memory (O(N) without DB roundtrips)
        for (MarketplaceListing listing : listings) {
            if (listing.getRoomTypeId() != null && rtMap.containsKey(listing.getRoomTypeId())) {
                com.ecomer.productmanagement.entity.RoomType rt = rtMap.get(listing.getRoomTypeId());
                if (listing.getRoomTypeName() == null || listing.getRoomTypeName().isBlank()) {
                    listing.setRoomTypeName(rt.getName());
                }
                if (listing.getImageUrl() == null || listing.getImageUrl().isBlank()) {
                    listing.setImageUrl(rt.getImageUrl());
                }
                if (listing.getGalleryImages() == null || listing.getGalleryImages().isBlank()) {
                    listing.setGalleryImages(rt.getGalleryImages());
                }
                if (listing.getAmenities() == null || listing.getAmenities().isBlank()) {
                    listing.setAmenities(rt.getAmenities());
                }
                if (listing.getDescription() == null || listing.getDescription().isBlank()) {
                    listing.setDescription(rt.getDescription());
                }
                if (listing.getAreaSquareMeter() == null) {
                    listing.setAreaSquareMeter(rt.getAreaSquareMeter());
                }
                if (listing.getMaxOccupants() == null) {
                    listing.setMaxOccupants(rt.getMaxOccupants());
                }

                BigDecimal currentBasePrice = rt.getBasePrice();
                listing.setOtaPrice(currentBasePrice);
                int discount = listing.getDiscountPercent() != null ? listing.getDiscountPercent() : 0;
                if (currentBasePrice != null) {
                    BigDecimal finalPrice = currentBasePrice.multiply(BigDecimal.valueOf(100 - discount)).divide(BigDecimal.valueOf(100), RoundingMode.HALF_UP);
                    listing.setFinalOnlinePrice(finalPrice);
                }
            }
            if (listing.getPropertyId() != null && (listing.getPropertyName() == null || listing.getPropertyName().isBlank())) {
                Property prop = propMap.computeIfAbsent(listing.getPropertyId(), id -> propertyRepository.findById(id).orElse(null));
                if (prop != null) {
                    listing.setPropertyName(prop.getName());
                    listing.setPropertyType(prop.getPropertyType());
                }
            }
        }
        return listings;
    }

    @Transactional(rollbackFor = Throwable.class)
    public MarketplaceListing updateMarketplaceListing(Long id, MarketplaceListing details) {
        MarketplaceListing existing = marketplaceListingRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Listing not found with ID: " + id));
        if (details.getTitle() != null) existing.setTitle(details.getTitle());
        if (details.getImageUrl() != null) existing.setImageUrl(details.getImageUrl());
        if (details.getGalleryImages() != null) existing.setGalleryImages(details.getGalleryImages());
        if (details.getVideoUrl() != null) existing.setVideoUrl(details.getVideoUrl());
        if (details.getAmenities() != null) existing.setAmenities(details.getAmenities());
        if (details.getDescription() != null) existing.setDescription(details.getDescription());
        if (details.getAreaSquareMeter() != null) existing.setAreaSquareMeter(details.getAreaSquareMeter());
        if (details.getMaxOccupants() != null) existing.setMaxOccupants(details.getMaxOccupants());
        if (details.getOtaPrice() != null) {
            existing.setOtaPrice(details.getOtaPrice());
            existing.setFinalOnlinePrice(details.getOtaPrice());
        }
        if (details.getFinalOnlinePrice() != null) existing.setFinalOnlinePrice(details.getFinalOnlinePrice());
        if (details.getDiscountPercent() != null) existing.setDiscountPercent(details.getDiscountPercent());
        if (details.getVatInclusive() != null) existing.setVatInclusive(details.getVatInclusive());
        if (details.getVatRate() != null) existing.setVatRate(details.getVatRate());
        if (details.getInstantBooking() != null) existing.setInstantBooking(details.getInstantBooking());
        if (details.getCancellationPolicy() != null) existing.setCancellationPolicy(details.getCancellationPolicy());
        if (details.getCommissionRatePercent() != null) existing.setCommissionRatePercent(details.getCommissionRatePercent());
        if (details.getPropertyId() != null) existing.setPropertyId(details.getPropertyId());
        if (details.getPropertyName() != null) existing.setPropertyName(details.getPropertyName());
        if (details.getPropertyType() != null) existing.setPropertyType(details.getPropertyType());
        if (details.getRoomTypeId() != null) existing.setRoomTypeId(details.getRoomTypeId());
        if (details.getRoomTypeName() != null) existing.setRoomTypeName(details.getRoomTypeName());
        if (details.getRankBadge() != null) existing.setRankBadge(details.getRankBadge());

        MarketplaceListing saved = marketplaceListingRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), null, null),
                null, null, null,
                "MARKETPLACE_UPDATE", null, null, null, null, null,
                "Cập nhật bài đăng & giá bán trên sàn OTA: " + (saved.getTitle() != null ? saved.getTitle() : saved.getRoomTypeName())
                        + " (Giá sàn: " + saved.getFinalOnlinePrice() + "đ · Giảm " + (saved.getDiscountPercent() != null ? saved.getDiscountPercent() : 0) + "%)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public MarketplaceListing toggleListingOnline(Long id) {
        MarketplaceListing existing = marketplaceListingRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Listing not found with ID: " + id));
        existing.setIsListedOnline(existing.getIsListedOnline() == null || !existing.getIsListedOnline());
        MarketplaceListing saved = marketplaceListingRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), null, null),
                null, null, null,
                "MARKETPLACE_TOGGLE", null, null, null, Boolean.TRUE.equals(saved.getIsListedOnline()) ? "ONLINE" : "OFFLINE", null,
                (Boolean.TRUE.equals(saved.getIsListedOnline()) ? "Bật mở bán (LIVE)" : "Tạm ẩn bài đăng")
                        + " hạng phòng trên sàn OTA: " + (saved.getTitle() != null ? saved.getTitle() : saved.getRoomTypeName())
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public MarketplaceListing toggleListingBoost(Long id) {
        return configureListingBoost(id, null);
    }

    /**
     * Dual-option OTA Boost Configurator:
     * - Option 1 (COMMISSION_BOOST): 0 VND upfront; extra commission +3% / +5% / +8% on successful bookings.
     * - Option 2 (PREPAID_PACKAGE): fixed package 7d (199k) / 15d (349k) / 30d (599k); base commission unchanged;
     *   persisted into ota_boost_orders + host LedgerTransaction (OTA_BOOST_MARKETING).
     * - STOP: disables boost and closes active boost orders.
     */
    @Transactional(rollbackFor = Throwable.class)
    public MarketplaceListing configureListingBoost(Long id, Map<String, Object> config) {
        MarketplaceListing existing = marketplaceListingRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Listing not found with ID: " + id));

        LocalDateTime now = LocalDateTime.now();
        String listingTitle = existing.getTitle() != null ? existing.getTitle() : existing.getRoomTypeName();
        Long propId = resolveAuditPropertyId(existing.getPropertyId(), null, null);
        Property prop = propId != null ? propertyRepository.findById(propId).orElse(null) : null;
        Long agentId = prop != null ? prop.getAgentId() : null;

        // Backward-compatible simple toggle if called with empty body
        if (config == null || config.isEmpty()) {
            boolean nextState = !Boolean.TRUE.equals(existing.getIsFeaturedBoosted());
            if (!nextState) {
                return stopListingBoostInternal(existing, propId, listingTitle);
            }
            config = Map.of("action", "ACTIVATE", "boostMode", "COMMISSION_BOOST", "packageCode", "COMM_5");
        }

        String action = config.get("action") != null ? String.valueOf(config.get("action")).trim().toUpperCase(Locale.ROOT) : "ACTIVATE";
        if ("STOP".equals(action) || "DISABLE".equals(action) || "OFF".equals(action)) {
            return stopListingBoostInternal(existing, propId, listingTitle);
        }

        String boostMode = config.get("boostMode") != null
                ? String.valueOf(config.get("boostMode")).trim().toUpperCase(Locale.ROOT)
                : "COMMISSION_BOOST";
        String packageCode = config.get("packageCode") != null
                ? String.valueOf(config.get("packageCode")).trim().toUpperCase(Locale.ROOT)
                : ("PREPAID_PACKAGE".equals(boostMode) ? "PKG_15D" : "COMM_5");
        String paymentMethod = config.get("paymentMethod") != null
                ? String.valueOf(config.get("paymentMethod")).trim().toUpperCase(Locale.ROOT)
                : ("PREPAID_PACKAGE".equals(boostMode) ? "HOST_WALLET" : "PAY_PER_BOOKING");

        // Close any previously active boost orders on this listing
        List<OtaBoostOrder> prevOrders = otaBoostOrderRepository.findByListingIdOrderByCreatedAtDesc(existing.getId());
        for (OtaBoostOrder po : prevOrders) {
            if ("ACTIVE".equalsIgnoreCase(po.getStatus())) {
                po.setStatus("STOPPED");
                otaBoostOrderRepository.save(po);
            }
        }

        String orderCode = "BST-" + existing.getId() + "-" + (System.currentTimeMillis() % 1_000_000);

        if ("PREPAID_PACKAGE".equals(boostMode)) {
            int days;
            BigDecimal price;
            String pkgLabel;
            String badge;
            switch (packageCode) {
                case "PKG_7D" -> {
                    days = 7;
                    price = BigDecimal.valueOf(199_000);
                    pkgLabel = "Gói Đẩy Top 7 Ngày";
                    badge = "Tài trợ · 7 ngày";
                }
                case "PKG_30D" -> {
                    days = 30;
                    price = BigDecimal.valueOf(599_000);
                    pkgLabel = "Gói Đẩy Top VIP 30 Ngày";
                    badge = "Tài trợ · VIP Top";
                }
                default -> {
                    packageCode = "PKG_15D";
                    days = 15;
                    price = BigDecimal.valueOf(349_000);
                    pkgLabel = "Gói Đẩy Top 15 Ngày";
                    badge = "Tài trợ · Ưu tiên";
                }
            }

            LocalDateTime expiresAt = now.plusDays(days);
            existing.setIsFeaturedBoosted(true);
            existing.setBoostMode("PREPAID_PACKAGE");
            existing.setBoostExtraCommissionPercent(0);
            existing.setBoostPackageCode(packageCode);
            existing.setBoostPackagePrice(price);
            existing.setBoostStartedAt(now);
            existing.setBoostExpiresAt(expiresAt);
            existing.setRankBadge(badge);

            MarketplaceListing saved = marketplaceListingRepository.save(existing);

            otaBoostOrderRepository.save(OtaBoostOrder.builder()
                    .orderCode(orderCode)
                    .listingId(saved.getId())
                    .propertyId(saved.getPropertyId())
                    .agentId(agentId)
                    .propertyName(saved.getPropertyName())
                    .roomTypeName(listingTitle)
                    .boostMode("PREPAID_PACKAGE")
                    .packageCode(packageCode)
                    .packageLabel(pkgLabel)
                    .durationDays(days)
                    .extraCommissionPercent(0)
                    .amountPaid(price)
                    .paymentMethod(paymentMethod)
                    .status("ACTIVE")
                    .startedAt(now)
                    .expiresAt(expiresAt)
                    .build());

            // Record marketing expense in Host Ledger Cashbook
            ledgerTransactionRepository.save(LedgerTransaction.builder()
                    .type("EXPENSE")
                    .category("OTA_BOOST_MARKETING")
                    .description("Mua " + pkgLabel + " (" + orderCode + ") cho hạng phòng: " + listingTitle)
                    .amount(price)
                    .date(LocalDate.now().toString())
                    .paymentMethod("VIETQR".equals(paymentMethod) ? "BANK_TRANSFER" : "HOST_WALLET")
                    .agentId(agentId)
                    .propertyId(saved.getPropertyId())
                    .build());

            roomAuditLogService.recordManualEvent(
                    propId, null, null, null,
                    "MARKETPLACE_BOOST", null, null, null, "PREPAID_" + packageCode, null,
                    "Kích hoạt " + pkgLabel + " (" + price.longValue() + "đ · " + paymentMethod + ") cho tin OTA: " + listingTitle
            );
            return saved;
        } else {
            // Option 1: COMMISSION_BOOST (Pay-per-booking visibility booster)
            int extraPct;
            String pkgLabel;
            switch (packageCode) {
                case "COMM_3" -> {
                    extraPct = 3;
                    pkgLabel = "Đẩy Top Hoa Hồng +3%";
                }
                case "COMM_8" -> {
                    extraPct = 8;
                    pkgLabel = "Đẩy Top Siêu Tốc +8%";
                }
                default -> {
                    packageCode = "COMM_5";
                    extraPct = 5;
                    pkgLabel = "Đẩy Top Hoa Hồng +5%";
                }
            }

            existing.setIsFeaturedBoosted(true);
            existing.setBoostMode("COMMISSION_BOOST");
            existing.setBoostExtraCommissionPercent(extraPct);
            existing.setBoostPackageCode(packageCode);
            existing.setBoostPackagePrice(BigDecimal.ZERO);
            existing.setBoostStartedAt(now);
            existing.setBoostExpiresAt(null);
            existing.setRankBadge("Nổi bật +" + extraPct + "%");

            MarketplaceListing saved = marketplaceListingRepository.save(existing);

            otaBoostOrderRepository.save(OtaBoostOrder.builder()
                    .orderCode(orderCode)
                    .listingId(saved.getId())
                    .propertyId(saved.getPropertyId())
                    .agentId(agentId)
                    .propertyName(saved.getPropertyName())
                    .roomTypeName(listingTitle)
                    .boostMode("COMMISSION_BOOST")
                    .packageCode(packageCode)
                    .packageLabel(pkgLabel)
                    .durationDays(null)
                    .extraCommissionPercent(extraPct)
                    .amountPaid(BigDecimal.ZERO)
                    .paymentMethod("PAY_PER_BOOKING")
                    .status("ACTIVE")
                    .startedAt(now)
                    .expiresAt(null)
                    .build());

            roomAuditLogService.recordManualEvent(
                    propId, null, null, null,
                    "MARKETPLACE_BOOST", null, null, null, "COMMISSION_" + extraPct + "PCT", null,
                    "Bật Đẩy Top theo hoa hồng (+" + extraPct + "% mỗi đơn đặt, 0đ trả trước) cho tin OTA: " + listingTitle
            );
            return saved;
        }
    }

    private MarketplaceListing stopListingBoostInternal(MarketplaceListing existing, Long propId, String listingTitle) {
        existing.setIsFeaturedBoosted(false);
        existing.setBoostMode("NONE");
        existing.setBoostExtraCommissionPercent(0);
        existing.setBoostPackageCode(null);
        existing.setBoostPackagePrice(BigDecimal.ZERO);
        existing.setBoostExpiresAt(null);
        existing.setRankBadge("Tiêu chuẩn");
        MarketplaceListing saved = marketplaceListingRepository.save(existing);

        List<OtaBoostOrder> prevOrders = otaBoostOrderRepository.findByListingIdOrderByCreatedAtDesc(existing.getId());
        for (OtaBoostOrder po : prevOrders) {
            if ("ACTIVE".equalsIgnoreCase(po.getStatus())) {
                po.setStatus("STOPPED");
                otaBoostOrderRepository.save(po);
            }
        }

        roomAuditLogService.recordManualEvent(
                propId, null, null, null,
                "MARKETPLACE_BOOST", null, null, null, "NORMAL", null,
                "Dừng Đẩy Top OTA cho tin: " + listingTitle
        );
        return saved;
    }

    public List<OtaBoostOrder> getBoostOrdersByListing(Long listingId) {
        return otaBoostOrderRepository.findByListingIdOrderByCreatedAtDesc(listingId);
    }

    @Transactional(rollbackFor = Throwable.class)
    public MarketplaceListing createMarketplaceListing(MarketplaceListing listing) {
        // Inherit RoomType metadata if provided
        if (listing.getRoomTypeId() != null) {
            roomTypeRepository.findById(listing.getRoomTypeId()).ifPresent(rt -> {
                if (listing.getRoomTypeName() == null || listing.getRoomTypeName().isBlank()) {
                    listing.setRoomTypeName(rt.getName());
                }
                if (listing.getImageUrl() == null || listing.getImageUrl().isBlank()) {
                    listing.setImageUrl(rt.getImageUrl());
                }
                if (listing.getGalleryImages() == null || listing.getGalleryImages().isBlank()) {
                    listing.setGalleryImages(rt.getGalleryImages());
                }
                if (listing.getAmenities() == null || listing.getAmenities().isBlank()) {
                    listing.setAmenities(rt.getAmenities());
                }
                if (listing.getDescription() == null || listing.getDescription().isBlank()) {
                    listing.setDescription(rt.getDescription());
                }
                if (listing.getAreaSquareMeter() == null) {
                    listing.setAreaSquareMeter(rt.getAreaSquareMeter());
                }
                if (listing.getMaxOccupants() == null) {
                    listing.setMaxOccupants(rt.getMaxOccupants());
                }
                if (listing.getPropertyId() == null) {
                    listing.setPropertyId(rt.getPropertyId());
                }
            });
        }

        if (listing.getPropertyId() != null && (listing.getPropertyName() == null || listing.getPropertyName().isBlank())) {
            propertyRepository.findById(listing.getPropertyId()).ifPresent(prop -> {
                listing.setPropertyName(prop.getName());
                if (listing.getPropertyType() == null || listing.getPropertyType().isBlank()) {
                    listing.setPropertyType(prop.getPropertyType());
                }
            });
        }

        if (listing.getPropertyName() == null) {
            listing.setPropertyName("Cơ sở lưu trú");
        }
        if (listing.getPropertyType() == null) {
            listing.setPropertyType("HOTEL");
        }

        if (listing.getIsListedOnline() == null) {
            listing.setIsListedOnline(true);
        }
        if (listing.getInstantBooking() == null) {
            listing.setInstantBooking(true);
        }
        if (listing.getViewsCount() == null) listing.setViewsCount(0);
        if (listing.getWishlistCount() == null) listing.setWishlistCount(0);
        if (listing.getTotalBookingsCount() == null) listing.setTotalBookingsCount(0);
        if (listing.getRating() == null) listing.setRating(5.0);
        if (listing.getReviewsCount() == null) listing.setReviewsCount(0);
        if (listing.getRankBadge() == null) listing.setRankBadge("TIÊU CHUẨN");
        if (listing.getIsFeaturedBoosted() == null) listing.setIsFeaturedBoosted(false);
        if (listing.getCommissionRatePercent() == null) listing.setCommissionRatePercent(10);
        if (listing.getCancellationPolicy() == null) listing.setCancellationPolicy("FREE_24H");
        MarketplaceListing saved = marketplaceListingRepository.save(listing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), null, null),
                null, null, null,
                "MARKETPLACE_CREATE", null, null, null, "ONLINE", null,
                "Đăng bán hạng phòng lên sàn OTA: " + (saved.getTitle() != null ? saved.getTitle() : saved.getRoomTypeName())
                        + " (Giá niêm yết: " + (saved.getFinalOnlinePrice() != null ? saved.getFinalOnlinePrice() : saved.getOtaPrice()) + "đ)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteMarketplaceListing(Long id) {
        marketplaceListingRepository.findById(id).ifPresent(existing -> {
            existing.setIsListedOnline(false);
            existing.setValidFlag(2);
            marketplaceListingRepository.save(existing);
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(existing.getPropertyId(), null, null),
                    null, null, null,
                    "MARKETPLACE_DELETE", null, null, null, "SOFT_DELETED", null,
                    "Gỡ / khóa bài đăng hạng phòng khỏi sàn OTA (valid_flag=2): " + (existing.getTitle() != null ? existing.getTitle() : existing.getRoomTypeName())
            );
        });
    }

    // ==========================================
    // 7. VOUCHERS & PRICING RULES
    // ==========================================
    public List<PromotionVoucher> getAllVouchers(Long propertyId, Long agentId) {
        List<PromotionVoucher> list;
        if (propertyId != null) {
            list = promotionVoucherRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = promotionVoucherRepository.findByAgentId(agentId);
        } else {
            list = promotionVoucherRepository.findAll();
        }
        return list.stream()
                .sorted(Comparator.comparing(PromotionVoucher::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    @Transactional(rollbackFor = Throwable.class)
    public PromotionVoucher createVoucher(PromotionVoucher voucher) {
        normalizeVoucherDefaults(voucher);
        PromotionVoucher saved = promotionVoucherRepository.save(voucher);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), null),
                null, null, null,
                "VOUCHER_CREATE", null, null, null, saved.getStatus(), null,
                "Tạo chiến dịch [" + saved.getCode() + "] (" + saved.getAppliedTargetDisplay()
                        + " · Giảm " + saved.getDiscountPercent() + "%)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public PromotionVoucher updateVoucher(Long id, PromotionVoucher payload) {
        PromotionVoucher existing = promotionVoucherRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chiến dịch #" + id));
        if (payload.getCampaignName() != null) existing.setCampaignName(payload.getCampaignName().trim());
        if (payload.getDescription() != null) existing.setDescription(payload.getDescription().trim());
        if (payload.getCode() != null && !payload.getCode().isBlank()) existing.setCode(payload.getCode().trim().toUpperCase());
        if (payload.getDiscountPercent() != null) existing.setDiscountPercent(payload.getDiscountPercent());
        if (payload.getMinBookingValue() != null) existing.setMinBookingValue(payload.getMinBookingValue());
        if (payload.getMaxDiscount() != null) existing.setMaxDiscount(payload.getMaxDiscount());
        if (payload.getValidFrom() != null) existing.setValidFrom(payload.getValidFrom());
        if (payload.getValidUntil() != null) existing.setValidUntil(payload.getValidUntil());
        if (payload.getUsageLimitType() != null) existing.setUsageLimitType(payload.getUsageLimitType());
        if (payload.getMaxUsageCount() != null) existing.setMaxUsageCount(payload.getMaxUsageCount());
        if (payload.getStatus() != null) existing.setStatus(payload.getStatus().toUpperCase());
        if (payload.getScopeType() != null) existing.setScopeType(payload.getScopeType());
        if (payload.getTargetFeature() != null) existing.setTargetFeature(payload.getTargetFeature().toUpperCase());
        if (payload.getGeoScopeType() != null) existing.setGeoScopeType(payload.getGeoScopeType().toUpperCase());
        existing.setTargetRegions(payload.getTargetRegions());
        existing.setTargetProvinceCodes(payload.getTargetProvinceCodes());
        existing.setTargetProvinceNames(payload.getTargetProvinceNames());
        existing.setTargetWardCodes(payload.getTargetWardCodes());
        existing.setTargetWardNames(payload.getTargetWardNames());
        existing.setTargetPropertyIds(payload.getTargetPropertyIds());
        existing.setTargetPropertyNames(payload.getTargetPropertyNames());
        if (payload.getTargetPropertyTypes() != null) existing.setTargetPropertyTypes(payload.getTargetPropertyTypes());
        if (payload.getStackableWithVip() != null) existing.setStackableWithVip(payload.getStackableWithVip());
        normalizeVoucherDefaults(existing);
        return promotionVoucherRepository.save(existing);
    }

    private void normalizeVoucherDefaults(PromotionVoucher v) {
        if (v.getCode() != null) v.setCode(v.getCode().trim().toUpperCase());
        if (v.getUsedCount() == null) v.setUsedCount(0);
        if (v.getStatus() == null || v.getStatus().isBlank()) v.setStatus("ACTIVE");
        if (v.getScopeType() == null || v.getScopeType().isBlank()) v.setScopeType("ALL_ROOMS");
        if (v.getUsageLimitType() == null || v.getUsageLimitType().isBlank()) v.setUsageLimitType("LIMITED");
        if (v.getTargetFeature() == null || v.getTargetFeature().isBlank()) v.setTargetFeature("ALL_FEATURES");
        if (v.getGeoScopeType() == null || v.getGeoScopeType().isBlank()) v.setGeoScopeType("ALL_VIETNAM");
        if (v.getTargetPropertyTypes() == null || v.getTargetPropertyTypes().isBlank()) v.setTargetPropertyTypes("ALL");
        if (v.getStackableWithVip() == null) {
            v.setStackableWithVip(v.isEffectiveStackableWithVip());
        }
        if (v.getCampaignName() == null || v.getCampaignName().isBlank()) {
            v.setCampaignName(v.getAppliedTargetDisplay() != null && !v.getAppliedTargetDisplay().isBlank()
                    ? v.getAppliedTargetDisplay()
                    : "Chiến dịch " + v.getCode());
        }
        v.setAppliedTargetDisplay(com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.buildHumanScopeLabel(v));
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteVoucher(Long id) {
        promotionVoucherRepository.findById(id).ifPresent(existing -> {
            existing.setStatus("EXPIRED");
            existing.setValidFlag(2);
            promotionVoucherRepository.save(existing);
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(existing.getPropertyId(), existing.getAgentId(), null),
                    null, null, null,
                    "VOUCHER_DELETE", null, null, existing.getStatus(), "SOFT_DELETED", null,
                    "Khóa / ẩn mã khuyến mãi [" + existing.getCode() + "] (valid_flag=2)"
            );
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public List<DynamicPriceRule> getAllPricingRules(Long propertyId, Long agentId) {
        if (propertyId != null) {
            List<DynamicPriceRule> existingRules = dynamicPriceRuleRepository.findByPropertyId(propertyId);
            List<com.ecomer.productmanagement.entity.RoomType> roomTypes = roomTypeRepository.findByPropertyId(propertyId);

            if (roomTypes != null && !roomTypes.isEmpty()) {
                Map<String, DynamicPriceRule> ruleMap = new HashMap<>();
                for (DynamicPriceRule rule : existingRules) {
                    if (rule.getRoomType() != null) {
                        ruleMap.put(rule.getRoomType().trim().toLowerCase(), rule);
                    }
                }

                Set<String> validRoomTypeNames = new HashSet<>();
                List<DynamicPriceRule> resultRules = new ArrayList<>();

                for (com.ecomer.productmanagement.entity.RoomType rt : roomTypes) {
                    if (rt.getName() == null || rt.getName().isBlank()) continue;
                    String rtKey = rt.getName().trim().toLowerCase();
                    validRoomTypeNames.add(rtKey);

                    if (!ruleMap.containsKey(rtKey)) {
                        BigDecimal weekday = rt.getBasePrice() != null ? rt.getBasePrice() : BigDecimal.valueOf(500000);
                        BigDecimal weekend = weekday.multiply(BigDecimal.valueOf(1.2)).setScale(0, RoundingMode.HALF_UP);

                        DynamicPriceRule newRule = DynamicPriceRule.builder()
                                .propertyId(propertyId)
                                .agentId(agentId != null ? agentId : (propertyRepository.findById(propertyId).map(Property::getAgentId).orElse(null)))
                                .roomType(rt.getName().trim())
                                .weekdayPrice(weekday)
                                .weekendPrice(weekend)
                                .holidaySurchargePercent(15)
                                .build();

                        DynamicPriceRule saved = dynamicPriceRuleRepository.save(newRule);
                        resultRules.add(saved);
                    } else {
                        DynamicPriceRule existing = ruleMap.get(rtKey);
                        // Đảm bảo tên hiển thị chuẩn
                        if (!rt.getName().trim().equals(existing.getRoomType())) {
                            existing.setRoomType(rt.getName().trim());
                            existing = dynamicPriceRuleRepository.save(existing);
                        }
                        resultRules.add(existing);
                    }
                }

                // Soft-delete những rules mồ côi nếu hạng phòng tương ứng đã bị ẩn
                for (DynamicPriceRule rule : existingRules) {
                    String ruleKey = rule.getRoomType() != null ? rule.getRoomType().trim().toLowerCase() : "";
                    if (!validRoomTypeNames.contains(ruleKey)) {
                        rule.setValidFlag(2);
                        dynamicPriceRuleRepository.save(rule);
                    }
                }

                return resultRules;
            } else if (existingRules != null && !existingRules.isEmpty()) {
                for (DynamicPriceRule rule : existingRules) {
                    rule.setValidFlag(2);
                }
                dynamicPriceRuleRepository.saveAll(existingRules);
                return Collections.emptyList();
            }
            return Collections.emptyList();
        }
        if (agentId != null) {
            return dynamicPriceRuleRepository.findByAgentId(agentId);
        }
        return dynamicPriceRuleRepository.findAll();
    }

    @Transactional(rollbackFor = Throwable.class)
    public DynamicPriceRule updatePricingRule(Long id, DynamicPriceRule details) {
        DynamicPriceRule existing = dynamicPriceRuleRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Rule not found with ID: " + id));
        existing.setWeekdayPrice(details.getWeekdayPrice());
        existing.setWeekendPrice(details.getWeekendPrice());
        existing.setHolidaySurchargePercent(details.getHolidaySurchargePercent());
        if (details.getVatInclusive() != null) existing.setVatInclusive(details.getVatInclusive());
        if (details.getPropertyId() != null) existing.setPropertyId(details.getPropertyId());
        if (details.getAgentId() != null) existing.setAgentId(details.getAgentId());
        DynamicPriceRule saved = dynamicPriceRuleRepository.save(existing);

        // Đồng bộ ngược lại RoomType và Room nếu giá ngày thường thay đổi:
        if (existing.getPropertyId() != null && existing.getRoomType() != null) {
            List<com.ecomer.productmanagement.entity.RoomType> rts = roomTypeRepository.findByPropertyId(existing.getPropertyId());
            for (com.ecomer.productmanagement.entity.RoomType rt : rts) {
                if (existing.getRoomType().equalsIgnoreCase(rt.getName())) {
                    rt.setBasePrice(saved.getWeekdayPrice());
                    if (saved.getVatInclusive() != null) {
                        rt.setVatInclusive(saved.getVatInclusive());
                        syncVatInclusiveToListings(existing.getPropertyId(), rt.getId(), rt.getName(), saved.getVatInclusive());
                    }
                    roomTypeRepository.save(rt);

                    List<Room> rooms = roomRepository.findByRoomTypeId(rt.getId());
                    if (rooms != null && !rooms.isEmpty()) {
                        for (Room r : rooms) {
                            r.setBasePrice(saved.getWeekdayPrice());
                        }
                        roomRepository.saveAll(rooms);
                    }
                    break;
                }
            }
        }

        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), null),
                null, null, null,
                "PRICING_RULE_UPDATE", null, null, null, null, null,
                "Cập nhật bảng giá linh hoạt hạng phòng " + saved.getRoomType()
                        + " (Ngày thường: " + saved.getWeekdayPrice() + "đ · Cuối tuần: " + saved.getWeekendPrice()
                        + "đ · Phụ thu Lễ: +" + saved.getHolidaySurchargePercent() + "%)"
        );
        return saved;
    }

    // ==========================================
    // 8. FINANCIAL LEDGER & CASH FLOW
    // ==========================================
    public List<LedgerTransaction> getAllTransactions(Long propertyId, Long agentId) {
        return getAllTransactions(propertyId, agentId, null, null);
    }

    public List<LedgerTransaction> getAllTransactions(Long propertyId, Long agentId, String dateFrom, String dateTo) {
        List<LedgerTransaction> list;
        if (propertyId != null) {
            list = ledgerTransactionRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = ledgerTransactionRepository.findByAgentId(agentId);
        } else {
            list = ledgerTransactionRepository.findAll();
        }
        boolean hasDateFilter = (dateFrom != null && !dateFrom.isBlank()) || (dateTo != null && !dateTo.isBlank());
        return list.stream()
                .filter(t -> !hasDateFilter || matchesIsoDateRange(t.getDate() != null ? t.getDate() : t.getCreatedAt(), dateFrom, dateTo))
                .sorted(Comparator.comparing(LedgerTransaction::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    @Transactional(rollbackFor = Throwable.class)
    public LedgerTransaction createTransaction(LedgerTransaction transaction) {
        if (transaction.getDate() == null) {
            transaction.setDate(LocalDate.now().toString());
        }
        LedgerTransaction saved = ledgerTransactionRepository.save(transaction);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), null),
                null, null, null,
                "LEDGER_CREATE", null, null, null, saved.getType(), null,
                "Tạo phiếu " + ("INCOME".equalsIgnoreCase(saved.getType()) ? "THU" : "CHI")
                        + " sổ quỹ: " + (saved.getCategory() != null ? saved.getCategory() : "")
                        + " · " + saved.getAmount() + "đ (" + (saved.getDescription() != null ? saved.getDescription() : "") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteTransaction(Long id) {
        ledgerTransactionRepository.findById(id).ifPresent(existing -> {
            existing.setValidFlag(2);
            ledgerTransactionRepository.save(existing);
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(existing.getPropertyId(), existing.getAgentId(), null),
                    null, null, null,
                    "LEDGER_DELETE", null, null, existing.getType(), "SOFT_DELETED", null,
                    "Ẩn / khóa phiếu thu/chi sổ quỹ #" + id + " (valid_flag=2) (" + existing.getCategory() + " · " + existing.getAmount() + "đ)"
            );
        });
    }

    // ==========================================
    // 9. LEASES & CONTRACTS
    // ==========================================
    public List<LeaseContract> getAllLeases(Long propertyId, Long agentId) {
        List<LeaseContract> list;
        if (propertyId != null) {
            list = leaseContractRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = leaseContractRepository.findByAgentId(agentId);
        } else {
            list = leaseContractRepository.findAll();
        }
        return list.stream()
                .sorted(Comparator.comparing(LeaseContract::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    @Transactional(rollbackFor = Throwable.class)
    public LeaseContract createLease(LeaseContract lease) {
        if (lease.getContractCode() == null || lease.getContractCode().isBlank()) {
            lease.setContractCode("HD-" + LocalDate.now().getYear() + "-" + (System.currentTimeMillis() % 100000));
        }
        if (lease.getStatus() == null || lease.getStatus().isBlank()) {
            lease.setStatus("ACTIVE");
        }
        if (lease.getStartDate() == null || lease.getStartDate().isBlank()) {
            lease.setStartDate(LocalDate.now().toString());
        }
        if (lease.getEndDate() == null || lease.getEndDate().isBlank()) {
            lease.setEndDate(LocalDate.now().plusMonths(6).toString());
        }
        if (lease.getMonthlyRent() == null) {
            lease.setMonthlyRent(BigDecimal.ZERO);
        }
        if (lease.getDepositAmount() == null) {
            lease.setDepositAmount(BigDecimal.ZERO);
        }
        if (lease.getPaymentCycleMonths() == null || lease.getPaymentCycleMonths() <= 0) {
            lease.setPaymentCycleMonths(1);
        }
        if (lease.getPaymentDueDay() == null || lease.getPaymentDueDay() < 1 || lease.getPaymentDueDay() > 31) {
            lease.setPaymentDueDay(5);
        }
        if (lease.getOccupantsCount() == null || lease.getOccupantsCount() <= 0) {
            lease.setOccupantsCount(1);
        }
        if (lease.getNoticePeriodDays() == null || lease.getNoticePeriodDays() < 0) {
            lease.setNoticePeriodDays(30);
        }
        if (lease.getElectricityRate() == null) {
            lease.setElectricityRate(BigDecimal.valueOf(3500));
        }
        if (lease.getWaterRate() == null) {
            lease.setWaterRate(BigDecimal.valueOf(20000));
        }
        if (lease.getServiceFee() == null) {
            lease.setServiceFee(BigDecimal.ZERO);
        }
        if (lease.getSignedAt() == null && (
                (lease.getLandlordSignature() != null && !lease.getLandlordSignature().isBlank())
                || (lease.getTenantSignature() != null && !lease.getTenantSignature().isBlank()))) {
            lease.setSignedAt(LocalDateTime.now());
        }

        Room room = resolveRoomForOps(null, lease.getPropertyId(), lease.getRoomNumber());
        if (room != null) {
            if (lease.getPropertyId() == null) {
                lease.setPropertyId(room.getPropertyId());
            }
            if ("ACTIVE".equalsIgnoreCase(lease.getStatus()) && "AVAILABLE".equalsIgnoreCase(room.getStatus())) {
                room.setStatus("OCCUPIED");
                roomRepository.save(room);
            }
        }

        LeaseContract saved = leaseContractRepository.save(lease);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                room != null ? room.getId() : null, saved.getRoomNumber(), null,
                "LEASE_CREATE", null, room != null ? room.getStatus() : null, null, saved.getStatus(), saved.getTenantName(),
                "Tạo hợp đồng thuê dài hạn [" + saved.getContractCode() + "] cho Phòng #" + saved.getRoomNumber()
                        + " (Khách thuê: " + saved.getTenantName() + " · Giá: " + saved.getMonthlyRent() + "đ/tháng)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public LeaseContract updateLease(Long id, LeaseContract details) {
        LeaseContract existing = leaseContractRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Lease contract not found with ID: " + id));
        String prevStatus = existing.getStatus();

        if (details.getRoomNumber() != null && !details.getRoomNumber().isBlank()) existing.setRoomNumber(details.getRoomNumber());
        if (details.getTenantName() != null && !details.getTenantName().isBlank()) existing.setTenantName(details.getTenantName());
        if (details.getPhone() != null && !details.getPhone().isBlank()) existing.setPhone(details.getPhone());
        if (details.getIdentityCard() != null) existing.setIdentityCard(details.getIdentityCard());
        if (details.getTenantEmail() != null) existing.setTenantEmail(details.getTenantEmail());
        if (details.getTenantAddress() != null) existing.setTenantAddress(details.getTenantAddress());
        if (details.getOccupantsCount() != null) existing.setOccupantsCount(details.getOccupantsCount());
        if (details.getLandlordName() != null) existing.setLandlordName(details.getLandlordName());
        if (details.getLandlordPhone() != null) existing.setLandlordPhone(details.getLandlordPhone());
        if (details.getStartDate() != null && !details.getStartDate().isBlank()) existing.setStartDate(details.getStartDate());
        if (details.getEndDate() != null && !details.getEndDate().isBlank()) existing.setEndDate(details.getEndDate());
        if (details.getMonthlyRent() != null) existing.setMonthlyRent(details.getMonthlyRent());
        if (details.getDepositAmount() != null) existing.setDepositAmount(details.getDepositAmount());
        if (details.getPaymentCycleMonths() != null) existing.setPaymentCycleMonths(details.getPaymentCycleMonths());
        if (details.getPaymentDueDay() != null) existing.setPaymentDueDay(details.getPaymentDueDay());
        if (details.getElectricityRate() != null) existing.setElectricityRate(details.getElectricityRate());
        if (details.getWaterRate() != null) existing.setWaterRate(details.getWaterRate());
        if (details.getServiceFee() != null) existing.setServiceFee(details.getServiceFee());
        if (details.getNoticePeriodDays() != null) existing.setNoticePeriodDays(details.getNoticePeriodDays());
        if (details.getDepositPolicy() != null) existing.setDepositPolicy(details.getDepositPolicy());
        if (details.getHouseRules() != null) existing.setHouseRules(details.getHouseRules());
        if (details.getHandoverAssets() != null) existing.setHandoverAssets(details.getHandoverAssets());
        if (details.getTermsAndConditions() != null) existing.setTermsAndConditions(details.getTermsAndConditions());
        if (details.getTermsAccepted() != null) existing.setTermsAccepted(details.getTermsAccepted());
        if (details.getLandlordSignature() != null) existing.setLandlordSignature(details.getLandlordSignature());
        if (details.getTenantSignature() != null) existing.setTenantSignature(details.getTenantSignature());
        if (details.getSignedAt() != null) existing.setSignedAt(details.getSignedAt());
        if (details.getStatus() != null && !details.getStatus().isBlank()) existing.setStatus(details.getStatus().toUpperCase());

        LeaseContract saved = leaseContractRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                null, saved.getRoomNumber(), null,
                "LEASE_UPDATE", null, null, prevStatus, saved.getStatus(), saved.getTenantName(),
                "Cập nhật hợp đồng thuê [" + saved.getContractCode() + "] Phòng #" + saved.getRoomNumber()
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public LeaseContract updateLeaseStatus(Long id, String status) {
        LeaseContract existing = leaseContractRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Lease contract not found with ID: " + id));
        String prevStatus = existing.getStatus();
        String nextStatus = (status != null && !status.isBlank()) ? status.trim().toUpperCase() : "ACTIVE";
        existing.setStatus(nextStatus);
        LeaseContract saved = leaseContractRepository.save(existing);

        Room room = resolveRoomForOps(null, saved.getPropertyId(), saved.getRoomNumber());
        if (room != null && "TERMINATED".equalsIgnoreCase(nextStatus) && "OCCUPIED".equalsIgnoreCase(room.getStatus())) {
            room.setStatus("CLEANING");
            roomRepository.save(room);
            ensureCleaningTaskForRoom(room, "CHECK_OUT_CLEANING",
                    "Thanh lý hợp đồng thuê dài hạn [" + saved.getContractCode() + "] — cần dọn phòng bàn giao");
        }

        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                room != null ? room.getId() : null, saved.getRoomNumber(), null,
                "LEASE_STATUS", null, room != null ? room.getStatus() : null, prevStatus, nextStatus, saved.getTenantName(),
                "Cập nhật trạng thái hợp đồng [" + saved.getContractCode() + "]: " + prevStatus + " -> " + nextStatus
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteLease(Long id) {
        LeaseContract existing = leaseContractRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Lease contract not found with ID: " + id));
        existing.setValidFlag(2);
        leaseContractRepository.save(existing);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(existing.getPropertyId(), existing.getAgentId(), existing.getRoomNumber()),
                null, existing.getRoomNumber(), null,
                "LEASE_DELETE", null, null, existing.getStatus(), "SOFT_DELETED", existing.getTenantName(),
                "Khóa / ẩn hợp đồng thuê [" + existing.getContractCode() + "] (valid_flag=2) Phòng #" + existing.getRoomNumber()
        );
    }

    // ==========================================
    // 10. HOUSEKEEPING & MAINTENANCE TICKETS
    // ==========================================
    private Room resolveRoomForOps(Long roomId, Long propertyId, String roomNumber) {
        if (roomId != null) {
            Optional<Room> byId = roomRepository.findById(roomId);
            if (byId.isPresent()) return byId.get();
        }
        if (roomNumber == null || roomNumber.isBlank()) return null;
        String target = roomNumber.trim();
        List<Room> candidates = propertyId != null
                ? roomRepository.findByPropertyId(propertyId)
                : roomRepository.findAll();
        return candidates.stream()
                .filter(r -> r.getRoomNumber() != null && r.getRoomNumber().trim().equalsIgnoreCase(target))
                .findFirst()
                .orElse(null);
    }

    private void ensureCleaningTaskForRoom(Room room, String taskType, String notes) {
        if (room == null || room.getRoomNumber() == null || room.getRoomNumber().isBlank()) return;
        List<HousekeepingTask> openTasks = room.getPropertyId() != null
                ? housekeepingTaskRepository.findByPropertyIdAndRoomNumberAndStatusNot(room.getPropertyId(), room.getRoomNumber(), "COMPLETED")
                : housekeepingTaskRepository.findAllByOrderByIdDesc().stream()
                        .filter(t -> room.getRoomNumber().equalsIgnoreCase(t.getRoomNumber()) && !"COMPLETED".equalsIgnoreCase(t.getStatus()))
                        .collect(Collectors.toList());
        if (openTasks != null && !openTasks.isEmpty()) return;

        HousekeepingTask task = HousekeepingTask.builder()
                .roomId(room.getId())
                .roomNumber(room.getRoomNumber())
                .taskType(taskType != null && !taskType.isBlank() ? taskType : "CHECK_OUT_CLEANING")
                .priority("CHECK_OUT_CLEANING".equalsIgnoreCase(taskType) ? "HIGH" : "NORMAL")
                .status("PENDING")
                .notes(notes)
                .propertyId(room.getPropertyId())
                .createdAt(LocalDateTime.now())
                .build();
        housekeepingTaskRepository.save(task);
    }

    private void completeOpenHousekeepingTasksForRoom(Long propertyId, String roomNumber) {
        if (roomNumber == null || roomNumber.isBlank()) return;
        List<HousekeepingTask> openTasks = propertyId != null
                ? housekeepingTaskRepository.findByPropertyIdAndRoomNumberAndStatusNot(propertyId, roomNumber, "COMPLETED")
                : housekeepingTaskRepository.findAllByOrderByIdDesc().stream()
                        .filter(t -> roomNumber.equalsIgnoreCase(t.getRoomNumber()) && !"COMPLETED".equalsIgnoreCase(t.getStatus()))
                        .collect(Collectors.toList());
        if (openTasks == null || openTasks.isEmpty()) return;
        LocalDateTime now = LocalDateTime.now();
        for (HousekeepingTask t : openTasks) {
            t.setStatus("COMPLETED");
            t.setCompletedAt(now);
        }
        housekeepingTaskRepository.saveAll(openTasks);
    }

    private String normalizeHousekeepingStatus(String raw) {
        if (raw == null || raw.isBlank()) return "PENDING";
        String upper = raw.trim().toUpperCase();
        if ("CLEANING".equals(upper) || "IN_PROGRESS".equals(upper)) return "IN_PROGRESS";
        if ("CLEAN".equals(upper) || "DONE".equals(upper) || "COMPLETED".equals(upper)) return "COMPLETED";
        return "PENDING";
    }

    private String normalizeMaintenanceStatus(String raw) {
        if (raw == null || raw.isBlank()) return "PENDING";
        String upper = raw.trim().toUpperCase();
        if ("FIXING".equals(upper) || "IN_PROGRESS".equals(upper)) return "IN_PROGRESS";
        if ("RESOLVED".equals(upper) || "COMPLETED".equals(upper) || "DONE".equals(upper)) return "RESOLVED";
        return "PENDING";
    }

    @Transactional(rollbackFor = Throwable.class)
    public List<HousekeepingTask> getAllHousekeepingTasks(Long propertyId, Long agentId) {
        List<Room> cleaningRooms = propertyId != null
                ? roomRepository.findByPropertyIdAndStatus(propertyId, "CLEANING")
                : roomRepository.findByStatus("CLEANING");
        if (cleaningRooms != null) {
            for (Room r : cleaningRooms) {
                ensureCleaningTaskForRoom(r, "CHECK_OUT_CLEANING", "Phòng đang ở trạng thái chờ dọn dẹp");
            }
        }
        if (propertyId != null) {
            return housekeepingTaskRepository.findByPropertyIdOrderByIdDesc(propertyId);
        }
        if (agentId != null) {
            return housekeepingTaskRepository.findByAgentIdOrderByIdDesc(agentId);
        }
        return housekeepingTaskRepository.findAllByOrderByIdDesc();
    }

    @Transactional(rollbackFor = Throwable.class)
    public HousekeepingTask createHousekeepingTask(HousekeepingTask task) {
        Room room = resolveRoomForOps(task.getRoomId(), task.getPropertyId(), task.getRoomNumber());
        if (room != null) {
            task.setRoomId(room.getId());
            if (task.getRoomNumber() == null || task.getRoomNumber().isBlank()) {
                task.setRoomNumber(room.getRoomNumber());
            }
            if (task.getPropertyId() == null) {
                task.setPropertyId(room.getPropertyId());
            }
        }
        if (task.getRoomNumber() == null || task.getRoomNumber().isBlank()) {
            throw new IllegalArgumentException("Vui lòng chọn số phòng cần dọn dẹp.");
        }
        task.setStatus(normalizeHousekeepingStatus(task.getStatus()));
        if (task.getTaskType() == null || task.getTaskType().isBlank()) {
            task.setTaskType("DAILY_CLEANING");
        }
        if (task.getPriority() == null || task.getPriority().isBlank()) {
            task.setPriority("NORMAL");
        }
        if (task.getCreatedAt() == null) {
            task.setCreatedAt(LocalDateTime.now());
        }
        if ("COMPLETED".equals(task.getStatus())) {
            task.setCompletedAt(LocalDateTime.now());
        }

        HousekeepingTask saved = housekeepingTaskRepository.save(task);
        if (room != null && !"COMPLETED".equals(saved.getStatus()) && "AVAILABLE".equalsIgnoreCase(room.getStatus())) {
            room.setStatus("CLEANING");
            roomRepository.save(room);
        }

        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                saved.getRoomId(), saved.getRoomNumber(), null,
                "HOUSEKEEPING_CREATE", null, room != null ? room.getStatus() : null, null, saved.getStatus(), saved.getAssignedStaff(),
                "Tạo lệnh dọn phòng #" + saved.getRoomNumber() + " (" + saved.getTaskType()
                        + (saved.getAssignedStaff() != null && !saved.getAssignedStaff().isBlank() ? " · Nhân viên: " + saved.getAssignedStaff() : "") + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public HousekeepingTask updateHousekeepingTask(Long id, Map<String, Object> body) {
        HousekeepingTask task = housekeepingTaskRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Housekeeping task not found with ID: " + id));
        String prevStatus = task.getStatus();

        if (body != null) {
            if (body.containsKey("status") && body.get("status") != null) {
                task.setStatus(normalizeHousekeepingStatus(String.valueOf(body.get("status"))));
            }
            if (body.containsKey("assignedStaff")) {
                Object staff = body.get("assignedStaff");
                task.setAssignedStaff(staff != null ? String.valueOf(staff).trim() : null);
            }
            if (body.containsKey("priority") && body.get("priority") != null) {
                task.setPriority(String.valueOf(body.get("priority")).trim().toUpperCase());
            }
            if (body.containsKey("taskType") && body.get("taskType") != null) {
                task.setTaskType(String.valueOf(body.get("taskType")).trim().toUpperCase());
            }
            if (body.containsKey("notes")) {
                Object notes = body.get("notes");
                task.setNotes(notes != null ? String.valueOf(notes) : null);
            }
        }

        if ("COMPLETED".equals(task.getStatus())) {
            task.setCompletedAt(LocalDateTime.now());
        } else {
            task.setCompletedAt(null);
        }

        HousekeepingTask saved = housekeepingTaskRepository.save(task);
        Room room = resolveRoomForOps(saved.getRoomId(), saved.getPropertyId(), saved.getRoomNumber());
        String prevRoomStatus = room != null ? room.getStatus() : null;
        String nextRoomStatus = prevRoomStatus;

        if (room != null) {
            if ("COMPLETED".equals(saved.getStatus()) && "CLEANING".equalsIgnoreCase(room.getStatus())) {
                List<HousekeepingTask> remainingOpen = room.getPropertyId() != null
                        ? housekeepingTaskRepository.findByPropertyIdAndRoomNumberAndStatusNot(room.getPropertyId(), room.getRoomNumber(), "COMPLETED")
                        : List.of();
                boolean hasOtherOpen = remainingOpen.stream().anyMatch(t -> !t.getId().equals(saved.getId()));
                if (!hasOtherOpen) {
                    room.setStatus("AVAILABLE");
                    roomRepository.save(room);
                    nextRoomStatus = "AVAILABLE";
                }
            } else if (!"COMPLETED".equals(saved.getStatus()) && "AVAILABLE".equalsIgnoreCase(room.getStatus())) {
                room.setStatus("CLEANING");
                roomRepository.save(room);
                nextRoomStatus = "CLEANING";
            }
        }

        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                saved.getRoomId(), saved.getRoomNumber(), null,
                "HOUSEKEEPING_UPDATE", prevRoomStatus, nextRoomStatus, prevStatus, saved.getStatus(), saved.getAssignedStaff(),
                "Cập nhật buồng phòng #" + saved.getRoomNumber() + ": " + prevStatus + " -> " + saved.getStatus()
                        + (saved.getAssignedStaff() != null && !saved.getAssignedStaff().isBlank() ? " (Phụ trách: " + saved.getAssignedStaff() + ")" : "")
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteHousekeepingTask(Long id) {
        HousekeepingTask task = housekeepingTaskRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Housekeeping task not found with ID: " + id));
        task.setValidFlag(2);
        housekeepingTaskRepository.saveAndFlush(task);
        Room room = resolveRoomForOps(task.getRoomId(), task.getPropertyId(), task.getRoomNumber());
        if (room != null && "CLEANING".equalsIgnoreCase(room.getStatus())) {
            List<HousekeepingTask> remainingOpen = room.getPropertyId() != null
                    ? housekeepingTaskRepository.findByPropertyIdAndRoomNumberAndStatusNot(room.getPropertyId(), room.getRoomNumber(), "COMPLETED")
                    : List.of();
            if (remainingOpen == null || remainingOpen.isEmpty()) {
                room.setStatus("AVAILABLE");
                roomRepository.save(room);
            }
        }
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(task.getPropertyId(), task.getAgentId(), task.getRoomNumber()),
                task.getRoomId(), task.getRoomNumber(), null,
                "HOUSEKEEPING_DELETE", null, room != null ? room.getStatus() : null, task.getStatus(), "DELETED", task.getAssignedStaff(),
                "Xóa lệnh dọn phòng #" + task.getRoomNumber() + " (#HK-" + id + ")"
        );
    }

    public List<MaintenanceTicket> getAllMaintenanceTickets(Long propertyId, Long agentId) {
        List<MaintenanceTicket> list;
        if (propertyId != null) {
            list = maintenanceTicketRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = maintenanceTicketRepository.findByAgentId(agentId);
        } else {
            list = maintenanceTicketRepository.findAll();
        }
        return list.stream()
                .sorted(Comparator.comparing(MaintenanceTicket::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    @Transactional(rollbackFor = Throwable.class)
    public MaintenanceTicket createMaintenanceTicket(MaintenanceTicket ticket) {
        if (ticket.getRoomNumber() == null || ticket.getRoomNumber().isBlank()) {
            throw new IllegalArgumentException("Vui lòng chọn số phòng báo sự cố.");
        }
        if (ticket.getIssueTitle() == null || ticket.getIssueTitle().isBlank()) {
            ticket.setIssueTitle("Sự cố thiết bị phòng " + ticket.getRoomNumber());
        }
        if (ticket.getCategory() == null || ticket.getCategory().isBlank()) {
            ticket.setCategory("ĐIỆN - NƯỚC");
        }
        if (ticket.getPriority() == null || ticket.getPriority().isBlank()) {
            ticket.setPriority("MEDIUM");
        } else {
            ticket.setPriority(ticket.getPriority().trim().toUpperCase());
        }
        ticket.setStatus(normalizeMaintenanceStatus(ticket.getStatus()));
        if (ticket.getReportedDate() == null || ticket.getReportedDate().isBlank()) {
            ticket.setReportedDate(LocalDate.now().toString());
        }
        if (ticket.getEstimatedCost() == null) {
            ticket.setEstimatedCost(BigDecimal.ZERO);
        }

        Room room = resolveRoomForOps(null, ticket.getPropertyId(), ticket.getRoomNumber());
        String prevRoomStatus = room != null ? room.getStatus() : null;
        if (room != null) {
            if (ticket.getPropertyId() == null) {
                ticket.setPropertyId(room.getPropertyId());
            }
            if (!"RESOLVED".equals(ticket.getStatus())
                    && ("AVAILABLE".equalsIgnoreCase(room.getStatus()) || "CLEANING".equalsIgnoreCase(room.getStatus()))) {
                room.setStatus("MAINTENANCE");
                roomRepository.save(room);
            }
        }

        MaintenanceTicket saved = maintenanceTicketRepository.save(ticket);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                room != null ? room.getId() : null, saved.getRoomNumber(), null,
                "MAINTENANCE_CREATE", prevRoomStatus, room != null ? room.getStatus() : null, null, saved.getStatus(), saved.getTechnicianName(),
                "Tạo phiếu bảo trì/sửa chữa cho Phòng #" + saved.getRoomNumber()
                        + " (" + saved.getIssueTitle() + " · Hạng mục: " + saved.getCategory()
                        + " · Mức độ: " + saved.getPriority() + ")"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public MaintenanceTicket updateMaintenanceStatus(Long id, String status) {
        Map<String, Object> payload = new HashMap<>();
        payload.put("status", status);
        return updateMaintenanceTicket(id, payload);
    }

    @Transactional(rollbackFor = Throwable.class)
    public MaintenanceTicket updateMaintenanceTicket(Long id, Map<String, Object> body) {
        MaintenanceTicket ticket = maintenanceTicketRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Ticket not found with ID: " + id));
        String prevStatus = ticket.getStatus();

        if (body != null) {
            if (body.containsKey("status") && body.get("status") != null) {
                ticket.setStatus(normalizeMaintenanceStatus(String.valueOf(body.get("status"))));
            }
            if (body.containsKey("technicianName")) {
                Object tech = body.get("technicianName");
                ticket.setTechnicianName(tech != null ? String.valueOf(tech).trim() : null);
            }
            if (body.containsKey("priority") && body.get("priority") != null) {
                ticket.setPriority(String.valueOf(body.get("priority")).trim().toUpperCase());
            }
            if (body.containsKey("category") && body.get("category") != null) {
                ticket.setCategory(String.valueOf(body.get("category")).trim());
            }
            if (body.containsKey("issueTitle") && body.get("issueTitle") != null) {
                ticket.setIssueTitle(String.valueOf(body.get("issueTitle")).trim());
            } else if (body.containsKey("issueDescription") && body.get("issueDescription") != null) {
                ticket.setIssueTitle(String.valueOf(body.get("issueDescription")).trim());
            }
            Object costVal = body.containsKey("estimatedCost") ? body.get("estimatedCost") : body.get("costEstimate");
            if (costVal != null && !String.valueOf(costVal).isBlank()) {
                try {
                    ticket.setEstimatedCost(new BigDecimal(String.valueOf(costVal)));
                } catch (NumberFormatException ignored) {}
            }
        }

        MaintenanceTicket saved = maintenanceTicketRepository.save(ticket);
        Room room = resolveRoomForOps(null, saved.getPropertyId(), saved.getRoomNumber());
        String prevRoomStatus = room != null ? room.getStatus() : null;
        String nextRoomStatus = prevRoomStatus;

        if (room != null) {
            if ("RESOLVED".equals(saved.getStatus()) && "MAINTENANCE".equalsIgnoreCase(room.getStatus())) {
                List<MaintenanceTicket> propTickets = saved.getPropertyId() != null
                        ? maintenanceTicketRepository.findByPropertyId(saved.getPropertyId())
                        : maintenanceTicketRepository.findByRoomNumber(saved.getRoomNumber());
                boolean hasOtherOpen = propTickets.stream().anyMatch(t ->
                        !t.getId().equals(saved.getId())
                                && t.getRoomNumber() != null
                                && t.getRoomNumber().equalsIgnoreCase(saved.getRoomNumber())
                                && !"RESOLVED".equalsIgnoreCase(t.getStatus()));
                if (!hasOtherOpen) {
                    room.setStatus("AVAILABLE");
                    roomRepository.save(room);
                    nextRoomStatus = "AVAILABLE";
                }
            } else if (!"RESOLVED".equals(saved.getStatus()) && "AVAILABLE".equalsIgnoreCase(room.getStatus())) {
                room.setStatus("MAINTENANCE");
                roomRepository.save(room);
                nextRoomStatus = "MAINTENANCE";
            }
        }

        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                room != null ? room.getId() : null, saved.getRoomNumber(), null,
                "MAINTENANCE_UPDATE", prevRoomStatus, nextRoomStatus, prevStatus, saved.getStatus(), saved.getTechnicianName(),
                "Cập nhật phiếu bảo trì Phòng #" + saved.getRoomNumber()
                        + " (" + saved.getIssueTitle() + "): " + prevStatus + " -> " + saved.getStatus()
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteMaintenanceTicket(Long id) {
        MaintenanceTicket ticket = maintenanceTicketRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Ticket not found with ID: " + id));
        ticket.setValidFlag(2);
        maintenanceTicketRepository.saveAndFlush(ticket);

        Room room = resolveRoomForOps(null, ticket.getPropertyId(), ticket.getRoomNumber());
        if (room != null && "MAINTENANCE".equalsIgnoreCase(room.getStatus())) {
            List<MaintenanceTicket> propTickets = ticket.getPropertyId() != null
                    ? maintenanceTicketRepository.findByPropertyId(ticket.getPropertyId())
                    : maintenanceTicketRepository.findByRoomNumber(ticket.getRoomNumber());
            boolean hasOtherOpen = propTickets.stream().anyMatch(t ->
                    t.getRoomNumber() != null
                            && t.getRoomNumber().equalsIgnoreCase(ticket.getRoomNumber())
                            && !"RESOLVED".equalsIgnoreCase(t.getStatus()));
            if (!hasOtherOpen) {
                room.setStatus("AVAILABLE");
                roomRepository.save(room);
            }
        }

        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(ticket.getPropertyId(), ticket.getAgentId(), ticket.getRoomNumber()),
                room != null ? room.getId() : null, ticket.getRoomNumber(), null,
                "MAINTENANCE_DELETE", null, room != null ? room.getStatus() : null, ticket.getStatus(), "DELETED", ticket.getTechnicianName(),
                "Xóa phiếu bảo trì Phòng #" + ticket.getRoomNumber() + " (" + ticket.getIssueTitle() + ")"
        );
    }

    // ==========================================
    // 11. INVOICES
    // ==========================================
    public List<Invoice> getAllInvoices(Long propertyId, Long agentId) {
        List<Invoice> list;
        if (propertyId != null) {
            list = invoiceRepository.findByPropertyId(propertyId);
        } else if (agentId != null) {
            list = invoiceRepository.findByAgentId(agentId);
        } else {
            list = invoiceRepository.findAll();
        }
        return list.stream()
                .sorted(Comparator.comparing(Invoice::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                .collect(Collectors.toList());
    }

    @Transactional(rollbackFor = Throwable.class)
    public Invoice createInvoice(Invoice invoice) {
        Room room = roomRepository.findById(invoice.getRoomId())
                .orElseThrow(() -> new RuntimeException("Room not found with ID: " + invoice.getRoomId()));

        if (invoice.getRoomNumber() == null || invoice.getRoomNumber().isBlank()) {
            invoice.setRoomNumber(room.getRoomNumber());
        }
        if (invoice.getPropertyId() == null) {
            invoice.setPropertyId(room.getPropertyId());
        }
        if (invoice.getBasePrice() == null) {
            invoice.setBasePrice(room.getBasePrice());
        }

        // Tự động gán thông tin khách hàng nếu có customerId
        if (invoice.getCustomerId() != null) {
            customerRepository.findById(invoice.getCustomerId()).ifPresent(c -> {
                if (invoice.getCustomerName() == null || invoice.getCustomerName().isBlank()) {
                    invoice.setCustomerName(c.getFullName());
                }
            });
        }

        // Tự động thu thập và tóm tắt danh sách các món dịch vụ / minibar đã dùng trên phòng
        if (invoice.getServiceOrdersSummary() == null || invoice.getServiceOrdersSummary().isBlank()) {
            List<ServiceOrder> orders = serviceOrderRepository.findByRoomNumber(room.getRoomNumber());
            if (orders != null && !orders.isEmpty()) {
                StringBuilder summary = new StringBuilder();
                BigDecimal calculatedServiceFee = BigDecimal.ZERO;
                for (ServiceOrder order : orders) {
                    if ("DELIVERED".equalsIgnoreCase(order.getStatus()) || "BILLED".equalsIgnoreCase(order.getStatus())) {
                        summary.append(order.getItemName())
                               .append(" (x").append(order.getQuantity()).append("): ")
                               .append(order.getTotalPrice()).append("đ; ");
                        if (order.getTotalPrice() != null) {
                            calculatedServiceFee = calculatedServiceFee.add(order.getTotalPrice());
                        }
                        order.setStatus("BILLED");
                        serviceOrderRepository.save(order);
                    }
                }
                invoice.setServiceOrdersSummary(summary.toString());
                if (invoice.getServiceFee() == null || invoice.getServiceFee().compareTo(BigDecimal.ZERO) == 0) {
                    invoice.setServiceFee(calculatedServiceFee);
                }
            }
        }

        int electricUsage = 0;
        if (invoice.getNewElectricReading() != null && invoice.getOldElectricReading() != null) {
            electricUsage = Math.max(0, invoice.getNewElectricReading() - invoice.getOldElectricReading());
        }
        int waterUsage = 0;
        if (invoice.getNewWaterReading() != null && invoice.getOldWaterReading() != null) {
            waterUsage = Math.max(0, invoice.getNewWaterReading() - invoice.getOldWaterReading());
        }

        BigDecimal electricRate = room.getElectricityRate() != null ? room.getElectricityRate() : BigDecimal.valueOf(3500);
        BigDecimal waterRate = room.getWaterRate() != null ? room.getWaterRate() : BigDecimal.valueOf(25000);

        BigDecimal electricCost = electricRate.multiply(BigDecimal.valueOf(electricUsage));
        BigDecimal waterCost = waterRate.multiply(BigDecimal.valueOf(waterUsage));
        BigDecimal serviceFee = invoice.getServiceFee() != null ? invoice.getServiceFee() : BigDecimal.ZERO;
        BigDecimal roomCharge = invoice.getRoomCharge() != null ? invoice.getRoomCharge() : BigDecimal.ZERO;
        BigDecimal discount = invoice.getDiscountAmount() != null ? invoice.getDiscountAmount() : BigDecimal.ZERO;
        BigDecimal depositDeducted = invoice.getDepositDeducted() != null ? invoice.getDepositDeducted() : BigDecimal.ZERO;

        if (invoice.getTotalAmount() == null) {
            BigDecimal total = roomCharge
                    .add(electricCost)
                    .add(waterCost)
                    .add(serviceFee)
                    .subtract(discount)
                    .subtract(depositDeducted);
            invoice.setTotalAmount(total.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : total);
        }

        invoice.setElectricCost(electricCost);
        invoice.setWaterCost(waterCost);
        invoice.setServiceFee(serviceFee);
        if (invoice.getDueDate() == null) {
            invoice.setDueDate(LocalDate.now().plusDays(3));
        }
        if (invoice.getStatus() == null) {
            invoice.setStatus("PAID");
        }

        // Tự động chuyển booking tương ứng sang CHECKED_OUT và phòng sang CLEANING/AVAILABLE
        Booking checkedOutBooking = null;
        if (invoice.getBookingId() != null) {
            checkedOutBooking = bookingRepository.findById(invoice.getBookingId()).orElse(null);
            if (checkedOutBooking != null) {
                checkedOutBooking.setStatus("CHECKED_OUT");
                bookingRepository.save(checkedOutBooking);
            }
        } else {
            // Tìm booking đang CHECKED_IN hoặc CONFIRMED của phòng này
            List<Booking> activeBookings = bookingRepository.findByRoomId(room.getId());
            if (activeBookings != null) {
                checkedOutBooking = activeBookings.stream()
                        .filter(b -> "CHECKED_IN".equalsIgnoreCase(b.getStatus()) || "CONFIRMED".equalsIgnoreCase(b.getStatus()))
                        .findFirst()
                        .orElse(null);
                if (checkedOutBooking != null) {
                    checkedOutBooking.setStatus("CHECKED_OUT");
                    bookingRepository.save(checkedOutBooking);
                    invoice.setBookingId(checkedOutBooking.getId());
                }
            }
        }

        String prevRoomStatus = room.getStatus();
        room.setStatus("CLEANING");
        roomRepository.save(room);
        ensureCleaningTaskForRoom(room, "CHECK_OUT_CLEANING",
                "Khách trả phòng & thanh toán hóa đơn — cần dọn dẹp chuẩn bị đón khách mới");

        Invoice saved = invoiceRepository.save(invoice);
        try {
            Property archiveProp = saved.getPropertyId() != null
                    ? propertyRepository.findById(saved.getPropertyId()).orElse(null) : null;
            Customer archiveCust = saved.getCustomerId() != null
                    ? customerRepository.findById(saved.getCustomerId()).orElse(null) : null;
            Invoice archived = invoiceReceiptArchiveService.archiveInvoiceAutomatically(
                    saved, archiveProp, archiveCust, checkedOutBooking);
            if (archived != null) {
                saved = archived;
            }
        } catch (Exception ex) {
            log.warn("Could not auto-archive receipt HTML for invoice #{}: {}", saved.getId(), ex.getMessage());
        }
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), saved.getAgentId(), saved.getRoomNumber()),
                room.getId(), room.getRoomNumber(), saved.getBookingId(),
                "INVOICE_CHECKOUT", prevRoomStatus, "CLEANING", "CHECKED_IN", "CHECKED_OUT", saved.getCustomerName(),
                "Xuất hóa đơn thanh toán #INV-" + saved.getId() + " & chốt trả phòng #" + room.getRoomNumber()
                        + " (Khách: " + (saved.getCustomerName() != null ? saved.getCustomerName() : "Lưu trú")
                        + " · Tổng thu: " + saved.getTotalAmount() + "đ)"
        );

        // Nếu là đơn OFFLINE (đặt trực tiếp tại quầy) đã thanh toán xong & trả phòng -> ghi nợ hoa hồng + VAT cho sàn (thu cuối tháng)
        String src = checkedOutBooking != null && checkedOutBooking.getBookingSource() != null
                ? checkedOutBooking.getBookingSource().trim().toUpperCase()
                : "";
        String bkNotes = checkedOutBooking != null && checkedOutBooking.getNotes() != null
                ? checkedOutBooking.getNotes().toLowerCase()
                : "";
        boolean isOnlineBooking = "ONLINE_MARKETPLACE".equals(src) || "ONLINE_OTA".equals(src)
                || bkNotes.contains("storefront") || bkNotes.contains("sàn ota") || bkNotes.contains("đặt hạng phòng");

        if (!isOnlineBooking) {
            BigDecimal netRoomRev = roomCharge.subtract(discount).max(BigDecimal.ZERO);
            if (netRoomRev.compareTo(BigDecimal.ZERO) <= 0 && checkedOutBooking != null && checkedOutBooking.getTotalAmount() != null) {
                netRoomRev = checkedOutBooking.getTotalAmount();
            }
            if (netRoomRev.compareTo(BigDecimal.ZERO) > 0) {
                Long resolvedHostId = saved.getAgentId();
                String resolvedHostName = null;
                if (saved.getPropertyId() != null) {
                    Property prop = propertyRepository.findById(saved.getPropertyId()).orElse(null);
                    if (prop != null) {
                        if (prop.getAgentId() != null) resolvedHostId = prop.getAgentId();
                        resolvedHostName = prop.getName();
                    }
                }
                if (resolvedHostId == null && checkedOutBooking != null) {
                    resolvedHostId = checkedOutBooking.getAgentId();
                }
                if (resolvedHostId != null) {
                    String bookingRef = saved.getBookingId() != null ? ("BK-" + saved.getBookingId()) : ("INV-" + saved.getId());
                    recordOfflineCheckoutDebtToPaymentService(
                            String.valueOf(resolvedHostId),
                            resolvedHostName != null ? resolvedHostName : ("Host #" + resolvedHostId),
                            bookingRef,
                            room.getRoomNumber(),
                            netRoomRev
                    );
                }
            }
        }
        return saved;
    }

    private void recordOfflineCheckoutDebtToPaymentService(
            String hostId, String hostName, String bookingId, String roomNumber, BigDecimal roomAmount) {
        try {
            SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
            factory.setConnectTimeout(3000);
            factory.setReadTimeout(4500);
            RestTemplate rt = new RestTemplate(factory);
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(org.springframework.http.MediaType.APPLICATION_JSON);
            headers.set("X-Internal-Secret", internalSecret);
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("hostId", hostId);
            body.put("hostName", hostName);
            body.put("bookingId", bookingId);
            body.put("roomNumber", roomNumber);
            body.put("roomAmount", roomAmount);
            rt.postForEntity(
                    paymentServiceUrl + "/finance/internal/offline-checkout-debt",
                    new HttpEntity<>(body, headers),
                    Map.class
            );
            log.info("Recorded offline checkout platform debt for hostId={}, bookingId={}, roomAmount={}", hostId, bookingId, roomAmount);
        } catch (Exception e) {
            log.warn("Could not record offline checkout debt to payment-service for bookingId={}: {}", bookingId, e.getMessage());
        }
    }

    // ==========================================
    // 10. AMENITIES MANAGEMENT (CUSTOM PER AGENT/PROPERTY)
    // ==========================================
    public List<Amenity> getAmenities(Long propertyId) {
        if (propertyId != null) {
            return amenityRepository.findByPropertyIdOrderByIdAsc(propertyId);
        }
        return amenityRepository.findAll();
    }

    @Transactional(rollbackFor = Throwable.class)
    public Amenity createAmenity(Amenity amenity) {
        if (amenity.getIcon() == null || amenity.getIcon().isBlank()) {
            amenity.setIcon(resolveAmenityIcon(amenity.getName()));
        }
        if (amenity.getCategory() == null || amenity.getCategory().isBlank()) {
            amenity.setCategory("GENERAL");
        }
        amenity.setIsCustom(true);
        Amenity saved = amenityRepository.save(amenity);
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), null, null),
                null, null, null,
                "AMENITY_UPDATE", null, null, null, null, null,
                "Thêm tiện ích cơ sở mới: " + saved.getName()
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public List<Amenity> savePropertyAmenities(Long propertyId, List<Amenity> amenities) {
        if (propertyId == null) return List.of();
        amenityRepository.deleteByPropertyId(propertyId);
        amenityRepository.flush();

        if (amenities != null && !amenities.isEmpty()) {
            List<Amenity> toSave = new ArrayList<>();
            for (Amenity a : amenities) {
                if (a.getName() == null || a.getName().isBlank()) continue;
                Amenity item = Amenity.builder()
                        .propertyId(propertyId)
                        .name(a.getName().trim())
                        .icon(a.getIcon() != null && !a.getIcon().isBlank() ? a.getIcon() : resolveAmenityIcon(a.getName()))
                        .category(a.getCategory() != null && !a.getCategory().isBlank() ? a.getCategory() : "GENERAL")
                        .isCustom(false)
                        .createdAt(LocalDateTime.now())
                        .build();
                toSave.add(item);
            }
            if (!toSave.isEmpty()) {
                amenityRepository.saveAll(toSave);
                amenityRepository.flush();
            }
        }
        List<Amenity> result = amenityRepository.findByPropertyIdOrderByIdAsc(propertyId);
        roomAuditLogService.recordManualEvent(
                propertyId, null, null, null,
                "AMENITY_UPDATE", null, null, null, null, null,
                "Đồng bộ danh sách tiện ích cơ sở (" + result.size() + " tiện ích)"
        );
        return result;
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteAmenity(Long id) {
        amenityRepository.findById(id).ifPresent(existing -> {
            existing.setValidFlag(2);
            amenityRepository.save(existing);
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(existing.getPropertyId(), null, null),
                    null, null, null,
                    "AMENITY_UPDATE", null, null, null, "SOFT_DELETED", null,
                    "Ẩn tiện ích cơ sở (valid_flag=2): " + existing.getName()
            );
        });
    }

    private String resolveAmenityIcon(String name) {
        if (name == null) return "fa-circle-check";
        String lower = name.toLowerCase();
        if (lower.contains("wifi")) return "fa-wifi";
        if (lower.contains("điều hòa") || lower.contains("lạnh")) return "fa-snowflake";
        if (lower.contains("tv")) return "fa-tv";
        if (lower.contains("tủ lạnh") || lower.contains("minibar")) return "fa-wine-bottle";
        if (lower.contains("bồn tắm") || lower.contains("jacuzzi") || lower.contains("nóng lạnh")) return "fa-bath";
        if (lower.contains("bảo vệ") || lower.contains("lễ tân") || lower.contains("khóa")) return "fa-shield-halved";
        if (lower.contains("thang máy")) return "fa-elevator";
        if (lower.contains("bãi đỗ") || lower.contains("xe")) return "fa-square-parking";
        if (lower.contains("dọn phòng")) return "fa-broom";
        if (lower.contains("giặt")) return "fa-shirt";
        if (lower.contains("sân bay") || lower.contains("đưa đón")) return "fa-van-shuttle";
        if (lower.contains("bữa sáng") || lower.contains("nhà hàng") || lower.contains("bar")) return "fa-utensils";
        if (lower.contains("hồ bơi") || lower.contains("bể bơi")) return "fa-person-swimming";
        if (lower.contains("gym") || lower.contains("fitness")) return "fa-dumbbell";
        if (lower.contains("trẻ em")) return "fa-child-reaching";
        if (lower.contains("bbq") || lower.contains("sân vườn")) return "fa-fire-burner";
        if (lower.contains("thú cưng")) return "fa-paw";
        if (lower.contains("xe gắn máy") || lower.contains("xe máy")) return "fa-motorcycle";
        return "fa-circle-check";
    }



    public List<com.ecomer.productmanagement.entity.RoomType> getRoomTypesByPropertyId(Long propertyId) {
        return roomTypeRepository.findByPropertyId(propertyId);
    }

    private boolean promoteRoomTypeDraftMedia(com.ecomer.productmanagement.entity.RoomType rt) {
        if (rt == null || rt.getPropertyId() == null || rt.getId() == null) return false;
        String newImg = mediaStorageService.promoteDraftUrlsForRoomType(rt.getPropertyId(), rt.getId(), rt.getImageUrl());
        String newGal = mediaStorageService.promoteDraftUrlsForRoomType(rt.getPropertyId(), rt.getId(), rt.getGalleryImages());
        String newVid = mediaStorageService.promoteDraftUrlsForRoomType(rt.getPropertyId(), rt.getId(), rt.getVideoUrl());
        boolean changed = !Objects.equals(newImg, rt.getImageUrl())
                || !Objects.equals(newGal, rt.getGalleryImages())
                || !Objects.equals(newVid, rt.getVideoUrl());
        if (changed) {
            rt.setImageUrl(newImg);
            rt.setGalleryImages(newGal);
            rt.setVideoUrl(newVid);
        }
        return changed;
    }

    @Transactional(rollbackFor = Throwable.class)
    public com.ecomer.productmanagement.entity.RoomType createRoomType(com.ecomer.productmanagement.entity.RoomType roomType) {
        if (roomType.getVatInclusive() == null) {
            roomType.setVatInclusive(true);
        }
        com.ecomer.productmanagement.entity.RoomType saved = roomTypeRepository.save(roomType);
        if (promoteRoomTypeDraftMedia(saved)) {
            saved = roomTypeRepository.save(saved);
        }
        if (saved.getPropertyId() != null) {
            BigDecimal weekday = saved.getBasePrice() != null ? saved.getBasePrice() : BigDecimal.valueOf(500000);
            BigDecimal weekend = weekday.multiply(BigDecimal.valueOf(1.2)).setScale(0, RoundingMode.HALF_UP);
            DynamicPriceRule rule = DynamicPriceRule.builder()
                    .propertyId(saved.getPropertyId())
                    .roomType(saved.getName())
                    .weekdayPrice(weekday)
                    .weekendPrice(weekend)
                    .holidaySurchargePercent(15)
                    .vatInclusive(saved.getVatInclusive() != null ? saved.getVatInclusive() : true)
                    .build();
            dynamicPriceRuleRepository.save(rule);
        }
        roomAuditLogService.recordManualEvent(
                resolveAuditPropertyId(saved.getPropertyId(), null, null),
                null, null, null,
                "ROOM_TYPE_CREATE", null, null, null, null, null,
                "Tạo hạng phòng mới: " + saved.getName() + " (Giá chuẩn: " + saved.getBasePrice() + "đ/đêm)"
        );
        return saved;
    }

    @Transactional(rollbackFor = Throwable.class)
    public com.ecomer.productmanagement.entity.RoomType updateRoomType(Long id, com.ecomer.productmanagement.entity.RoomType roomTypeDetails) {
        return roomTypeRepository.findById(id).map(rt -> {
            String oldName = rt.getName();

            rt.setName(roomTypeDetails.getName());
            rt.setBasePrice(roomTypeDetails.getBasePrice());
            rt.setAmenities(roomTypeDetails.getAmenities());
            rt.setDescription(roomTypeDetails.getDescription());
            rt.setImageUrl(roomTypeDetails.getImageUrl());
            rt.setGalleryImages(roomTypeDetails.getGalleryImages());
            rt.setVideoUrl(roomTypeDetails.getVideoUrl());
            rt.setAreaSquareMeter(roomTypeDetails.getAreaSquareMeter());
            rt.setMaxOccupants(roomTypeDetails.getMaxOccupants());
            if (roomTypeDetails.getVatInclusive() != null) {
                rt.setVatInclusive(roomTypeDetails.getVatInclusive());
            }
            promoteRoomTypeDraftMedia(rt);
            com.ecomer.productmanagement.entity.RoomType saved = roomTypeRepository.save(rt);

            // 1. Cập nhật đồng bộ giá và tên loại phòng cho toàn bộ các phòng thuộc hạng này
            List<Room> rooms = roomRepository.findByRoomTypeId(id);
            if (rooms != null && !rooms.isEmpty()) {
                for (Room r : rooms) {
                    r.setRoomType(saved.getName());
                    r.setBasePrice(saved.getBasePrice());
                }
                roomRepository.saveAll(rooms);
            }

            // 2. Cập nhật đồng bộ bảng giá linh hoạt (DynamicPriceRule)
            if (saved.getPropertyId() != null) {
                List<DynamicPriceRule> rules = dynamicPriceRuleRepository.findByPropertyId(saved.getPropertyId());
                boolean found = false;
                for (DynamicPriceRule rule : rules) {
                    if (rule.getRoomType() != null && (rule.getRoomType().equalsIgnoreCase(oldName) || rule.getRoomType().equalsIgnoreCase(saved.getName()))) {
                        rule.setRoomType(saved.getName());
                        rule.setWeekdayPrice(saved.getBasePrice());
                        BigDecimal weekend = saved.getBasePrice().multiply(BigDecimal.valueOf(1.2)).setScale(0, RoundingMode.HALF_UP);
                        rule.setWeekendPrice(weekend);
                        if (saved.getVatInclusive() != null) {
                            rule.setVatInclusive(saved.getVatInclusive());
                        }
                        dynamicPriceRuleRepository.save(rule);
                        found = true;
                        break;
                    }
                }
                if (!found) {
                    BigDecimal weekday = saved.getBasePrice() != null ? saved.getBasePrice() : BigDecimal.valueOf(500000);
                    BigDecimal weekend = weekday.multiply(BigDecimal.valueOf(1.2)).setScale(0, RoundingMode.HALF_UP);
                    DynamicPriceRule rule = DynamicPriceRule.builder()
                            .propertyId(saved.getPropertyId())
                            .roomType(saved.getName())
                            .weekdayPrice(weekday)
                            .weekendPrice(weekend)
                            .holidaySurchargePercent(15)
                            .vatInclusive(saved.getVatInclusive() != null ? saved.getVatInclusive() : true)
                            .build();
                    dynamicPriceRuleRepository.save(rule);
                }
            }

            // 3. Đồng bộ cờ vatInclusive sang MarketplaceListing (trang đặt phòng của khách)
            if (saved.getVatInclusive() != null) {
                syncVatInclusiveToListings(saved.getPropertyId(), saved.getId(), saved.getName(), saved.getVatInclusive());
            }

            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(saved.getPropertyId(), null, null),
                    null, null, null,
                    "ROOM_TYPE_UPDATE", null, null, null, null, null,
                    "Cập nhật hạng phòng: " + saved.getName() + " (Giá chuẩn: " + saved.getBasePrice() + "đ/đêm)"
            );
            return saved;
        }).orElseThrow(() -> new RuntimeException("RoomType not found"));
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteRoomType(Long id) {
        roomTypeRepository.findById(id).ifPresent(rt -> {
            if (rt.getPropertyId() != null) {
                List<DynamicPriceRule> rules = dynamicPriceRuleRepository.findByPropertyId(rt.getPropertyId());
                for (DynamicPriceRule rule : rules) {
                    if (rule.getRoomType() != null && rule.getRoomType().equalsIgnoreCase(rt.getName())) {
                        rule.setValidFlag(2);
                        dynamicPriceRuleRepository.save(rule);
                    }
                }
            }
            rt.setValidFlag(2);
            roomTypeRepository.save(rt);
            roomAuditLogService.recordManualEvent(
                    resolveAuditPropertyId(rt.getPropertyId(), null, null),
                    null, null, null,
                    "ROOM_TYPE_DELETE", null, null, null, "SOFT_DELETED", null,
                    "Khóa / ẩn hạng phòng khỏi cơ sở (valid_flag=2): " + rt.getName()
            );
        });
    }

    // Không dùng readOnly = true vì getAllPricingRules() bên trong có thể đồng bộ INSERT/DELETE DynamicPriceRule
    @Transactional(rollbackFor = Throwable.class)
    public com.ecomer.productmanagement.dto.PropertyPortalBundleDTO getPropertyPortalBundle(Long propertyId, Long agentId) {
        List<Property> props = getAllProperties();
        Long activePropId = propertyId;
        if (activePropId == null && !props.isEmpty()) {
            activePropId = props.get(0).getId();
        }

        return com.ecomer.productmanagement.dto.PropertyPortalBundleDTO.builder()
                .properties(props)
                .roomTypes(activePropId != null ? getRoomTypesByPropertyId(activePropId) : Collections.emptyList())
                .rooms(activePropId != null ? getRoomsByProperty(activePropId) : getAllRooms())
                .customers(getAllCustomers(activePropId, agentId))
                .bookings(getAllBookings(activePropId, agentId))
                .invoices(getAllInvoices(activePropId, agentId))
                .services(getAllServiceItems(agentId, activePropId, null))
                .serviceOrders(getAllServiceOrders(activePropId, agentId))
                .marketplaceListings(getAllMarketplaceListings(activePropId))
                .leases(getAllLeases(activePropId, agentId))
                .maintenanceTickets(getAllMaintenanceTickets(activePropId, agentId))
                .housekeepingTasks(getAllHousekeepingTasks(activePropId, agentId))
                .vouchers(getAllVouchers(activePropId, agentId))
                .pricingRules(getAllPricingRules(activePropId, agentId))
                .transactions(getAllTransactions(activePropId, agentId))
                .amenities(getAmenities(activePropId))
                .build();
    }

    // =========================================================================
    // DATE-BASED STOREFRONT AVAILABILITY SEARCH & ROOM-TYPE BOOKING
    // Returns ONLY hotels with free rooms and ONLY available RoomTypes (NEVER room numbers)
    // =========================================================================

    @Transactional(readOnly = true)
    public com.ecomer.productmanagement.dto.AvailabilitySearchResponseDTO searchAvailableRoomTypes(
            LocalDate checkIn,
            LocalDate checkOut,
            String city,
            Long propertyId,
            String propertyType,
            Integer guests,
            BigDecimal minPrice,
            BigDecimal maxPrice,
            String keyword) {

        LocalDate effectiveCheckIn = checkIn != null ? checkIn : LocalDate.now();
        LocalDate effectiveCheckOut = (checkOut != null && checkOut.isAfter(effectiveCheckIn))
                ? checkOut
                : effectiveCheckIn.plusDays(1);
        long nights = Math.max(1, java.time.temporal.ChronoUnit.DAYS.between(effectiveCheckIn, effectiveCheckOut));

        List<Property> allProps = propertyRepository.findAll();
        Set<Long> suspendedPropIds = suspendedOwnerVisibilityService.resolveSuspendedPropertyIds(allProps);
        Map<Long, Property> propMap = allProps.stream().collect(Collectors.toMap(Property::getId, p -> p, (a, b) -> a));
        Map<Long, RoomType> roomTypeMap = roomTypeRepository.findAll().stream()
                .collect(Collectors.toMap(RoomType::getId, rt -> rt, (a, b) -> a));

        List<Room> allRooms = roomRepository.findAll();
        List<Booking> allBookings = bookingRepository.findAll();
        List<Booking> activeBookings = allBookings.stream()
                .filter(b -> b.getStatus() != null
                        && !"CANCELLED".equalsIgnoreCase(b.getStatus())
                        && !"CHECKED_OUT".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());

        // Real valid bookings count per property (excludes CANCELLED / REJECTED) for Search Ranking tie-breaking & Organic ordering
        Map<Long, Integer> realBookingsByPropertyId = new HashMap<>();
        for (Booking b : allBookings) {
            if (b.getPropertyId() == null || suspendedPropIds.contains(b.getPropertyId())) continue;
            if (b.getStatus() != null && ("CANCELLED".equalsIgnoreCase(b.getStatus()) || "REJECTED".equalsIgnoreCase(b.getStatus()))) {
                continue;
            }
            realBookingsByPropertyId.merge(b.getPropertyId(), 1, Integer::sum);
        }

        Map<Long, List<Booking>> bookingsByRoomId = activeBookings.stream()
                .filter(b -> b.getRoomId() != null)
                .collect(Collectors.groupingBy(Booking::getRoomId));

        List<MarketplaceListing> onlineListings = marketplaceListingRepository.findAll().stream()
                .filter(l -> !Boolean.FALSE.equals(l.getIsListedOnline()))
                .filter(l -> l.getPropertyId() == null || !suspendedPropIds.contains(l.getPropertyId()))
                .collect(Collectors.toList());

        String cityNorm = normalizeCityQuery(city);
        String kwNorm = normalizeVietnamese(keyword);
        String propTypeNorm = (propertyType != null && !"ALL".equalsIgnoreCase(propertyType.trim()))
                ? propertyType.trim().toUpperCase()
                : "";

        // 1. Evaluate all online room-type listings matching city/type/guests/price/keyword
        //    and keep ONLY those with availableRoomsCount > 0 in [effectiveCheckIn, effectiveCheckOut)
        List<com.ecomer.productmanagement.dto.AvailableRoomTypeDTO> allMatchingAvailable = new ArrayList<>();

        for (MarketplaceListing listing : onlineListings) {
            Property prop = listing.getPropertyId() != null ? propMap.get(listing.getPropertyId()) : null;
            RoomType rt = listing.getRoomTypeId() != null ? roomTypeMap.get(listing.getRoomTypeId()) : null;

            String pName = prop != null ? prop.getName() : listing.getPropertyName();
            String pType = prop != null ? prop.getPropertyType() : listing.getPropertyType();
            String pCity = prop != null ? prop.getCity() : "";
            String pAddress = prop != null ? prop.getAddress() : "";
            String rtName = (rt != null && rt.getName() != null)
                    ? rt.getName()
                    : (listing.getRoomTypeName() != null ? listing.getRoomTypeName() : listing.getTitle());

            // City / address filter (diacritic-insensitive + strips 'Thành phố' / 'TP.' / 'Tỉnh' + handles 'Khánh Hòa' vs 'Khánh Hoà')
            if (!cityNorm.isEmpty()) {
                String pCityNorm = normalizeCityQuery(pCity);
                String pAddrNorm = normalizeVietnamese(pAddress);
                String pNameNorm = normalizeVietnamese(pName);
                boolean matchCity = (!pCityNorm.isEmpty() && (pCityNorm.contains(cityNorm) || cityNorm.contains(pCityNorm)))
                        || pAddrNorm.contains(cityNorm)
                        || pNameNorm.contains(cityNorm);
                if (!matchCity) continue;
            }

            // Property type filter
            if (!propTypeNorm.isEmpty() && (pType == null || !pType.equalsIgnoreCase(propTypeNorm))) {
                continue;
            }

            // Guest capacity filter
            int maxOcc = listing.getMaxOccupants() != null ? listing.getMaxOccupants()
                    : (rt != null && rt.getMaxOccupants() != null ? rt.getMaxOccupants() : 2);
            if (guests != null && guests > 0 && maxOcc < guests) {
                continue;
            }

            // Price filter
            BigDecimal effectivePrice = listing.getFinalOnlinePrice() != null ? listing.getFinalOnlinePrice()
                    : (listing.getOtaPrice() != null ? listing.getOtaPrice()
                    : (rt != null && rt.getBasePrice() != null ? rt.getBasePrice() : BigDecimal.valueOf(500000)));
            if (minPrice != null && effectivePrice.compareTo(minPrice) < 0) continue;
            if (maxPrice != null && effectivePrice.compareTo(maxPrice) > 0) continue;

            // Keyword filter (room type name, title, amenities, hotel name — Vietnamese diacritic-insensitive)
            if (!kwNorm.isEmpty()) {
                String hay = normalizeVietnamese(
                        String.valueOf(rtName) + " " + String.valueOf(listing.getTitle()) + " "
                        + String.valueOf(listing.getAmenities()) + " " + String.valueOf(pName) + " "
                        + String.valueOf(pCity) + " " + String.valueOf(pAddress));
                if (!hay.contains(kwNorm)) continue;
            }

            // Physical rooms belonging to this (propertyId, roomTypeId)
            List<Room> roomsOfType = findPhysicalRoomsForType(allRooms, listing.getPropertyId(), listing.getRoomTypeId(), rtName);
            int totalOfType = roomsOfType.size();
            int freeCount = 0;
            for (Room rm : roomsOfType) {
                if (isRoomAvailableForRange(rm, bookingsByRoomId.getOrDefault(rm.getId(), Collections.emptyList()),
                        effectiveCheckIn, effectiveCheckOut)) {
                    freeCount++;
                }
            }

            // STRICT RULE: Only show RoomTypes that actually have >= 1 free room in [checkIn, checkOut)
            if (freeCount <= 0) {
                continue;
            }

            allMatchingAvailable.add(com.ecomer.productmanagement.dto.AvailableRoomTypeDTO.builder()
                    .listingId(listing.getId())
                    .propertyId(listing.getPropertyId())
                    .propertyName(pName)
                    .propertyType(pType)
                    .city(pCity)
                    .address(pAddress)
                    .roomTypeId(listing.getRoomTypeId())
                    .roomTypeName(rtName)
                    .title(listing.getTitle() != null && !listing.getTitle().isBlank() ? listing.getTitle() : rtName)
                    .imageUrl(listing.getImageUrl() != null ? listing.getImageUrl() : (rt != null ? rt.getImageUrl() : null))
                    .galleryImages(listing.getGalleryImages() != null ? listing.getGalleryImages() : (rt != null ? rt.getGalleryImages() : null))
                    .videoUrl(listing.getVideoUrl() != null ? listing.getVideoUrl() : (rt != null ? rt.getVideoUrl() : null))
                    .amenities(listing.getAmenities() != null ? listing.getAmenities() : (rt != null ? rt.getAmenities() : null))
                    .description(listing.getDescription() != null ? listing.getDescription() : (rt != null ? rt.getDescription() : null))
                    .areaSquareMeter(listing.getAreaSquareMeter() != null ? listing.getAreaSquareMeter() : (rt != null ? rt.getAreaSquareMeter() : 30.0))
                    .maxOccupants(maxOcc)
                    .otaPrice(listing.getOtaPrice() != null ? listing.getOtaPrice() : effectivePrice)
                    .discountPercent(listing.getDiscountPercent() != null ? listing.getDiscountPercent() : 0)
                    .finalOnlinePrice(effectivePrice)
                    .instantBooking(listing.getInstantBooking())
                    .cancellationPolicy(listing.getCancellationPolicy())
                    .rating(listing.getRating() != null ? listing.getRating() : 4.9)
                    .reviewsCount(listing.getReviewsCount() != null ? listing.getReviewsCount() : 48)
                    .rankBadge(listing.getRankBadge())
                    .isFeaturedBoosted(listing.getIsFeaturedBoosted())
                    .totalRoomsCount(totalOfType)
                    .availableRoomsCount(freeCount)
                    .build());
        }

        // 2. Rank all matching room types FIRST by Boost Power (strongest boost on top sequentially) -> real booking demand & quality
        Map<Long, MarketplaceListing> listingById = onlineListings.stream()
                .filter(l -> l.getId() != null)
                .collect(Collectors.toMap(MarketplaceListing::getId, l -> l, (a, b) -> a));

        List<com.ecomer.productmanagement.dto.AvailableRoomTypeDTO> rankedAllMatching =
                homeFeedRankingService.rankSearchResultsByBoostPower(allMatchingAvailable, listingById, realBookingsByPropertyId);

        // 3. Build list of Hotels/Properties that have at least 1 available room (sorted by strongest boost power -> real bookings)
        Map<Long, List<com.ecomer.productmanagement.dto.AvailableRoomTypeDTO>> byProp = rankedAllMatching.stream()
                .filter(item -> item.getPropertyId() != null)
                .collect(Collectors.groupingBy(com.ecomer.productmanagement.dto.AvailableRoomTypeDTO::getPropertyId, LinkedHashMap::new, Collectors.toList()));

        List<com.ecomer.productmanagement.dto.AvailablePropertySummaryDTO> availableProperties = new ArrayList<>();
        for (Map.Entry<Long, List<com.ecomer.productmanagement.dto.AvailableRoomTypeDTO>> entry : byProp.entrySet()) {
            Long pId = entry.getKey();
            List<com.ecomer.productmanagement.dto.AvailableRoomTypeDTO> items = entry.getValue();
            Property prop = propMap.get(pId);
            int totalFree = items.stream().mapToInt(i -> i.getAvailableRoomsCount() != null ? i.getAvailableRoomsCount() : 0).sum();
            BigDecimal minP = items.stream()
                    .map(com.ecomer.productmanagement.dto.AvailableRoomTypeDTO::getFinalOnlinePrice)
                    .filter(Objects::nonNull)
                    .min(BigDecimal::compareTo)
                    .orElse(BigDecimal.ZERO);
            double maxBoostPower = items.stream()
                    .mapToDouble(i -> i.getBoostPowerScore() != null ? i.getBoostPowerScore() : 0.0)
                    .max()
                    .orElse(0.0);
            int propRealBookings = realBookingsByPropertyId.getOrDefault(pId, 0);

            availableProperties.add(com.ecomer.productmanagement.dto.AvailablePropertySummaryDTO.builder()
                    .propertyId(pId)
                    .propertyName(prop != null ? prop.getName() : items.get(0).getPropertyName())
                    .propertyType(prop != null ? prop.getPropertyType() : items.get(0).getPropertyType())
                    .city(prop != null ? prop.getCity() : items.get(0).getCity())
                    .address(prop != null ? prop.getAddress() : items.get(0).getAddress())
                    .availableRoomTypesCount(items.size())
                    .totalAvailableRooms(totalFree)
                    .minPrice(minP)
                    .isFeaturedBoosted(maxBoostPower > 0.0)
                    .maxBoostPowerScore(maxBoostPower)
                    .realBookingsCount(propRealBookings)
                    .build());
        }

        availableProperties.sort(Comparator
                .comparingDouble((com.ecomer.productmanagement.dto.AvailablePropertySummaryDTO p) -> p.getMaxBoostPowerScore() != null ? p.getMaxBoostPowerScore() : 0.0).reversed()
                .thenComparing(Comparator.comparingInt((com.ecomer.productmanagement.dto.AvailablePropertySummaryDTO p) -> p.getRealBookingsCount() != null ? p.getRealBookingsCount() : 0).reversed())
                .thenComparing(Comparator.comparingInt((com.ecomer.productmanagement.dto.AvailablePropertySummaryDTO p) -> p.getTotalAvailableRooms() != null ? p.getTotalAvailableRooms() : 0).reversed()));

        // 4. Apply specific hotel filter (propertyId) while preserving Boost-Power sequential order
        List<com.ecomer.productmanagement.dto.AvailableRoomTypeDTO> filteredTypes = (propertyId != null && propertyId > 0)
                ? rankedAllMatching.stream().filter(i -> propertyId.equals(i.getPropertyId())).collect(Collectors.toList())
                : rankedAllMatching;

        return com.ecomer.productmanagement.dto.AvailabilitySearchResponseDTO.builder()
                .checkInDate(effectiveCheckIn)
                .checkOutDate(effectiveCheckOut)
                .nights(nights)
                .availableProperties(availableProperties)
                .availableRoomTypes(filteredTypes)
                .build();
    }

    private String normalizeVietnamese(String raw) {
        if (raw == null || raw.isBlank()) return "";
        String replaced = raw.replace('đ', 'd').replace('Đ', 'D');
        String decomposed = java.text.Normalizer.normalize(replaced, java.text.Normalizer.Form.NFD);
        return decomposed.replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .toLowerCase(Locale.ROOT)
                .replaceAll("\\s+", " ")
                .trim();
    }

    private String normalizeCityQuery(String raw) {
        String norm = normalizeVietnamese(raw);
        if (norm.isEmpty()) return "";
        norm = norm.replaceFirst("^(thanh pho|tp\\.?|tinh|thi xa)\\s+", "").trim();
        if (norm.equals("sai gon") || norm.equals("saigon") || norm.equals("hcm") || norm.equals("tphcm")) {
            return "ho chi minh";
        }
        if (norm.equals("hn")) return "ha noi";
        if (norm.equals("dn")) return "da nang";
        return norm;
    }

    @Transactional(readOnly = true)
    public Map<String, Object> checkRoomTypeAvailability(Long listingId, Long roomTypeId, Long propertyId,
                                                         LocalDate checkIn, LocalDate checkOut) {
        LocalDate effectiveCheckIn = checkIn != null ? checkIn : LocalDate.now();
        LocalDate effectiveCheckOut = (checkOut != null && checkOut.isAfter(effectiveCheckIn))
                ? checkOut
                : effectiveCheckIn.plusDays(1);
        long nights = Math.max(1, java.time.temporal.ChronoUnit.DAYS.between(effectiveCheckIn, effectiveCheckOut));

        Long resolvedRoomTypeId = roomTypeId;
        Long resolvedPropertyId = propertyId;
        String resolvedRoomTypeName = null;

        if (listingId != null) {
            MarketplaceListing listing = marketplaceListingRepository.findById(listingId).orElse(null);
            if (listing != null) {
                if (resolvedRoomTypeId == null) resolvedRoomTypeId = listing.getRoomTypeId();
                if (resolvedPropertyId == null) resolvedPropertyId = listing.getPropertyId();
                resolvedRoomTypeName = listing.getRoomTypeName();
            }
        }
        if (resolvedRoomTypeId != null && resolvedRoomTypeName == null) {
            RoomType rt = roomTypeRepository.findById(resolvedRoomTypeId).orElse(null);
            if (rt != null) {
                resolvedRoomTypeName = rt.getName();
                if (resolvedPropertyId == null) resolvedPropertyId = rt.getPropertyId();
            }
        }

        if (suspendedOwnerVisibilityService.isPropertyIdSuspended(resolvedPropertyId, propertyRepository)) {
            Map<String, Object> suspendedResult = new LinkedHashMap<>();
            suspendedResult.put("available", false);
            suspendedResult.put("availableRoomsCount", 0);
            suspendedResult.put("totalRoomsCount", 0);
            suspendedResult.put("ownerSuspended", true);
            suspendedResult.put("message", "Cơ sở lưu trú này hiện đang tạm ngưng hoạt động trên sàn SmartStay.");
            suspendedResult.put("roomTypeId", resolvedRoomTypeId);
            suspendedResult.put("propertyId", resolvedPropertyId);
            suspendedResult.put("roomTypeName", resolvedRoomTypeName != null ? resolvedRoomTypeName : "");
            suspendedResult.put("checkInDate", effectiveCheckIn.toString());
            suspendedResult.put("checkOutDate", effectiveCheckOut.toString());
            suspendedResult.put("nights", nights);
            return suspendedResult;
        }

        List<Room> roomsOfType = findPhysicalRoomsForType(roomRepository.findAll(), resolvedPropertyId, resolvedRoomTypeId, resolvedRoomTypeName);
        List<Booking> activeBookings = bookingRepository.findAll().stream()
                .filter(b -> b.getStatus() != null
                        && !"CANCELLED".equalsIgnoreCase(b.getStatus())
                        && !"CHECKED_OUT".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());
        Map<Long, List<Booking>> byRoom = activeBookings.stream()
                .filter(b -> b.getRoomId() != null)
                .collect(Collectors.groupingBy(Booking::getRoomId));

        int freeCount = 0;
        for (Room rm : roomsOfType) {
            if (isRoomAvailableForRange(rm, byRoom.getOrDefault(rm.getId(), Collections.emptyList()),
                    effectiveCheckIn, effectiveCheckOut)) {
                freeCount++;
            }
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("available", freeCount > 0);
        result.put("availableRoomsCount", freeCount);
        result.put("totalRoomsCount", roomsOfType.size());
        result.put("roomTypeId", resolvedRoomTypeId);
        result.put("propertyId", resolvedPropertyId);
        result.put("roomTypeName", resolvedRoomTypeName != null ? resolvedRoomTypeName : "");
        result.put("checkInDate", effectiveCheckIn.toString());
        result.put("checkOutDate", effectiveCheckOut.toString());
        result.put("nights", nights);
        return result;
    }

    /**
     * Storefront booking by RoomType (or Listing) + Date range.
     * Automatically allocates a real available physical Room and prevents double-booking (409 Conflict if sold out).
     */
    @Transactional(rollbackFor = Throwable.class)
    public Booking createBookingByRoomType(com.ecomer.productmanagement.dto.RoomTypeBookingRequestDTO req, String currentUsername) {
        if (req.getCheckInDate() == null) {
            throw new IllegalArgumentException("Vui lòng chọn ngày nhận phòng.");
        }
        String rawPayMethod = req.getPaymentMethod() != null ? req.getPaymentMethod().trim().toUpperCase(Locale.ROOT) : "";
        String breakdownUpper = req.getPricingBreakdown() != null ? req.getPricingBreakdown().toUpperCase(Locale.ROOT) : "";
        if (rawPayMethod.equals("CASH") || rawPayMethod.equals("OFFLINE")
                || rawPayMethod.equals("PAY_AT_CHECKIN") || rawPayMethod.equals("PAY_AT_HOTEL")
                || rawPayMethod.contains("TIỀN MẶT") || rawPayMethod.contains("TIEN_MAT")
                || breakdownUpper.contains("PAY_AT_CHECKIN") || breakdownUpper.contains("PAY_AT_HOTEL")
                || breakdownUpper.contains("| CASH")) {
            throw new IllegalArgumentException(
                    "Hệ thống SmartStay chỉ hỗ trợ thanh toán trực tuyến (VNPAY, MoMo, VietQR, Thẻ thanh toán). Không hỗ trợ thanh toán tiền mặt hoặc offline.");
        }
        if (rawPayMethod.isBlank()) {
            req.setPaymentMethod("VNPAY");
        }
        LocalDate checkIn = req.getCheckInDate();
        LocalDate checkOut = (req.getCheckOutDate() != null && req.getCheckOutDate().isAfter(checkIn))
                ? req.getCheckOutDate()
                : checkIn.plusDays(1);
        int nights = (int) Math.max(1, java.time.temporal.ChronoUnit.DAYS.between(checkIn, checkOut));

        Long roomTypeId = req.getRoomTypeId();
        Long propertyId = req.getPropertyId();
        String roomTypeName = null;
        MarketplaceListing listing = null;

        if (req.getListingId() != null) {
            listing = marketplaceListingRepository.findById(req.getListingId()).orElse(null);
            if (listing != null) {
                if (roomTypeId == null) roomTypeId = listing.getRoomTypeId();
                if (propertyId == null) propertyId = listing.getPropertyId();
                roomTypeName = listing.getRoomTypeName();
            }
        }
        if (roomTypeId != null && roomTypeName == null) {
            RoomType rt = roomTypeRepository.findById(roomTypeId).orElse(null);
            if (rt != null) {
                roomTypeName = rt.getName();
                if (propertyId == null) propertyId = rt.getPropertyId();
            }
        }
        if (roomTypeId == null) {
            throw new IllegalArgumentException("Không xác định được loại phòng cần đặt.");
        }
        if (suspendedOwnerVisibilityService.isPropertyIdSuspended(propertyId, propertyRepository)) {
            throw new IllegalStateException("Cơ sở lưu trú này hiện đang tạm ngưng hoạt động trên sàn SmartStay, không thể đặt phòng lúc này.");
        }

        // Find all physical rooms for this RoomType and prioritize currently AVAILABLE ("TRỐNG") rooms first
        List<Room> roomsOfType = findPhysicalRoomsForType(roomRepository.findAll(), propertyId, roomTypeId, roomTypeName);
        roomsOfType.sort(Comparator
                .comparing((Room rm) -> !"AVAILABLE".equalsIgnoreCase(rm.getStatus()))
                .thenComparing(rm -> rm.getFloor() != null ? rm.getFloor() : 0)
                .thenComparing(rm -> rm.getRoomNumber() != null ? rm.getRoomNumber() : ""));

        List<Booking> activeBookings = bookingRepository.findAll().stream()
                .filter(b -> b.getStatus() != null
                        && !"CANCELLED".equalsIgnoreCase(b.getStatus())
                        && !"CHECKED_OUT".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());
        Map<Long, List<Booking>> byRoom = activeBookings.stream()
                .filter(b -> b.getRoomId() != null)
                .collect(Collectors.groupingBy(Booking::getRoomId));

        Room allocatedRoom = null;
        for (Room rm : roomsOfType) {
            if (isRoomAvailableForRange(rm, byRoom.getOrDefault(rm.getId(), Collections.emptyList()), checkIn, checkOut)) {
                allocatedRoom = rm;
                break;
            }
        }

        if (allocatedRoom == null) {
            throw new IllegalStateException(String.format(
                    "Rất tiếc! Hạng phòng [%s] đã hết phòng trống trong khoảng %s → %s. Vui lòng chọn ngày hoặc hạng phòng khác.",
                    roomTypeName != null ? roomTypeName : ("#" + roomTypeId), checkIn, checkOut));
        }

        Property prop = allocatedRoom.getPropertyId() != null
                ? propertyRepository.findById(allocatedRoom.getPropertyId()).orElse(null)
                : null;
        Long resolvedAgentId = prop != null ? prop.getAgentId() : null;

        // Check Host's PropertyAutomationConfig for online booking room state transition
        com.ecomer.productmanagement.entity.PropertyAutomationConfig autoCfg =
                propertyAutomationService.getOrCreateConfig(allocatedRoom.getPropertyId());
        boolean autoCheckInImmediate = Boolean.TRUE.equals(autoCfg.getAutoAssignOnlineBookingEnabled())
                && com.ecomer.productmanagement.entity.PropertyAutomationConfig.ONLINE_TARGET_OCCUPIED
                        .equalsIgnoreCase(autoCfg.getOnlineBookingTargetRoomState());
        String initialBookingStatus = autoCheckInImmediate ? "CHECKED_IN" : "CONFIRMED";

        String resolvedCustomerName = req.getCustomerName() != null && !req.getCustomerName().isBlank()
                ? req.getCustomerName().trim()
                : (currentUsername != null ? currentUsername : "Khách SmartStay");
        String resolvedCustomerPhone = req.getCustomerPhone() != null && !req.getCustomerPhone().isBlank()
                ? req.getCustomerPhone().trim()
                : "0900000000";

        // Resolve or create Customer record and bind allocated room number + stay date
        Long customerId = req.getCustomerId();
        if (customerId == null) {
            Customer newCustomer = Customer.builder()
                    .fullName(resolvedCustomerName)
                    .phone(resolvedCustomerPhone)
                    .email(req.getCustomerEmail())
                    .identityCard(req.getCustomerIdentity())
                    .roomNumber(allocatedRoom.getRoomNumber())
                    .stayDate(checkIn.toString())
                    .propertyId(allocatedRoom.getPropertyId())
                    .agentId(resolvedAgentId)
                    .tier("REGULAR")
                    .policeReported(false)
                    .totalStays(1)
                    .totalSpend(req.getTotalAmount() != null ? req.getTotalAmount() : BigDecimal.ZERO)
                    .notes("Đặt trực tuyến trên sàn OTA · Tự động gán Phòng #" + allocatedRoom.getRoomNumber())
                    .build();
            customerId = customerRepository.save(newCustomer).getId();
        } else {
            final String allocatedRoomNo = allocatedRoom.getRoomNumber();
            customerRepository.findById(customerId).ifPresent(existingCust -> {
                existingCust.setRoomNumber(allocatedRoomNo);
                existingCust.setStayDate(checkIn.toString());
                customerRepository.save(existingCust);
            });
        }

        // ============================================================
        // AUTHORITATIVE SERVER-SIDE VIP + VOUCHER + DIRECT OTA PRICING ENGINE
        // 0) Direct OTA Promo vs Voucher are MUTUALLY EXCLUSIVE:
        //    - If a valid voucher is applied -> compute from ORIGINAL otaPrice (direct OTA discount is NOT applied).
        //    - If no voucher is applied -> keep direct OTA discounted finalOnlinePrice.
        // 1) Tier VIP Cap (200k/400k/800k/1.5M) + Monthly Quota (3/5/10/unlimited)
        // 2) Voucher Stacking: stackableWithVip ? Waterfall : Best-Discount-Wins (MAX)
        // 3) Global Discount Cap <= 30% of Original Room Subtotal
        // ============================================================
        BigDecimal rawOtaNightlyPrice = (listing != null && listing.getOtaPrice() != null && listing.getOtaPrice().compareTo(BigDecimal.ZERO) > 0)
                ? listing.getOtaPrice()
                : (allocatedRoom.getBasePrice() != null && allocatedRoom.getBasePrice().compareTo(BigDecimal.ZERO) > 0)
                    ? allocatedRoom.getBasePrice()
                    : (req.getBasePrice() != null ? req.getBasePrice() : BigDecimal.ZERO);

        BigDecimal directDiscountedNightlyPrice = (listing != null && listing.getFinalOnlinePrice() != null && listing.getFinalOnlinePrice().compareTo(BigDecimal.ZERO) > 0)
                ? listing.getFinalOnlinePrice()
                : rawOtaNightlyPrice;

        boolean hasDirectOtaDiscount = listing != null
                && ((listing.getDiscountPercent() != null && listing.getDiscountPercent() > 0)
                || directDiscountedNightlyPrice.compareTo(rawOtaNightlyPrice) < 0);

        // Pre-validate requested voucher against ORIGINAL otaPrice subtotal (since voucher replaces direct OTA discount)
        BigDecimal fullOriginalStayAmount = rawOtaNightlyPrice.multiply(BigDecimal.valueOf(nights));

        Map<String, Object> vipPolicy = fetchUserVipPolicy(currentUsername);
        String vipTier = String.valueOf(vipPolicy.getOrDefault("vipTier", "MEMBER"));
        int vipAutoPct = vipPolicy.get("autoDiscountPercent") instanceof Number n ? n.intValue() : 0;
        long vipMaxPerBooking = vipPolicy.get("maxDiscountPerBookingVnd") instanceof Number n ? n.longValue() : 0L;
        int vipMonthlyLimit = vipPolicy.get("monthlyVipDiscountLimit") instanceof Number n ? n.intValue() : 0;
        int globalMaxPct = vipPolicy.get("globalMaxDiscountPercent") instanceof Number n ? n.intValue() : 30;

        PromotionVoucher appliedVoucherEntity = null;
        if (req.getVoucherCode() != null && !req.getVoucherCode().isBlank()) {
            String code = req.getVoucherCode().trim().toUpperCase();
            PromotionVoucher candidate = promotionVoucherRepository.findByCode(code).orElse(null);
            if (candidate != null && "ACTIVE".equalsIgnoreCase(candidate.getStatus())) {
                LocalDate today = LocalDate.now();
                boolean notExpired = true;
                try {
                    if (candidate.getValidUntil() != null && !candidate.getValidUntil().isBlank()) {
                        notExpired = !today.isAfter(LocalDate.parse(candidate.getValidUntil().trim()));
                    }
                } catch (Exception ignored) {}
                boolean notDepleted = !"LIMITED".equalsIgnoreCase(candidate.getUsageLimitType())
                        || candidate.getMaxUsageCount() == null
                        || candidate.getMaxUsageCount() <= 0
                        || (candidate.getUsedCount() != null ? candidate.getUsedCount() : 0) < candidate.getMaxUsageCount();
                boolean minValOk = candidate.getMinBookingValue() == null
                        || fullOriginalStayAmount.compareTo(candidate.getMinBookingValue()) >= 0;
                boolean vipFeatureOk = !"VIP_LOYALTY".equalsIgnoreCase(candidate.getTargetFeature())
                        || !"MEMBER".equalsIgnoreCase(vipTier);
                if (notExpired && notDepleted && minValOk && vipFeatureOk) {
                    appliedVoucherEntity = candidate;
                }
            }
        }

        // If a valid voucher is applied -> use ORIGINAL otaPrice (direct OTA discount is NOT applied).
        // Otherwise -> use directDiscountedNightlyPrice.
        BigDecimal serverNightlyPrice = (appliedVoucherEntity != null) ? rawOtaNightlyPrice : directDiscountedNightlyPrice;
        BigDecimal originalStayAmount = serverNightlyPrice.multiply(BigDecimal.valueOf(nights));

        // Resolve authoritative RoomType / Listing vatInclusive setting & platform VAT rate
        Boolean resolvedVatInclusive = (listing != null && listing.getVatInclusive() != null)
                ? listing.getVatInclusive()
                : null;
        if (resolvedVatInclusive == null && allocatedRoom.getRoomTypeId() != null) {
            resolvedVatInclusive = roomTypeRepository.findById(allocatedRoom.getRoomTypeId())
                    .map(com.ecomer.productmanagement.entity.RoomType::getVatInclusive)
                    .orElse(true);
        }
        boolean isVatInclusive = resolvedVatInclusive == null || resolvedVatInclusive;
        BigDecimal platformVatRate = getPlatformVatRate();

        int usedVipThisMonth = countMonthlyVipDiscountUsage(currentUsername, YearMonth.now());
        boolean vipQuotaOk = vipAutoPct > 0 && (vipMonthlyLimit < 0 || usedVipThisMonth < vipMonthlyLimit);

        BigDecimal rawVipDiscount = BigDecimal.ZERO;
        if (vipQuotaOk) {
            BigDecimal pctAmt = originalStayAmount.multiply(BigDecimal.valueOf(vipAutoPct))
                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
            rawVipDiscount = vipMaxPerBooking > 0
                    ? pctAmt.min(BigDecimal.valueOf(vipMaxPerBooking))
                    : pctAmt;
        }

        BigDecimal finalVipDiscount = BigDecimal.ZERO;
        BigDecimal finalVoucherDiscount = BigDecimal.ZERO;
        String finalVoucherCode = null;
        String pricingRuleNote = "";

        if (appliedVoucherEntity == null) {
            finalVipDiscount = rawVipDiscount;
            if (finalVipDiscount.compareTo(BigDecimal.ZERO) > 0) {
                pricingRuleNote = "VIP " + vipTier + " -" + vipAutoPct + "%";
            } else if (vipAutoPct > 0 && !vipQuotaOk) {
                pricingRuleNote = "VIP " + vipTier + " (đã hết hạn mức " + vipMonthlyLimit + " đơn/tháng)";
            }
        } else {
            boolean stackable = appliedVoucherEntity.isEffectiveStackableWithVip();
            BigDecimal vPct = BigDecimal.valueOf(appliedVoucherEntity.getDiscountPercent() != null ? appliedVoucherEntity.getDiscountPercent() : 0);
            BigDecimal vCap = appliedVoucherEntity.getMaxDiscount() != null && appliedVoucherEntity.getMaxDiscount().compareTo(BigDecimal.ZERO) > 0
                    ? appliedVoucherEntity.getMaxDiscount() : originalStayAmount;

            if (!stackable) {
                // Rule A: Non-stackable campaign -> Best Discount Wins (MAX)
                BigDecimal standaloneVoucher = originalStayAmount.multiply(vPct)
                        .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP).min(vCap);
                if (standaloneVoucher.compareTo(rawVipDiscount) >= 0) {
                    finalVipDiscount = BigDecimal.ZERO;
                    finalVoucherDiscount = standaloneVoucher;
                    finalVoucherCode = appliedVoucherEntity.getCode();
                    pricingRuleNote = "Ưu tiên mã " + finalVoucherCode + " (không cộng dồn VIP)";
                } else {
                    finalVipDiscount = rawVipDiscount;
                    finalVoucherDiscount = BigDecimal.ZERO;
                    finalVoucherCode = null;
                    appliedVoucherEntity = null;
                    pricingRuleNote = "Ưu tiên VIP " + vipTier + " -" + vipAutoPct + "% (lợi hơn mã)";
                }
            } else {
                // Rule B: Stackable -> Waterfall (deduct VIP first, then voucher on remaining subtotal)
                finalVipDiscount = rawVipDiscount;
                BigDecimal baseForVoucher = originalStayAmount.subtract(finalVipDiscount).max(BigDecimal.ZERO);
                finalVoucherDiscount = baseForVoucher.multiply(vPct)
                        .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP).min(vCap);
                finalVoucherCode = appliedVoucherEntity.getCode();
                pricingRuleNote = (finalVipDiscount.compareTo(BigDecimal.ZERO) > 0
                        ? "VIP " + vipTier + " -" + vipAutoPct + "% + " : "")
                        + "Mã " + finalVoucherCode + " (nối tiếp)";
            }
        }

        // 3. Global Discount Cap <= 30% of Original Room Subtotal
        BigDecimal globalCap = originalStayAmount.multiply(BigDecimal.valueOf(globalMaxPct))
                .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
        BigDecimal combinedDiscount = finalVipDiscount.add(finalVoucherDiscount);
        if (combinedDiscount.compareTo(globalCap) > 0) {
            BigDecimal excess = combinedDiscount.subtract(globalCap);
            if (finalVoucherDiscount.compareTo(excess) >= 0) {
                finalVoucherDiscount = finalVoucherDiscount.subtract(excess);
            } else {
                BigDecimal rem = excess.subtract(finalVoucherDiscount);
                finalVoucherDiscount = BigDecimal.ZERO;
                finalVipDiscount = finalVipDiscount.subtract(rem).max(BigDecimal.ZERO);
            }
            pricingRuleNote = (pricingRuleNote.isBlank() ? "" : pricingRuleNote + " · ") + "Trần giảm tối đa " + globalMaxPct + "%";
        }

        BigDecimal totalDiscount = finalVipDiscount.add(finalVoucherDiscount);
        BigDecimal netRoomAfterDiscount = originalStayAmount.subtract(totalDiscount).max(BigDecimal.ZERO);

        // Authoritative VAT Calculation:
        // - If Host enabled vatInclusive = true: room price ALREADY includes VAT -> customer pays netRoomAfterDiscount;
        //   included VAT = netRoomAfterDiscount * rate / (100 + rate).
        // - If Host disabled vatInclusive = false: room price EXCLUDES VAT -> add VAT = netRoomAfterDiscount * rate / 100 to customer bill.
        BigDecimal vatAmount;
        BigDecimal totalAmount;
        String vatLabel;
        String vatPctText = platformVatRate.stripTrailingZeros().toPlainString();
        if (isVatInclusive) {
            vatAmount = netRoomAfterDiscount.multiply(platformVatRate)
                    .divide(BigDecimal.valueOf(100).add(platformVatRate), 0, RoundingMode.HALF_UP);
            totalAmount = netRoomAfterDiscount;
            vatLabel = "Đã bao gồm VAT " + vatPctText + "% (" + vatAmount.toPlainString() + "đ)";
        } else {
            vatAmount = netRoomAfterDiscount.multiply(platformVatRate)
                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
            totalAmount = netRoomAfterDiscount.add(vatAmount);
            vatLabel = "Cộng thêm VAT " + vatPctText + "% (+" + vatAmount.toPlainString() + "đ)";
        }

        BigDecimal depositAmt = totalAmount.multiply(BigDecimal.valueOf(30))
                .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);

        String breakdown = nights + " đêm"
                + (!pricingRuleNote.isBlank() ? " | " + pricingRuleNote : "")
                + " | " + vatLabel;

        Booking booking = Booking.builder()
                .roomId(allocatedRoom.getId())
                .roomNumber(allocatedRoom.getRoomNumber())
                .propertyId(allocatedRoom.getPropertyId())
                .agentId(resolvedAgentId)
                .customerId(customerId)
                .customerName(resolvedCustomerName)
                .customerPhone(resolvedCustomerPhone)
                .customerEmail(req.getCustomerEmail())
                .customerIdentity(req.getCustomerIdentity())
                .bookingSource("ONLINE_MARKETPLACE")
                .bookingType(req.getBookingType() != null && !req.getBookingType().isBlank() ? req.getBookingType() : "DAILY")
                .checkInDate(checkIn)
                .checkOutDate(checkOut)
                .checkInTime(req.getCheckInTime())
                .checkOutTime(req.getCheckOutTime())
                .nightsCount(req.getNightsCount() != null ? req.getNightsCount() : nights)
                .basePrice(serverNightlyPrice)
                .originalStayAmount(originalStayAmount)
                .voucherCode(finalVoucherCode)
                .vipDiscountAmount(finalVipDiscount)
                .discountAmount(totalDiscount)
                .pricingBreakdown(breakdown)
                .totalAmount(totalAmount)
                .deposit(depositAmt)
                .depositPaid(depositAmt)
                .status(initialBookingStatus)
                .notes(req.getNotes() != null ? req.getNotes() : ("Đặt hạng phòng trên sàn OTA: " + (roomTypeName != null ? roomTypeName : "") + " -> Auto gán Phòng #" + allocatedRoom.getRoomNumber()))
                .createdByUser(currentUsername)
                .build();

        Booking saved = createBooking(booking);

        // Increment voucher usedCount when actually applied
        if (appliedVoucherEntity != null && finalVoucherCode != null) {
            int nextUsed = (appliedVoucherEntity.getUsedCount() != null ? appliedVoucherEntity.getUsedCount() : 0) + 1;
            appliedVoucherEntity.setUsedCount(nextUsed);
            if ("LIMITED".equalsIgnoreCase(appliedVoucherEntity.getUsageLimitType())
                    && appliedVoucherEntity.getMaxUsageCount() != null
                    && appliedVoucherEntity.getMaxUsageCount() > 0
                    && nextUsed >= appliedVoucherEntity.getMaxUsageCount()) {
                appliedVoucherEntity.setStatus("DEPLETED");
            }
            promotionVoucherRepository.save(appliedVoucherEntity);
        }

        // Increment listing booking count
        if (listing != null) {
            listing.setTotalBookingsCount((listing.getTotalBookingsCount() != null ? listing.getTotalBookingsCount() : 0) + 1);
            marketplaceListingRepository.save(listing);
        }

        // Dispatch real-time notifications to User, Host (Agent), and Admins
        String propDisplayName = prop != null ? prop.getName() : ("Cơ sở #" + saved.getPropertyId());
        String amountStr = String.format("%,dđ", saved.getTotalAmount() != null ? saved.getTotalAmount().longValue() : 0L);
        String stayDates = saved.getCheckInDate() + " → " + (saved.getCheckOutDate() != null ? saved.getCheckOutDate() : "");

        if (currentUsername != null && !currentUsername.isBlank()) {
            directNotificationDispatcher.sendToUser(
                    currentUsername, propDisplayName,
                    "BOOKING_CREATED",
                    "Đặt phòng thành công #BK-" + saved.getId(),
                    "Đơn tại " + propDisplayName + " (" + stayDates + ") · Tổng: " + amountStr + " đã được ghi nhận.",
                    "/profile?tab=bookings"
            );
        }
        directNotificationDispatcher.sendToHostByAgentOrProperty(
                resolvedAgentId, saved.getPropertyId(), currentUsername,
                "NEW_BOOKING",
                "Đơn đặt phòng mới #BK-" + saved.getId(),
                "Khách " + resolvedCustomerName + " đặt phòng tại " + propDisplayName + " (" + stayDates + ") · " + amountStr + ".",
                "/agent"
        );
        directNotificationDispatcher.sendToAllAdmins(
                currentUsername,
                "BOOKING_NEW",
                "Đơn đặt phòng OTA mới #BK-" + saved.getId(),
                resolvedCustomerName + " đặt tại " + propDisplayName + " (" + stayDates + ") · " + amountStr + ".",
                "/admin"
        );

        return saved;
    }

    private List<Room> findPhysicalRoomsForType(List<Room> allRooms, Long propertyId, Long roomTypeId, String roomTypeName) {
        return allRooms.stream()
                .filter(rm -> propertyId == null || propertyId.equals(rm.getPropertyId()))
                .filter(rm -> (roomTypeId != null && roomTypeId.equals(rm.getRoomTypeId()))
                        || (roomTypeName != null && rm.getRoomType() != null && rm.getRoomType().equalsIgnoreCase(roomTypeName)))
                .collect(Collectors.toList());
    }

    private boolean isRoomAvailableForRange(Room room, List<Booking> activeRoomBookings, LocalDate checkIn, LocalDate checkOut) {
        if (room == null) return false;
        String status = room.getStatus() != null ? room.getStatus().toUpperCase() : "AVAILABLE";
        if ("MAINTENANCE".equals(status)) {
            return false;
        }

        // Check date overlap against every active booking (PENDING, CONFIRMED, CHECKED_IN)
        for (Booking b : activeRoomBookings) {
            LocalDate bStart = b.getCheckInDate();
            if (bStart == null) continue;
            LocalDate bEnd = b.getCheckOutDate() != null ? b.getCheckOutDate() : bStart.plusDays(1);
            // Intervals [checkIn, checkOut) and [bStart, bEnd) overlap iff bStart < checkOut && bEnd > checkIn
            if (bStart.isBefore(checkOut) && bEnd.isAfter(checkIn)) {
                return false;
            }
        }

        // If searching for TODAY specifically and room is physically marked OCCUPIED/CLEANING without a booking covering today
        LocalDate today = LocalDate.now();
        boolean includesToday = !checkIn.isAfter(today) && checkOut.isAfter(today);
        if (includesToday && activeRoomBookings.isEmpty() && ("OCCUPIED".equals(status) || "CLEANING".equals(status))) {
            return false;
        }

        return true;
    }
}
