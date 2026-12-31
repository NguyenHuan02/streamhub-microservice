-- ============================================================================
-- USER MANAGEMENT SERVICE - SEED DATA SCRIPT (MINIMAL STANDARD)
-- Chỉ giữ lại:
--   1. Super Admin: admin (SUPER_ADMIN)
--   2. Agent Admin: nhuan465 (AGENT_ADMIN - Khách Sạn Mường Thanh)
--   3. Booking Staff: dkhanh02 (BOOKING_STAFF - Nhân viên Lễ Tân của nhuan465)
-- Database: streamhub_users
-- Chạy: psql -h localhost -U postgres -d streamhub_users -f seed-data.sql
-- Mật khẩu mặc định: '123456'
-- ============================================================================

DO $$
DECLARE
    v_encoded_password VARCHAR(255) := '$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy';
    v_agent_id BIGINT;
BEGIN
    RAISE NOTICE '=== Bắt đầu seed dữ liệu chuẩn User Management (1 Admin, 1 Agent, 1 Staff) ===';

    -- 👑 1. PLATFORM SUPER ADMIN
    INSERT INTO users (username, email, password, first_name, last_name, role, sub_role, permissions, is_active, is_email_verified, created_at, updated_at)
    VALUES ('admin', 'admin@gmail.com', v_encoded_password, 'Ban Quản Trị', 'Sàn SmartStay', 'ADMIN', 'SUPER_ADMIN', 'PERM_ALL,PERM_ADMIN_ACCOUNTS,PERM_FINANCE,PERM_STAY_MANAGEMENT,PERM_ROOMS,PERM_BOOKINGS', true, true, NOW(), NOW())
    ON CONFLICT (username) DO UPDATE SET 
        role = EXCLUDED.role,
        sub_role = EXCLUDED.sub_role,
        permissions = EXCLUDED.permissions;

    -- 🏨 2. AGENT ADMIN (Chủ Cơ Sở)
    INSERT INTO users (username, email, password, first_name, last_name, role, sub_role, property_id, property_name, permissions, is_active, is_email_verified, created_at, updated_at)
    VALUES ('nhuan465', 'nqhuan2002@gmail.com', v_encoded_password, 'Nguyễn Quốc', 'Huân (Chủ Cơ Sở)', 'MODERATOR', 'AGENT_ADMIN', 1, 'Khách Sạn Mường Thanh', 'PERM_ALL,PERM_AGENT_MANAGEMENT,PERM_STAY_MANAGEMENT,PERM_FINANCE,PERM_STAFF_MANAGEMENT,PERM_BOOKINGS,PERM_ROOMS,PERM_SERVICES_MANAGE,PERM_MAINTENANCE,PERM_CUSTOMERS,PERM_LEASES,PERM_MEDIA,PERM_PROMOTIONS', true, true, NOW(), NOW())
    ON CONFLICT (username) DO UPDATE SET 
        role = EXCLUDED.role,
        sub_role = EXCLUDED.sub_role,
        property_id = EXCLUDED.property_id,
        property_name = EXCLUDED.property_name,
        permissions = EXCLUDED.permissions;

    -- Lấy ID của Agent chính để liên kết cấp dưới
    SELECT id INTO v_agent_id FROM users WHERE username = 'nhuan465';

    -- 👨‍💼 3. BOOKING STAFF (Nhân Viên Lễ Tân trực thuộc Agent nhuan465)
    INSERT INTO users (username, email, password, first_name, last_name, role, sub_role, parent_agent_id, property_id, property_name, permissions, is_active, is_email_verified, created_at, updated_at)
    VALUES ('dkhanh02', 'dkhanh@gmail.com', v_encoded_password, 'Đặng', 'Khánh (Lễ Tân)', 'MODERATOR', 'BOOKING_STAFF', v_agent_id, 1, 'Khách Sạn Mường Thanh', 'PERM_ROOMS_VIEW,PERM_BOOKINGS,PERM_CUSTOMERS,PERM_SERVICES_VIEW,PERM_MAINTENANCE', true, true, NOW(), NOW())
    ON CONFLICT (username) DO UPDATE SET 
        role = EXCLUDED.role,
        sub_role = EXCLUDED.sub_role,
        parent_agent_id = EXCLUDED.parent_agent_id,
        property_id = EXCLUDED.property_id,
        property_name = EXCLUDED.property_name,
        permissions = EXCLUDED.permissions;

    RAISE NOTICE '=== Hoàn tất seed User: 1 Super Admin, 1 Agent Admin, 1 Booking Staff kèm bộ permissions chuẩn DB ===';
END $$;
