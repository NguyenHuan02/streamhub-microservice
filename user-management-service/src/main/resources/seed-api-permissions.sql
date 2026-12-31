-- ============================================================================
-- SEED: api_endpoint_permissions (100% DB-driven RBAC URL mapping)
-- Supports AntPathMatcher patterns sorted by specificity:
--   e.g. PUT /stay-manager/rooms/*/status wins over PUT /stay-manager/rooms/*
-- required_action:
--   - PUBLIC: no login required (is_public = true)
--   - AUTHENTICATED: any valid JWT
--   - Comma-separated action codes: user's live DB role must permit at least one
-- ============================================================================

ALTER TABLE api_endpoint_permissions ADD COLUMN IF NOT EXISTS required_module VARCHAR(64);
ALTER TABLE api_endpoint_permissions ALTER COLUMN required_action TYPE VARCHAR(255);

-- Clean up legacy non-AntPath single-segment PUT/DELETE rules that lack /* suffix
DELETE FROM api_endpoint_permissions
WHERE (http_method IN ('PUT', 'DELETE') AND url_pattern IN (
    '/stay-manager/room-types',
    '/stay-manager/rooms',
    '/stay-manager/customers',
    '/stay-manager/services',
    '/stay-manager/maintenance-tickets',
    '/stay-manager/pricing-rules',
    '/stay-manager/leases',
    '/stay-manager/transactions',
    '/stay-manager/vouchers',
    '/stay-manager/amenities',
    '/marketplace-listings'
))
OR (http_method = 'PATCH' AND url_pattern IN (
    '/stay-manager/rooms',
    '/stay-manager/bookings',
    '/stay-manager/maintenance-tickets'
));

INSERT INTO api_endpoint_permissions (http_method, url_pattern, required_action, required_module, service_name, description, is_public)
VALUES
-- PUBLIC STOREFRONT
('GET',    '/stay-manager/properties',                          'PUBLIC', NULL, 'product-service', 'Danh sách cơ sở lưu trú công khai', true),
('GET',    '/stay-manager/properties/*',                        'PUBLIC', NULL, 'product-service', 'Chi tiết cơ sở lưu trú công khai', true),
('GET',    '/stay-manager/properties/*/showcase',               'PUBLIC', NULL, 'product-service', 'Trang chi tiết khách sạn & tất cả hạng phòng đang đăng bán', true),
('GET',    '/stay-manager/marketplace-listings',                'PUBLIC', NULL, 'product-service', 'Danh sách phòng đăng bán công khai', true),
('GET',    '/stay-manager/marketplace-listings/*',              'PUBLIC', NULL, 'product-service', 'Chi tiết tin đăng bán công khai', true),
('GET',    '/marketplace-listings',                             'PUBLIC', NULL, 'product-service', 'Danh sách đăng bán công khai (legacy)', true),
('GET',    '/marketplace-listings/*',                           'PUBLIC', NULL, 'product-service', 'Chi tiết đăng bán công khai (legacy)', true),
('GET',    '/stay-manager/amenities',                           'PUBLIC', NULL, 'product-service', 'Danh sách tiện ích công khai', true),
('GET',    '/stay-manager/amenities/*',                         'PUBLIC', NULL, 'product-service', 'Chi tiết tiện ích công khai', true),
('GET',    '/stay-manager/home-feed',                           'PUBLIC', NULL, 'product-service', 'SmartRank v2.0 Curated Homepage Feed', true),
('POST',   '/stay-manager/ai-concierge/chat',                   'PUBLIC', NULL, 'product-service', 'SmartStay Ask AI — Chat tìm phòng theo mô tả tự nhiên', true),
('GET',    '/stay-manager/ai-concierge/status',                 'PUBLIC', NULL, 'product-service', 'SmartStay Ask AI — Trạng thái AI Engine công khai', true),
('GET',    '/stay-manager/ai-concierge/admin/config',           'SYSTEM_CONFIG_FULL', NULL, 'product-service', 'Admin xem cấu hình AI Engine (Ollama / Gemini)', false),
('PUT',    '/stay-manager/ai-concierge/admin/config',           'SYSTEM_CONFIG_FULL', NULL, 'product-service', 'Admin chuyển đổi & cấu hình AI Engine (Ollama / Gemini)', false),
('POST',   '/stay-manager/ai-concierge/admin/test',             'SYSTEM_CONFIG_FULL', NULL, 'product-service', 'Admin kiểm tra kết nối AI Engine (Ollama / Gemini)', false),
('POST',   '/stay-manager/ai-concierge/admin/ollama/start',     'SYSTEM_CONFIG_FULL', NULL, 'product-service', 'Admin bật Ollama Local Server', false),
('POST',   '/stay-manager/ai-concierge/admin/ollama/stop',      'SYSTEM_CONFIG_FULL', NULL, 'ai-service', 'Admin tắt Ollama Local Server giải phóng RAM', false),
('POST',   '/stay-manager/ai-concierge/admin/gemini/sync-models', 'SYSTEM_CONFIG_FULL', NULL, 'ai-service', 'Admin đồng bộ danh sách model trực tiếp từ Google Gemini API', false),
('GET',    '/stay-manager/availability/search',                 'PUBLIC', NULL, 'product-service', 'Tìm kiếm khách sạn & loại phòng trống theo ngày', true),
('GET',    '/stay-manager/availability/check',                  'PUBLIC', NULL, 'product-service', 'Kiểm tra số phòng trống theo loại phòng & ngày', true),
('GET',    '/media/images/**',                                  'PUBLIC', NULL, 'product-service', 'Xem ảnh công khai', true),
('GET',    '/media/thumbnails/**',                              'PUBLIC', NULL, 'product-service', 'Xem ảnh thumbnail công khai', true),
('GET',    '/media/stream/**',                                  'PUBLIC', NULL, 'product-service', 'Stream video công khai', true),
('GET',    '/media/videos/**',                                  'PUBLIC', NULL, 'product-service', 'Xem video công khai', true),

-- PORTAL SHELL & PROPERTIES
('GET',    '/stay-manager/portal-bundle',                       'AUTHENTICATED', NULL, 'product-service', 'Tải bundle khởi tạo Portal (lọc theo quyền thực tế)', false),
('POST',   '/stay-manager/properties',                          'PROPERTY_CREATE,ROOM_CREATE', NULL, 'product-service', 'Tạo cơ sở lưu trú mới', false),
('PUT',    '/stay-manager/properties/*',                        'PROPERTY_EDIT,ROOM_EDIT', NULL, 'product-service', 'Cập nhật thông tin cơ sở lưu trú', false),

-- ROOM TYPES (HOST_ROOM_TYPES)
('GET',    '/stay-manager/room-types',                          'ROOM_TYPE_VIEW',   'HOST_ROOM_TYPES', 'product-service', 'Xem danh sách loại phòng', false),
('POST',   '/stay-manager/room-types',                          'ROOM_TYPE_CREATE', 'HOST_ROOM_TYPES', 'product-service', 'Tạo loại phòng mới', false),
('PUT',    '/stay-manager/room-types/*',                        'ROOM_TYPE_EDIT',   'HOST_ROOM_TYPES', 'product-service', 'Cập nhật loại phòng', false),
('DELETE', '/stay-manager/room-types/*',                        'ROOM_TYPE_DELETE', 'HOST_ROOM_TYPES', 'product-service', 'Xóa loại phòng', false),

-- ROOMS (HOST_ROOMS)
('GET',    '/stay-manager/rooms',                               'ROOM_VIEW',          'HOST_ROOMS', 'product-service', 'Xem danh sách phòng', false),
('GET',    '/stay-manager/rooms/*',                             'ROOM_VIEW',          'HOST_ROOMS', 'product-service', 'Xem chi tiết phòng', false),
('POST',   '/stay-manager/rooms',                               'ROOM_CREATE',        'HOST_ROOMS', 'product-service', 'Tạo phòng mới', false),
('PUT',    '/stay-manager/rooms/*',                             'ROOM_EDIT',          'HOST_ROOMS', 'product-service', 'Cập nhật thông tin phòng', false),
('PUT',    '/stay-manager/rooms/*/status',                      'ROOM_STATUS_CHANGE', 'HOST_ROOMS', 'product-service', 'Đổi trạng thái buồng phòng', false),
('PATCH',  '/stay-manager/rooms/**',                            'ROOM_STATUS_CHANGE', 'HOST_ROOMS', 'product-service', 'Đổi trạng thái buồng phòng (PATCH)', false),
('DELETE', '/stay-manager/rooms/*',                             'ROOM_DELETE',        'HOST_ROOMS', 'product-service', 'Xóa phòng', false),

-- AMENITIES
('POST',   '/stay-manager/amenities',                           'AMENITY_MANAGE', 'HOST_ROOMS', 'product-service', 'Thêm tiện ích cơ sở', false),
('POST',   '/stay-manager/amenities/batch',                     'AMENITY_MANAGE', NULL,         'product-service', 'Lưu danh sách tiện ích hàng loạt', false),
('DELETE', '/stay-manager/amenities/*',                         'AMENITY_MANAGE', 'HOST_ROOMS', 'product-service', 'Xóa tiện ích cơ sở', false),

-- CUSTOMERS (HOST_CUSTOMERS)
('GET',    '/stay-manager/customers',                           'CUSTOMER_VIEW',   'HOST_CUSTOMERS', 'product-service', 'Xem danh sách khách hàng', false),
('GET',    '/stay-manager/customers/*',                         'CUSTOMER_VIEW',   'HOST_CUSTOMERS', 'product-service', 'Xem chi tiết khách hàng', false),
('POST',   '/stay-manager/customers',                           'CUSTOMER_CREATE', 'HOST_CUSTOMERS', 'product-service', 'Thêm hồ sơ khách hàng', false),
('PUT',    '/stay-manager/customers/*',                         'CUSTOMER_EDIT',   'HOST_CUSTOMERS', 'product-service', 'Cập nhật hồ sơ khách hàng', false),
('PUT',    '/stay-manager/customers/*/toggle-police',           'CUSTOMER_POLICE', 'HOST_CUSTOMERS', 'product-service', 'Khai báo tạm trú công an', false),
('DELETE', '/stay-manager/customers/*',                         'CUSTOMER_DELETE', 'HOST_CUSTOMERS', 'product-service', 'Xóa hồ sơ khách hàng', false),

-- BOOKINGS (HOST_BOOKINGS)
('GET',    '/stay-manager/bookings/my',                         'AUTHENTICATED', NULL, 'product-service', 'Khách hàng xem đơn đặt phòng của bản thân', false),
('POST',   '/stay-manager/bookings/by-room-type',               'AUTHENTICATED', NULL, 'product-service', 'Khách hàng đặt phòng theo loại phòng & ngày (tự động gán phòng trống)', false),
('PUT',    '/stay-manager/bookings/*/cancel-my',                'AUTHENTICATED', NULL, 'product-service', 'Khách hàng tự hủy đơn đặt phòng của bản thân', false),
('GET',    '/stay-manager/bookings',                            'BOOKING_VIEW', 'HOST_BOOKINGS', 'product-service', 'Xem danh sách đơn đặt phòng', false),
('GET',    '/stay-manager/bookings/*',                          'BOOKING_VIEW', 'HOST_BOOKINGS', 'product-service', 'Xem chi tiết đơn đặt phòng', false),
('POST',   '/stay-manager/bookings',                            'BOOKING_CREATE', 'HOST_BOOKINGS', 'product-service', 'Tạo đơn đặt phòng', false),
('PUT',    '/stay-manager/bookings/*',                          'BOOKING_EDIT,BOOKING_CREATE', 'HOST_BOOKINGS', 'product-service', 'Cập nhật đơn đặt phòng', false),
('PUT',    '/stay-manager/bookings/*/status',                   'BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CREATE,BOOKING_CANCEL', 'HOST_BOOKINGS', 'product-service', 'Đổi trạng thái đơn (check-in/out/hủy)', false),
('PUT',    '/stay-manager/bookings/*/checkin',                  'BOOKING_CHECKIN', 'HOST_BOOKINGS', 'product-service', 'Check-in nhận phòng', false),
('PATCH',  '/stay-manager/bookings/**',                         'BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CREATE', 'HOST_BOOKINGS', 'product-service', 'Cập nhật trạng thái đơn (PATCH)', false),
('DELETE', '/stay-manager/bookings/*',                          'BOOKING_CANCEL', 'HOST_BOOKINGS', 'product-service', 'Hủy / xóa đơn đặt phòng', false),

-- SERVICES & MINIBAR (HOST_SERVICES)
('GET',    '/stay-manager/services',                            'SERVICE_VIEW',         'HOST_SERVICES', 'product-service', 'Xem catalog dịch vụ minibar', false),
('GET',    '/stay-manager/services/*',                          'SERVICE_VIEW',         'HOST_SERVICES', 'product-service', 'Xem chi tiết dịch vụ minibar', false),
('POST',   '/stay-manager/services',                            'SERVICE_ITEM_CREATE',  'HOST_SERVICES', 'product-service', 'Thêm món vào menu dịch vụ', false),
('PUT',    '/stay-manager/services/*',                          'SERVICE_ITEM_EDIT',    'HOST_SERVICES', 'product-service', 'Sửa thông tin/giá dịch vụ', false),
('DELETE', '/stay-manager/services/*',                          'SERVICE_ITEM_DELETE',  'HOST_SERVICES', 'product-service', 'Xóa món khỏi menu dịch vụ', false),
('GET',    '/stay-manager/service-orders',                      'SERVICE_VIEW',         'HOST_SERVICES', 'product-service', 'Xem lịch sử gọi món dịch vụ', false),
('POST',   '/stay-manager/service-orders',                      'SERVICE_ORDER_CREATE', 'HOST_SERVICES', 'product-service', 'Tạo đơn gọi dịch vụ tại phòng', false),
('POST',   '/stay-manager/service-orders/batch',                'SERVICE_ORDER_CREATE', 'HOST_SERVICES', 'product-service', 'Tạo hàng loạt đơn gọi dịch vụ', false),
('PUT',    '/stay-manager/service-orders/*/status',             'SERVICE_ORDER_CREATE,SERVICE_ITEM_EDIT', 'HOST_SERVICES', 'product-service', 'Cập nhật trạng thái order dịch vụ', false),

-- MARKETPLACE LISTINGS (HOST_MARKETPLACE)
('POST',   '/stay-manager/marketplace-listings',                'ROOM_MARKETPLACE_POST', 'HOST_MARKETPLACE', 'product-service', 'Đăng phòng lên sàn SmartStay', false),
('PUT',    '/stay-manager/marketplace-listings/*',              'MARKETPLACE_EDIT',      'HOST_MARKETPLACE', 'product-service', 'Sửa tin đăng bán trên sàn', false),
('PUT',    '/stay-manager/marketplace-listings/*/toggle-online','MARKETPLACE_EDIT',      'HOST_MARKETPLACE', 'product-service', 'Bật/tắt hiển thị tin đăng sàn', false),
('PUT',    '/stay-manager/marketplace-listings/*/boost',        'MARKETPLACE_EDIT',      'HOST_MARKETPLACE', 'product-service', 'Đẩy top tin đăng sàn', false),
('DELETE', '/stay-manager/marketplace-listings/*',              'MARKETPLACE_DELETE',    'HOST_MARKETPLACE', 'product-service', 'Gỡ/xóa tin đăng trên sàn', false),
('POST',   '/marketplace-listings',                             'ROOM_MARKETPLACE_POST', 'HOST_MARKETPLACE', 'product-service', 'Đăng phòng lên sàn (legacy)', false),
('PUT',    '/marketplace-listings/*',                           'MARKETPLACE_EDIT',      'HOST_MARKETPLACE', 'product-service', 'Sửa tin đăng sàn (legacy)', false),
('DELETE', '/marketplace-listings/*',                           'MARKETPLACE_DELETE',    'HOST_MARKETPLACE', 'product-service', 'Xóa tin đăng sàn (legacy)', false),

-- PRICING & VOUCHERS (HOST_PRICING)
('GET',    '/stay-manager/vouchers',                            'PRICING_VIEW',           'HOST_PRICING', 'product-service', 'Xem danh sách mã giảm giá', false),
('POST',   '/stay-manager/vouchers',                            'PRICING_VOUCHER_CREATE', 'HOST_PRICING', 'product-service', 'Tạo mã giảm giá mới', false),
('DELETE', '/stay-manager/vouchers/*',                          'PRICING_VOUCHER_DELETE', 'HOST_PRICING', 'product-service', 'Xóa mã giảm giá', false),
('GET',    '/stay-manager/pricing-rules',                       'PRICING_VIEW',           'HOST_PRICING', 'product-service', 'Xem quy tắc giá linh hoạt', false),
('PUT',    '/stay-manager/pricing-rules/*',                     'PRICING_RULE_UPDATE',    'HOST_PRICING', 'product-service', 'Cập nhật quy tắc giá linh hoạt', false),

-- FINANCIAL LEDGER (HOST_LEDGER)
('GET',    '/stay-manager/transactions',                        'FINANCE_VIEW',                                  'HOST_LEDGER', 'product-service', 'Xem sổ quỹ thu/chi', false),
('POST',   '/stay-manager/transactions',                        'FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE', 'HOST_LEDGER', 'product-service', 'Tạo phiếu thu / phiếu chi', false),
('DELETE', '/stay-manager/transactions/*',                      'FINANCE_DELETE',                                'HOST_LEDGER', 'product-service', 'Xóa giao dịch sổ quỹ', false),

-- LEASES (HOST_LEASES)
('GET',    '/stay-manager/leases',                              'LEASE_VIEW',   'HOST_LEASES', 'product-service', 'Xem danh sách hợp đồng thuê', false),
('POST',   '/stay-manager/leases',                              'LEASE_CREATE', 'HOST_LEASES', 'product-service', 'Tạo hợp đồng thuê mới', false),
('DELETE', '/stay-manager/leases/*',                            'LEASE_DELETE', 'HOST_LEASES', 'product-service', 'Xóa hợp đồng thuê', false),

-- MAINTENANCE & HOUSEKEEPING (HOST_HOUSEKEEPING)
('GET',    '/stay-manager/maintenance-tickets',                 'HOUSEKEEPING_VIEW',                     'HOST_HOUSEKEEPING', 'product-service', 'Xem phiếu bảo trì / buồng phòng', false),
('POST',   '/stay-manager/maintenance-tickets',                 'MAINTENANCE_CREATE',                    'HOST_HOUSEKEEPING', 'product-service', 'Tạo phiếu báo hỏng / bảo trì', false),
('PUT',    '/stay-manager/maintenance-tickets/*/status',        'MAINTENANCE_RESOLVE,HOUSEKEEPING_DONE', 'HOST_HOUSEKEEPING', 'product-service', 'Cập nhật trạng thái phiếu bảo trì', false),
('PUT',    '/stay-manager/maintenance-tickets/*',               'MAINTENANCE_RESOLVE',                   'HOST_HOUSEKEEPING', 'product-service', 'Cập nhật phiếu bảo trì', false),
('PATCH',  '/stay-manager/maintenance-tickets/**',              'HOUSEKEEPING_DONE',                     'HOST_HOUSEKEEPING', 'product-service', 'Hoàn tất dọn phòng (PATCH)', false),

-- INVOICES & ANALYTICS
('GET',    '/stay-manager/invoices',                            'BOOKING_VIEW,FINANCE_VIEW',               NULL, 'product-service', 'Xem danh sách hóa đơn', false),
('POST',   '/stay-manager/invoices',                            'BOOKING_CHECKOUT,FINANCE_RECEIPT_CREATE', NULL, 'product-service', 'Xuất hóa đơn / checkout', false),
('GET',    '/stay-manager/analytics',                           'ANALYTICS_VIEW',                          'HOST_DASHBOARD_ANALYTICS', 'product-service', 'Xem báo cáo thống kê', false),
('GET',    '/stay-manager/analytics/export',                    'ANALYTICS_EXPORT',                        'HOST_DASHBOARD_ANALYTICS', 'product-service', 'Xuất file báo cáo thống kê', false),

-- MEDIA UPLOAD
('POST',   '/media/images/upload',                              'ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL', NULL, 'product-service', 'Tải ảnh lên server', false),
('POST',   '/media/thumbnails/upload',                          'ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL', NULL, 'product-service', 'Tải thumbnail lên server', false),
('POST',   '/media/videos/upload',                              'ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL', NULL, 'product-service', 'Tải video tour phòng lên server', false),
('POST',   '/media/upload',                                     'ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL', NULL, 'product-service', 'Tải file media lên server', false),

-- JOB SERVICE
('POST',   '/jobs/import/rooms',                                'ROOM_IMPORT_EXCEL',           'HOST_ROOMS', 'job-service', 'Nhập danh sách phòng từ file Excel', false),
('POST',   '/jobs/submit',                                      'ROOM_IMPORT_EXCEL',           'HOST_ROOMS', 'job-service', 'Gửi batch job bất đồng bộ', false),
('GET',    '/jobs/template/rooms',                              'ROOM_VIEW,ROOM_IMPORT_EXCEL', 'HOST_ROOMS', 'job-service', 'Tải file mẫu Excel nhập phòng', false),
('GET',    '/jobs/history',                                     'ROOM_VIEW,ROOM_IMPORT_EXCEL', 'HOST_ROOMS', 'job-service', 'Xem lịch sử batch job', false),
('GET',    '/jobs/*',                                           'ROOM_VIEW,ROOM_IMPORT_EXCEL', 'HOST_ROOMS', 'job-service', 'Theo dõi tiến độ batch job', false),

-- PAYMENT & FINANCE SERVICE
('POST',   '/payments',                                         'AUTHENTICATED', NULL, 'payment-service', 'Khởi tạo giao dịch thanh toán', false),
('GET',    '/payments/*',                                       'AUTHENTICATED', NULL, 'payment-service', 'Tra cứu trạng thái thanh toán', false),
('GET',    '/finance/platform-settings',                        'AUTHENTICATED', NULL, 'payment-service', 'Đọc cấu hình hoa hồng / thuế sàn', false),
('POST',   '/finance/platform-settings',                        'SYSTEM_CONFIG_FULL,COMMISSION_FULL', NULL, 'payment-service', 'Cập nhật cấu hình hoa hồng & phí sàn', false),
('GET',    '/finance/platform-settings/history',                'SYSTEM_CONFIG_FULL,COMMISSION_FULL,PAYMENT_FULL', NULL, 'payment-service', 'Lịch sử cấu hình phí sàn', false),
('GET',    '/finance/admin/**',                                 'PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,REPORT_FULL', NULL, 'payment-service', 'Dashboard & công nợ tài chính toàn sàn', false),
('GET',    '/finance/host/*/dashboard',                         'FINANCE_VIEW,ANALYTICS_VIEW,PAYMENT_FULL', NULL, 'payment-service', 'Dashboard tài chính của Host', false),
('GET',    '/finance/host/*/amount-due',                        'FINANCE_VIEW,PAYMENT_FULL', NULL, 'payment-service', 'Danh sách công nợ hoa hồng của Host', false),
('POST',   '/finance/host/pay-commission',                      'FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,SETTLEMENT_FULL', NULL, 'payment-service', 'Host thanh toán quyết toán hoa hồng', false),
('POST',   '/finance/calculate-commission',                     'AUTHENTICATED', NULL, 'payment-service', 'Tính toán hoa hồng & thuế', false),
('GET',    '/finance/commission-rules',                         'COMMISSION_VIEW,COMMISSION_FULL,FINANCE_VIEW', NULL, 'payment-service', 'Xem quy tắc hoa hồng', false),
('POST',   '/finance/commission-rules',                         'COMMISSION_FULL', NULL, 'payment-service', 'Tạo/sửa quy tắc hoa hồng', false),
('DELETE', '/finance/commission-rules/*',                       'COMMISSION_FULL', NULL, 'payment-service', 'Xóa quy tắc hoa hồng', false),
('GET',    '/finance/tax-rules',                                'COMMISSION_VIEW,COMMISSION_FULL,FINANCE_VIEW', NULL, 'payment-service', 'Xem quy tắc thuế', false),
('POST',   '/finance/tax-rules',                                'COMMISSION_FULL,SYSTEM_CONFIG_FULL', NULL, 'payment-service', 'Tạo/sửa quy tắc thuế', false),
('DELETE', '/finance/tax-rules/*',                              'COMMISSION_FULL,SYSTEM_CONFIG_FULL', NULL, 'payment-service', 'Xóa quy tắc thuế', false),
('GET',    '/finance/ledger',                                   'FINANCE_VIEW,PAYMENT_FULL,SETTLEMENT_FULL', NULL, 'payment-service', 'Xem sổ cái tài chính', false),
('GET',    '/finance/settlements',                              'FINANCE_VIEW,SETTLEMENT_FULL,PAYMENT_FULL', NULL, 'payment-service', 'Xem danh sách đối soát / payout', false),
('PUT',    '/finance/settlements/*/approve',                    'SETTLEMENT_FULL', NULL, 'payment-service', 'Duyệt giải ngân payout', false),
('GET',    '/finance/reconciliations',                          'PAYMENT_FULL,SETTLEMENT_FULL,REPORT_FULL', NULL, 'payment-service', 'Xem đối soát thanh toán', false),

-- USER MANAGEMENT & RBAC SERVICE
('GET',    '/agent-rbac',                                       'AUTHENTICATED', NULL, 'user-service', 'Đọc ma trận phân quyền của cơ sở', false),
('GET',    '/agent-rbac/check',                                 'AUTHENTICATED', NULL, 'user-service', 'Kiểm tra quyền action từ DB', false),
('POST',   '/agent-rbac',                                       'STAFF_EDIT,SYSTEM_CONFIG_FULL', 'HOST_STAFF_MANAGEMENT', 'user-service', 'Lưu / cập nhật cấu hình vai trò cơ sở', false),
('DELETE', '/agent-rbac/*',                                     'STAFF_DELETE,SYSTEM_CONFIG_FULL', 'HOST_STAFF_MANAGEMENT', 'user-service', 'Xóa vai trò tùy chỉnh cơ sở', false),
('POST',   '/agent-rbac/reset',                                 'STAFF_EDIT,SYSTEM_CONFIG_FULL', 'HOST_STAFF_MANAGEMENT', 'user-service', 'Khôi phục ma trận phân quyền mặc định', false),
('GET',    '/platform-rbac',                                    'AUTHENTICATED', NULL, 'user-service', 'Xem danh sách vai trò cấp sàn', false),
('POST',   '/platform-rbac',                                    'SYSTEM_CONFIG_FULL', NULL, 'user-service', 'Tạo/sửa vai trò cấp sàn', false),
('DELETE', '/platform-rbac/*',                                  'SYSTEM_CONFIG_FULL', NULL, 'user-service', 'Xóa vai trò cấp sàn', false),
('GET',    '/permissions/endpoint-map',                         'PUBLIC', NULL, 'user-service', 'Tải endpoint-map (nội bộ/gateway)', true),
('GET',    '/permissions/rbac-snapshot',                        'PUBLIC', NULL, 'user-service', 'Tải snapshot RBAC toàn hệ thống', true),
('GET',    '/permissions/endpoints',                            'SYSTEM_CONFIG_FULL,STAFF_VIEW', NULL, 'user-service', 'Xem bảng cấu hình API endpoint permissions', false),
('POST',   '/permissions/endpoints',                            'SYSTEM_CONFIG_FULL', NULL, 'user-service', 'Thêm/cập nhật rule API endpoint permission', false),
('PUT',    '/permissions/endpoints/*',                          'SYSTEM_CONFIG_FULL', NULL, 'user-service', 'Cập nhật rule API endpoint permission theo ID', false),
('DELETE', '/permissions/endpoints/*',                          'SYSTEM_CONFIG_FULL', NULL, 'user-service', 'Xóa rule API endpoint permission', false),
('POST',   '/permissions/sync',                                 'SYSTEM_CONFIG_FULL', NULL, 'user-service', 'Đồng bộ nóng cache RBAC trên Gateway', false),
('GET',    '/users/public/**',                                  'PUBLIC', NULL, 'user-service', 'Hồ sơ công khai người dùng', true),
('GET',    '/users/*/followers',                                'PUBLIC', NULL, 'user-service', 'Danh sách người theo dõi', true),
('GET',    '/users/*/following',                                'PUBLIC', NULL, 'user-service', 'Danh sách đang theo dõi', true),
('GET',    '/users/*/follow-stats',                             'PUBLIC', NULL, 'user-service', 'Thống kê theo dõi', true),
('POST',   '/users/follow/*',                                   'AUTHENTICATED', NULL, 'user-service', 'Theo dõi người dùng / cơ sở', false),
('DELETE', '/users/unfollow/*',                                 'AUTHENTICATED', NULL, 'user-service', 'Bỏ theo dõi người dùng / cơ sở', false),
('POST',   '/users/upgrade-requests',                           'PUBLIC', NULL, 'user-service', 'Gửi yêu cầu nâng cấp thành Chủ Cơ Sở', true),
('GET',    '/users/upgrade-requests/my-status',                 'AUTHENTICATED', NULL, 'user-service', 'Xem trạng thái yêu cầu nâng cấp của bản thân', false),
('GET',    '/users/upgrade-requests',                           'AGENT_VIEW,AGENT_FULL,USER_VIEW,USER_FULL', NULL, 'user-service', 'Xem danh sách yêu cầu nâng cấp Host', false),
('PUT',    '/users/upgrade-requests/*/approve',                 'AGENT_FULL', NULL, 'user-service', 'Phê duyệt yêu cầu nâng cấp Host', false),
('PUT',    '/users/upgrade-requests/*/reject',                  'AGENT_FULL', NULL, 'user-service', 'Từ chối yêu cầu nâng cấp Host', false),
('GET',    '/users/agents/hierarchy',                           'AGENT_VIEW,AGENT_FULL,STAFF_VIEW', NULL, 'user-service', 'Xem cấu trúc cây đại lý & nhân viên', false),
('GET',    '/users/agents/*/staff',                             'STAFF_VIEW,AGENT_VIEW,AGENT_FULL', NULL, 'user-service', 'Xem danh sách nhân viên của cơ sở', false),
('POST',   '/users/agents/*/staff',                             'STAFF_CREATE,AGENT_FULL', NULL, 'user-service', 'Tạo tài khoản nhân viên mới cho cơ sở', false),
('GET',    '/users/search',                                     'USER_VIEW,USER_FULL,STAFF_VIEW', NULL, 'user-service', 'Tìm kiếm tài khoản người dùng', false),
('GET',    '/users',                                            'USER_VIEW,USER_FULL', NULL, 'user-service', 'Xem toàn bộ danh sách tài khoản', false),
('GET',    '/users/username/*',                                 'AUTHENTICATED', NULL, 'user-service', 'Xem thông tin user theo username', false),
('POST',   '/users/change-password',                            'AUTHENTICATED', NULL, 'user-service', 'Người dùng tự đổi mật khẩu tài khoản', false),
('GET',    '/users/*',                                          'AUTHENTICATED', NULL, 'user-service', 'Xem thông tin user theo ID', false),
('PUT',    '/users/*',                                          'AUTHENTICATED', NULL, 'user-service', 'Cập nhật thông tin tài khoản', false),
('PUT',    '/users/*/activate',                                 'USER_FULL,STAFF_EDIT', NULL, 'user-service', 'Kích hoạt tài khoản', false),
('PUT',    '/users/*/deactivate',                               'USER_FULL,STAFF_DELETE', NULL, 'user-service', 'Khóa tài khoản', false),
('PUT',    '/users/*/permissions',                              'USER_FULL,STAFF_EDIT', NULL, 'user-service', 'Cập nhật quyền riêng tài khoản', false),
('DELETE', '/users/*',                                          'USER_FULL,STAFF_DELETE', NULL, 'user-service', 'Xóa tài khoản', false),

-- NOTIFICATION SERVICE
('GET',    '/notifications/stream/*',                           'PUBLIC', NULL, 'notification-service', 'SSE stream thông báo thời gian thực (EventSource)', true),
('GET',    '/notifications/**',                                 'AUTHENTICATED', NULL, 'notification-service', 'Xem danh sách & đếm thông báo chưa đọc', false),
('PUT',    '/notifications/**',                                 'AUTHENTICATED', NULL, 'notification-service', 'Đánh dấu đã đọc thông báo', false),
('POST',   '/notifications',                                    'AUTHENTICATED', NULL, 'notification-service', 'Gửi thông báo', false),
('DELETE', '/notifications/*',                                  'AUTHENTICATED', NULL, 'notification-service', 'Xóa thông báo', false),

-- FINDER SERVICE (ADMIN ONLY)
('GET',    '/finder/**',                                        'SYSTEM_CONFIG_FULL,AUDIT_LOG_FULL', NULL, 'finder-service', 'Xem file log & cấu hình hệ thống (Finder)', false),
('POST',   '/finder/**',                                        'SYSTEM_CONFIG_FULL', NULL, 'finder-service', 'Tạo thư mục / ghi log hệ thống (Finder)', false),
('PUT',    '/finder/**',                                        'SYSTEM_CONFIG_FULL', NULL, 'finder-service', 'Đổi tên file/thư mục (Finder)', false),
('DELETE', '/finder/**',                                        'SYSTEM_CONFIG_FULL', NULL, 'finder-service', 'Xóa file/thư mục (Finder)', false)

ON CONFLICT (http_method, url_pattern) DO UPDATE
    SET required_action = EXCLUDED.required_action,
        required_module = EXCLUDED.required_module,
        service_name    = EXCLUDED.service_name,
        is_public       = EXCLUDED.is_public,
        description     = EXCLUDED.description;
