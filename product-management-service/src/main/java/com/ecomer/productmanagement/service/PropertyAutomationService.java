package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.AutomationSweepResultDTO;
import com.ecomer.productmanagement.entity.Booking;
import com.ecomer.productmanagement.entity.MarketplaceListing;
import com.ecomer.productmanagement.entity.OtaBoostOrder;
import com.ecomer.productmanagement.entity.PromotionVoucher;
import com.ecomer.productmanagement.entity.PropertyAutomationConfig;
import com.ecomer.productmanagement.entity.Room;
import com.ecomer.productmanagement.repository.BookingRepository;
import com.ecomer.productmanagement.repository.MarketplaceListingRepository;
import com.ecomer.productmanagement.repository.OtaBoostOrderRepository;
import com.ecomer.productmanagement.repository.PromotionVoucherRepository;
import com.ecomer.productmanagement.repository.PropertyAutomationConfigRepository;
import com.ecomer.productmanagement.repository.RoomRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

/**
 * Clean, single-responsibility domain service for:
 * 1. Host-configurable Check-in / Check-out clock times & automation policies
 * 2. Executing atomic background sweeps called by job-service (No-Show, Expired Checkout, Unpaid Hold, Voucher Expiry)
 * 3. Pushing real-time SSE notifications to Host & Receptionists via AutomationNotificationPublisher
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PropertyAutomationService {

    private static final Pattern HH_MM_PATTERN = Pattern.compile("^([01]\\d|2[0-3]):([0-5]\\d)$");
    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");
    private static final String OVERSTAY_MARKER = "[AUTO-JOB OVERSTAY]";

    private final PropertyAutomationConfigRepository configRepository;
    private final BookingRepository bookingRepository;
    private final RoomRepository roomRepository;
    private final PromotionVoucherRepository voucherRepository;
    private final MarketplaceListingRepository marketplaceListingRepository;
    private final OtaBoostOrderRepository otaBoostOrderRepository;
    private final RoomAuditLogService roomAuditLogService;
    private final AutomationNotificationPublisher notificationPublisher;

    // =========================================================================
    // 1. HOST AUTOMATION CONFIG CRUD
    // =========================================================================

    @Transactional
    public PropertyAutomationConfig getOrCreateConfig(Long propertyId) {
        if (propertyId == null) {
            throw new IllegalArgumentException("propertyId là bắt buộc");
        }
        return configRepository.findByPropertyId(propertyId)
                .orElseGet(() -> configRepository.save(
                        PropertyAutomationConfig.builder()
                                .propertyId(propertyId)
                                .build()
                ));
    }

    @Transactional
    public PropertyAutomationConfig updateConfig(Long propertyId, PropertyAutomationConfig req, String actor) {
        PropertyAutomationConfig cfg = getOrCreateConfig(propertyId);
        String oldDefaultIn = cfg.getDefaultCheckInTime();
        String oldDefaultOut = cfg.getDefaultCheckOutTime();

        if (req.getDefaultCheckInTime() != null) {
            validateTime(req.getDefaultCheckInTime(), "Giờ Check-in chuẩn");
            cfg.setDefaultCheckInTime(req.getDefaultCheckInTime().trim());
        }
        if (req.getDefaultCheckOutTime() != null) {
            validateTime(req.getDefaultCheckOutTime(), "Giờ Check-out chuẩn");
            cfg.setDefaultCheckOutTime(req.getDefaultCheckOutTime().trim());
        }
        if (req.getAutoCancelNoShowEnabled() != null) {
            cfg.setAutoCancelNoShowEnabled(req.getAutoCancelNoShowEnabled());
        }
        if (req.getLateCheckInGraceMinutes() != null) {
            if (req.getLateCheckInGraceMinutes() < 0 || req.getLateCheckInGraceMinutes() > 1440) {
                throw new IllegalArgumentException("Thời gian trễ Check-in phải từ 0 đến 1440 phút (24 giờ).");
            }
            cfg.setLateCheckInGraceMinutes(req.getLateCheckInGraceMinutes());
        }
        if (req.getAutoCheckoutEnabled() != null) {
            cfg.setAutoCheckoutEnabled(req.getAutoCheckoutEnabled());
        }
        if (req.getLateCheckOutGraceMinutes() != null) {
            if (req.getLateCheckOutGraceMinutes() < 0 || req.getLateCheckOutGraceMinutes() > 720) {
                throw new IllegalArgumentException("Thời gian gia hạn Check-out phải từ 0 đến 720 phút (12 giờ).");
            }
            cfg.setLateCheckOutGraceMinutes(req.getLateCheckOutGraceMinutes());
        }
        if (req.getLateCheckOutAction() != null && !req.getLateCheckOutAction().isBlank()) {
            String action = req.getLateCheckOutAction().trim().toUpperCase();
            if (!PropertyAutomationConfig.ACTION_AUTO_CHECKOUT.equals(action)
                    && !PropertyAutomationConfig.ACTION_NOTIFY_ONLY.equals(action)) {
                throw new IllegalArgumentException("Chế độ xử lý quá giờ Check-out không hợp lệ: " + action);
            }
            cfg.setLateCheckOutAction(action);
        }
        if (req.getAutoCancelUnpaidEnabled() != null) {
            cfg.setAutoCancelUnpaidEnabled(req.getAutoCancelUnpaidEnabled());
        }
        if (req.getUnpaidHoldMinutes() != null) {
            if (req.getUnpaidHoldMinutes() < 1 || req.getUnpaidHoldMinutes() > 1440) {
                throw new IllegalArgumentException("Thời gian giữ chỗ chưa cọc phải từ 1 đến 1440 phút.");
            }
            cfg.setUnpaidHoldMinutes(req.getUnpaidHoldMinutes());
        }
        if (req.getPreCheckInReminderEnabled() != null) {
            cfg.setPreCheckInReminderEnabled(req.getPreCheckInReminderEnabled());
        }
        if (req.getAutoAssignOnlineBookingEnabled() != null) {
            cfg.setAutoAssignOnlineBookingEnabled(req.getAutoAssignOnlineBookingEnabled());
        }
        if (req.getOnlineBookingTargetRoomState() != null && !req.getOnlineBookingTargetRoomState().isBlank()) {
            String targetState = req.getOnlineBookingTargetRoomState().trim().toUpperCase();
            if (!PropertyAutomationConfig.ONLINE_TARGET_BOOKED.equals(targetState)
                    && !PropertyAutomationConfig.ONLINE_TARGET_OCCUPIED.equals(targetState)) {
                throw new IllegalArgumentException("Chế độ chuyển trạng thái phòng đặt trên sàn không hợp lệ: " + targetState);
            }
            cfg.setOnlineBookingTargetRoomState(targetState);
        }
        cfg.setUpdatedBy(actor);
        PropertyAutomationConfig saved = configRepository.save(cfg);

        // Sync active bookings' default check-in/out schedule when Host updates standard times
        syncActiveBookingsWithUpdatedConfig(propertyId, saved, oldDefaultIn, oldDefaultOut);

        roomAuditLogService.recordManualEvent(
                propertyId, null, null, null,
                "AUTOMATION_CONFIG_UPDATE", null, null, null, null, null,
                "Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in " + saved.getDefaultCheckInTime()
                        + " / Check-out " + saved.getDefaultCheckOutTime()
                        + " · Auto gán phòng sàn: " + (Boolean.TRUE.equals(saved.getAutoAssignOnlineBookingEnabled()) ? "Bật" : "Tắt")
                        + " · Auto hủy No-Show: " + (Boolean.TRUE.equals(saved.getAutoCancelNoShowEnabled()) ? ("Bật +" + saved.getLateCheckInGraceMinutes() + "p") : "Tắt")
                        + " · Auto Check-out: " + (Boolean.TRUE.equals(saved.getAutoCheckoutEnabled()) ? ("Bật +" + saved.getLateCheckOutGraceMinutes() + "p") : "Tắt") + ")"
        );
        return saved;
    }

    private void syncActiveBookingsWithUpdatedConfig(
            Long propertyId,
            PropertyAutomationConfig saved,
            String oldDefaultIn,
            String oldDefaultOut
    ) {
        Map<Long, Room> roomById = roomRepository.findAll().stream()
                .collect(Collectors.toMap(Room::getId, r -> r, (a, b) -> a));

        List<Booking> toSave = new ArrayList<>();
        LocalDateTime now = LocalDateTime.now();

        for (Booking b : bookingRepository.findAll()) {
            Long bPropId = resolveBookingPropertyId(b, roomById);
            if (bPropId == null || !bPropId.equals(propertyId)) continue;

            String st = b.getStatus() != null ? b.getStatus().toUpperCase() : "";
            boolean isActive = "PENDING".equals(st) || "CONFIRMED".equals(st) || "BOOKED".equals(st)
                    || "CHECKED_IN".equals(st) || "OCCUPIED".equals(st);
            if (!isActive) continue;

            boolean changed = false;
            if (b.getPropertyId() == null) {
                b.setPropertyId(bPropId);
                changed = true;
            }

            if (b.getCheckInDate() != null) {
                boolean usedDefaultIn = !isValidTime(b.getCheckInTime())
                        || (oldDefaultIn != null && oldDefaultIn.equals(b.getCheckInTime().trim()));
                if (usedDefaultIn && !Objects.equals(b.getCheckInTime(), saved.getDefaultCheckInTime())) {
                    b.setCheckInTime(saved.getDefaultCheckInTime());
                    changed = true;
                }
                String effIn = isValidTime(b.getCheckInTime()) ? b.getCheckInTime().trim() : saved.getDefaultCheckInTime();
                LocalDateTime newExpIn = LocalDateTime.of(b.getCheckInDate(), LocalTime.parse(effIn, TIME_FMT));
                if (!Objects.equals(b.getExpectedCheckInAt(), newExpIn)) {
                    b.setExpectedCheckInAt(newExpIn);
                    changed = true;
                }
            }

            LocalDate coDate = b.getCheckOutDate() != null
                    ? b.getCheckOutDate()
                    : (b.getCheckInDate() != null ? b.getCheckInDate().plusDays(1) : null);
            if (coDate != null) {
                boolean usedDefaultOut = !isValidTime(b.getCheckOutTime())
                        || (oldDefaultOut != null && oldDefaultOut.equals(b.getCheckOutTime().trim()));
                if (usedDefaultOut && !Objects.equals(b.getCheckOutTime(), saved.getDefaultCheckOutTime())) {
                    b.setCheckOutTime(saved.getDefaultCheckOutTime());
                    changed = true;
                }
                String effOut = isValidTime(b.getCheckOutTime()) ? b.getCheckOutTime().trim() : saved.getDefaultCheckOutTime();
                LocalDateTime newExpOut = LocalDateTime.of(coDate, LocalTime.parse(effOut, TIME_FMT));
                if (!Objects.equals(b.getExpectedCheckOutAt(), newExpOut)) {
                    b.setExpectedCheckOutAt(newExpOut);
                    changed = true;
                }

                // Clear old overstay marker if the updated deadline is in the future so it can re-trigger cleanly
                int grace = saved.getLateCheckOutGraceMinutes() != null ? saved.getLateCheckOutGraceMinutes() : 60;
                if (b.getNotes() != null && b.getNotes().contains(OVERSTAY_MARKER)
                        && now.isBefore(newExpOut.plusMinutes(grace))) {
                    b.setNotes(stripOverstayMarker(b.getNotes()));
                    changed = true;
                }
            }

            if (changed) {
                toSave.add(b);
            }
        }

        if (!toSave.isEmpty()) {
            bookingRepository.saveAll(toSave);
            log.info("[AUTO-CONFIG] Synced {} active bookings for propertyId={} with updated schedule ({} -> {})",
                    toSave.size(), propertyId, saved.getDefaultCheckInTime(), saved.getDefaultCheckOutTime());
        }
    }

    /**
     * Populates explicit check-in/check-out clock times & timestamps on a Booking
     * using customer's requested time or falling back to the property's configured schedule.
     */
    public void applyCheckInOutTimes(Booking booking) {
        if (booking == null || booking.getCheckInDate() == null) return;

        PropertyAutomationConfig cfg = booking.getPropertyId() != null
                ? configRepository.findByPropertyId(booking.getPropertyId()).orElse(null)
                : null;

        String defaultIn = cfg != null ? cfg.getDefaultCheckInTime() : "14:00";
        String defaultOut = cfg != null ? cfg.getDefaultCheckOutTime() : "12:00";

        String inTimeStr = isValidTime(booking.getCheckInTime()) ? booking.getCheckInTime().trim() : defaultIn;
        String outTimeStr = isValidTime(booking.getCheckOutTime()) ? booking.getCheckOutTime().trim() : defaultOut;

        booking.setCheckInTime(inTimeStr);
        booking.setCheckOutTime(outTimeStr);

        LocalTime inTime = LocalTime.parse(inTimeStr, TIME_FMT);
        LocalTime outTime = LocalTime.parse(outTimeStr, TIME_FMT);

        booking.setExpectedCheckInAt(LocalDateTime.of(booking.getCheckInDate(), inTime));
        LocalDate coDate = booking.getCheckOutDate() != null
                ? booking.getCheckOutDate()
                : booking.getCheckInDate().plusDays(1);
        booking.setExpectedCheckOutAt(LocalDateTime.of(coDate, outTime));

        // If check-out was moved into the future, clear stale overstay warning marker
        int grace = (cfg != null && cfg.getLateCheckOutGraceMinutes() != null) ? cfg.getLateCheckOutGraceMinutes() : 60;
        if (booking.getNotes() != null && booking.getNotes().contains(OVERSTAY_MARKER)
                && LocalDateTime.now().isBefore(booking.getExpectedCheckOutAt().plusMinutes(grace))) {
            booking.setNotes(stripOverstayMarker(booking.getNotes()));
        }
    }

    // =========================================================================
    // 2. AUTOMATION SWEEPS (INVOKED BY job-service)
    // =========================================================================

    /**
     * Sweep #1: Auto-cancel PENDING / CONFIRMED / BOOKED bookings that exceeded (expectedCheckInAt + lateCheckInGraceMinutes)
     * ONLY for properties whose Host opted in (autoCancelNoShowEnabled = true).
     */
    @Transactional(rollbackFor = Throwable.class)
    public AutomationSweepResultDTO sweepNoShowBookings(Long filterPropertyId) {
        LocalDateTime now = LocalDateTime.now();
        List<PropertyAutomationConfig> enabledConfigs = filterPropertyId != null
                ? configRepository.findByPropertyId(filterPropertyId)
                    .filter(c -> Boolean.TRUE.equals(c.getAutoCancelNoShowEnabled()))
                    .map(List::of).orElse(List.of())
                : configRepository.findByAutoCancelNoShowEnabledTrue();

        if (enabledConfigs.isEmpty()) {
            return emptyResult("BOOKING_NOSHOW_AUTO_CANCEL", now,
                    "Không có cơ sở nào đang bật tự động hủy No-Show.");
        }

        Map<Long, PropertyAutomationConfig> cfgByProp = enabledConfigs.stream()
                .collect(Collectors.toMap(PropertyAutomationConfig::getPropertyId, c -> c));
        Map<Long, Room> roomById = roomRepository.findByPropertyIdIn(cfgByProp.keySet()).stream()
                .collect(Collectors.toMap(Room::getId, r -> r, (a, b) -> a));

        List<Booking> candidates = bookingRepository.findByStatusIn(List.of("PENDING", "CONFIRMED", "BOOKED")).stream()
                .filter(b -> {
                    Long propId = resolveBookingPropertyId(b, roomById);
                    return propId != null && cfgByProp.containsKey(propId);
                })
                .collect(Collectors.toList());

        List<Long> affectedIds = new ArrayList<>();
        List<String> summaries = new ArrayList<>();

        for (Booking b : candidates) {
            Long propId = resolveBookingPropertyId(b, roomById);
            if (b.getPropertyId() == null) b.setPropertyId(propId);
            PropertyAutomationConfig cfg = cfgByProp.get(propId);
            LocalDateTime expectedIn = resolveExpectedCheckIn(b, cfg);
            if (expectedIn == null) continue;

            int grace = cfg.getLateCheckInGraceMinutes() != null ? cfg.getLateCheckInGraceMinutes() : 120;
            LocalDateTime deadline = expectedIn.plusMinutes(grace);

            if (!now.isBefore(deadline)) {
                String prevBookingStatus = b.getStatus();
                b.setStatus("CANCELLED");
                b.setAutoProcessedByJob(true);
                String reason = String.format(
                        "[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in %d phút (giờ nhận phòng %s, hạn chót %s) & trả phòng về trống.",
                        grace, expectedIn.toLocalTime().format(TIME_FMT), deadline.toLocalTime().format(TIME_FMT));
                b.setCancellationReason(reason);
                b.setNotes(appendNote(b.getNotes(), reason));
                b.setUpdatedByUser("SYSTEM AUTO-JOB");
                bookingRepository.save(b);

                String[] roomTransition = releaseAndClearRoomIfNoOtherActiveBooking(b.getRoomId(), b.getId());

                roomAuditLogService.recordSystemJobEvent(
                        propId, b.getRoomId(), b.getRoomNumber(), b.getId(),
                        "AUTO_CANCEL_NOSHOW",
                        roomTransition[0], roomTransition[1],
                        prevBookingStatus, "CANCELLED",
                        b.getCustomerName(),
                        reason
                );

                notificationPublisher.notifyPropertyTeamAfterCommit(
                        propId,
                        b.getAgentId(),
                        Arrays.asList(cfg.getUpdatedBy(), b.getCreatedByUser()),
                        "AUTO_CANCEL_NOSHOW",
                        "🚫 Tự động hủy No-Show · Phòng #" + b.getRoomNumber(),
                        String.format("Đơn #BK-%d (Khách %s) quá giờ nhận phòng %s (+%dp). Hệ thống đã tự hủy đơn và trả Phòng #%s về TRỐNG.",
                                b.getId(), b.getCustomerName(), expectedIn.toLocalTime().format(TIME_FMT), grace, b.getRoomNumber()),
                        "/smartstay/agent?module=rooms",
                        "fas fa-user-slash text-danger",
                        "bg-danger bg-opacity-20"
                );

                affectedIds.add(b.getId());
                summaries.add("Booking #" + b.getId() + " (Phòng " + b.getRoomNumber() + ", Khách " + b.getCustomerName() + ") -> CANCELLED & Phòng AVAILABLE");
                log.info("[AUTO-NOSHOW] Cancelled booking #{} (property={}, room={})", b.getId(), propId, b.getRoomNumber());
            }
        }

        return AutomationSweepResultDTO.builder()
                .jobType("BOOKING_NOSHOW_AUTO_CANCEL")
                .executedAt(now)
                .scannedCount(candidates.size())
                .affectedCount(affectedIds.size())
                .affectedIds(affectedIds)
                .summaries(summaries)
                .message(String.format("Đã quét %d đơn chờ nhận phòng, tự hủy %d đơn No-Show quá hạn.", candidates.size(), affectedIds.size()))
                .build();
    }

    /**
     * Sweep #2: Process CHECKED_IN / OCCUPIED bookings that exceeded (expectedCheckOutAt + lateCheckOutGraceMinutes)
     * according to each Host's selected action: AUTO_CHECKOUT_AND_CLEANING or NOTIFY_OVERSTAY_ONLY.
     */
    @Transactional(rollbackFor = Throwable.class)
    public AutomationSweepResultDTO sweepExpiredCheckouts(Long filterPropertyId) {
        return sweepExpiredCheckouts(filterPropertyId, false);
    }

    @Transactional(rollbackFor = Throwable.class)
    public AutomationSweepResultDTO sweepExpiredCheckouts(Long filterPropertyId, boolean manualTrigger) {
        LocalDateTime now = LocalDateTime.now();
        List<PropertyAutomationConfig> enabledConfigs = filterPropertyId != null
                ? configRepository.findByPropertyId(filterPropertyId)
                    .filter(c -> Boolean.TRUE.equals(c.getAutoCheckoutEnabled()))
                    .map(List::of).orElse(List.of())
                : configRepository.findByAutoCheckoutEnabledTrue();

        if (enabledConfigs.isEmpty()) {
            return emptyResult("BOOKING_CHECKOUT_EXPIRED", now,
                    "Chưa bật công tắc 'Tự Động Xử Lý Khi Hết Hạn Giờ Check-out' (nhớ bấm Lưu Cấu Hình Auto-Job sau khi bật).");
        }

        Map<Long, PropertyAutomationConfig> cfgByProp = enabledConfigs.stream()
                .collect(Collectors.toMap(PropertyAutomationConfig::getPropertyId, c -> c));
        Map<Long, Room> roomById = roomRepository.findByPropertyIdIn(cfgByProp.keySet()).stream()
                .collect(Collectors.toMap(Room::getId, r -> r, (a, b) -> a));

        List<Booking> allBookings = bookingRepository.findByStatusIn(List.of("CHECKED_IN", "OCCUPIED", "CONFIRMED", "BOOKED"));

        // Auto-heal: if a room is physically OCCUPIED and its latest active booking is still CONFIRMED/BOOKED, promote to CHECKED_IN
        for (Booking b : allBookings) {
            Long propId = resolveBookingPropertyId(b, roomById);
            if (propId == null || !cfgByProp.containsKey(propId)) continue;
            if ("CONFIRMED".equalsIgnoreCase(b.getStatus()) || "BOOKED".equalsIgnoreCase(b.getStatus())) {
                Room r = b.getRoomId() != null ? roomById.get(b.getRoomId()) : null;
                if (r != null && "OCCUPIED".equalsIgnoreCase(r.getStatus())) {
                    b.setStatus("CHECKED_IN");
                    if (b.getPropertyId() == null) b.setPropertyId(propId);
                    bookingRepository.save(b);
                }
            }
        }

        List<Booking> allActiveStays = allBookings.stream()
                .filter(b -> {
                    Long propId = resolveBookingPropertyId(b, roomById);
                    return propId != null && cfgByProp.containsKey(propId);
                })
                .filter(b -> "CHECKED_IN".equalsIgnoreCase(b.getStatus()) || "OCCUPIED".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());

        int actualScannedCount = 0;
        int skippedAlreadyWarnedCount = 0;
        List<Long> affectedIds = new ArrayList<>();
        List<String> summaries = new ArrayList<>();

        for (Booking b : allActiveStays) {
            Long propId = resolveBookingPropertyId(b, roomById);
            if (b.getPropertyId() == null) b.setPropertyId(propId);
            PropertyAutomationConfig cfg = cfgByProp.get(propId);

            // Nếu chế độ là "Chỉ cảnh báo thu phụ thu" và phòng này ĐÃ ĐƯỢC THÔNG BÁO HẾT HẠN trước đó -> BỎ QUA HOÀN TOÀN (không quét lại, không spam thông báo)
            boolean isNotifyOnly = PropertyAutomationConfig.ACTION_NOTIFY_ONLY.equalsIgnoreCase(cfg.getLateCheckOutAction());
            boolean alreadyWarned = b.getNotes() != null && b.getNotes().contains(OVERSTAY_MARKER);
            if (isNotifyOnly && alreadyWarned) {
                skippedAlreadyWarnedCount++;
                continue;
            }

            actualScannedCount++;
            LocalDateTime expectedOut = resolveExpectedCheckOut(b, cfg);
            if (expectedOut == null) continue;

            int grace = cfg.getLateCheckOutGraceMinutes() != null ? cfg.getLateCheckOutGraceMinutes() : 60;
            LocalDateTime deadline = expectedOut.plusMinutes(grace);

            log.debug("[AUTO-CHECKOUT-CHECK] Booking #{} (Room #{}) expectedOut={}, grace=+{}m, deadline={}, now={}",
                    b.getId(), b.getRoomNumber(), expectedOut, grace, deadline, now);

            if (!now.isBefore(deadline)) {
                long overdueMinutes = Math.max(1, Duration.between(expectedOut, now).toMinutes());
                String expectedOutStr = expectedOut.toLocalTime().format(TIME_FMT);

                if (PropertyAutomationConfig.ACTION_AUTO_CHECKOUT.equalsIgnoreCase(cfg.getLateCheckOutAction())) {
                    String prevBookingStatus = b.getStatus();
                    b.setStatus("CHECKED_OUT");
                    b.setAutoProcessedByJob(true);
                    String note = String.format(
                            "[AUTO-JOB CHECKOUT] Tự động chốt Check-out quá hạn %d phút (giờ trả phòng %s) & chuyển phòng sang trạng thái dọn dẹp.",
                            overdueMinutes, expectedOutStr);
                    b.setNotes(appendNote(b.getNotes(), note));
                    b.setUpdatedByUser("SYSTEM AUTO-JOB");
                    bookingRepository.save(b);

                    String prevRoomStatus = "OCCUPIED";
                    if (b.getRoomId() != null) {
                        Room room = roomRepository.findById(b.getRoomId()).orElse(null);
                        if (room != null) {
                            prevRoomStatus = room.getStatus();
                            room.setStatus("CLEANING");
                            roomRepository.save(room);
                        }
                    }

                    roomAuditLogService.recordSystemJobEvent(
                            propId, b.getRoomId(), b.getRoomNumber(), b.getId(),
                            "AUTO_CHECKOUT",
                            prevRoomStatus, "CLEANING",
                            prevBookingStatus, "CHECKED_OUT",
                            b.getCustomerName(),
                            note
                    );

                    notificationPublisher.notifyPropertyTeamAfterCommit(
                            propId,
                            b.getAgentId(),
                            Arrays.asList(cfg.getUpdatedBy(), b.getCreatedByUser(), b.getUpdatedByUser()),
                            "AUTO_CHECKOUT_DONE",
                            "🤖 Tự động Check-out · Phòng #" + b.getRoomNumber(),
                            String.format("Đơn #BK-%d (Khách %s) đã quá giờ trả phòng %s (%d phút). Hệ thống đã tự chốt Check-out và chuyển Phòng #%s sang Cần Dọn Dẹp.",
                                    b.getId(), b.getCustomerName(), expectedOutStr, overdueMinutes, b.getRoomNumber()),
                            "/smartstay/agent?module=rooms",
                            "fas fa-door-open text-info",
                            "bg-info bg-opacity-20"
                    );

                    affectedIds.add(b.getId());
                    summaries.add("Booking #" + b.getId() + " (Phòng " + b.getRoomNumber() + ") -> AUTO CHECKED_OUT + CLEANING");
                    log.info("[AUTO-CHECKOUT] Auto checked-out booking #{} (property={}, room={})", b.getId(), propId, b.getRoomNumber());
                } else {
                    // Đánh dấu & bắn thông báo DUY NHẤT 1 LẦN (đã lọc bỏ alreadyWarned ở đầu vòng lặp)
                    String note = String.format(
                            "%s Khách lưu trú quá giờ Check-out %d phút (giờ chuẩn %s, gia hạn +%dp) — Lễ tân cần liên hệ gia hạn hoặc thu phụ thu.",
                            OVERSTAY_MARKER, overdueMinutes, expectedOutStr, grace);

                    b.setNotes(appendNote(b.getNotes(), note));
                    b.setAutoProcessedByJob(true);
                    b.setUpdatedByUser("SYSTEM AUTO-JOB");
                    bookingRepository.save(b);

                    roomAuditLogService.recordSystemJobEvent(
                            propId, b.getRoomId(), b.getRoomNumber(), b.getId(),
                            "OVERSTAY_WARNING",
                            "OCCUPIED", "OCCUPIED",
                            b.getStatus(), b.getStatus(),
                            b.getCustomerName(),
                            note
                    );

                    notificationPublisher.notifyPropertyTeamAfterCommit(
                            propId,
                            b.getAgentId(),
                            Arrays.asList(cfg.getUpdatedBy(), b.getCreatedByUser(), b.getUpdatedByUser()),
                            "AUTO_OVERSTAY_WARNING",
                            "⚠️ Quá giờ Check-out · Phòng #" + b.getRoomNumber() + " (Thu phụ thu)",
                            String.format("Khách %s (Đơn #BK-%d) đã quá giờ trả phòng %s (%d phút). Lễ tân vui lòng liên hệ khách gia hạn hoặc thu phụ thu quá giờ!",
                                    b.getCustomerName(), b.getId(), expectedOutStr, overdueMinutes),
                            "/smartstay/agent?module=bookings",
                            "fas fa-bell-concierge text-warning",
                            "bg-warning bg-opacity-20"
                    );

                    affectedIds.add(b.getId());
                    summaries.add("Booking #" + b.getId() + " (Phòng " + b.getRoomNumber() + ") -> CẢNH BÁO QUÁ GIỜ & BẮN THÔNG BÁO PHỤ THU");
                    log.info("[AUTO-OVERSTAY-WARN] Notified overstay ONCE for booking #{} (property={}, room={}, manual={})",
                            b.getId(), propId, b.getRoomNumber(), manualTrigger);
                }
            }
        }

        String summaryMsg = skippedAlreadyWarnedCount > 0
                ? String.format("Đã quét %d đơn đang lưu trú (bỏ qua %d phòng đã cảnh báo quá giờ trước đó), xử lý %d đơn mới.",
                    actualScannedCount, skippedAlreadyWarnedCount, affectedIds.size())
                : String.format("Đã quét %d đơn đang lưu trú, xử lý %d đơn quá giờ Check-out.",
                    actualScannedCount, affectedIds.size());

        return AutomationSweepResultDTO.builder()
                .jobType("BOOKING_CHECKOUT_EXPIRED")
                .executedAt(now)
                .scannedCount(actualScannedCount)
                .affectedCount(affectedIds.size())
                .affectedIds(affectedIds)
                .summaries(summaries)
                .message(summaryMsg)
                .build();
    }

    /**
     * Sweep #3: Auto-cancel PENDING online bookings without deposit past unpaidHoldMinutes.
     */
    @Transactional(rollbackFor = Throwable.class)
    public AutomationSweepResultDTO sweepUnpaidExpiredBookings(Long filterPropertyId) {
        LocalDateTime now = LocalDateTime.now();
        List<PropertyAutomationConfig> enabledConfigs = filterPropertyId != null
                ? configRepository.findByPropertyId(filterPropertyId)
                    .filter(c -> Boolean.TRUE.equals(c.getAutoCancelUnpaidEnabled()))
                    .map(List::of).orElse(List.of())
                : configRepository.findByAutoCancelUnpaidEnabledTrue();

        if (enabledConfigs.isEmpty()) {
            return emptyResult("BOOKING_UNPAID_EXPIRE", now,
                    "Không có cơ sở nào đang bật tự hủy đơn chưa thanh toán cọc.");
        }

        Map<Long, PropertyAutomationConfig> cfgByProp = enabledConfigs.stream()
                .collect(Collectors.toMap(PropertyAutomationConfig::getPropertyId, c -> c));
        Map<Long, Room> roomById = roomRepository.findByPropertyIdIn(cfgByProp.keySet()).stream()
                .collect(Collectors.toMap(Room::getId, r -> r, (a, b) -> a));

        List<Booking> candidates = bookingRepository.findByStatusIn(List.of("PENDING")).stream()
                .filter(b -> {
                    Long propId = resolveBookingPropertyId(b, roomById);
                    return propId != null && cfgByProp.containsKey(propId);
                })
                .filter(b -> b.getDepositPaid() == null || b.getDepositPaid().compareTo(BigDecimal.ZERO) <= 0)
                .collect(Collectors.toList());

        List<Long> affectedIds = new ArrayList<>();
        List<String> summaries = new ArrayList<>();

        for (Booking b : candidates) {
            if (b.getCreatedAt() == null) continue;
            Long propId = resolveBookingPropertyId(b, roomById);
            if (b.getPropertyId() == null) b.setPropertyId(propId);
            PropertyAutomationConfig cfg = cfgByProp.get(propId);
            int holdMin = cfg.getUnpaidHoldMinutes() != null ? cfg.getUnpaidHoldMinutes() : 30;
            if (!now.isBefore(b.getCreatedAt().plusMinutes(holdMin))) {
                String prevBookingStatus = b.getStatus();
                b.setStatus("CANCELLED");
                b.setAutoProcessedByJob(true);
                String reason = String.format("[AUTO-JOB UNPAID] Tự hủy do quá %d phút chưa thanh toán cọc & trả phòng về trống.", holdMin);
                b.setCancellationReason(reason);
                b.setNotes(appendNote(b.getNotes(), reason));
                b.setUpdatedByUser("SYSTEM AUTO-JOB");
                bookingRepository.save(b);

                String[] roomTransition = releaseAndClearRoomIfNoOtherActiveBooking(b.getRoomId(), b.getId());

                roomAuditLogService.recordSystemJobEvent(
                        propId, b.getRoomId(), b.getRoomNumber(), b.getId(),
                        "AUTO_CANCEL_UNPAID",
                        roomTransition[0], roomTransition[1],
                        prevBookingStatus, "CANCELLED",
                        b.getCustomerName(),
                        reason
                );

                notificationPublisher.notifyPropertyTeamAfterCommit(
                        propId,
                        b.getAgentId(),
                        Arrays.asList(cfg.getUpdatedBy(), b.getCreatedByUser()),
                        "AUTO_CANCEL_UNPAID",
                        "⏳ Hủy giữ chỗ quá hạn cọc · Phòng #" + b.getRoomNumber(),
                        String.format("Đơn #BK-%d (Khách %s) quá %d phút chưa thanh toán cọc. Hệ thống đã tự hủy và giải phóng Phòng #%s.",
                                b.getId(), b.getCustomerName(), holdMin, b.getRoomNumber()),
                        "/smartstay/agent?module=rooms",
                        "fas fa-hourglass-end text-danger",
                        "bg-danger bg-opacity-20"
                );

                affectedIds.add(b.getId());
                summaries.add("Booking #" + b.getId() + " -> CANCELLED (Quá hạn cọc " + holdMin + "p) & Phòng AVAILABLE");
            }
        }

        return AutomationSweepResultDTO.builder()
                .jobType("BOOKING_UNPAID_EXPIRE")
                .executedAt(now)
                .scannedCount(candidates.size())
                .affectedCount(affectedIds.size())
                .affectedIds(affectedIds)
                .summaries(summaries)
                .message(String.format("Đã quét %d đơn chưa cọc, tự hủy %d đơn hết hạn giữ chỗ.", candidates.size(), affectedIds.size()))
                .build();
    }

    /**
     * Sweep #4: Expire ACTIVE promotion vouchers whose validUntil date is in the past.
     */
    @Transactional(rollbackFor = Throwable.class)
    public AutomationSweepResultDTO sweepExpiredVouchers() {
        LocalDateTime now = LocalDateTime.now();
        LocalDate today = LocalDate.now();
        List<PromotionVoucher> activeVouchers = voucherRepository.findByStatusIgnoreCase("ACTIVE");

        List<Long> affectedIds = new ArrayList<>();
        List<String> summaries = new ArrayList<>();

        for (PromotionVoucher v : activeVouchers) {
            if (v.getValidUntil() == null || v.getValidUntil().isBlank()) continue;
            try {
                LocalDate expiry = LocalDate.parse(v.getValidUntil().trim().substring(0, 10));
                if (expiry.isBefore(today)) {
                    v.setStatus("EXPIRED");
                    voucherRepository.save(v);
                    affectedIds.add(v.getId());
                    summaries.add("Voucher " + v.getCode() + " -> EXPIRED");
                }
            } catch (Exception ignored) {
                // Ignore unparseable custom date strings
            }
        }

        return AutomationSweepResultDTO.builder()
                .jobType("VOUCHER_EXPIRE_SWEEP")
                .executedAt(now)
                .scannedCount(activeVouchers.size())
                .affectedCount(affectedIds.size())
                .affectedIds(affectedIds)
                .summaries(summaries)
                .message(String.format("Đã kiểm tra %d mã khuyến mãi, chuyển %d mã hết hạn sang EXPIRED.", activeVouchers.size(), affectedIds.size()))
                .build();
    }

    public List<Booking> getAutoProcessedHistory(Long propertyId) {
        return bookingRepository.findByPropertyId(propertyId).stream()
                .filter(b -> Boolean.TRUE.equals(b.getAutoProcessedByJob()))
                .sorted(Comparator.comparing(Booking::getId).reversed())
                .limit(50)
                .collect(Collectors.toList());
    }

    // =========================================================================
    // HELPERS
    // =========================================================================

    private Long resolveBookingPropertyId(Booking b, Map<Long, Room> roomById) {
        if (b.getPropertyId() != null) return b.getPropertyId();
        if (b.getRoomId() != null && roomById != null) {
            Room r = roomById.get(b.getRoomId());
            if (r != null && r.getPropertyId() != null) {
                return r.getPropertyId();
            }
        }
        return null;
    }

    private String[] releaseAndClearRoomIfNoOtherActiveBooking(Long roomId, Long cancelledBookingId) {
        if (roomId == null) return new String[]{null, null};
        Room room = roomRepository.findById(roomId).orElse(null);
        if (room == null) return new String[]{null, null};

        String prevStatus = room.getStatus();
        boolean hasOtherActive = bookingRepository.findByRoomId(roomId).stream()
                .anyMatch(other -> !other.getId().equals(cancelledBookingId)
                        && other.getStatus() != null
                        && !"CANCELLED".equalsIgnoreCase(other.getStatus())
                        && !"CHECKED_OUT".equalsIgnoreCase(other.getStatus()));
        if (!hasOtherActive && ("BOOKED".equalsIgnoreCase(prevStatus) || "OCCUPIED".equalsIgnoreCase(prevStatus))) {
            room.setStatus("AVAILABLE");
            roomRepository.save(room);
            return new String[]{prevStatus, "AVAILABLE"};
        }
        return new String[]{prevStatus, prevStatus};
    }

    private LocalDateTime resolveExpectedCheckIn(Booking b, PropertyAutomationConfig cfg) {
        if (b.getCheckInDate() != null) {
            String t = isValidTime(b.getCheckInTime()) ? b.getCheckInTime().trim() : cfg.getDefaultCheckInTime();
            return LocalDateTime.of(b.getCheckInDate(), LocalTime.parse(t, TIME_FMT));
        }
        return b.getExpectedCheckInAt();
    }

    private LocalDateTime resolveExpectedCheckOut(Booking b, PropertyAutomationConfig cfg) {
        LocalDate coDate = b.getCheckOutDate() != null
                ? b.getCheckOutDate()
                : (b.getCheckInDate() != null ? b.getCheckInDate().plusDays(1) : null);
        if (coDate != null) {
            String t = isValidTime(b.getCheckOutTime()) ? b.getCheckOutTime().trim() : cfg.getDefaultCheckOutTime();
            return LocalDateTime.of(coDate, LocalTime.parse(t, TIME_FMT));
        }
        return b.getExpectedCheckOutAt();
    }

    private void validateTime(String time, String label) {
        if (!isValidTime(time)) {
            throw new IllegalArgumentException(label + " không đúng định dạng HH:mm (VD: 14:00, 12:00).");
        }
    }

    private boolean isValidTime(String time) {
        return time != null && HH_MM_PATTERN.matcher(time.trim()).matches();
    }

    private String appendNote(String existing, String addition) {
        if (existing == null || existing.isBlank()) return addition;
        return existing + " | " + addition;
    }

    private String stripOverstayMarker(String notes) {
        if (notes == null) return null;
        String[] parts = notes.split("\\s*\\|\\s*");
        List<String> kept = new ArrayList<>();
        for (String p : parts) {
            if (!p.contains(OVERSTAY_MARKER)) {
                kept.add(p);
            }
        }
        return String.join(" | ", kept);
    }

    /**
     * Sweep #5: OTA Boost Maintenance (called every 10 mins by job-service when ON):
     * 1. Auto-expire PREPAID_PACKAGE listings whose boostExpiresAt < NOW() -> reset to NORMAL & mark order EXPIRED.
     * 2. Decay rolling boostImpressionsCount gently once per 24h so Fair Rotation stays fresh.
     */
    @Transactional(rollbackFor = Throwable.class)
    public AutomationSweepResultDTO sweepOtaBoostPackages() {
        LocalDateTime now = LocalDateTime.now();
        List<MarketplaceListing> boostedListings = marketplaceListingRepository.findAll().stream()
                .filter(l -> Boolean.TRUE.equals(l.getIsFeaturedBoosted()))
                .collect(Collectors.toList());

        List<Long> affectedIds = new ArrayList<>();
        List<String> summaries = new ArrayList<>();
        int expiredCount = 0;
        int decayedCount = 0;

        for (MarketplaceListing listing : boostedListings) {
            boolean isPrepaid = "PREPAID_PACKAGE".equalsIgnoreCase(listing.getBoostMode());
            if (isPrepaid && listing.getBoostExpiresAt() != null && listing.getBoostExpiresAt().isBefore(now)) {
                String oldPkg = listing.getBoostPackageCode() != null ? listing.getBoostPackageCode() : "PREPAID";
                listing.setIsFeaturedBoosted(false);
                listing.setBoostMode("NONE");
                listing.setBoostExtraCommissionPercent(0);
                listing.setBoostPackageCode(null);
                listing.setBoostExpiresAt(null);
                listing.setRankBadge("Tiêu chuẩn");
                marketplaceListingRepository.save(listing);

                // Mark matching boost orders EXPIRED
                List<OtaBoostOrder> orders = otaBoostOrderRepository.findByListingIdOrderByCreatedAtDesc(listing.getId());
                for (OtaBoostOrder o : orders) {
                    if ("ACTIVE".equalsIgnoreCase(o.getStatus())) {
                        o.setStatus("EXPIRED");
                        otaBoostOrderRepository.save(o);
                    }
                }

                roomAuditLogService.recordManualEvent(
                        listing.getPropertyId() != null ? listing.getPropertyId() : 1L,
                        null, null, null,
                        "MARKETPLACE_BOOST_EXPIRED", null, null, null, "EXPIRED", null,
                        "Tự động tắt gói Đẩy Top cố định (" + oldPkg + ") đã hết hạn cho tin: "
                                + (listing.getTitle() != null ? listing.getTitle() : listing.getRoomTypeName())
                );
                affectedIds.add(listing.getId());
                summaries.add("Listing #" + listing.getId() + " (" + oldPkg + ") -> EXPIRED");
                expiredCount++;
            } else {
                // Gentle 24h impression pacing decay so Fair Rotation never gets stuck
                int imp = listing.getBoostImpressionsCount() != null ? listing.getBoostImpressionsCount() : 0;
                if (imp > 0 && (listing.getBoostLastRotatedAt() == null
                        || listing.getBoostLastRotatedAt().isBefore(now.minusHours(24)))) {
                    listing.setBoostImpressionsCount((int) Math.floor(imp * 0.85));
                    listing.setBoostLastRotatedAt(now);
                    marketplaceListingRepository.save(listing);
                    decayedCount++;
                }
            }
        }

        return AutomationSweepResultDTO.builder()
                .jobType("OTA_BOOST_SWEEP")
                .executedAt(now)
                .scannedCount(boostedListings.size())
                .affectedCount(expiredCount)
                .affectedIds(affectedIds)
                .summaries(summaries)
                .message(String.format("Đã quét %d tin Đẩy Top: tắt %d gói hết hạn, cập nhật pacing xoay vòng cho %d tin.",
                        boostedListings.size(), expiredCount, decayedCount))
                .build();
    }

    private AutomationSweepResultDTO emptyResult(String jobType, LocalDateTime now, String message) {
        return AutomationSweepResultDTO.builder()
                .jobType(jobType)
                .executedAt(now)
                .scannedCount(0)
                .affectedCount(0)
                .message(message)
                .build();
    }
}
