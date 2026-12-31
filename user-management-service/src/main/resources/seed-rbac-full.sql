-- ============================================================================
-- USER MANAGEMENT SERVICE - COMPLETE 2-TIER RBAC MATRIX & DATA SCOPE SCRIPT
-- Bao gồm cả 2 cấp độ + vai trò khách hàng:
--   1. CẤP ĐỘ 1: PLATFORM ADMIN & CUSTOMER (platform_role_configs)
--   2. CẤP ĐỘ 2: AGENT / PARTNER (agent_role_configs — dùng granular action codes)
-- Database: stay_users
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE '=== Bắt đầu seed Hệ thống Phân quyền 2 Cấp Độ (100%% DB-Driven) ===';

    INSERT INTO platform_role_configs (role_code, role_name, category, scope, description, color, icon, permissions, created_at, updated_at)
    VALUES
        ('SUPER_ADMIN',   'Super Admin (Chủ Sàn)',                  'PLATFORM', 'ALL', 'Toàn quyền tối cao trên toàn bộ platform.', '#fbbf24', 'fa-crown', '*', NOW(), NOW()),
        ('SYSTEM_ADMIN',  'System Admin (Quản Trị Kỹ Thuật)',       'PLATFORM', 'ALL', 'Quản trị hạ tầng, tài khoản, phân quyền RBAC và Audit Log.', '#818cf8', 'fa-server', 'USER_FULL,AGENT_FULL,PROPERTY_VIEW,ROOM_VIEW,BOOKING_VIEW,REPORT_VIEW,AUDIT_LOG_FULL,SYSTEM_CONFIG_FULL,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE', NOW(), NOW()),
        ('CONTENT_ADMIN', 'Content Admin (Quản Trị Nội Dung Sàn)',  'PLATFORM', 'ALL', 'Quản lý nội dung sàn, kiểm duyệt phòng, media và CMS.', '#38bdf8', 'fa-photo-film', 'USER_VIEW,AGENT_VIEW,PROPERTY_FULL,ROOM_FULL,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_DELETE,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,MARKETPLACE_VIEW,ROOM_MARKETPLACE_POST,MARKETPLACE_EDIT,MARKETPLACE_DELETE,AMENITY_MANAGE,CMS_FULL,REPORT_VIEW', NOW(), NOW()),
        ('FINANCE_ADMIN', 'Finance Admin (Quản Trị Tài Chính Sàn)', 'PLATFORM', 'ALL', 'Quản lý doanh thu sàn, quyết toán Payout và hoa hồng.', '#34d399', 'fa-wallet', 'USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,FINANCE_VIEW,PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT', NOW(), NOW()),
        ('BOOKING_ADMIN', 'Booking Admin (Quản Trị Đặt Phòng Sàn)', 'PLATFORM', 'ALL', 'Điều phối đơn đặt phòng trên toàn sàn SmartStay.', '#f472b6', 'fa-calendar-check', 'USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,ROOM_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,CUSTOMER_VIEW,PAYMENT_VIEW,REPORT_VIEW', NOW(), NOW()),
        ('REPORT_ADMIN',  'Report Admin (Chuyên Viên Phân Tích)',   'PLATFORM', 'ALL', 'Báo cáo phân tích số liệu kinh doanh toàn sàn.', '#a78bfa', 'fa-chart-pie', 'USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,COMMISSION_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT', NOW(), NOW()),
        ('SUPPORT_ADMIN', 'Support Admin (CSKH & Host)',            'PLATFORM', 'ALL', 'Hỗ trợ khiếu nại, xử lý sự cố và khách hàng.', '#2dd4bf', 'fa-headset', 'USER_FULL,AGENT_VIEW,PROPERTY_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_EDIT,CUSTOMER_VIEW,CUSTOMER_EDIT,REPORT_VIEW', NOW(), NOW()),
        ('USER',          'Khách Hàng (Storefront User)',           'CUSTOMER', 'PERSONAL', 'Khách đặt phòng trên sàn SmartStay.', '#94a3b8', 'fa-user', 'ROOM_VIEW,BOOKING_CREATE,BOOKING_VIEW,CUSTOMER_CREATE', NOW(), NOW()),
        ('PENDING_AGENT', 'Chủ Cơ Sở Chờ Duyệt',                    'CUSTOMER', 'PERSONAL', 'Người dùng đang đăng ký trở thành Chủ Cơ Sở.', '#f59e0b', 'fa-hourglass-half', 'ROOM_VIEW,BOOKING_CREATE,BOOKING_VIEW,CUSTOMER_CREATE,PROPERTY_CREATE,AMENITY_MANAGE', NOW(), NOW())
    ON CONFLICT (role_code) DO UPDATE SET
        role_name = EXCLUDED.role_name,
        category = EXCLUDED.category,
        scope = EXCLUDED.scope,
        description = EXCLUDED.description,
        color = EXCLUDED.color,
        icon = EXCLUDED.icon,
        permissions = EXCLUDED.permissions,
        updated_at = NOW();

    -- BẢNG MẪU CHUẨN MẶC ĐỊNH CHO AGENT MỚI (DEFAULT) với granular action codes
    INSERT INTO agent_role_configs (agent_username, role_code, role_name, description, color, icon, data_scope, allowed_modules, allowed_actions, is_custom, created_at, updated_at)
    VALUES
        ('DEFAULT', 'AGENT_ADMIN', 'Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)', 'Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.', '#fbbf24', 'fa-crown', 'ALL_PROPERTIES',
         'HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS',
         'ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL',
         false, NOW(), NOW()),
        ('DEFAULT', 'BOOKING_STAFF', 'Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)', 'Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.', '#60a5fa', 'fa-bell-concierge', 'ASSIGNED_PROPERTY',
         'HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS',
         'ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE',
         false, NOW(), NOW()),
        ('DEFAULT', 'PROPERTY_MANAGER', 'Property Manager (Quản Lý Từng Chi Nhánh)', 'Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.', '#4ade80', 'fa-building-user', 'ASSIGNED_PROPERTY',
         'HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING',
         'ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE',
         false, NOW(), NOW()),
        ('DEFAULT', 'CONTENT_STAFF', 'Content Staff (Nhân Viên Media & Đăng Sàn)', 'Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.', '#f87171', 'fa-camera', 'ALL_PROPERTIES',
         'HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING',
         'ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE',
         false, NOW(), NOW()),
        ('DEFAULT', 'FINANCE_STAFF', 'Finance Staff (Kế Toán Cơ Sở / Thu Ngân)', 'Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.', '#34d399', 'fa-calculator', 'ALL_PROPERTIES',
         'HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING',
         'ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE',
         false, NOW(), NOW()),
        ('DEFAULT', 'REPORT_STAFF', 'Report Staff (Nhân Viên Thống Kê & Báo Cáo)', 'Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.', '#c084fc', 'fa-chart-pie', 'ALL_PROPERTIES',
         'HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS',
         'ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW',
         false, NOW(), NOW())
    ON CONFLICT (agent_username, role_code) DO UPDATE SET
        role_name = EXCLUDED.role_name,
        description = EXCLUDED.description,
        color = EXCLUDED.color,
        icon = EXCLUDED.icon,
        data_scope = EXCLUDED.data_scope,
        allowed_modules = EXCLUDED.allowed_modules,
        allowed_actions = EXCLUDED.allowed_actions,
        updated_at = NOW();

    RAISE NOTICE '=== Hoàn tất seed Hệ thống Phân quyền 2 Cấp Độ ===';
END $$;
