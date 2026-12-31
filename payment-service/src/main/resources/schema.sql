-- Payments Table
CREATE TABLE IF NOT EXISTS payments (
    id BIGSERIAL PRIMARY KEY,
    transaction_id VARCHAR(64) UNIQUE NOT NULL,
    idempotency_key VARCHAR(128) UNIQUE NOT NULL,
    account_id VARCHAR(64) NOT NULL,
    amount NUMERIC(15, 2) NOT NULL,
    currency VARCHAR(10) NOT NULL,
    status VARCHAR(32) NOT NULL,
    gateway_reference VARCHAR(128),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_payments_idempotency ON payments(idempotency_key);
CREATE INDEX IF NOT EXISTS idx_payments_transaction ON payments(transaction_id);
CREATE INDEX IF NOT EXISTS idx_payments_account ON payments(account_id);

-- Commission Rules Table
CREATE TABLE IF NOT EXISTS commission_rules (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(128) NOT NULL,
    host_id VARCHAR(64),
    commission_type VARCHAR(32) NOT NULL DEFAULT 'PERCENTAGE',
    rate_percent NUMERIC(5, 2) DEFAULT 0,
    fixed_fee NUMERIC(15, 2) DEFAULT 0,
    status VARCHAR(32) DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tax Rules Table
CREATE TABLE IF NOT EXISTS tax_rules (
    id BIGSERIAL PRIMARY KEY,
    tax_type VARCHAR(32) NOT NULL DEFAULT 'VAT',
    rate_percent NUMERIC(5, 2) NOT NULL,
    is_inclusive BOOLEAN DEFAULT false,
    applicable_service VARCHAR(64) NOT NULL DEFAULT 'PLATFORM_COMMISSION',
    country VARCHAR(10) DEFAULT 'VN',
    status VARCHAR(32) DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Financial Ledger (Double-Entry, Immutable)
CREATE TABLE IF NOT EXISTS financial_ledger (
    id BIGSERIAL PRIMARY KEY,
    transaction_id VARCHAR(64) UNIQUE NOT NULL,
    booking_id VARCHAR(64),
    host_id VARCHAR(64),
    user_id VARCHAR(64),
    transaction_type VARCHAR(64) NOT NULL,
    direction VARCHAR(16) NOT NULL,
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    amount NUMERIC(15, 2) NOT NULL,
    tax_amount NUMERIC(15, 2) DEFAULT 0,
    net_amount NUMERIC(15, 2) NOT NULL,
    status VARCHAR(32) NOT NULL,
    reference_type VARCHAR(64),
    reference_id VARCHAR(128),
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_ledger_host ON financial_ledger(host_id);
CREATE INDEX IF NOT EXISTS idx_ledger_booking ON financial_ledger(booking_id);
CREATE INDEX IF NOT EXISTS idx_ledger_type ON financial_ledger(transaction_type);

-- Host Account Balances Table
CREATE TABLE IF NOT EXISTS host_account_balances (
    id BIGSERIAL PRIMARY KEY,
    host_id VARCHAR(64) UNIQUE NOT NULL,
    host_name VARCHAR(128),
    opening_balance NUMERIC(15, 2) DEFAULT 0,
    total_gmv NUMERIC(15, 2) DEFAULT 0,
    commission_due NUMERIC(15, 2) DEFAULT 0,
    tax_due NUMERIC(15, 2) DEFAULT 0,
    payment_received NUMERIC(15, 2) DEFAULT 0,
    refund_adjustment NUMERIC(15, 2) DEFAULT 0,
    net_balance NUMERIC(15, 2) DEFAULT 0,
    currency VARCHAR(10) DEFAULT 'VND',
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Settlements Table
CREATE TABLE IF NOT EXISTS settlements (
    id BIGSERIAL PRIMARY KEY,
    settlement_code VARCHAR(64) UNIQUE NOT NULL,
    host_id VARCHAR(64) NOT NULL,
    host_name VARCHAR(128),
    period_start TIMESTAMP WITH TIME ZONE NOT NULL,
    period_end TIMESTAMP WITH TIME ZONE NOT NULL,
    total_gmv NUMERIC(15, 2) DEFAULT 0,
    total_commission NUMERIC(15, 2) DEFAULT 0,
    total_tax NUMERIC(15, 2) DEFAULT 0,
    amount_due NUMERIC(15, 2) NOT NULL,
    payout_amount NUMERIC(15, 2) DEFAULT 0,
    payment_method VARCHAR(32) DEFAULT 'VIETQR',
    settlement_type VARCHAR(32) NOT NULL DEFAULT 'HOST_PAYABLE_COMMISSION',
    status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
    due_date TIMESTAMP WITH TIME ZONE,
    paid_at TIMESTAMP WITH TIME ZONE,
    note TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Reconciliation Records Table
CREATE TABLE IF NOT EXISTS reconciliation_records (
    id BIGSERIAL PRIMARY KEY,
    reconciliation_code VARCHAR(64) UNIQUE NOT NULL,
    period VARCHAR(32) NOT NULL,
    expected_amount NUMERIC(15, 2) NOT NULL,
    received_amount NUMERIC(15, 2) NOT NULL,
    difference NUMERIC(15, 2) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'MATCHED',
    matched_count INT DEFAULT 0,
    mismatched_count INT DEFAULT 0,
    reconciled_by VARCHAR(64),
    reconciled_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

-- Platform System Settings Table (Versioned & Invalidation pattern: status_flag 1=ACTIVE, 2=INVALIDATED)
CREATE TABLE IF NOT EXISTS platform_system_settings (
    id BIGSERIAL PRIMARY KEY,
    version INT NOT NULL DEFAULT 1,
    default_commission_rate NUMERIC(5, 2) NOT NULL DEFAULT 10.00,
    vat_tax_rate NUMERIC(5, 2) NOT NULL DEFAULT 8.00,
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    auto_payout_enabled BOOLEAN NOT NULL DEFAULT false,
    payout_hold_days INT NOT NULL DEFAULT 3,
    auto_approve_hotel_registration BOOLEAN NOT NULL DEFAULT false,
    max_voucher_discount_rate NUMERIC(5, 2) NOT NULL DEFAULT 40.00,
    support_email VARCHAR(128) DEFAULT 'support@smartstay.vn',
    support_hotline VARCHAR(32) DEFAULT '1900 8899',
    vnpay_enabled BOOLEAN NOT NULL DEFAULT true,
    momo_enabled BOOLEAN NOT NULL DEFAULT true,
    zalopay_enabled BOOLEAN NOT NULL DEFAULT true,
    stripe_enabled BOOLEAN NOT NULL DEFAULT true,
    free_cancel_hours INT NOT NULL DEFAULT 48,
    penalty_percent INT NOT NULL DEFAULT 100,
    status_flag INT NOT NULL DEFAULT 1, -- 1: ACTIVE, 2: INVALIDATED / HISTORICAL
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    invalidated_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX IF NOT EXISTS idx_settings_status ON platform_system_settings(status_flag);
ALTER TABLE platform_system_settings ADD COLUMN IF NOT EXISTS host_payout_time VARCHAR(10) DEFAULT '18:00';
ALTER TABLE platform_system_settings ADD COLUMN IF NOT EXISTS no_show_cancel_host_payout_percent NUMERIC(5, 2) DEFAULT 40.00;
ALTER TABLE platform_system_settings ADD COLUMN IF NOT EXISTS senior_approval_threshold NUMERIC(19, 2) DEFAULT 5000000.00;
ALTER TABLE platform_system_settings ADD COLUMN IF NOT EXISTS require_senior_approval_for_bank_payout BOOLEAN DEFAULT true;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS platform_no_show_share NUMERIC(19, 2) DEFAULT 0;
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS requires_senior_approval BOOLEAN DEFAULT false;
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS submitted_by VARCHAR(80);
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS submitted_at TIMESTAMP;
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS senior_approved_by VARCHAR(80);
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS senior_approved_at TIMESTAMP;
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS approval_note TEXT;

-- Schema Evolutions (Idempotent for existing PostgreSQL tables)
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS bank_name VARCHAR(128);
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS bank_account VARCHAR(64);
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS bank_owner VARCHAR(128);
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS available_payout_balance NUMERIC(15, 2) DEFAULT 0;
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS wallet_code VARCHAR(48);
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS debt_warning_sent_at TIMESTAMP WITH TIME ZONE;
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS debt_lock_deadline TIMESTAMP WITH TIME ZONE;
ALTER TABLE host_account_balances ADD COLUMN IF NOT EXISTS debt_lock_status VARCHAR(24) DEFAULT 'CLEAR';
CREATE UNIQUE INDEX IF NOT EXISTS uk_host_balances_wallet_code ON host_account_balances(wallet_code);

ALTER TABLE settlements ADD COLUMN IF NOT EXISTS bank_name VARCHAR(128);
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS bank_account VARCHAR(64);
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS bank_owner VARCHAR(128);
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS wallet_code VARCHAR(48);
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS reject_reason TEXT;

-- Insert Default Config Rules ONLY if tables are completely empty (never re-inject duplicates on restart)
INSERT INTO commission_rules (name, commission_type, rate_percent, fixed_fee, status)
SELECT 'Tiêu chuẩn Sàn SmartStay (5%)', 'PERCENTAGE', 5.00, 0, 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM commission_rules);

INSERT INTO tax_rules (tax_type, rate_percent, is_inclusive, applicable_service, country, status)
SELECT 'VAT', 8.00, false, 'PLATFORM_COMMISSION', 'VN', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM tax_rules);

-- Insert Initial Platform Settings if table empty
INSERT INTO platform_system_settings (
    version, default_commission_rate, vat_tax_rate, currency,
    auto_payout_enabled, payout_hold_days, auto_approve_hotel_registration,
    max_voucher_discount_rate, support_email, support_hotline,
    vnpay_enabled, momo_enabled, zalopay_enabled, stripe_enabled,
    free_cancel_hours, penalty_percent, status_flag
)
SELECT 1, 5.00, 8.00, 'VND', true, 3, false, 40.00, 'support@smartstay.vn', '1900 8899', true, true, true, true, 48, 100, 1
WHERE NOT EXISTS (SELECT 1 FROM platform_system_settings WHERE status_flag = 1);

-- Unified Revenue / Cost / Fee & Tax Matrix Table
CREATE TABLE IF NOT EXISTS finance_fee_tax_configs (
    id BIGSERIAL PRIMARY KEY,
    item_code VARCHAR(64) NOT NULL UNIQUE,
    item_name VARCHAR(160) NOT NULL,
    item_group VARCHAR(32) NOT NULL DEFAULT 'REVENUE',
    account_code VARCHAR(20),
    payer_type VARCHAR(32) NOT NULL DEFAULT 'HOST',
    commission_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    commission_rate_percent NUMERIC(6, 2) NOT NULL DEFAULT 0.00,
    fixed_fee_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    tax_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    tax_type VARCHAR(32) NOT NULL DEFAULT 'VAT',
    tax_rate_percent NUMERIC(6, 2) NOT NULL DEFAULT 0.00,
    tax_inclusive BOOLEAN NOT NULL DEFAULT FALSE,
    entity_type VARCHAR(32) NOT NULL DEFAULT 'ALL',
    withholding_required BOOLEAN NOT NULL DEFAULT FALSE,
    is_system_core BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Backfill bank details on existing host balances if missing
UPDATE host_account_balances
SET bank_name = COALESCE(bank_name, 'Vietcombank (VCB)'),
    bank_account = COALESCE(bank_account, '10293847' || host_id),
    bank_owner = COALESCE(bank_owner, host_name);

UPDATE settlements
SET bank_name = COALESCE(bank_name, 'MB Bank (VietQR)'),
    bank_account = COALESCE(bank_account, '10293847' || host_id),
    bank_owner = COALESCE(bank_owner, host_name);

-- =====================================================================
-- FINANCE ARCHITECTURE v1.0 EXTENSIONS (Double-Entry, Subscriptions, Refunds, Entity Tax)
-- =====================================================================
ALTER TABLE tax_rules ADD COLUMN IF NOT EXISTS entity_type VARCHAR(32) DEFAULT 'ALL';
ALTER TABLE tax_rules ADD COLUMN IF NOT EXISTS withholding_required BOOLEAN DEFAULT false;
ALTER TABLE settlements ADD COLUMN IF NOT EXISTS hold_reason TEXT;

-- 1. Chart of Accounts (1000-5020)
CREATE TABLE IF NOT EXISTS finance_accounts (
    id BIGSERIAL PRIMARY KEY,
    account_code VARCHAR(30) UNIQUE NOT NULL,
    account_name VARCHAR(120) NOT NULL,
    account_type VARCHAR(20) NOT NULL, -- ASSET, LIABILITY, REVENUE, EXPENSE
    normal_balance VARCHAR(10) NOT NULL, -- DEBIT, CREDIT
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

INSERT INTO finance_accounts (account_code, account_name, account_type, normal_balance, description)
VALUES
('1000', 'Gateway Clearing', 'ASSET', 'DEBIT', 'Tiền chờ cổng thanh toán (VNPay/MoMo/Stripe) đối soát về ngân hàng'),
('1010', 'Bank Account', 'ASSET', 'DEBIT', 'Tài khoản ngân hàng thanh toán của nền tảng'),
('1100', 'Platform Receivable', 'ASSET', 'DEBIT', 'Phải thu từ đối tác khách sạn (hoa hồng tiền mặt, hoàn ứng)'),
('2000', 'Hotel Payable', 'LIABILITY', 'CREDIT', 'Phải trả khách sạn từ các đơn đặt phòng đã thu hộ'),
('2010', 'Customer Refund Payable', 'LIABILITY', 'CREDIT', 'Phải trả hoàn tiền cho khách hàng'),
('2020', 'Tax Payable', 'LIABILITY', 'CREDIT', 'Thuế GTGT / khấu trừ thuế phải nộp cơ quan thuế'),
('2030', 'Deferred Subscription Revenue', 'LIABILITY', 'CREDIT', 'Doanh thu gói thuê bao nhận trước chưa phân bổ'),
('2040', 'Host Electronic Wallet', 'LIABILITY', 'CREDIT', 'Số dư ví điện tử định danh của Host trên sàn SmartStay chờ rút về ngân hàng'),
('4000', 'Commission Revenue', 'REVENUE', 'CREDIT', 'Doanh thu hoa hồng môi giới đặt phòng'),
('4010', 'Subscription Revenue', 'REVENUE', 'CREDIT', 'Doanh thu gói phần mềm / thuê bao khách sạn'),
('4020', 'Cancellation Fee Revenue', 'REVENUE', 'CREDIT', 'Doanh thu phí hủy phòng theo chính sách'),
('5000', 'Payment Gateway Fee', 'EXPENSE', 'DEBIT', 'Chi phí giao dịch cổng thanh toán'),
('5010', 'Refund Expense', 'EXPENSE', 'DEBIT', 'Chi phí xử lý hoàn tiền / bù trừ chênh lệch'),
('5020', 'Operating Expense', 'EXPENSE', 'DEBIT', 'Chi phí vận hành tài chính nền tảng')
ON CONFLICT (account_code) DO NOTHING;

-- 2. Double-Entry Accounting Journals (Immutable once POSTED)
CREATE TABLE IF NOT EXISTS finance_journal_entries (
    id BIGSERIAL PRIMARY KEY,
    journal_code VARCHAR(64) UNIQUE NOT NULL,
    reference_type VARCHAR(40) NOT NULL,
    reference_id VARCHAR(128) NOT NULL,
    posting_type VARCHAR(50) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'POSTED', -- POSTED, REVERSED
    reversed_by_journal_id BIGINT,
    total_debit NUMERIC(19, 2) NOT NULL DEFAULT 0,
    total_credit NUMERIC(19, 2) NOT NULL DEFAULT 0,
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    posting_date DATE NOT NULL DEFAULT CURRENT_DATE,
    created_by VARCHAR(64) DEFAULT 'SYSTEM',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS finance_journal_lines (
    id BIGSERIAL PRIMARY KEY,
    journal_entry_id BIGINT NOT NULL REFERENCES finance_journal_entries(id),
    account_code VARCHAR(30) NOT NULL,
    account_name VARCHAR(120) NOT NULL,
    host_id VARCHAR(64),
    debit NUMERIC(19, 2) NOT NULL DEFAULT 0,
    credit NUMERIC(19, 2) NOT NULL DEFAULT 0,
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    memo TEXT,
    CHECK (debit >= 0 AND credit >= 0),
    CHECK ((debit > 0 AND credit = 0) OR (credit > 0 AND debit = 0))
);

CREATE INDEX IF NOT EXISTS idx_fjl_entry ON finance_journal_lines(journal_entry_id);
CREATE INDEX IF NOT EXISTS idx_fjl_account ON finance_journal_lines(account_code);

-- Seed balanced double-entry journals (only if empty)
INSERT INTO finance_journal_entries (journal_code, reference_type, reference_id, posting_type, description, status, total_debit, total_credit, currency, posting_date, created_by, created_at)
SELECT 'JE-2026-0001', 'BOOKING_PAYMENT', 'BK-2026-9205', 'PAYMENT_CAPTURED', 'Thu tiền Online Visa/Stripe 12,000,000đ · Ghi nhận Phải trả KS & Hoa hồng + VAT', 'POSTED', 12000000, 12000000, 'VND', CURRENT_DATE - 6, 'SYSTEM', CURRENT_TIMESTAMP - INTERVAL '6 days'
WHERE NOT EXISTS (SELECT 1 FROM finance_journal_entries WHERE journal_code = 'JE-2026-0001');

INSERT INTO finance_journal_lines (journal_entry_id, account_code, account_name, host_id, debit, credit, memo)
SELECT e.id, v.account_code, v.account_name, v.host_id, v.debit, v.credit, v.memo
FROM finance_journal_entries e
CROSS JOIN (VALUES
    ('1000', 'Gateway Clearing', '6', 12000000::numeric, 0::numeric, 'Thu hộ Stripe BK-2026-9205'),
    ('2000', 'Hotel Payable', '6', 0::numeric, 10704000::numeric, 'Phải trả Host #6 (sau HH 10% & VAT 8%)'),
    ('4000', 'Commission Revenue', '6', 0::numeric, 1200000::numeric, 'Doanh thu hoa hồng sàn 10%'),
    ('2020', 'Tax Payable', '6', 0::numeric, 96000::numeric, 'Thuế VAT 8% trên hoa hồng sàn')
) AS v(account_code, account_name, host_id, debit, credit, memo)
WHERE e.journal_code = 'JE-2026-0001'
  AND NOT EXISTS (SELECT 1 FROM finance_journal_lines l WHERE l.journal_entry_id = e.id);

INSERT INTO finance_journal_entries (journal_code, reference_type, reference_id, posting_type, description, status, total_debit, total_credit, currency, posting_date, created_by, created_at)
SELECT 'JE-2026-0002', 'GATEWAY_SETTLEMENT', 'STRIPE-BATCH-09', 'GATEWAY_REMITTANCE', 'Cổng Stripe đối soát tiền về Ngân hàng nền tảng (phí cổng 180,000đ)', 'POSTED', 12000000, 12000000, 'VND', CURRENT_DATE - 5, 'SYSTEM', CURRENT_TIMESTAMP - INTERVAL '5 days'
WHERE NOT EXISTS (SELECT 1 FROM finance_journal_entries WHERE journal_code = 'JE-2026-0002');

INSERT INTO finance_journal_lines (journal_entry_id, account_code, account_name, host_id, debit, credit, memo)
SELECT e.id, v.account_code, v.account_name, v.host_id, v.debit, v.credit, v.memo
FROM finance_journal_entries e
CROSS JOIN (VALUES
    ('1010', 'Bank Account', NULL, 11820000::numeric, 0::numeric, 'Tiền về TK Ngân hàng SmartStay'),
    ('5000', 'Payment Gateway Fee', NULL, 180000::numeric, 0::numeric, 'Phí xử lý cổng thanh toán 1.5%'),
    ('1000', 'Gateway Clearing', NULL, 0::numeric, 12000000::numeric, 'Tất toán số dư chờ đối soát cổng')
) AS v(account_code, account_name, host_id, debit, credit, memo)
WHERE e.journal_code = 'JE-2026-0002'
  AND NOT EXISTS (SELECT 1 FROM finance_journal_lines l WHERE l.journal_entry_id = e.id);

INSERT INTO finance_journal_entries (journal_code, reference_type, reference_id, posting_type, description, status, total_debit, total_credit, currency, posting_date, created_by, created_at)
SELECT 'JE-2026-0003', 'BOOKING_PAYMENT', 'BK-2026-9301', 'PAYMENT_CAPTURED', 'Thu tiền Online MoMo 8,000,000đ · Ghi nhận Phải trả KS Biển Xanh & Hoa hồng', 'POSTED', 8000000, 8000000, 'VND', CURRENT_DATE - 5, 'SYSTEM', CURRENT_TIMESTAMP - INTERVAL '5 days'
WHERE NOT EXISTS (SELECT 1 FROM finance_journal_entries WHERE journal_code = 'JE-2026-0003');

INSERT INTO finance_journal_lines (journal_entry_id, account_code, account_name, host_id, debit, credit, memo)
SELECT e.id, v.account_code, v.account_name, v.host_id, v.debit, v.credit, v.memo
FROM finance_journal_entries e
CROSS JOIN (VALUES
    ('1000', 'Gateway Clearing', '20', 8000000::numeric, 0::numeric, 'Thu hộ MoMo BK-2026-9301'),
    ('2000', 'Hotel Payable', '20', 0::numeric, 7136000::numeric, 'Phải trả Host #20'),
    ('4000', 'Commission Revenue', '20', 0::numeric, 800000::numeric, 'Doanh thu hoa hồng sàn 10%'),
    ('2020', 'Tax Payable', '20', 0::numeric, 64000::numeric, 'Thuế VAT 8% trên hoa hồng')
) AS v(account_code, account_name, host_id, debit, credit, memo)
WHERE e.journal_code = 'JE-2026-0003'
  AND NOT EXISTS (SELECT 1 FROM finance_journal_lines l WHERE l.journal_entry_id = e.id);

INSERT INTO finance_journal_entries (journal_code, reference_type, reference_id, posting_type, description, status, total_debit, total_credit, currency, posting_date, created_by, created_at)
SELECT 'JE-2026-0004', 'HOTEL_PAYOUT', 'ST-PO-2026-02', 'PAYOUT_COMPLETED', 'Giải ngân Payout cho Host #20 (Khách Sạn Biển Xanh) qua Techcombank', 'POSTED', 7120000, 7120000, 'VND', CURRENT_DATE - 1, 'superadmin', CURRENT_TIMESTAMP - INTERVAL '1 day'
WHERE NOT EXISTS (SELECT 1 FROM finance_journal_entries WHERE journal_code = 'JE-2026-0004');

INSERT INTO finance_journal_lines (journal_entry_id, account_code, account_name, host_id, debit, credit, memo)
SELECT e.id, v.account_code, v.account_name, v.host_id, v.debit, v.credit, v.memo
FROM finance_journal_entries e
CROSS JOIN (VALUES
    ('2000', 'Hotel Payable', '20', 7120000::numeric, 0::numeric, 'Giảm công nợ phải trả Host #20'),
    ('1010', 'Bank Account', '20', 0::numeric, 7120000::numeric, 'Chuyển khoản ngân hàng ST-PO-2026-02')
) AS v(account_code, account_name, host_id, debit, credit, memo)
WHERE e.journal_code = 'JE-2026-0004'
  AND NOT EXISTS (SELECT 1 FROM finance_journal_lines l WHERE l.journal_entry_id = e.id);

INSERT INTO finance_journal_entries (journal_code, reference_type, reference_id, posting_type, description, status, total_debit, total_credit, currency, posting_date, created_by, created_at)
SELECT 'JE-2026-0005', 'SUBSCRIPTION', 'SUB-INV-2026-001', 'SUBSCRIPTION_REVENUE', 'Thu phí gói thuê bao Premium & Standard tháng hiện tại (Ocean Luxury + Biển Xanh)', 'POSTED', 1498000, 1498000, 'VND', CURRENT_DATE - 2, 'SYSTEM', CURRENT_TIMESTAMP - INTERVAL '2 days'
WHERE NOT EXISTS (SELECT 1 FROM finance_journal_entries WHERE journal_code = 'JE-2026-0005');

INSERT INTO finance_journal_lines (journal_entry_id, account_code, account_name, host_id, debit, credit, memo)
SELECT e.id, v.account_code, v.account_name, v.host_id, v.debit, v.credit, v.memo
FROM finance_journal_entries e
CROSS JOIN (VALUES
    ('1010', 'Bank Account', NULL, 1498000::numeric, 0::numeric, 'Thu phí thuê bao SaaS kỳ tháng'),
    ('4010', 'Subscription Revenue', NULL, 0::numeric, 1498000::numeric, 'Ghi nhận doanh thu Subscription MRR')
) AS v(account_code, account_name, host_id, debit, credit, memo)
WHERE e.journal_code = 'JE-2026-0005'
  AND NOT EXISTS (SELECT 1 FROM finance_journal_lines l WHERE l.journal_entry_id = e.id);

-- 3. Subscription Plans & Hotel Subscriptions (SaaS MRR Stream)
CREATE TABLE IF NOT EXISTS subscription_plans (
    id BIGSERIAL PRIMARY KEY,
    plan_code VARCHAR(32) UNIQUE NOT NULL,
    name VARCHAR(80) NOT NULL,
    monthly_price NUMERIC(15, 2) NOT NULL DEFAULT 0,
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    max_rooms INT DEFAULT 20,
    max_staff INT DEFAULT 5,
    features TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO subscription_plans (plan_code, name, monthly_price, max_rooms, max_staff, features, status)
VALUES
('FREE', 'Free', 0, 20, 5, 'Gói miễn phí khởi đầu: quản lý tối đa 20 phòng & 5 nhân sự. Toàn bộ các tính năng vận hành khác sử dụng bình thường.', 'ACTIVE'),
('BASIC', 'Basic', 199000, 50, 10, 'Mở rộng quản lý tối đa 50 phòng & 10 nhân sự. Toàn bộ các tính năng vận hành khác hoạt động đầy đủ.', 'ACTIVE'),
('STANDARD', 'Standard', 499000, 150, 30, 'Mở rộng quản lý tối đa 150 phòng & 30 nhân sự. Toàn bộ các tính năng vận hành khác hoạt động đầy đủ.', 'ACTIVE'),
('PREMIUM', 'Premium', 999000, 400, 80, 'Mở rộng quản lý tối đa 400 phòng & 80 nhân sự. Phù hợp khách sạn quy mô lớn & đa chi nhánh.', 'ACTIVE'),
('ENTERPRISE', 'Enterprise', 2490000, 2000, 300, 'Mở rộng quản lý tối đa 2,000 phòng & 300 nhân sự. Dành cho chuỗi khách sạn & tập đoàn lưu trú lớn.', 'ACTIVE')
ON CONFLICT (plan_code) DO NOTHING;

CREATE TABLE IF NOT EXISTS hotel_subscriptions (
    id BIGSERIAL PRIMARY KEY,
    subscription_code VARCHAR(64) UNIQUE NOT NULL,
    host_id VARCHAR(64) NOT NULL,
    host_name VARCHAR(128) NOT NULL,
    plan_code VARCHAR(32) NOT NULL,
    plan_name VARCHAR(80) NOT NULL,
    monthly_price NUMERIC(15, 2) NOT NULL,
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    status VARCHAR(24) NOT NULL DEFAULT 'ACTIVE', -- TRIAL, ACTIVE, RENEWAL_DUE, PAST_DUE, GRACE_PERIOD, SUSPENDED, CANCELLED
    current_period_start DATE NOT NULL DEFAULT CURRENT_DATE,
    current_period_end DATE NOT NULL DEFAULT (CURRENT_DATE + 30),
    auto_renew BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO hotel_subscriptions (subscription_code, host_id, host_name, plan_code, plan_name, monthly_price, status, current_period_start, current_period_end, auto_renew)
SELECT 'SUB-HTL-001', '2', 'Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)', 'FREE', 'Free', 0, 'ACTIVE', CURRENT_DATE, CURRENT_DATE + 365, true
WHERE NOT EXISTS (SELECT 1 FROM hotel_subscriptions WHERE subscription_code = 'SUB-HTL-001');

INSERT INTO hotel_subscriptions (subscription_code, host_id, host_name, plan_code, plan_name, monthly_price, status, current_period_start, current_period_end, auto_renew)
SELECT 'SUB-HTL-002', '20', 'Nu Nguyen Van (Nu Boutique Residence Tây Hồ)', 'BASIC', 'Basic', 199000, 'ACTIVE', CURRENT_DATE - 12, CURRENT_DATE + 18, true
WHERE NOT EXISTS (SELECT 1 FROM hotel_subscriptions WHERE subscription_code = 'SUB-HTL-002');

INSERT INTO hotel_subscriptions (subscription_code, host_id, host_name, plan_code, plan_name, monthly_price, status, current_period_start, current_period_end, auto_renew)
SELECT 'SUB-HTL-003', '18', 'HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)', 'STANDARD', 'Standard', 499000, 'ACTIVE', CURRENT_DATE - 5, CURRENT_DATE + 25, true
WHERE NOT EXISTS (SELECT 1 FROM hotel_subscriptions WHERE subscription_code = 'SUB-HTL-003');

INSERT INTO hotel_subscriptions (subscription_code, host_id, host_name, plan_code, plan_name, monthly_price, status, current_period_start, current_period_end, auto_renew)
SELECT 'SUB-HTL-004', '28', 'Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)', 'BASIC', 'Basic', 199000, 'ACTIVE', CURRENT_DATE - 10, CURRENT_DATE + 20, true
WHERE NOT EXISTS (SELECT 1 FROM hotel_subscriptions WHERE subscription_code = 'SUB-HTL-004');

CREATE TABLE IF NOT EXISTS subscription_invoices (
    id BIGSERIAL PRIMARY KEY,
    invoice_code VARCHAR(64) UNIQUE NOT NULL,
    subscription_id BIGINT NOT NULL REFERENCES hotel_subscriptions(id),
    host_id VARCHAR(64) NOT NULL,
    host_name VARCHAR(128),
    plan_code VARCHAR(32) NOT NULL,
    amount NUMERIC(15, 2) NOT NULL,
    tax_amount NUMERIC(15, 2) DEFAULT 0,
    total_amount NUMERIC(15, 2) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'PAID', -- PAID, UNPAID, VOID
    billing_period VARCHAR(64),
    journal_entry_id BIGINT,
    paid_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO subscription_invoices (invoice_code, subscription_id, host_id, host_name, plan_code, amount, tax_amount, total_amount, status, billing_period, paid_at)
SELECT 'SUB-INV-2026-001', s.id, s.host_id, s.host_name, s.plan_code, 999000, 79920, 1078920, 'PAID', '12/2026', CURRENT_TIMESTAMP - INTERVAL '2 days'
FROM hotel_subscriptions s WHERE s.subscription_code = 'SUB-HTL-001'
  AND NOT EXISTS (SELECT 1 FROM subscription_invoices WHERE invoice_code = 'SUB-INV-2026-001');

INSERT INTO subscription_invoices (invoice_code, subscription_id, host_id, host_name, plan_code, amount, tax_amount, total_amount, status, billing_period, paid_at)
SELECT 'SUB-INV-2026-002', s.id, s.host_id, s.host_name, s.plan_code, 499000, 39920, 538920, 'PAID', '12/2026', CURRENT_TIMESTAMP - INTERVAL '2 days'
FROM hotel_subscriptions s WHERE s.subscription_code = 'SUB-HTL-002'
  AND NOT EXISTS (SELECT 1 FROM subscription_invoices WHERE invoice_code = 'SUB-INV-2026-002');

-- 4. Refunds Table (Full & Partial Refund Workflow with Idempotency)
CREATE TABLE IF NOT EXISTS finance_refunds (
    id BIGSERIAL PRIMARY KEY,
    refund_code VARCHAR(64) UNIQUE NOT NULL,
    payment_id BIGINT NOT NULL REFERENCES payments(id),
    payment_transaction_id VARCHAR(64) NOT NULL,
    booking_id VARCHAR(64),
    host_id VARCHAR(64),
    amount NUMERIC(15, 2) NOT NULL CHECK (amount > 0),
    currency VARCHAR(10) NOT NULL DEFAULT 'VND',
    refund_type VARCHAR(20) NOT NULL DEFAULT 'FULL', -- FULL, PARTIAL
    reason TEXT,
    status VARCHAR(24) NOT NULL DEFAULT 'COMPLETED', -- PENDING, COMPLETED, FAILED
    idempotency_key VARCHAR(128) UNIQUE NOT NULL,
    journal_entry_id BIGINT,
    created_by VARCHAR(64) DEFAULT 'superadmin',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE
);

-- 5. Partner Tax Profiles & Bank Verification (Partner Finance Architecture §9.1)
CREATE TABLE IF NOT EXISTS partner_tax_profiles (
    id BIGSERIAL PRIMARY KEY,
    host_id VARCHAR(64) UNIQUE NOT NULL,
    legal_name VARCHAR(200) NOT NULL,
    entity_type VARCHAR(32) NOT NULL DEFAULT 'COMPANY', -- COMPANY, HOUSEHOLD, INDIVIDUAL
    tax_code VARCHAR(64),
    tax_address TEXT,
    invoice_email VARCHAR(128),
    verification_status VARCHAR(32) NOT NULL DEFAULT 'VERIFIED', -- VERIFIED, PENDING_VERIFY, REJECTED
    bank_verification_status VARCHAR(32) NOT NULL DEFAULT 'VERIFIED', -- VERIFIED, PENDING_VERIFY
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);



