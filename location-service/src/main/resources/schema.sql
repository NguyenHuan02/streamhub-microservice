-- Standalone Location & Postal Code Database Schema (location_db)
-- International-ready (country_code = 'VN' default) with 2-tier administrative hierarchy + Postal Codes

CREATE TABLE IF NOT EXISTS provinces (
    code VARCHAR(10) PRIMARY KEY,
    country_code VARCHAR(5) NOT NULL DEFAULT 'VN',
    name VARCHAR(150) NOT NULL,
    name_en VARCHAR(150),
    full_name VARCHAR(200) NOT NULL,
    full_name_en VARCHAR(200),
    code_name VARCHAR(150),
    administrative_unit VARCHAR(100),
    postcode_prefix VARCHAR(100),
    default_postcode VARCHAR(10),
    search_text VARCHAR(500),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS wards (
    code VARCHAR(15) PRIMARY KEY,
    country_code VARCHAR(5) NOT NULL DEFAULT 'VN',
    province_code VARCHAR(10) NOT NULL REFERENCES provinces(code) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    name_en VARCHAR(150),
    full_name VARCHAR(200) NOT NULL,
    full_name_en VARCHAR(200),
    code_name VARCHAR(150),
    administrative_unit VARCHAR(100),
    postcode VARCHAR(10),
    search_text VARCHAR(500),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS hamlets (
    id BIGSERIAL PRIMARY KEY,
    country_code VARCHAR(5) NOT NULL DEFAULT 'VN',
    code VARCHAR(40) UNIQUE,
    ward_code VARCHAR(15) NOT NULL REFERENCES wards(code) ON DELETE CASCADE,
    province_code VARCHAR(10) NOT NULL REFERENCES provinces(code) ON DELETE CASCADE,
    name VARCHAR(180) NOT NULL,
    hamlet_type VARCHAR(50) NOT NULL DEFAULT 'THÔN',
    full_name VARCHAR(220) NOT NULL,
    postcode VARCHAR(10),
    search_text VARCHAR(500),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS location_sync_logs (
    id BIGSERIAL PRIMARY KEY,
    country_code VARCHAR(5) NOT NULL DEFAULT 'VN',
    source VARCHAR(255) NOT NULL,
    dataset_version VARCHAR(50),
    latest_decree VARCHAR(120),
    provinces_count INT DEFAULT 0,
    wards_count INT DEFAULT 0,
    hamlets_count INT DEFAULT 0,
    status VARCHAR(30) NOT NULL,
    message TEXT,
    synced_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_provinces_country ON provinces (country_code);
CREATE INDEX IF NOT EXISTS idx_provinces_search ON provinces (search_text);
CREATE INDEX IF NOT EXISTS idx_wards_province ON wards (province_code);
CREATE INDEX IF NOT EXISTS idx_wards_postcode ON wards (postcode);
CREATE INDEX IF NOT EXISTS idx_wards_search ON wards (search_text);
CREATE INDEX IF NOT EXISTS idx_hamlets_ward ON hamlets (ward_code);
CREATE INDEX IF NOT EXISTS idx_hamlets_province ON hamlets (province_code);
CREATE INDEX IF NOT EXISTS idx_hamlets_postcode ON hamlets (postcode);
CREATE INDEX IF NOT EXISTS idx_hamlets_search ON hamlets (search_text);
CREATE UNIQUE INDEX IF NOT EXISTS uq_hamlets_ward_fullname ON hamlets (ward_code, LOWER(full_name));
