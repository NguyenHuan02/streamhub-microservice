-- ============================================================================
-- USER MANAGEMENT SERVICE DATABASE SCHEMA & INITIAL SETUP
-- Database: streamhub_users
-- ============================================================================

CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(64) UNIQUE NOT NULL,
    email VARCHAR(128) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(64),
    last_name VARCHAR(64),
    phone_number VARCHAR(32),
    birth_date DATE,
    role VARCHAR(32) NOT NULL DEFAULT 'USER',
    sub_role VARCHAR(64),
    permissions VARCHAR(2048),
    parent_agent_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    property_id BIGINT,
    property_name VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    is_email_verified BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS agent_role_configs (
    id BIGSERIAL PRIMARY KEY,
    agent_username VARCHAR(64) NOT NULL,
    role_code VARCHAR(64) NOT NULL,
    role_name VARCHAR(128) NOT NULL,
    description TEXT,
    color VARCHAR(32) DEFAULT '#38bdf8',
    icon VARCHAR(64) DEFAULT 'fa-user-gear',
    data_scope VARCHAR(64) DEFAULT 'ASSIGNED_PROPERTY',
    allowed_modules TEXT NOT NULL,
    allowed_actions TEXT DEFAULT '',
    is_custom BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_agent_role_master UNIQUE(agent_username, role_code)
);

CREATE TABLE IF NOT EXISTS platform_role_configs (
    id BIGSERIAL PRIMARY KEY,
    role_code VARCHAR(64) UNIQUE NOT NULL,
    role_name VARCHAR(128) NOT NULL,
    category VARCHAR(32) DEFAULT 'PLATFORM',
    scope VARCHAR(64) DEFAULT 'ALL',
    description TEXT,
    color VARCHAR(32) DEFAULT '#fbbf24',
    icon VARCHAR(64) DEFAULT 'fa-crown',
    permissions TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS agent_upgrade_requests (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT,
    username VARCHAR(64) NOT NULL,
    full_name VARCHAR(128),
    email VARCHAR(128),
    phone VARCHAR(32),
    channel_name VARCHAR(255),
    property_name VARCHAR(255),
    property_type VARCHAR(32) DEFAULT 'HOTEL',
    city VARCHAR(64) DEFAULT 'Việt Nam',
    address TEXT,
    reason TEXT,
    status VARCHAR(32) DEFAULT 'PENDING',
    admin_note TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_upgrade_req_status ON agent_upgrade_requests(status);

-- ============================================================================
-- API ENDPOINT PERMISSIONS TABLE — DB-driven RBAC URL mapping
-- Mỗi row: (http_method, url_pattern) → required_action
-- Gateway load bảng này lúc khởi động, cache trong memory, check mỗi request
-- ============================================================================
CREATE TABLE IF NOT EXISTS api_endpoint_permissions (
    id BIGSERIAL PRIMARY KEY,
    http_method  VARCHAR(10)  NOT NULL,
    url_pattern  VARCHAR(255) NOT NULL,
    required_action VARCHAR(255) NOT NULL,
    required_module VARCHAR(64),
    service_name VARCHAR(64)  DEFAULT 'product-service',
    description  TEXT,
    is_public    BOOLEAN      DEFAULT FALSE,
    created_at   TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_endpoint_permission UNIQUE(http_method, url_pattern)
);

ALTER TABLE api_endpoint_permissions ADD COLUMN IF NOT EXISTS required_module VARCHAR(64);
ALTER TABLE api_endpoint_permissions ALTER COLUMN required_action TYPE VARCHAR(255);
