-- ============================================================================
-- PRODUCT MANAGEMENT SERVICE - SEED DATA SCRIPT
-- Chỉ bao gồm:
--   1. Cơ sở: Khách Sạn Mường Thanh (Property ID 1)
--   2. Đúng 10 Phòng Mới hoàn toàn Trống (Status: AVAILABLE, chưa có booking)
--   3. Đồng bộ 10 Phòng lên Sàn Marketplace Listings
--   4. Tiện ích và Minibar mẫu
-- Database: postgres
-- Chạy: psql -h localhost -U postgres -d postgres -f seed-data.sql
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE '=== Bắt đầu seed dữ liệu Product Management (1 Cơ sở, 10 Phòng Trống Mới) ===';

    -- =============================================
    -- 🏨 1. PROPERTY (Khách Sạn Mường Thanh)
    -- =============================================
    INSERT INTO properties (id, name, property_type, address, city, phone, total_rooms, facilities, description, agent_id)
    VALUES
        (1, 'Khách Sạn Mường Thanh', 'HOTEL', '56 Đường Lê Lợi, Phường Phú Hội', 'Huế', '0234 382 5555', 10, 'Wifi 5G, Điều hòa 2 chiều, Bãi đỗ xe ô tô, Hồ bơi, Nhà hàng, Spa', 'Khách sạn phong cách sang trọng hiện đại trung tâm thành phố', 2)
    ON CONFLICT (id) DO UPDATE SET
        name = EXCLUDED.name,
        agent_id = EXCLUDED.agent_id,
        total_rooms = 10;

    PERFORM setval('properties_id_seq', COALESCE((SELECT MAX(id) FROM properties), 0) + 1, false);

    -- =============================================
    -- 🛏️ 2. ĐÚNG 10 PHÒNG MẪU MỚI - 100% TRỐNG (AVAILABLE)
    -- =============================================
    INSERT INTO rooms (id, property_id, room_number, floor, room_type, status, base_price, electricity_rate, water_rate, amenities, image_url, description, area_m2, max_occupants)
    VALUES
        (1, 1, '101', 1, 'STANDARD', 'AVAILABLE', 450000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar', 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800&auto=format&fit=crop', 'Phòng Standard tầng 1 ấm cúng, đầy đủ tiện nghi tiêu chuẩn.', 24, 2),
        (2, 1, '102', 1, 'STANDARD', 'AVAILABLE', 450000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar', 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800&auto=format&fit=crop', 'Phòng Standard tầng 1 yên tĩnh, view sân vườn thoáng mát.', 24, 2),
        (3, 1, '103', 1, 'SUPERIOR', 'AVAILABLE', 550000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar, Máy sấy', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&auto=format&fit=crop', 'Phòng Superior tầng 1 rộng rãi, giường Queen cao cấp.', 28, 2),
        (4, 1, '201', 2, 'SUPERIOR', 'AVAILABLE', 550000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar, Ban công', 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=800&auto=format&fit=crop', 'Phòng Superior tầng 2 có ban công đón gió tự nhiên.', 28, 2),
        (5, 1, '202', 2, 'DELUXE', 'AVAILABLE', 750000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV 55 inch, Minibar, Bồn tắm, Ban công', 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800&auto=format&fit=crop', 'Phòng Deluxe tầng 2 view thành phố, bồn tắm nằm sang trọng.', 34, 2),
        (6, 1, '203', 2, 'DELUXE', 'AVAILABLE', 750000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV 55 inch, Minibar, Bồn tắm, Ban công', 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800&auto=format&fit=crop', 'Phòng Deluxe view sông thơ mộng, không gian nghỉ dưỡng lý tưởng.', 34, 2),
        (7, 1, '301', 3, 'EXECUTIVE', 'AVAILABLE', 950000, 3500, 25000, 'Wifi 5G, Điều hòa 2 chiều, TV 55 inch, Minibar, Bàn làm việc, Bồn tắm', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800&auto=format&fit=crop', 'Phòng Executive tầng 3 dành cho chuyên gia và khách công tác.', 40, 2),
        (8, 1, '302', 3, 'EXECUTIVE', 'AVAILABLE', 950000, 3500, 25000, 'Wifi 5G, Điều hòa 2 chiều, TV 55 inch, Minibar, Bàn làm việc, Ban công view cao', 'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?w=800&auto=format&fit=crop', 'Phòng Executive view toàn cảnh thành phố, nội thất gỗ cao cấp.', 40, 2),
        (9, 1, '401', 4, 'SUITE', 'AVAILABLE', 1400000, 3500, 25000, 'Wifi 5G, Điều hòa, TV 65 inch, Minibar cao cấp, Phòng khách riêng, Bồn sục Jacuzzi', 'https://images.unsplash.com/photo-1590381105924-c72589b9ef3f?w=800&auto=format&fit=crop', 'Căn Suite cao cấp với phòng khách riêng biệt và bồn tắm Jacuzzi.', 55, 3),
        (10, 1, '402', 4, 'VIP_PRESIDENTIAL', 'AVAILABLE', 2200000, 3500, 25000, 'Wifi 5G, Điều hòa, Smart TV 75 inch, Minibar, Phòng họp mini, Jacuzzi, Ban công panorama', 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800&auto=format&fit=crop', 'Phòng Tổng Thống VIP Penthouse view panorama 360 độ đỉnh cao.', 75, 4)
    ON CONFLICT (id) DO NOTHING;

    PERFORM setval('rooms_id_seq', COALESCE((SELECT MAX(id) FROM rooms), 0) + 1, false);

    -- =============================================
    -- 🛒 3. ĐỒNG BỘ 10 PHÒNG LÊN SÀN MARKETPLACE LISTINGS
    -- =============================================
    INSERT INTO marketplace_listings (id, property_id, room_id, title, room_number, property_name, property_type, room_type, image_url, amenities, description, area_m2, max_occupants, direct_price, ota_price, discount_percent, final_online_price, is_listed_online, instant_booking, views_count, wishlist_count, total_bookings_count, rating, reviews_count, rank_badge, is_featured_boosted, commission_rate_percent, cancellation_policy)
    VALUES
        (1, 1, 1, 'Phòng Standard 101 - Tiện Nghi Tiêu Chuẩn', '101', 'Khách Sạn Mường Thanh', 'HOTEL', 'STANDARD', 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar', 'Phòng Standard tầng 1 ấm cúng, đầy đủ tiện nghi tiêu chuẩn.', 24, 2, 450000, 450000, 10, 405000, true, true, 45, 8, 0, 5.0, 12, 'VERIFIED_STAY', false, 10, 'FREE_24H'),
        (2, 1, 2, 'Phòng Standard 102 - View Sân Vườn', '102', 'Khách Sạn Mường Thanh', 'HOTEL', 'STANDARD', 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar', 'Phòng Standard tầng 1 yên tĩnh, view sân vườn thoáng mát.', 24, 2, 450000, 450000, 10, 405000, true, true, 32, 5, 0, 4.9, 9, 'VERIFIED_STAY', false, 10, 'FREE_24H'),
        (3, 1, 3, 'Phòng Superior 103 - Giường Queen Rộng Rãi', '103', 'Khách Sạn Mường Thanh', 'HOTEL', 'SUPERIOR', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar, Máy sấy', 'Phòng Superior tầng 1 rộng rãi, giường Queen cao cấp.', 28, 2, 550000, 550000, 15, 467500, true, true, 68, 14, 0, 5.0, 18, 'TOP_CHOICE', false, 10, 'FREE_24H'),
        (4, 1, 4, 'Phòng Superior 201 - Ban Công Đón Gió', '201', 'Khách Sạn Mường Thanh', 'HOTEL', 'SUPERIOR', 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV, Tủ lạnh minibar, Ban công', 'Phòng Superior tầng 2 có ban công đón gió tự nhiên.', 28, 2, 550000, 550000, 10, 495000, true, true, 55, 11, 0, 4.8, 15, 'VERIFIED_STAY', false, 10, 'FREE_24H'),
        (5, 1, 5, 'Phòng Deluxe 202 - View Phố Bồn Tắm Nằm', '202', 'Khách Sạn Mường Thanh', 'HOTEL', 'DELUXE', 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV 55 inch, Minibar, Bồn tắm, Ban công', 'Phòng Deluxe tầng 2 view thành phố, bồn tắm nằm sang trọng.', 34, 2, 750000, 750000, 12, 660000, true, true, 110, 24, 0, 5.0, 28, 'BEST_SELLER', true, 10, 'FREE_24H'),
        (6, 1, 6, 'Phòng Deluxe 203 - View Sông Hương Lãng Mạn', '203', 'Khách Sạn Mường Thanh', 'HOTEL', 'DELUXE', 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV 55 inch, Minibar, Bồn tắm, Ban công', 'Phòng Deluxe view sông thơ mộng, không gian nghỉ dưỡng lý tưởng.', 34, 2, 750000, 750000, 10, 675000, true, true, 92, 19, 0, 4.9, 22, 'BEST_SELLER', true, 10, 'FREE_24H'),
        (7, 1, 7, 'Phòng Executive 301 - Không Gian Doanh Nhân', '301', 'Khách Sạn Mường Thanh', 'HOTEL', 'EXECUTIVE', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa 2 chiều, TV 55 inch, Minibar, Bàn làm việc, Bồn tắm', 'Phòng Executive tầng 3 dành cho chuyên gia và khách công tác.', 40, 2, 950000, 950000, 15, 807500, true, true, 78, 16, 0, 5.0, 19, 'VERIFIED_STAY', false, 10, 'FREE_24H'),
        (8, 1, 8, 'Phòng Executive 302 - View Cao Toàn Cảnh', '302', 'Khách Sạn Mường Thanh', 'HOTEL', 'EXECUTIVE', 'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa 2 chiều, TV 55 inch, Minibar, Bàn làm việc, Ban công view cao', 'Phòng Executive view toàn cảnh thành phố, nội thất gỗ cao cấp.', 40, 2, 950000, 950000, 10, 855000, true, true, 84, 18, 0, 4.9, 17, 'VERIFIED_STAY', false, 10, 'FREE_24H'),
        (9, 1, 9, 'Căn Suite 401 - Phòng Khách & Jacuzzi Riêng', '401', 'Khách Sạn Mường Thanh', 'HOTEL', 'SUITE', 'https://images.unsplash.com/photo-1590381105924-c72589b9ef3f?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, TV 65 inch, Minibar cao cấp, Phòng khách riêng, Bồn sục Jacuzzi', 'Căn Suite cao cấp với phòng khách riêng biệt và bồn tắm Jacuzzi.', 55, 3, 1400000, 1400000, 20, 1120000, true, true, 165, 42, 0, 5.0, 36, 'LUXURY_PICK', true, 10, 'FREE_24H'),
        (10, 1, 10, 'Penthouse VIP 402 - Presidential Suite 360 Panorama', '402', 'Khách Sạn Mường Thanh', 'HOTEL', 'VIP_PRESIDENTIAL', 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800&auto=format&fit=crop', 'Wifi 5G, Điều hòa, Smart TV 75 inch, Minibar, Phòng họp mini, Jacuzzi, Ban công panorama', 'Phòng Tổng Thống VIP Penthouse view panorama 360 độ đỉnh cao.', 75, 4, 2200000, 2200000, 20, 1760000, true, true, 280, 85, 0, 5.0, 58, 'PRESIDENTIAL_VIP', true, 10, 'FREE_24H')
    ON CONFLICT (id) DO NOTHING;

    PERFORM setval('marketplace_listings_id_seq', COALESCE((SELECT MAX(id) FROM marketplace_listings), 0) + 1, false);

    -- =============================================
    -- 🍹 4. SERVICE ITEMS (Minibar)
    -- =============================================
    INSERT INTO service_items (name, category, price, unit, icon, description, property_id, property_name)
    VALUES
        ('Nước Khoáng Lavie 500ml', 'DRINK', 15000, 'chai', 'fa-bottle-water', 'Nước khoáng thiên nhiên ướp lạnh minibar', 1, 'Khách Sạn Mường Thanh'),
        ('Bia Heineken Silver', 'DRINK', 35000, 'lon', 'fa-beer-mug-empty', 'Bia Heineken cao cấp ướp lạnh', 1, 'Khách Sạn Mường Thanh'),
        ('Coca Cola Zero 330ml', 'DRINK', 20000, 'lon', 'fa-wine-bottle', 'Nước ngọt có ga không đường', 1, 'Khách Sạn Mường Thanh'),
        ('Mì Ly Cung Đình Sườn Chua', 'FOOD', 25000, 'ly', 'fa-bowl-food', 'Mì ăn liền kèm nước sôi tại phòng', 1, 'Khách Sạn Mường Thanh'),
        ('Bim Bim Khoai Tây OStar', 'FOOD', 20000, 'gói', 'fa-cookie', 'Snack khoai tây giòn', 1, 'Khách Sạn Mường Thanh'),
        ('Giặt Ủi Nhanh (Lấy trong ngày)', 'LAUNDRY', 50000, 'kg', 'fa-shirt', 'Giặt sấy thơm tho và ủi phẳng', 1, 'Khách Sạn Mường Thanh'),
        ('Thuê Xe Máy Honda Vision', 'VEHICLE', 150000, 'ngày', 'fa-motorcycle', 'Xe ga đời mới kèm 2 mũ bảo hiểm', 1, 'Khách Sạn Mường Thanh')
    ON CONFLICT DO NOTHING;

    -- =============================================
    -- 🛋️ 5. AMENITIES
    -- =============================================
    INSERT INTO amenities (name, icon, is_custom)
    VALUES
        ('Wifi 5G Tốc Độ Cao', 'fa-wifi', false),
        ('Điều Hòa 2 Chiều', 'fa-snowflake', false),
        ('Smart TV 55 Inch', 'fa-tv', false),
        ('Tủ Lạnh Minibar', 'fa-cocktail', false),
        ('Bồn Tắm Thư Giãn', 'fa-bath', false),
        ('Ban Công View Thoáng', 'fa-mountain-sun', false),
        ('Khóa Cửa Thẻ Từ / Vân Tay', 'fa-key', false),
        ('Bếp Nấu Riêng & Dụng Cụ', 'fa-utensils', false),
        ('Máy Giặt & Sấy Quần Áo', 'fa-shirt', false),
        ('Chỗ Đậu Xe Ô Tô An Toàn', 'fa-car', false)
    ON CONFLICT DO NOTHING;

    -- =============================================
    -- 👤 6. CUSTOMERS
    -- =============================================
    INSERT INTO customers (id, full_name, phone, email, identity_card, address, nationality, tier, stay_date, room_number, police_reported, total_stays, total_spend, agent_id, property_id)
    VALUES
        (1, 'Nguyễn Văn Minh', '0912345678', 'minh.nguyen@gmail.com', '001095012345', '124 Phố Huế, Hai Bà Trưng, Hà Nội', 'Việt Nam', 'VIP', '2026-09-25', '1007', true, 3, 4500000, 2, 1),
        (2, 'Trần Thị Bích Ngọc', '0987654321', 'bichngoc.tran@yahoo.com', '048192003456', '88 Nguyễn Huệ, Quận 1, TP.HCM', 'Việt Nam', 'PLATINUM', '2026-09-27', '2001', true, 5, 8200000, 2, 1),
        (3, 'Michael Jonathan Smith', '0933112233', 'm.smith@globaltravel.com', 'P98452109', 'London, United Kingdom', 'Anh', 'DIAMOND', '2026-09-26', '2005', true, 2, 5400000, 2, 1),
        (4, 'Lê Hoàng Long', '0905123987', 'long.le@fpt.com.vn', '036089004567', '45 Trần Phú, Hải Châu, Đà Nẵng', 'Việt Nam', 'REGULAR', '2026-09-28', '3001', true, 1, 2200000, 2, 1),
        (5, 'Phạm Thu Trang', '0978998877', 'thutrang.pham@outlook.com', '025091008899', '12 Lê Duẩn, TP. Vinh, Nghệ An', 'Việt Nam', 'VIP', '2026-09-20', '1006', true, 4, 3800000, 2, 1)
    ON CONFLICT (id) DO UPDATE SET
        full_name = EXCLUDED.full_name,
        phone = EXCLUDED.phone;

    PERFORM setval('customers_id_seq', COALESCE((SELECT MAX(id) FROM customers), 0) + 1, false);

    -- =============================================
    -- 📅 7. BOOKINGS
    -- =============================================
    INSERT INTO bookings (id, room_id, room_number, customer_id, customer_name, customer_phone, customer_identity, booking_type, check_in_date, check_out_date, nights_count, base_price, original_stay_amount, discount_amount, total_amount, deposit, deposit_paid, status, notes, agent_id, property_id, created_by_user)
    VALUES
        (1, 25, '1007', 1, 'Nguyễn Văn Minh', '0912345678', '001095012345', 'DAILY', '2026-09-25', '2026-09-28', 3, 550000, 1650000, 150000, 1500000, 500000, 500000, 'CHECKED_IN', 'Khách VIP yêu cầu phòng tầng cao yên tĩnh, bổ sung thêm khăn tắm', 2, 1, 'admin'),
        (2, 31, '2005', 3, 'Michael Jonathan Smith', '0933112233', 'P98452109', 'DAILY', '2026-09-26', '2026-09-29', 3, 1800000, 5400000, 0, 5400000, 1000000, 1000000, 'CHECKED_IN', 'Khách quốc tế, Check-in muộn lúc 22:00, cần hóa đơn VAT công ty', 2, 1, 'admin'),
        (3, 27, '2001', 2, 'Trần Thị Bích Ngọc', '0987654321', '048192003456', 'DAILY', '2026-09-28', '2026-09-30', 2, 950000, 1900000, 100000, 1800000, 500000, 500000, 'CONFIRMED', 'Đặt trước qua sàn Online, yêu cầu dọn phòng sạch sẽ trước 14:00', 2, 1, 'admin'),
        (4, 36, '3001', 4, 'Lê Hoàng Long', '0905123987', '036089004567', 'DAILY', '2026-09-29', '2026-10-01', 2, 2200000, 4400000, 0, 4400000, 1000000, 1000000, 'CONFIRMED', 'Penthouse VIP đoàn công tác, chuẩn bị minibar đầy đủ', 2, 1, 'admin'),
        (5, 24, '1006', 5, 'Phạm Thu Trang', '0978998877', '025091008899', 'DAILY', '2026-09-20', '2026-09-23', 3, 750000, 2250000, 0, 2250000, 500000, 500000, 'CHECKED_OUT', 'Khách đã trả phòng và thanh toán đủ tiền mặt', 2, 1, 'admin')
    ON CONFLICT (id) DO UPDATE SET
        status = EXCLUDED.status,
        total_amount = EXCLUDED.total_amount;

    PERFORM setval('bookings_id_seq', COALESCE((SELECT MAX(id) FROM bookings), 0) + 1, false);

    -- =============================================
    -- 🧾 8. INVOICES
    -- =============================================
    INSERT INTO invoices (id, booking_id, room_id, room_number, customer_id, customer_name, billing_month, base_price, nights_count, room_charge, service_fee, discount_amount, total_amount, payment_method, payment_note, status, due_date, agent_id, property_id, created_by_user)
    VALUES
        (1, 5, 24, '1006', 5, 'Phạm Thu Trang', '09/2026', 750000, 3, 2250000, 120000, 0, 2370000, 'CASH', 'Thanh toán tiền mặt tại quầy lễ tân', 'PAID', '2026-09-23', 2, 1, 'admin')
    ON CONFLICT (id) DO UPDATE SET
        total_amount = EXCLUDED.total_amount,
        status = EXCLUDED.status;

    PERFORM setval('invoices_id_seq', COALESCE((SELECT MAX(id) FROM invoices), 0) + 1, false);

    RAISE NOTICE '=== Hoàn tất seed Product Management (kèm khách hàng & đơn đặt phòng mẫu) ===';
END $$;
