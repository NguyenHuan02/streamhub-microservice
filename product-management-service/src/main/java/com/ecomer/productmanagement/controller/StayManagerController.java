package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.dto.PropertyPortalBundleDTO;
import com.ecomer.productmanagement.entity.*;
import com.ecomer.productmanagement.service.StayManagerService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.util.*;

/**
 * Stay Manager Controller.
 * Authorization is 100% DB-driven (api_endpoint_permissions + agent_role_configs / platform_role_configs),
 * enforced dynamically in real-time by API Gateway and RbacAuthorizationFilter.
 * Zero hardcoded @PreAuthorize role annotations.
 */
@RestController
@RequestMapping("/stay-manager")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class StayManagerController {

    private final StayManagerService stayManagerService;
    private final com.ecomer.productmanagement.service.HomeFeedRankingService homeFeedRankingService;
    private final org.springframework.jdbc.core.JdbcTemplate jdbcTemplate;
    private final com.ecomer.productmanagement.security.PropertyOwnershipGuard ownershipGuard;
    private final com.ecomer.productmanagement.service.InvoiceReceiptArchiveService invoiceReceiptArchiveService;

    @GetMapping("/public/tax-policy")
    public ResponseEntity<Map<String, Object>> getPublicTaxPolicy() {
        double vatTaxRate = 8.0;
        String currency = "VND";
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT vat_tax_rate, currency FROM platform_system_settings WHERE status_flag = 1 ORDER BY id DESC LIMIT 1"
            );
            if (!rows.isEmpty()) {
                Object rateObj = rows.get(0).get("vat_tax_rate");
                if (rateObj instanceof Number n) {
                    vatTaxRate = n.doubleValue();
                } else if (rateObj != null) {
                    vatTaxRate = Double.parseDouble(rateObj.toString());
                }
                Object curObj = rows.get(0).get("currency");
                if (curObj != null && !curObj.toString().isBlank()) {
                    currency = curObj.toString();
                }
            }
        } catch (Exception ignored) {
        }
        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("vatTaxRate", vatTaxRate);
        resp.put("currency", currency);
        resp.put("source", "PLATFORM_ADMIN");
        return ResponseEntity.ok(resp);
    }

    // ==========================================
    // 0A. CURATED STOREFRONT HOME FEED (SMARTRANK v2.0 — ANTI-SPAM CURATION)
    // ==========================================
    @GetMapping("/home-feed")
    public ResponseEntity<com.ecomer.productmanagement.dto.HomeFeedResponseDTO> getCuratedHomeFeed(
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkIn,
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkOut,
            @RequestParam(required = false) Integer guests,
            @RequestParam(required = false) String preferredCity,
            @RequestParam(required = false) String wishlistIds) {
        return ResponseEntity.ok(homeFeedRankingService.buildCuratedHomeFeed(
                checkIn, checkOut, guests, preferredCity, wishlistIds));
    }

    /**
     * Public SmartSeason v1.0 endpoint — real-time 4-season destination recommendation algorithm.
     * Supports ?season=SPRING|SUMMER|AUTUMN|WINTER and optional ?month=1..12 (defaults to live calendar month).
     */
    @GetMapping("/public/seasonal-spotlight")
    public ResponseEntity<com.ecomer.productmanagement.dto.HomeFeedResponseDTO.SeasonalSpotlightPayload> getSeasonalSpotlight(
            @RequestParam(required = false) String season,
            @RequestParam(required = false) Integer month,
            @RequestParam(required = false, defaultValue = "4") Integer limit) {
        return ResponseEntity.ok(homeFeedRankingService.buildSeasonalSpotlightOnly(
                season, month, limit != null ? limit : 4));
    }

    // ==========================================
    // 0. STOREFRONT AVAILABILITY SEARCH & ROOM-TYPE BOOKING
    // ==========================================
    @GetMapping("/availability/search")
    public ResponseEntity<com.ecomer.productmanagement.dto.AvailabilitySearchResponseDTO> searchAvailability(
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkIn,
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkOut,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) String propertyType,
            @RequestParam(required = false) Integer guests,
            @RequestParam(required = false) java.math.BigDecimal minPrice,
            @RequestParam(required = false) java.math.BigDecimal maxPrice,
            @RequestParam(required = false) String keyword) {
        return ResponseEntity.ok(stayManagerService.searchAvailableRoomTypes(
                checkIn, checkOut, city, propertyId, propertyType, guests, minPrice, maxPrice, keyword));
    }

    @GetMapping("/availability/check")
    public ResponseEntity<Map<String, Object>> checkRoomTypeAvailability(
            @RequestParam(required = false) Long listingId,
            @RequestParam(required = false) Long roomTypeId,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkIn,
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkOut) {
        return ResponseEntity.ok(stayManagerService.checkRoomTypeAvailability(
                listingId, roomTypeId, propertyId, checkIn, checkOut));
    }

    @PostMapping("/bookings/by-room-type")
    public ResponseEntity<Booking> createBookingByRoomType(
            @RequestBody com.ecomer.productmanagement.dto.RoomTypeBookingRequestDTO bookingRequest,
            HttpServletRequest request) {
        String username = resolveCurrentUsername(request);
        return ResponseEntity.ok(stayManagerService.createBookingByRoomType(bookingRequest, username));
    }

    // ==========================================
    // 1. ROOM TYPES
    // ==========================================
    @GetMapping("/room-types")
    public ResponseEntity<List<RoomType>> getRoomTypes(@RequestParam Long propertyId) {
        return ResponseEntity.ok(stayManagerService.getRoomTypesByPropertyId(propertyId));
    }

    @PostMapping("/room-types")
    public ResponseEntity<RoomType> createRoomType(@RequestBody RoomType roomType, HttpServletRequest request) {
        if (roomType != null) {
            ownershipGuard.requirePropertyOwnership(request, roomType.getPropertyId());
        }
        return ResponseEntity.ok(stayManagerService.createRoomType(roomType));
    }

    @PutMapping("/room-types/{id}")
    public ResponseEntity<RoomType> updateRoomType(@PathVariable Long id, @RequestBody RoomType roomType, HttpServletRequest request) {
        ownershipGuard.requireRoomTypeOwnership(request, id);
        return ResponseEntity.ok(stayManagerService.updateRoomType(id, roomType));
    }

    @DeleteMapping("/room-types/{id}")
    public ResponseEntity<Map<String, String>> deleteRoomType(@PathVariable Long id, HttpServletRequest request) {
        ownershipGuard.requireRoomTypeOwnership(request, id);
        stayManagerService.deleteRoomType(id);
        return ResponseEntity.ok(Map.of("message", "Deleted room type successfully with ID: " + id));
    }

    // ==========================================
    // 2. PORTAL BUNDLE (DYNAMICALLY FILTERED BY LIVE DB PERMISSIONS)
    // ==========================================
    @GetMapping("/portal-bundle")
    public ResponseEntity<PropertyPortalBundleDTO> getPortalBundle(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId,
            HttpServletRequest request) {
        ownershipGuard.requireAgentScope(request, agentId);
        ownershipGuard.requirePropertyOwnership(request, propertyId);
        PropertyPortalBundleDTO raw = stayManagerService.getPropertyPortalBundle(propertyId, agentId);
        return ResponseEntity.ok(filterBundleByLivePermissions(raw, request));
    }

    private PropertyPortalBundleDTO filterBundleByLivePermissions(PropertyPortalBundleDTO raw, HttpServletRequest request) {
        String actionsCsv = (String) request.getAttribute("LIVE_ALLOWED_ACTIONS");
        if (!StringUtils.hasText(actionsCsv)) {
            actionsCsv = request.getHeader("X-Allowed-Actions");
        }
        if ("*".equals(actionsCsv)) {
            return raw;
        }
        Set<String> actions = StringUtils.hasText(actionsCsv)
                ? new HashSet<>(Arrays.asList(actionsCsv.split(",")))
                : Collections.emptySet();

        return PropertyPortalBundleDTO.builder()
                // Public resources
                .properties(raw.getProperties())
                .marketplaceListings(raw.getMarketplaceListings())
                .amenities(raw.getAmenities())
                // Permission-gated resources (prevent leaking data from disabled modules)
                .roomTypes(hasAny(actions, "ROOM_TYPE_VIEW", "ROOM_VIEW", "ROOM_FULL") ? raw.getRoomTypes() : Collections.emptyList())
                .rooms(hasAny(actions, "ROOM_VIEW", "ROOM_FULL") ? raw.getRooms() : Collections.emptyList())
                .customers(hasAny(actions, "CUSTOMER_VIEW", "USER_VIEW", "USER_FULL") ? raw.getCustomers() : Collections.emptyList())
                .bookings(hasAny(actions, "BOOKING_VIEW", "BOOKING_FULL") ? raw.getBookings() : Collections.emptyList())
                .invoices(hasAny(actions, "BOOKING_VIEW", "BOOKING_FULL", "FINANCE_VIEW", "PAYMENT_FULL") ? raw.getInvoices() : Collections.emptyList())
                .services(hasAny(actions, "SERVICE_VIEW") ? raw.getServices() : Collections.emptyList())
                .serviceOrders(hasAny(actions, "SERVICE_VIEW") ? raw.getServiceOrders() : Collections.emptyList())
                .leases(hasAny(actions, "LEASE_VIEW") ? raw.getLeases() : Collections.emptyList())
                .maintenanceTickets(hasAny(actions, "HOUSEKEEPING_VIEW") ? raw.getMaintenanceTickets() : Collections.emptyList())
                .housekeepingTasks(hasAny(actions, "HOUSEKEEPING_VIEW") ? raw.getHousekeepingTasks() : Collections.emptyList())
                .vouchers(hasAny(actions, "PRICING_VIEW") ? raw.getVouchers() : Collections.emptyList())
                .pricingRules(hasAny(actions, "PRICING_VIEW") ? raw.getPricingRules() : Collections.emptyList())
                .transactions(hasAny(actions, "FINANCE_VIEW", "PAYMENT_FULL") ? raw.getTransactions() : Collections.emptyList())
                .build();
    }

    private boolean hasAny(Set<String> granted, String... candidates) {
        if (granted.contains("*")) return true;
        for (String c : candidates) {
            if (granted.contains(c)) return true;
        }
        return false;
    }

    // ==========================================
    // 3. PROPERTIES & ROOMS
    // ==========================================
    @GetMapping("/properties")
    public ResponseEntity<List<Property>> getProperties() {
        return ResponseEntity.ok(stayManagerService.getAllProperties());
    }

    @GetMapping("/properties/{id}")
    public ResponseEntity<Property> getPropertyById(@PathVariable Long id) {
        return ResponseEntity.ok(stayManagerService.getPropertyById(id));
    }

    @GetMapping("/properties/{id}/showcase")
    public ResponseEntity<?> getPropertyShowcase(
            @PathVariable Long id,
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkIn,
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate checkOut,
            @RequestParam(required = false) Integer guests) {
        try {
            return ResponseEntity.ok(homeFeedRankingService.buildPropertyShowcase(id, checkIn, checkOut, guests));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.status(org.springframework.http.HttpStatus.NOT_FOUND)
                    .body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/properties")
    public ResponseEntity<Property> createProperty(@RequestBody Property property) {
        return ResponseEntity.ok(stayManagerService.createProperty(property));
    }

    @PutMapping("/properties/{id}")
    public ResponseEntity<Property> updateProperty(@PathVariable Long id, @RequestBody Property property, HttpServletRequest request) {
        ownershipGuard.requirePropertyOwnership(request, id);
        return ResponseEntity.ok(stayManagerService.updateProperty(id, property));
    }

    @GetMapping("/rooms")
    public ResponseEntity<List<Room>> getRooms(@RequestParam(required = false) Long propertyId) {
        if (propertyId != null) {
            return ResponseEntity.ok(stayManagerService.getRoomsByProperty(propertyId));
        }
        return ResponseEntity.ok(stayManagerService.getAllRooms());
    }

    @GetMapping("/rooms/{roomId}")
    public ResponseEntity<Room> getRoomById(@PathVariable Long roomId) {
        return ResponseEntity.ok(stayManagerService.getRoomById(roomId));
    }

    @PostMapping("/rooms")
    public ResponseEntity<Room> createRoom(@RequestBody Room room, HttpServletRequest request) {
        if (room != null) {
            ownershipGuard.requirePropertyOwnership(request, room.getPropertyId());
        }
        return ResponseEntity.ok(stayManagerService.createRoom(room));
    }

    @PutMapping("/rooms/{roomId}")
    public ResponseEntity<Room> updateRoom(@PathVariable Long roomId, @RequestBody Room room, HttpServletRequest request) {
        ownershipGuard.requireRoomOwnership(request, roomId);
        return ResponseEntity.ok(stayManagerService.updateRoom(roomId, room));
    }

    @DeleteMapping("/rooms/{roomId}")
    public ResponseEntity<Map<String, String>> deleteRoom(@PathVariable Long roomId, HttpServletRequest request) {
        ownershipGuard.requireRoomOwnership(request, roomId);
        stayManagerService.deleteRoom(roomId);
        return ResponseEntity.ok(Map.of("message", "Deleted room successfully with ID: " + roomId));
    }

    @PutMapping("/rooms/{roomId}/status")
    public ResponseEntity<Room> updateRoomStatus(@PathVariable Long roomId, @RequestBody Map<String, String> body, HttpServletRequest request) {
        ownershipGuard.requireRoomOwnership(request, roomId);
        String newStatus = body.get("status");
        return ResponseEntity.ok(stayManagerService.updateRoomStatus(roomId, newStatus));
    }

    // ==========================================
    // 4. CUSTOMERS CRM & POLICE REPORT
    // ==========================================
    @GetMapping("/customers")
    public ResponseEntity<List<Customer>> getCustomers(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllCustomers(propertyId, agentId));
    }

    @GetMapping("/customers/{id}")
    public ResponseEntity<Customer> getCustomerById(@PathVariable Long id) {
        return ResponseEntity.ok(stayManagerService.getCustomerById(id));
    }

    @PostMapping("/customers")
    public ResponseEntity<Customer> createCustomer(@RequestBody Customer customer) {
        return ResponseEntity.ok(stayManagerService.createCustomer(customer));
    }

    @PutMapping("/customers/{id}")
    public ResponseEntity<Customer> updateCustomer(@PathVariable Long id, @RequestBody Customer customer) {
        return ResponseEntity.ok(stayManagerService.updateCustomer(id, customer));
    }

    @PutMapping("/customers/{id}/toggle-police")
    public ResponseEntity<Customer> toggleCustomerPoliceReport(@PathVariable Long id) {
        return ResponseEntity.ok(stayManagerService.toggleCustomerPoliceReport(id));
    }

    // ==========================================
    // 5. BOOKINGS & CHECK-IN
    // ==========================================
    @GetMapping("/bookings")
    public ResponseEntity<List<Booking>> getBookings(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String dateField) {
        return ResponseEntity.ok(stayManagerService.getAllBookings(propertyId, agentId, dateFrom, dateTo, dateField));
    }

    @GetMapping("/bookings/my")
    public ResponseEntity<List<Booking>> getMyBookings(
            @RequestParam(required = false) String phone,
            HttpServletRequest request) {
        String username = resolveCurrentUsername(request);
        return ResponseEntity.ok(stayManagerService.getMyBookings(username, phone));
    }

    @GetMapping("/bookings/vip-monthly-usage")
    public ResponseEntity<Map<String, Object>> getMyMonthlyVipUsage(HttpServletRequest request) {
        String username = resolveCurrentUsername(request);
        return ResponseEntity.ok(stayManagerService.getMonthlyVipDiscountUsage(username));
    }

    @PutMapping("/bookings/{id}/cancel-my")
    public ResponseEntity<Booking> cancelMyBooking(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body,
            HttpServletRequest request) {
        String username = resolveCurrentUsername(request);
        String phone = body != null ? body.get("phone") : null;
        String reason = body != null ? body.get("reason") : null;
        return ResponseEntity.ok(stayManagerService.cancelMyBooking(id, username, phone, reason));
    }

    @GetMapping("/bookings/{id}")
    public ResponseEntity<Booking> getBookingById(@PathVariable Long id, HttpServletRequest request) {
        ownershipGuard.requireBookingAccess(request, id);
        return ResponseEntity.ok(stayManagerService.getBookingById(id));
    }

    @PostMapping("/bookings")
    public ResponseEntity<Booking> createBooking(@RequestBody Booking booking, HttpServletRequest request) {
        if (booking.getCreatedByUser() == null || booking.getCreatedByUser().isBlank()) {
            String username = resolveCurrentUsername(request);
            if (StringUtils.hasText(username)) {
                booking.setCreatedByUser(username);
            }
        }
        return ResponseEntity.ok(stayManagerService.createBooking(booking));
    }

    private String resolveCurrentUsername(HttpServletRequest request) {
        String headerUser = request.getHeader("X-Username");
        if (StringUtils.hasText(headerUser)) return headerUser.trim();
        Object directUser = request.getAttribute("DIRECT_USERNAME");
        if (directUser instanceof String s && StringUtils.hasText(s)) return s.trim();
        var auth = org.springframework.security.core.context.SecurityContextHolder.getContext().getAuthentication();
        return (auth != null && auth.isAuthenticated()) ? auth.getName() : null;
    }

    @PutMapping("/bookings/{id}")
    public ResponseEntity<Booking> updateBooking(@PathVariable Long id, @RequestBody Booking booking) {
        return ResponseEntity.ok(stayManagerService.updateBooking(id, booking));
    }

    @PutMapping("/bookings/{id}/status")
    public ResponseEntity<Booking> updateBookingStatus(@PathVariable Long id, @RequestBody Map<String, String> statusMap) {
        String status = statusMap.get("status");
        return ResponseEntity.ok(stayManagerService.updateBookingStatus(id, status));
    }

    @DeleteMapping("/bookings/{id}")
    public ResponseEntity<Map<String, String>> deleteBooking(@PathVariable Long id) {
        stayManagerService.deleteBooking(id);
        return ResponseEntity.ok(Map.of("message", "Booking deleted successfully", "id", id.toString()));
    }

    // ==========================================
    // 6. MINIBAR & SERVICES CATALOG (CRUD)
    // ==========================================
    @GetMapping("/services")
    public ResponseEntity<List<ServiceItem>> getServiceItems(
            @RequestParam(required = false) Long agentId,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) String propertyName) {
        return ResponseEntity.ok(stayManagerService.getAllServiceItems(agentId, propertyId, propertyName));
    }

    @GetMapping("/services/{id}")
    public ResponseEntity<ServiceItem> getServiceItemById(@PathVariable Long id) {
        return ResponseEntity.ok(stayManagerService.getServiceItemById(id));
    }

    @PostMapping("/services")
    public ResponseEntity<ServiceItem> createServiceItem(@RequestBody ServiceItem item) {
        return ResponseEntity.ok(stayManagerService.createServiceItem(item));
    }

    @PutMapping("/services/{id}")
    public ResponseEntity<ServiceItem> updateServiceItem(@PathVariable Long id, @RequestBody ServiceItem item) {
        return ResponseEntity.ok(stayManagerService.updateServiceItem(id, item));
    }

    @DeleteMapping("/services/{id}")
    public ResponseEntity<Map<String, String>> deleteServiceItem(@PathVariable Long id) {
        stayManagerService.deleteServiceItem(id);
        return ResponseEntity.ok(Map.of("message", "Deleted service item successfully with ID: " + id));
    }

    // ==========================================
    // 7. SERVICE ORDERS
    // ==========================================
    @GetMapping("/service-orders")
    public ResponseEntity<List<ServiceOrder>> getServiceOrders(
            @RequestParam(required = false) String roomNumber,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        if (roomNumber != null && !roomNumber.isBlank()) {
            return ResponseEntity.ok(stayManagerService.getServiceOrdersByRoom(roomNumber));
        }
        return ResponseEntity.ok(stayManagerService.getAllServiceOrders(propertyId, agentId));
    }

    @PostMapping("/service-orders")
    public ResponseEntity<ServiceOrder> createServiceOrder(@RequestBody ServiceOrder order) {
        return ResponseEntity.ok(stayManagerService.createServiceOrder(order));
    }

    @PostMapping("/service-orders/batch")
    public ResponseEntity<List<ServiceOrder>> createBatchServiceOrders(@RequestBody List<ServiceOrder> orders) {
        return ResponseEntity.ok(stayManagerService.createBatchServiceOrders(orders));
    }

    @PutMapping("/service-orders/{id}/status")
    public ResponseEntity<ServiceOrder> updateServiceOrderStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String status = body.get("status");
        return ResponseEntity.ok(stayManagerService.updateServiceOrderStatus(id, status));
    }

    // ==========================================
    // 8. MARKETPLACE LISTINGS & OTA PRICING
    // ==========================================
    @GetMapping("/marketplace-listings")
    public ResponseEntity<List<MarketplaceListing>> getMarketplaceListings(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false, defaultValue = "false") boolean includeSuspended) {
        return ResponseEntity.ok(stayManagerService.getAllMarketplaceListings(propertyId, includeSuspended));
    }

    @PostMapping("/marketplace-listings")
    public ResponseEntity<MarketplaceListing> createMarketplaceListing(@RequestBody MarketplaceListing listing) {
        return ResponseEntity.ok(stayManagerService.createMarketplaceListing(listing));
    }

    @PutMapping("/marketplace-listings/{id}")
    public ResponseEntity<MarketplaceListing> updateMarketplaceListing(@PathVariable Long id, @RequestBody MarketplaceListing details) {
        return ResponseEntity.ok(stayManagerService.updateMarketplaceListing(id, details));
    }

    @DeleteMapping("/marketplace-listings/{id}")
    public ResponseEntity<Map<String, String>> deleteMarketplaceListing(@PathVariable Long id) {
        stayManagerService.deleteMarketplaceListing(id);
        return ResponseEntity.ok(Map.of("message", "Deleted marketplace listing successfully with ID: " + id));
    }

    @PutMapping("/marketplace-listings/{id}/toggle-online")
    public ResponseEntity<MarketplaceListing> toggleListingOnline(@PathVariable Long id) {
        return ResponseEntity.ok(stayManagerService.toggleListingOnline(id));
    }

    @PutMapping("/marketplace-listings/{id}/boost")
    public ResponseEntity<MarketplaceListing> toggleListingBoost(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> body) {
        return ResponseEntity.ok(stayManagerService.configureListingBoost(id, body));
    }

    // ==========================================
    // 9. VOUCHERS & PRICING RULES
    // ==========================================
    @GetMapping("/vouchers")
    public ResponseEntity<List<PromotionVoucher>> getVouchers(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllVouchers(propertyId, agentId));
    }

    @PostMapping("/vouchers")
    public ResponseEntity<PromotionVoucher> createVoucher(@RequestBody PromotionVoucher voucher) {
        return ResponseEntity.ok(stayManagerService.createVoucher(voucher));
    }

    @PutMapping("/vouchers/{id}")
    public ResponseEntity<PromotionVoucher> updateVoucher(
            @PathVariable Long id,
            @RequestBody PromotionVoucher voucher) {
        return ResponseEntity.ok(stayManagerService.updateVoucher(id, voucher));
    }

    @DeleteMapping("/vouchers/{id}")
    public ResponseEntity<Map<String, String>> deleteVoucher(@PathVariable Long id) {
        stayManagerService.deleteVoucher(id);
        return ResponseEntity.ok(Map.of("message", "Deleted voucher successfully with ID: " + id));
    }

    @GetMapping("/pricing-rules")
    public ResponseEntity<List<DynamicPriceRule>> getPricingRules(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllPricingRules(propertyId, agentId));
    }

    @PutMapping("/pricing-rules/{id}")
    public ResponseEntity<DynamicPriceRule> updatePricingRule(@PathVariable Long id, @RequestBody DynamicPriceRule details) {
        return ResponseEntity.ok(stayManagerService.updatePricingRule(id, details));
    }

    // ==========================================
    // 10. FINANCIAL LEDGER & TRANSACTIONS
    // ==========================================
    @GetMapping("/transactions")
    public ResponseEntity<List<LedgerTransaction>> getTransactions(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo) {
        return ResponseEntity.ok(stayManagerService.getAllTransactions(propertyId, agentId, dateFrom, dateTo));
    }

    @PostMapping("/transactions")
    public ResponseEntity<LedgerTransaction> createTransaction(@RequestBody LedgerTransaction transaction) {
        return ResponseEntity.ok(stayManagerService.createTransaction(transaction));
    }

    @DeleteMapping("/transactions/{id}")
    public ResponseEntity<Map<String, String>> deleteTransaction(@PathVariable Long id) {
        stayManagerService.deleteTransaction(id);
        return ResponseEntity.ok(Map.of("message", "Deleted transaction successfully with ID: " + id));
    }

    // ==========================================
    // 11. LEASES & CONTRACTS
    // ==========================================
    @GetMapping("/leases")
    public ResponseEntity<List<LeaseContract>> getLeases(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllLeases(propertyId, agentId));
    }

    @PostMapping("/leases")
    public ResponseEntity<LeaseContract> createLease(@RequestBody LeaseContract lease) {
        return ResponseEntity.ok(stayManagerService.createLease(lease));
    }

    @PutMapping("/leases/{id}")
    public ResponseEntity<LeaseContract> updateLease(@PathVariable Long id, @RequestBody LeaseContract lease) {
        return ResponseEntity.ok(stayManagerService.updateLease(id, lease));
    }

    @PutMapping("/leases/{id}/status")
    public ResponseEntity<LeaseContract> updateLeaseStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(stayManagerService.updateLeaseStatus(id, body.get("status")));
    }

    @DeleteMapping("/leases/{id}")
    public ResponseEntity<Map<String, String>> deleteLease(@PathVariable Long id) {
        stayManagerService.deleteLease(id);
        return ResponseEntity.ok(Map.of("message", "Deleted lease contract successfully with ID: " + id));
    }

    // ==========================================
    // 12. HOUSEKEEPING & MAINTENANCE TICKETS
    // ==========================================
    @GetMapping("/housekeeping")
    public ResponseEntity<List<HousekeepingTask>> getHousekeepingTasks(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllHousekeepingTasks(propertyId, agentId));
    }

    @PostMapping("/housekeeping")
    public ResponseEntity<HousekeepingTask> createHousekeepingTask(@RequestBody HousekeepingTask task) {
        return ResponseEntity.ok(stayManagerService.createHousekeepingTask(task));
    }

    @PutMapping("/housekeeping/{id}/status")
    public ResponseEntity<HousekeepingTask> updateHousekeepingStatus(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(stayManagerService.updateHousekeepingTask(id, body));
    }

    @PutMapping("/housekeeping/{id}")
    public ResponseEntity<HousekeepingTask> updateHousekeepingTask(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(stayManagerService.updateHousekeepingTask(id, body));
    }

    @DeleteMapping("/housekeeping/{id}")
    public ResponseEntity<Map<String, String>> deleteHousekeepingTask(@PathVariable Long id) {
        stayManagerService.deleteHousekeepingTask(id);
        return ResponseEntity.ok(Map.of("message", "Deleted housekeeping task successfully with ID: " + id));
    }

    @GetMapping("/maintenance-tickets")
    public ResponseEntity<List<MaintenanceTicket>> getMaintenanceTickets(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllMaintenanceTickets(propertyId, agentId));
    }

    @PostMapping("/maintenance-tickets")
    public ResponseEntity<MaintenanceTicket> createMaintenanceTicket(@RequestBody MaintenanceTicket ticket) {
        return ResponseEntity.ok(stayManagerService.createMaintenanceTicket(ticket));
    }

    @PutMapping("/maintenance-tickets/{id}/status")
    public ResponseEntity<MaintenanceTicket> updateMaintenanceStatus(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(stayManagerService.updateMaintenanceTicket(id, body));
    }

    @PutMapping("/maintenance-tickets/{id}")
    public ResponseEntity<MaintenanceTicket> updateMaintenanceTicket(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(stayManagerService.updateMaintenanceTicket(id, body));
    }

    @DeleteMapping("/maintenance-tickets/{id}")
    public ResponseEntity<Map<String, String>> deleteMaintenanceTicket(@PathVariable Long id) {
        stayManagerService.deleteMaintenanceTicket(id);
        return ResponseEntity.ok(Map.of("message", "Deleted maintenance ticket successfully with ID: " + id));
    }

    // ==========================================
    // 13. INVOICES
    // ==========================================
    @GetMapping("/invoices")
    public ResponseEntity<List<Invoice>> getInvoices(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(stayManagerService.getAllInvoices(propertyId, agentId));
    }

    @PostMapping("/invoices")
    public ResponseEntity<Invoice> createInvoice(@RequestBody Invoice invoice) {
        return ResponseEntity.ok(stayManagerService.createInvoice(invoice));
    }

    @PostMapping("/invoices/archive-receipt")
    public ResponseEntity<Map<String, Object>> archiveInvoiceReceipt(
            @RequestBody Map<String, Object> body,
            HttpServletRequest request) {
        Long invoiceId = body != null && body.get("invoiceId") instanceof Number n ? n.longValue() : null;
        Long bookingId = body != null && body.get("bookingId") instanceof Number n ? n.longValue() : null;
        if (bookingId != null) {
            ownershipGuard.requireBookingAccess(request, bookingId);
        }
        String customerName = body != null && body.get("customerName") != null ? body.get("customerName").toString() : null;
        String receiptNumber = body != null && body.get("receiptNumber") != null ? body.get("receiptNumber").toString() : null;
        String htmlContent = body != null && body.get("htmlContent") != null ? body.get("htmlContent").toString() : null;
        return ResponseEntity.ok(invoiceReceiptArchiveService.archiveReceiptFromUi(
                invoiceId, bookingId, customerName, receiptNumber, htmlContent));
    }

    @GetMapping(value = "/invoices/{invoiceId}/receipt-file", produces = "text/html;charset=UTF-8")
    public ResponseEntity<String> getArchivedInvoiceReceiptFile(@PathVariable Long invoiceId) {
        var dl = invoiceReceiptArchiveService.loadArchivedReceiptForDownload(invoiceId);
        return ResponseEntity.ok()
                .header(org.springframework.http.HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=\"" + dl.fileName() + "\"")
                .header("X-Receipt-Filename", dl.fileName())
                .contentType(org.springframework.http.MediaType.parseMediaType("text/html;charset=UTF-8"))
                .body(dl.htmlContent());
    }

    // ==========================================
    // 14. AMENITIES (CUSTOM PER AGENT/PROPERTY)
    // ==========================================
    @GetMapping("/amenities")
    public ResponseEntity<List<Amenity>> getAmenities(@RequestParam(required = false) Long propertyId) {
        return ResponseEntity.ok(stayManagerService.getAmenities(propertyId));
    }

    @PostMapping("/amenities")
    public ResponseEntity<Amenity> createAmenity(@RequestBody Amenity amenity) {
        return ResponseEntity.ok(stayManagerService.createAmenity(amenity));
    }

    @PostMapping("/amenities/batch")
    public ResponseEntity<List<Amenity>> savePropertyAmenities(@RequestParam Long propertyId, @RequestBody List<Amenity> amenities) {
        return ResponseEntity.ok(stayManagerService.savePropertyAmenities(propertyId, amenities));
    }

    @DeleteMapping("/amenities/{id}")
    public ResponseEntity<Map<String, String>> deleteAmenity(@PathVariable Long id) {
        stayManagerService.deleteAmenity(id);
        return ResponseEntity.ok(Map.of("message", "Deleted amenity successfully with ID: " + id));
    }
}
