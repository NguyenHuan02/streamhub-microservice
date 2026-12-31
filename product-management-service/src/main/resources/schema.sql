-- ============================================================================
-- PRODUCT MANAGEMENT SERVICE DATABASE SCHEMA & INITIAL SETUP
-- Database: postgres (Stay Manager Core)
-- ============================================================================

-- Properties
CREATE TABLE IF NOT EXISTS properties (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    property_type VARCHAR(32) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(64) NOT NULL,
    phone VARCHAR(32),
    total_rooms INT DEFAULT 0,
    agent_id BIGINT,
    facilities TEXT,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Rooms
CREATE TABLE IF NOT EXISTS rooms (
    id BIGSERIAL PRIMARY KEY,
    property_id BIGINT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    room_number VARCHAR(32) NOT NULL,
    floor INT DEFAULT 1,
    room_type VARCHAR(32) NOT NULL,
    room_type_id BIGINT,
    status VARCHAR(32) NOT NULL DEFAULT 'AVAILABLE',
    base_price NUMERIC(15, 2) NOT NULL,
    electricity_rate NUMERIC(10, 2) DEFAULT 3500.00,
    water_rate NUMERIC(10, 2) DEFAULT 25000.00,
    amenities VARCHAR(512),
    image_url TEXT,
    gallery_images TEXT,
    video_url TEXT,
    description TEXT,
    area_m2 DOUBLE PRECISION,
    max_occupants INT DEFAULT 2,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Amenities
CREATE TABLE IF NOT EXISTS amenities (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(128) NOT NULL,
    icon VARCHAR(64) DEFAULT 'fa-check',
    category VARCHAR(64) DEFAULT 'CUSTOM',
    is_custom BOOLEAN DEFAULT FALSE,
    property_id BIGINT REFERENCES properties(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Customers
CREATE TABLE IF NOT EXISTS customers (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(128) NOT NULL,
    phone VARCHAR(32) NOT NULL,
    email VARCHAR(128),
    identity_card VARCHAR(32),
    address VARCHAR(255),
    license_plate VARCHAR(32),
    nationality VARCHAR(64) DEFAULT 'Việt Nam',
    stay_date VARCHAR(32),
    room_number VARCHAR(32),
    tier VARCHAR(32) DEFAULT 'REGULAR',
    police_reported BOOLEAN DEFAULT TRUE,
    total_stays INT DEFAULT 1,
    total_spend NUMERIC(15, 2) DEFAULT 0,
    notes TEXT,
    agent_id BIGINT,
    property_id BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Bookings
CREATE TABLE IF NOT EXISTS bookings (
    id BIGSERIAL PRIMARY KEY,
    room_id BIGINT NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
    room_number VARCHAR(32),
    customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    customer_name VARCHAR(128),
    customer_phone VARCHAR(32),
    customer_identity VARCHAR(32),
    booking_type VARCHAR(32) NOT NULL DEFAULT 'DAILY',
    check_in_date VARCHAR(32) NOT NULL,
    check_out_date VARCHAR(32),
    nights_count INT DEFAULT 1,
    base_price NUMERIC(15, 2),
    original_stay_amount NUMERIC(15, 2),
    voucher_code VARCHAR(64),
    discount_amount NUMERIC(15, 2) DEFAULT 0,
    pricing_breakdown TEXT,
    total_amount NUMERIC(15, 2) NOT NULL,
    deposit NUMERIC(15, 2) DEFAULT 0,
    deposit_paid NUMERIC(15, 2) DEFAULT 0,
    status VARCHAR(32) NOT NULL DEFAULT 'CONFIRMED',
    notes VARCHAR(512),
    agent_id BIGINT,
    property_id BIGINT,
    created_by_user VARCHAR(128),
    updated_by_user VARCHAR(128),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Invoices
CREATE TABLE IF NOT EXISTS invoices (
    id BIGSERIAL PRIMARY KEY,
    booking_id BIGINT REFERENCES bookings(id) ON DELETE SET NULL,
    room_id BIGINT NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
    room_number VARCHAR(32),
    customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    customer_name VARCHAR(128),
    billing_month VARCHAR(16) NOT NULL,
    base_price NUMERIC(15, 2),
    weekend_price NUMERIC(15, 2),
    holiday_surcharge_percent INT DEFAULT 0,
    nights_count INT DEFAULT 1,
    room_charge NUMERIC(15, 2) NOT NULL,
    voucher_id BIGINT,
    voucher_code VARCHAR(64),
    discount_amount NUMERIC(15, 2) DEFAULT 0,
    pricing_breakdown TEXT,
    service_orders_summary TEXT,
    service_fee NUMERIC(15, 2) DEFAULT 0,
    old_electric_reading INT DEFAULT 0,
    new_electric_reading INT DEFAULT 0,
    electric_cost NUMERIC(15, 2) DEFAULT 0,
    old_water_reading INT DEFAULT 0,
    new_water_reading INT DEFAULT 0,
    water_cost NUMERIC(15, 2) DEFAULT 0,
    deposit_deducted NUMERIC(15, 2) DEFAULT 0,
    total_amount NUMERIC(15, 2) NOT NULL,
    payment_method VARCHAR(32) DEFAULT 'CASH',
    payment_note VARCHAR(512),
    status VARCHAR(32) DEFAULT 'PAID',
    due_date VARCHAR(32),
    agent_id BIGINT,
    property_id BIGINT,
    created_by_user VARCHAR(128),
    updated_by_user VARCHAR(128),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Service Items (Minibar & F&B)
CREATE TABLE IF NOT EXISTS service_items (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(32) NOT NULL,
    price NUMERIC(15, 2) NOT NULL,
    unit VARCHAR(32) NOT NULL,
    icon VARCHAR(64) NOT NULL,
    description VARCHAR(1024),
    agent_id BIGINT,
    property_id BIGINT,
    property_name VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Service Orders
CREATE TABLE IF NOT EXISTS service_orders (
    id BIGSERIAL PRIMARY KEY,
    room_number VARCHAR(32) NOT NULL,
    customer_name VARCHAR(128) NOT NULL,
    item_name VARCHAR(255) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price NUMERIC(15, 2) NOT NULL,
    total_price NUMERIC(15, 2) NOT NULL,
    ordered_at VARCHAR(32),
    status VARCHAR(32) NOT NULL DEFAULT 'DELIVERED',
    agent_id BIGINT,
    property_id BIGINT,
    created_by_user VARCHAR(128),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Lease Contracts
CREATE TABLE IF NOT EXISTS lease_contracts (
    id BIGSERIAL PRIMARY KEY,
    contract_code VARCHAR(64) NOT NULL,
    room_number VARCHAR(32) NOT NULL,
    tenant_name VARCHAR(128) NOT NULL,
    phone VARCHAR(32) NOT NULL,
    identity_card VARCHAR(32) NOT NULL,
    start_date VARCHAR(32) NOT NULL,
    end_date VARCHAR(32) NOT NULL,
    monthly_rent NUMERIC(15, 2) NOT NULL,
    deposit_amount NUMERIC(15, 2) NOT NULL,
    payment_cycle_months INT DEFAULT 1,
    status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
    agent_id BIGINT,
    property_id BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Maintenance Tickets
CREATE TABLE IF NOT EXISTS maintenance_tickets (
    id BIGSERIAL PRIMARY KEY,
    room_number VARCHAR(32) NOT NULL,
    issue_title VARCHAR(255) NOT NULL,
    priority VARCHAR(32) DEFAULT 'NORMAL',
    status VARCHAR(32) DEFAULT 'PENDING',
    technician_name VARCHAR(128),
    estimated_cost NUMERIC(15, 2) DEFAULT 0,
    reported_date VARCHAR(32),
    notes TEXT,
    agent_id BIGINT,
    property_id BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Ledger Transactions
CREATE TABLE IF NOT EXISTS ledger_transactions (
    id BIGSERIAL PRIMARY KEY,
    date VARCHAR(32) NOT NULL,
    description VARCHAR(255) NOT NULL,
    type VARCHAR(32) NOT NULL,
    category VARCHAR(64) NOT NULL,
    amount NUMERIC(15, 2) NOT NULL,
    payment_method VARCHAR(32) DEFAULT 'CASH',
    agent_id BIGINT,
    property_id BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Promotion Vouchers
CREATE TABLE IF NOT EXISTS promotion_vouchers (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(64) NOT NULL,
    discount_percent INT NOT NULL,
    max_discount NUMERIC(15, 2) NOT NULL,
    min_booking_value NUMERIC(15, 2) NOT NULL,
    scope_type VARCHAR(32) NOT NULL,
    usage_limit_type VARCHAR(32) NOT NULL DEFAULT 'TOTAL_TIMES',
    max_usage_count INT DEFAULT 100,
    used_count INT DEFAULT 0,
    valid_from VARCHAR(32) NOT NULL,
    valid_until VARCHAR(32) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
    applied_target_display VARCHAR(255),
    agent_id BIGINT,
    property_id BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Dynamic Price Rules
CREATE TABLE IF NOT EXISTS dynamic_price_rules (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255),
    room_type VARCHAR(64),
    room_type_id BIGINT,
    rule_type VARCHAR(32),
    hourly_price NUMERIC(15, 2),
    weekday_price NUMERIC(15, 2),
    weekend_price NUMERIC(15, 2),
    holiday_surcharge_percent INT DEFAULT 15,
    is_active BOOLEAN DEFAULT TRUE,
    agent_id BIGINT,
    property_id BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Marketplace Listings
CREATE TABLE IF NOT EXISTS marketplace_listings (
    id BIGSERIAL PRIMARY KEY,
    property_id BIGINT,
    room_id BIGINT,
    room_type_id BIGINT,
    room_type_name VARCHAR(128),
    title VARCHAR(255),
    room_number VARCHAR(32),
    property_name VARCHAR(255) NOT NULL,
    property_type VARCHAR(32) NOT NULL,
    room_type VARCHAR(32),
    image_url TEXT,
    gallery_images TEXT,
    video_url TEXT,
    amenities TEXT,
    description TEXT,
    area_m2 DOUBLE PRECISION,
    max_occupants INT DEFAULT 2,
    direct_price NUMERIC(15, 2) DEFAULT 0,
    ota_price NUMERIC(15, 2),
    discount_percent INT DEFAULT 0,
    final_online_price NUMERIC(15, 2),
    is_listed_online BOOLEAN DEFAULT TRUE,
    instant_booking BOOLEAN DEFAULT TRUE,
    views_count INT DEFAULT 0,
    wishlist_count INT DEFAULT 0,
    total_bookings_count INT DEFAULT 0,
    rating DOUBLE PRECISION DEFAULT 5.0,
    reviews_count INT DEFAULT 0,
    rank_badge VARCHAR(64) DEFAULT 'VERIFIED_STAY',
    is_featured_boosted BOOLEAN DEFAULT FALSE,
    commission_rate_percent INT DEFAULT 10,
    cancellation_policy VARCHAR(32) DEFAULT 'FREE_24H',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_rooms_property ON rooms(property_id);
CREATE INDEX IF NOT EXISTS idx_room_types_property ON room_types(property_id);
CREATE INDEX IF NOT EXISTS idx_marketplace_property ON marketplace_listings(property_id);
CREATE INDEX IF NOT EXISTS idx_marketplace_room_type ON marketplace_listings(room_type_id);
CREATE INDEX IF NOT EXISTS idx_dynamic_price_rules_property ON dynamic_price_rules(property_id);
CREATE INDEX IF NOT EXISTS idx_vouchers_property ON promotion_vouchers(property_id);
CREATE INDEX IF NOT EXISTS idx_bookings_room ON bookings(room_id);
CREATE INDEX IF NOT EXISTS idx_bookings_customer ON bookings(customer_id);
CREATE INDEX IF NOT EXISTS idx_invoices_room ON invoices(room_id);
CREATE INDEX IF NOT EXISTS idx_invoices_booking ON invoices(booking_id);
CREATE INDEX IF NOT EXISTS idx_service_orders_room ON service_orders(room_number);
