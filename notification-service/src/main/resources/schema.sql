-- ============================================================================
-- NOTIFICATION SERVICE DATABASE SCHEMA & INITIAL SETUP
-- Database: streamhub_notifications
-- ============================================================================

CREATE TABLE IF NOT EXISTS notifications (
    id BIGSERIAL PRIMARY KEY,
    recipient_username VARCHAR(64) NOT NULL,
    sender_username VARCHAR(64),
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(32) NOT NULL DEFAULT 'SYSTEM',
    icon VARCHAR(128) DEFAULT 'fas fa-bell text-warning',
    bg_class VARCHAR(128) DEFAULT 'bg-warning bg-opacity-20',
    target_url VARCHAR(255),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_notifications_recipient ON notifications(recipient_username);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(is_read);
