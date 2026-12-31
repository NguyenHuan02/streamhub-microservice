package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.*;
import com.ecomer.productmanagement.repository.*;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class PropertyReviewService {

    private final PropertyReviewRepository reviewRepo;
    private final PropertyRepository propertyRepo;
    private final BookingRepository bookingRepo;
    private final RoomRepository roomRepo;
    private final DirectNotificationDispatcher notificationDispatcher;
    private final RoomTypeRepository roomTypeRepo;
    private final MarketplaceListingRepository listingRepo;

    private static final Set<String> VALID_STATUSES = Set.of("PUBLISHED", "PENDING", "HIDDEN", "REPORTED", "REMOVED");

    @PostConstruct
    public void seedAndBackfillReviews() {
        try {
            if (reviewRepo.count() == 0) {
                List<Property> props = propertyRepo.findAll();
                Long p1Id = props.isEmpty() ? 1L : props.get(0).getId();
                String p1Name = props.isEmpty() ? "SmartStay Luxury Riverside" : props.get(0).getName();
                Long p2Id = props.size() > 1 ? props.get(1).getId() : p1Id;
                String p2Name = props.size() > 1 ? props.get(1).getName() : "SmartStay Boutique Central";

                reviewRepo.saveAll(List.of(
                        PropertyReview.builder()
                                .propertyId(p1Id).hotelName(p1Name).username("khach_hang_1").userName("Nguyễn Minh Anh")
                                .rating(5).comment("Phòng cực kỳ sạch sẽ, view đẹp, lễ tân hỗ trợ check-in nhanh và thân thiện. Chắc chắn sẽ quay lại!")
                                .status("PUBLISHED").hostReply("Cảm ơn chị Minh Anh đã tin tưởng lựa chọn SmartStay! Hẹn gặp lại chị trong kỳ nghỉ tới.")
                                .repliedBy("host").repliedAt(LocalDateTime.now().minusDays(1))
                                .createdAt(LocalDateTime.now().minusDays(2)).build(),
                        PropertyReview.builder()
                                .propertyId(p1Id).hotelName(p1Name).username("khach_hang_2").userName("Trần Quốc Bảo")
                                .rating(4).comment("Vị trí trung tâm thuận tiện di chuyển, wifi mạnh, điều hòa êm. Bãi đỗ xe hơi nhỏ vào cuối tuần.")
                                .status("PUBLISHED").createdAt(LocalDateTime.now().minusDays(4)).build(),
                        PropertyReview.builder()
                                .propertyId(p2Id).hotelName(p2Name).username("khach_hang_3").userName("Lê Thảo Vy")
                                .rating(5).comment("Không gian yên tĩnh, thiết kế hiện đại đúng như hình đăng. Giá hợp lý khi áp mã khuyến mãi.")
                                .status("PENDING").createdAt(LocalDateTime.now().minusHours(6)).build(),
                        PropertyReview.builder()
                                .propertyId(p2Id).hotelName(p2Name).username("khach_hang_4").userName("Phạm Đức Huy")
                                .rating(2).comment("Nhận phòng hơi chậm so với giờ dự kiến do dọn phòng chưa kịp, mong cơ sở cải thiện quy trình.")
                                .status("REPORTED").createdAt(LocalDateTime.now().minusDays(1)).build()
                ));
                log.info("[REVIEWS] Seeded initial platform reviews into PostgreSQL.");
            }

            // Backfill roomTypeName / roomNumber on existing reviews missing room attribution
            List<PropertyReview> all = reviewRepo.findAll();
            List<Room> allRooms = roomRepo.findAll();
            Map<Long, List<Room>> roomsByProp = allRooms.stream()
                    .filter(r -> r.getPropertyId() != null)
                    .collect(Collectors.groupingBy(Room::getPropertyId));
            Map<Long, RoomType> rtMap = roomTypeRepo.findAll().stream()
                    .collect(Collectors.toMap(RoomType::getId, rt -> rt, (a, b) -> a));
            Map<Long, List<MarketplaceListing>> listingsByProp = listingRepo.findAll().stream()
                    .filter(l -> l.getPropertyId() != null)
                    .collect(Collectors.groupingBy(MarketplaceListing::getPropertyId));

            int updated = 0;
            for (int i = 0; i < all.size(); i++) {
                PropertyReview r = all.get(i);
                if (r.getRoomTypeName() != null && !r.getRoomTypeName().isBlank()) continue;

                boolean changed = enrichFromBookingOrRoom(r);
                if (!changed && r.getPropertyId() != null) {
                    List<Room> propRooms = roomsByProp.getOrDefault(r.getPropertyId(), List.of());
                    List<MarketplaceListing> propListings = listingsByProp.getOrDefault(r.getPropertyId(), List.of());
                    if (!propRooms.isEmpty()) {
                        Room picked = propRooms.get(i % propRooms.size());
                        r.setRoomId(picked.getId());
                        r.setRoomNumber(picked.getRoomNumber());
                        r.setRoomTypeId(picked.getRoomTypeId());
                        RoomType rt = picked.getRoomTypeId() != null ? rtMap.get(picked.getRoomTypeId()) : null;
                        r.setRoomTypeName(rt != null ? rt.getName() : picked.getRoomType());
                        changed = true;
                    } else if (!propListings.isEmpty()) {
                        MarketplaceListing ml = propListings.get(i % propListings.size());
                        r.setListingId(ml.getId());
                        r.setRoomTypeId(ml.getRoomTypeId());
                        r.setRoomTypeName(ml.getRoomTypeName() != null ? ml.getRoomTypeName() : ml.getTitle());
                        changed = true;
                    }
                }
                if (changed) {
                    reviewRepo.save(r);
                    updated++;
                }
            }
            if (updated > 0) {
                log.info("[REVIEWS] Enriched {} existing reviews with room & roomType attribution.", updated);
            }
        } catch (Exception e) {
            log.warn("[REVIEWS] Initial seed/backfill skipped: {}", e.getMessage());
        }
    }

    public Map<String, Object> getPublicReviews(Long propertyId) {
        List<PropertyReview> list = propertyId != null
                ? reviewRepo.findByPropertyIdAndStatusOrderByCreatedAtDesc(propertyId, "PUBLISHED")
                : reviewRepo.findByStatusOrderByCreatedAtDesc("PUBLISHED");
        enrichListTransient(list);

        double avg = list.isEmpty() ? 0.0 :
                Math.round(list.stream().mapToInt(PropertyReview::getRating).average().orElse(0.0) * 10.0) / 10.0;

        Map<Integer, Long> breakdown = new LinkedHashMap<>();
        for (int s = 5; s >= 1; s--) {
            final int star = s;
            breakdown.put(star, list.stream().filter(r -> Objects.equals(r.getRating(), star)).count());
        }

        // Public Storefront payload: NEVER expose physical roomNumber, bookingId, guestPhone, or guestEmail publicly!
        // Only show roomTypeName (hạng phòng) to guests on the storefront; physical roomNumber stays internal for Host/Admin.
        List<Map<String, Object>> sanitizedPublicReviews = list.stream().map(r -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", r.getId());
            m.put("propertyId", r.getPropertyId());
            m.put("hotelName", r.getHotelName());
            m.put("roomTypeId", r.getRoomTypeId());
            m.put("roomTypeName", r.getRoomTypeName());
            m.put("userName", r.getUserName());
            m.put("rating", r.getRating());
            m.put("comment", r.getComment());
            m.put("status", r.getStatus());
            m.put("hostReply", r.getHostReply());
            m.put("repliedBy", r.getRepliedBy());
            m.put("repliedAt", r.getRepliedAt());
            m.put("createdAt", r.getCreatedAt());
            return m;
        }).collect(Collectors.toList());

        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("reviews", sanitizedPublicReviews);
        resp.put("totalCount", list.size());
        resp.put("averageRating", avg);
        resp.put("ratingBreakdown", breakdown);
        return resp;
    }

    public List<PropertyReview> getMyReviews(String username) {
        if (username == null || username.isBlank()) return List.of();
        List<PropertyReview> list = reviewRepo.findByUsernameIgnoreCaseOrderByCreatedAtDesc(username.trim());
        enrichListTransient(list);
        return list;
    }

    public List<PropertyReview> getReviewsByProperty(Long propertyId) {
        if (propertyId == null) return List.of();
        List<PropertyReview> list = reviewRepo.findByPropertyIdOrderByCreatedAtDesc(propertyId);
        enrichListTransient(list);
        return list;
    }

    public List<PropertyReview> getAllReviewsForAdmin() {
        List<PropertyReview> list = reviewRepo.findAllByOrderByCreatedAtDesc();
        enrichListTransient(list);
        return list;
    }

    @Transactional
    public PropertyReview createReview(Map<String, Object> body, String actorUsername) {
        int rating = body.get("rating") instanceof Number n ? n.intValue() : 0;
        if (rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Số sao đánh giá phải từ 1 đến 5.");
        }
        String comment = body.get("comment") != null ? String.valueOf(body.get("comment")).trim() : "";
        if (comment.length() < 5) {
            throw new IllegalArgumentException("Nội dung đánh giá phải có ít nhất 5 ký tự.");
        }

        Long bookingId = body.get("bookingId") instanceof Number n ? n.longValue() : null;
        if (bookingId != null && reviewRepo.findByBookingId(bookingId).isPresent()) {
            throw new IllegalArgumentException("Đơn đặt phòng #BK-" + bookingId + " đã được đánh giá trước đó!");
        }

        Long propertyId = body.get("propertyId") instanceof Number n ? n.longValue() : null;
        Long roomId = body.get("roomId") instanceof Number n ? n.longValue() : null;
        Long listingId = body.get("listingId") instanceof Number n ? n.longValue() : null;
        Long roomTypeId = body.get("roomTypeId") instanceof Number n ? n.longValue() : null;
        String roomNumber = str(body.get("roomNumber"));
        String roomTypeName = str(body.get("roomTypeName"));
        String checkInDate = str(body.get("checkInDate"));
        String checkOutDate = str(body.get("checkOutDate"));
        String guestPhone = str(body.get("guestPhone"));
        String guestEmail = str(body.get("guestEmail"));
        String hotelName = str(body.get("hotelName"));
        String displayName = str(body.get("userName"));

        // Enrich from Booking if provided
        if (bookingId != null) {
            Booking b = bookingRepo.findById(bookingId).orElse(null);
            if (b != null) {
                if (propertyId == null) propertyId = b.getPropertyId();
                if (roomId == null) roomId = b.getRoomId();
                if (roomNumber.isEmpty() && b.getRoomNumber() != null) roomNumber = b.getRoomNumber();
                if (checkInDate.isEmpty() && b.getCheckInDate() != null) checkInDate = b.getCheckInDate().toString();
                if (checkOutDate.isEmpty() && b.getCheckOutDate() != null) checkOutDate = b.getCheckOutDate().toString();
                if (guestPhone.isEmpty() && b.getCustomerPhone() != null) guestPhone = b.getCustomerPhone();
                if (guestEmail.isEmpty() && b.getCustomerEmail() != null) guestEmail = b.getCustomerEmail();
                if (displayName.isEmpty() && b.getCustomerName() != null) displayName = b.getCustomerName();
            }
        }

        // Enrich from physical Room if available
        if (roomId != null) {
            Room rm = roomRepo.findById(roomId).orElse(null);
            if (rm != null) {
                if (propertyId == null) propertyId = rm.getPropertyId();
                if (roomNumber.isEmpty() && rm.getRoomNumber() != null) roomNumber = rm.getRoomNumber();
                if (roomTypeId == null) roomTypeId = rm.getRoomTypeId();
                if (roomTypeName.isEmpty() && rm.getRoomType() != null) roomTypeName = rm.getRoomType();
            }
        }

        // Enrich from Listing if provided
        if (listingId != null) {
            MarketplaceListing ml = listingRepo.findById(listingId).orElse(null);
            if (ml != null) {
                if (propertyId == null) propertyId = ml.getPropertyId();
                if (roomTypeId == null) roomTypeId = ml.getRoomTypeId();
                if (roomTypeName.isEmpty()) roomTypeName = ml.getRoomTypeName() != null ? ml.getRoomTypeName() : str(ml.getTitle());
                if (hotelName.isEmpty() && ml.getPropertyName() != null) hotelName = ml.getPropertyName();
            }
        }

        // Enrich RoomType name from RoomType master
        if (roomTypeId != null && roomTypeName.isEmpty()) {
            roomTypeName = roomTypeRepo.findById(roomTypeId).map(RoomType::getName).orElse("");
        }

        if (hotelName.isEmpty() && propertyId != null) {
            hotelName = propertyRepo.findById(propertyId).map(Property::getName).orElse("Cơ sở lưu trú #" + propertyId);
        }
        if (hotelName.isEmpty()) {
            hotelName = "SmartStay Property";
        }
        if (displayName.isEmpty()) {
            displayName = (actorUsername != null && !actorUsername.isBlank()) ? actorUsername : "Khách hàng SmartStay";
        }

        PropertyReview review = PropertyReview.builder()
                .propertyId(propertyId)
                .hotelName(hotelName)
                .roomId(roomId)
                .listingId(listingId)
                .roomTypeId(roomTypeId)
                .roomNumber(roomNumber.isEmpty() ? null : roomNumber)
                .roomTypeName(roomTypeName.isEmpty() ? null : roomTypeName)
                .bookingId(bookingId)
                .checkInDate(checkInDate.isEmpty() ? null : checkInDate)
                .checkOutDate(checkOutDate.isEmpty() ? null : checkOutDate)
                .username(actorUsername != null && !actorUsername.isBlank() ? actorUsername : displayName)
                .userName(displayName)
                .guestPhone(guestPhone.isEmpty() ? null : guestPhone)
                .guestEmail(guestEmail.isEmpty() ? null : guestEmail)
                .rating(rating)
                .comment(comment)
                .status("PUBLISHED")
                .build();

        PropertyReview saved = reviewRepo.save(review);
        notificationDispatcher.sendToHostByAgentOrProperty(
                null, saved.getPropertyId(), saved.getReviewerUsername(),
                "NEW_REVIEW",
                "Đánh giá mới " + saved.getRating() + "★ tại " + saved.getHotelName(),
                saved.getUserName() + ": \"" + (saved.getComment().length() > 90 ? saved.getComment().substring(0, 90) + "..." : saved.getComment()) + "\"",
                "/agent"
        );
        return saved;
    }

    @Transactional
    public PropertyReview updateStatus(Long id, String statusRaw) {
        String status = statusRaw != null ? statusRaw.trim().toUpperCase() : "";
        if (!VALID_STATUSES.contains(status)) {
            throw new IllegalArgumentException("Trạng thái đánh giá không hợp lệ: " + status);
        }
        PropertyReview r = reviewRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đánh giá #" + id));
        r.setStatus(status);
        return reviewRepo.save(r);
    }

    @Transactional
    public PropertyReview replyToReview(Long id, String replyText, String actor) {
        if (replyText == null || replyText.trim().isEmpty()) {
            throw new IllegalArgumentException("Nội dung phản hồi không được để trống.");
        }
        PropertyReview r = reviewRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đánh giá #" + id));
        r.setHostReply(replyText.trim());
        r.setRepliedBy(actor != null && !actor.isBlank() ? actor : "Host");
        r.setRepliedAt(LocalDateTime.now());
        PropertyReview saved = reviewRepo.save(r);
        if (saved.getReviewerUsername() != null && !saved.getReviewerUsername().isBlank()) {
            notificationDispatcher.sendToUser(
                    saved.getReviewerUsername(), saved.getHotelName(),
                    "REVIEW_REPLY",
                    "Chủ cơ sở " + saved.getHotelName() + " đã phản hồi đánh giá của bạn",
                    "\"" + (replyText.trim().length() > 100 ? replyText.trim().substring(0, 100) + "..." : replyText.trim()) + "\"",
                    saved.getListingId() != null ? ("/listings/" + saved.getListingId()) : "/profile?tab=bookings"
            );
        }
        return saved;
    }

    @Transactional
    public void deleteReview(Long id) {
        PropertyReview existing = reviewRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đánh giá #" + id));
        existing.setValidFlag(2);
        reviewRepo.save(existing);
    }

    private void enrichListTransient(List<PropertyReview> list) {
        for (PropertyReview r : list) {
            if (r.getRoomTypeName() == null || r.getRoomTypeName().isBlank()) {
                enrichFromBookingOrRoom(r);
            }
        }
    }

    private boolean enrichFromBookingOrRoom(PropertyReview r) {
        boolean changed = false;
        if (r.getBookingId() != null) {
            Booking b = bookingRepo.findById(r.getBookingId()).orElse(null);
            if (b != null) {
                if (r.getRoomId() == null && b.getRoomId() != null) { r.setRoomId(b.getRoomId()); changed = true; }
                if ((r.getRoomNumber() == null || r.getRoomNumber().isBlank()) && b.getRoomNumber() != null) {
                    r.setRoomNumber(b.getRoomNumber()); changed = true;
                }
                if (r.getCheckInDate() == null && b.getCheckInDate() != null) { r.setCheckInDate(b.getCheckInDate().toString()); changed = true; }
                if (r.getCheckOutDate() == null && b.getCheckOutDate() != null) { r.setCheckOutDate(b.getCheckOutDate().toString()); changed = true; }
                if (r.getGuestPhone() == null && b.getCustomerPhone() != null) { r.setGuestPhone(b.getCustomerPhone()); changed = true; }
                if (r.getGuestEmail() == null && b.getCustomerEmail() != null) { r.setGuestEmail(b.getCustomerEmail()); changed = true; }
            }
        }
        if (r.getRoomId() != null) {
            Room rm = roomRepo.findById(r.getRoomId()).orElse(null);
            if (rm != null) {
                if (r.getRoomNumber() == null || r.getRoomNumber().isBlank()) { r.setRoomNumber(rm.getRoomNumber()); changed = true; }
                if (r.getRoomTypeId() == null && rm.getRoomTypeId() != null) { r.setRoomTypeId(rm.getRoomTypeId()); changed = true; }
                if (r.getRoomTypeName() == null || r.getRoomTypeName().isBlank()) {
                    String rtName = rm.getRoomTypeId() != null
                            ? roomTypeRepo.findById(rm.getRoomTypeId()).map(RoomType::getName).orElse(rm.getRoomType())
                            : rm.getRoomType();
                    if (rtName != null && !rtName.isBlank()) { r.setRoomTypeName(rtName); changed = true; }
                }
            }
        }
        return changed;
    }

    private String str(Object o) {
        return o != null ? String.valueOf(o).trim() : "";
    }
}
