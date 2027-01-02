--
-- PostgreSQL database dump
--

\restrict qVtA2NdbZOKuw54BJLIGPqZCTu0DkDZuEuav5my1tL1kHRq4ruTwAYFoochkA2E

-- Dumped from database version 15.18 (Homebrew)
-- Dumped by pg_dump version 15.18 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.subscription_invoices DROP CONSTRAINT IF EXISTS subscription_invoices_subscription_id_fkey;
ALTER TABLE IF EXISTS ONLY public.rooms DROP CONSTRAINT IF EXISTS rooms_property_id_fkey;
ALTER TABLE IF EXISTS ONLY public.room_types DROP CONSTRAINT IF EXISTS room_types_property_id_fkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_room_id_fkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_customer_id_fkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_booking_id_fkey;
ALTER TABLE IF EXISTS ONLY public.finance_refunds DROP CONSTRAINT IF EXISTS finance_refunds_payment_id_fkey;
ALTER TABLE IF EXISTS ONLY public.finance_journal_lines DROP CONSTRAINT IF EXISTS finance_journal_lines_journal_entry_id_fkey;
ALTER TABLE IF EXISTS ONLY public.bookings DROP CONSTRAINT IF EXISTS bookings_room_id_fkey;
ALTER TABLE IF EXISTS ONLY public.bookings DROP CONSTRAINT IF EXISTS bookings_customer_id_fkey;
ALTER TABLE IF EXISTS ONLY public.amenities DROP CONSTRAINT IF EXISTS amenities_property_id_fkey;
DROP INDEX IF EXISTS public.uk_host_balances_wallet_code;
DROP INDEX IF EXISTS public.idx_vouchers_property;
DROP INDEX IF EXISTS public.idx_vouchers_prop_id;
DROP INDEX IF EXISTS public.idx_settings_status;
DROP INDEX IF EXISTS public.idx_service_orders_room;
DROP INDEX IF EXISTS public.idx_rooms_property;
DROP INDEX IF EXISTS public.idx_room_types_property;
DROP INDEX IF EXISTS public.idx_room_types_prop_id;
DROP INDEX IF EXISTS public.idx_room_audit_room;
DROP INDEX IF EXISTS public.idx_room_audit_property;
DROP INDEX IF EXISTS public.idx_room_audit_created;
DROP INDEX IF EXISTS public.idx_review_status;
DROP INDEX IF EXISTS public.idx_review_property;
DROP INDEX IF EXISTS public.idx_review_booking;
DROP INDEX IF EXISTS public.idx_res_audit_target;
DROP INDEX IF EXISTS public.idx_res_audit_created;
DROP INDEX IF EXISTS public.idx_payments_transaction;
DROP INDEX IF EXISTS public.idx_payments_idempotency;
DROP INDEX IF EXISTS public.idx_payments_account;
DROP INDEX IF EXISTS public.idx_marketplace_room_type_id;
DROP INDEX IF EXISTS public.idx_marketplace_room_type;
DROP INDEX IF EXISTS public.idx_marketplace_property;
DROP INDEX IF EXISTS public.idx_marketplace_prop_id;
DROP INDEX IF EXISTS public.idx_ledger_type;
DROP INDEX IF EXISTS public.idx_ledger_host;
DROP INDEX IF EXISTS public.idx_ledger_booking;
DROP INDEX IF EXISTS public.idx_job_status;
DROP INDEX IF EXISTS public.idx_job_property;
DROP INDEX IF EXISTS public.idx_job_code;
DROP INDEX IF EXISTS public.idx_job_agent;
DROP INDEX IF EXISTS public.idx_invoices_room;
DROP INDEX IF EXISTS public.idx_invoices_booking;
DROP INDEX IF EXISTS public.idx_fjl_entry;
DROP INDEX IF EXISTS public.idx_fjl_account;
DROP INDEX IF EXISTS public.idx_dynamic_price_rules_property;
DROP INDEX IF EXISTS public.idx_dynamic_price_rules_prop_id;
DROP INDEX IF EXISTS public.idx_cms_banner_placement;
DROP INDEX IF EXISTS public.idx_cms_banner_active;
DROP INDEX IF EXISTS public.idx_bookings_room;
DROP INDEX IF EXISTS public.idx_bookings_customer;
ALTER TABLE IF EXISTS ONLY public.property_automation_configs DROP CONSTRAINT IF EXISTS uq_prop_auto_cfg_property;
ALTER TABLE IF EXISTS ONLY public.property_automation_configs DROP CONSTRAINT IF EXISTS uk_mjda1a2l4nqsiwbtgtatju9vn;
ALTER TABLE IF EXISTS ONLY public.ota_boost_orders DROP CONSTRAINT IF EXISTS uk_kwgs3mka55uwbhou362cg66ye;
ALTER TABLE IF EXISTS ONLY public.scheduled_job_configs DROP CONSTRAINT IF EXISTS uk_dnl7e3vsu8c1bm9jkd1aecn5b;
ALTER TABLE IF EXISTS ONLY public.destination_profiles DROP CONSTRAINT IF EXISTS uk_7suu2rxs619ypkfpecsywdlso;
ALTER TABLE IF EXISTS ONLY public.cms_banners DROP CONSTRAINT IF EXISTS uk_5h3mh11mt6my568x6y27nrx36;
ALTER TABLE IF EXISTS ONLY public.job_records DROP CONSTRAINT IF EXISTS uk_4bmcldkqqc68qbpec8n1qh6wu;
ALTER TABLE IF EXISTS ONLY public.tax_rules DROP CONSTRAINT IF EXISTS tax_rules_pkey;
ALTER TABLE IF EXISTS ONLY public.subscription_plans DROP CONSTRAINT IF EXISTS subscription_plans_plan_code_key;
ALTER TABLE IF EXISTS ONLY public.subscription_plans DROP CONSTRAINT IF EXISTS subscription_plans_pkey;
ALTER TABLE IF EXISTS ONLY public.subscription_invoices DROP CONSTRAINT IF EXISTS subscription_invoices_pkey;
ALTER TABLE IF EXISTS ONLY public.subscription_invoices DROP CONSTRAINT IF EXISTS subscription_invoices_invoice_code_key;
ALTER TABLE IF EXISTS ONLY public.settlements DROP CONSTRAINT IF EXISTS settlements_settlement_code_key;
ALTER TABLE IF EXISTS ONLY public.settlements DROP CONSTRAINT IF EXISTS settlements_pkey;
ALTER TABLE IF EXISTS ONLY public.service_resource_policies DROP CONSTRAINT IF EXISTS service_resource_policies_pkey;
ALTER TABLE IF EXISTS ONLY public.service_orders DROP CONSTRAINT IF EXISTS service_orders_pkey;
ALTER TABLE IF EXISTS ONLY public.service_items DROP CONSTRAINT IF EXISTS service_items_pkey;
ALTER TABLE IF EXISTS ONLY public.scheduled_job_configs DROP CONSTRAINT IF EXISTS scheduled_job_configs_pkey;
ALTER TABLE IF EXISTS ONLY public.rooms DROP CONSTRAINT IF EXISTS rooms_pkey;
ALTER TABLE IF EXISTS ONLY public.room_types DROP CONSTRAINT IF EXISTS room_types_pkey;
ALTER TABLE IF EXISTS ONLY public.room_audit_logs DROP CONSTRAINT IF EXISTS room_audit_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.resource_audit_logs DROP CONSTRAINT IF EXISTS resource_audit_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.reconciliation_records DROP CONSTRAINT IF EXISTS reconciliation_records_reconciliation_code_key;
ALTER TABLE IF EXISTS ONLY public.reconciliation_records DROP CONSTRAINT IF EXISTS reconciliation_records_pkey;
ALTER TABLE IF EXISTS ONLY public.property_reviews DROP CONSTRAINT IF EXISTS property_reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.property_automation_configs DROP CONSTRAINT IF EXISTS property_automation_configs_pkey;
ALTER TABLE IF EXISTS ONLY public.properties DROP CONSTRAINT IF EXISTS properties_pkey;
ALTER TABLE IF EXISTS ONLY public.promotion_vouchers DROP CONSTRAINT IF EXISTS promotion_vouchers_pkey;
ALTER TABLE IF EXISTS ONLY public.platform_traffic_daily DROP CONSTRAINT IF EXISTS platform_traffic_daily_pkey;
ALTER TABLE IF EXISTS ONLY public.platform_system_settings DROP CONSTRAINT IF EXISTS platform_system_settings_pkey;
ALTER TABLE IF EXISTS ONLY public.platform_page_traffic DROP CONSTRAINT IF EXISTS platform_page_traffic_pkey;
ALTER TABLE IF EXISTS ONLY public.platform_daily_visitors DROP CONSTRAINT IF EXISTS platform_daily_visitors_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_transaction_id_key;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_idempotency_key_key;
ALTER TABLE IF EXISTS ONLY public.partner_tax_profiles DROP CONSTRAINT IF EXISTS partner_tax_profiles_pkey;
ALTER TABLE IF EXISTS ONLY public.partner_tax_profiles DROP CONSTRAINT IF EXISTS partner_tax_profiles_host_id_key;
ALTER TABLE IF EXISTS ONLY public.ota_boost_orders DROP CONSTRAINT IF EXISTS ota_boost_orders_pkey;
ALTER TABLE IF EXISTS ONLY public.marketplace_listings DROP CONSTRAINT IF EXISTS marketplace_listings_pkey;
ALTER TABLE IF EXISTS ONLY public.maintenance_tickets DROP CONSTRAINT IF EXISTS maintenance_tickets_pkey;
ALTER TABLE IF EXISTS ONLY public.ledger_transactions DROP CONSTRAINT IF EXISTS ledger_transactions_pkey;
ALTER TABLE IF EXISTS ONLY public.lease_contracts DROP CONSTRAINT IF EXISTS lease_contracts_pkey;
ALTER TABLE IF EXISTS ONLY public.job_service_runtime_config DROP CONSTRAINT IF EXISTS job_service_runtime_config_pkey;
ALTER TABLE IF EXISTS ONLY public.job_records DROP CONSTRAINT IF EXISTS job_records_pkey;
ALTER TABLE IF EXISTS ONLY public.job_locks DROP CONSTRAINT IF EXISTS job_locks_pkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_pkey;
ALTER TABLE IF EXISTS ONLY public.housekeeping_tasks DROP CONSTRAINT IF EXISTS housekeeping_tasks_pkey;
ALTER TABLE IF EXISTS ONLY public.hotel_subscriptions DROP CONSTRAINT IF EXISTS hotel_subscriptions_subscription_code_key;
ALTER TABLE IF EXISTS ONLY public.hotel_subscriptions DROP CONSTRAINT IF EXISTS hotel_subscriptions_pkey;
ALTER TABLE IF EXISTS ONLY public.host_account_balances DROP CONSTRAINT IF EXISTS host_account_balances_pkey;
ALTER TABLE IF EXISTS ONLY public.host_account_balances DROP CONSTRAINT IF EXISTS host_account_balances_host_id_key;
ALTER TABLE IF EXISTS ONLY public.financial_ledger DROP CONSTRAINT IF EXISTS financial_ledger_transaction_id_key;
ALTER TABLE IF EXISTS ONLY public.financial_ledger DROP CONSTRAINT IF EXISTS financial_ledger_pkey;
ALTER TABLE IF EXISTS ONLY public.finance_refunds DROP CONSTRAINT IF EXISTS finance_refunds_refund_code_key;
ALTER TABLE IF EXISTS ONLY public.finance_refunds DROP CONSTRAINT IF EXISTS finance_refunds_pkey;
ALTER TABLE IF EXISTS ONLY public.finance_refunds DROP CONSTRAINT IF EXISTS finance_refunds_idempotency_key_key;
ALTER TABLE IF EXISTS ONLY public.finance_journal_lines DROP CONSTRAINT IF EXISTS finance_journal_lines_pkey;
ALTER TABLE IF EXISTS ONLY public.finance_journal_entries DROP CONSTRAINT IF EXISTS finance_journal_entries_pkey;
ALTER TABLE IF EXISTS ONLY public.finance_journal_entries DROP CONSTRAINT IF EXISTS finance_journal_entries_journal_code_key;
ALTER TABLE IF EXISTS ONLY public.finance_fee_tax_configs DROP CONSTRAINT IF EXISTS finance_fee_tax_configs_pkey;
ALTER TABLE IF EXISTS ONLY public.finance_fee_tax_configs DROP CONSTRAINT IF EXISTS finance_fee_tax_configs_item_code_key;
ALTER TABLE IF EXISTS ONLY public.finance_accounts DROP CONSTRAINT IF EXISTS finance_accounts_pkey;
ALTER TABLE IF EXISTS ONLY public.finance_accounts DROP CONSTRAINT IF EXISTS finance_accounts_account_code_key;
ALTER TABLE IF EXISTS ONLY public.dynamic_price_rules DROP CONSTRAINT IF EXISTS dynamic_price_rules_pkey;
ALTER TABLE IF EXISTS ONLY public.destination_profiles DROP CONSTRAINT IF EXISTS destination_profiles_pkey;
ALTER TABLE IF EXISTS ONLY public.customers DROP CONSTRAINT IF EXISTS customers_pkey;
ALTER TABLE IF EXISTS ONLY public.commission_rules DROP CONSTRAINT IF EXISTS commission_rules_pkey;
ALTER TABLE IF EXISTS ONLY public.cms_banners DROP CONSTRAINT IF EXISTS cms_banners_pkey;
ALTER TABLE IF EXISTS ONLY public.bookings DROP CONSTRAINT IF EXISTS bookings_pkey;
ALTER TABLE IF EXISTS ONLY public.amenities DROP CONSTRAINT IF EXISTS amenities_pkey;
ALTER TABLE IF EXISTS public.tax_rules ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.subscription_plans ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.subscription_invoices ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.settlements ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.service_orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.service_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.scheduled_job_configs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.rooms ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.room_types ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.room_audit_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.resource_audit_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.reconciliation_records ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.property_reviews ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.property_automation_configs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.properties ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.promotion_vouchers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.platform_system_settings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.payments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.partner_tax_profiles ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.ota_boost_orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.marketplace_listings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.maintenance_tickets ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.ledger_transactions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.lease_contracts ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.job_records ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.invoices ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.housekeeping_tasks ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.hotel_subscriptions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.host_account_balances ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.financial_ledger ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.finance_refunds ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.finance_journal_lines ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.finance_journal_entries ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.finance_fee_tax_configs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.finance_accounts ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.dynamic_price_rules ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.destination_profiles ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.customers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.commission_rules ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.cms_banners ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.bookings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.amenities ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.tax_rules_id_seq;
DROP TABLE IF EXISTS public.tax_rules;
DROP SEQUENCE IF EXISTS public.subscription_plans_id_seq;
DROP TABLE IF EXISTS public.subscription_plans;
DROP SEQUENCE IF EXISTS public.subscription_invoices_id_seq;
DROP TABLE IF EXISTS public.subscription_invoices;
DROP SEQUENCE IF EXISTS public.settlements_id_seq;
DROP TABLE IF EXISTS public.settlements;
DROP TABLE IF EXISTS public.service_resource_policies;
DROP SEQUENCE IF EXISTS public.service_orders_id_seq;
DROP TABLE IF EXISTS public.service_orders;
DROP SEQUENCE IF EXISTS public.service_items_id_seq;
DROP TABLE IF EXISTS public.service_items;
DROP SEQUENCE IF EXISTS public.scheduled_job_configs_id_seq;
DROP TABLE IF EXISTS public.scheduled_job_configs;
DROP SEQUENCE IF EXISTS public.rooms_id_seq;
DROP TABLE IF EXISTS public.rooms;
DROP SEQUENCE IF EXISTS public.room_types_id_seq;
DROP TABLE IF EXISTS public.room_types;
DROP SEQUENCE IF EXISTS public.room_audit_logs_id_seq;
DROP TABLE IF EXISTS public.room_audit_logs;
DROP SEQUENCE IF EXISTS public.resource_audit_logs_id_seq;
DROP TABLE IF EXISTS public.resource_audit_logs;
DROP SEQUENCE IF EXISTS public.reconciliation_records_id_seq;
DROP TABLE IF EXISTS public.reconciliation_records;
DROP SEQUENCE IF EXISTS public.property_reviews_id_seq;
DROP TABLE IF EXISTS public.property_reviews;
DROP SEQUENCE IF EXISTS public.property_automation_configs_id_seq;
DROP TABLE IF EXISTS public.property_automation_configs;
DROP SEQUENCE IF EXISTS public.properties_id_seq;
DROP TABLE IF EXISTS public.properties;
DROP SEQUENCE IF EXISTS public.promotion_vouchers_id_seq;
DROP TABLE IF EXISTS public.promotion_vouchers;
DROP TABLE IF EXISTS public.platform_traffic_daily;
DROP SEQUENCE IF EXISTS public.platform_system_settings_id_seq;
DROP TABLE IF EXISTS public.platform_system_settings;
DROP TABLE IF EXISTS public.platform_page_traffic;
DROP TABLE IF EXISTS public.platform_daily_visitors;
DROP SEQUENCE IF EXISTS public.payments_id_seq;
DROP TABLE IF EXISTS public.payments;
DROP SEQUENCE IF EXISTS public.partner_tax_profiles_id_seq;
DROP TABLE IF EXISTS public.partner_tax_profiles;
DROP SEQUENCE IF EXISTS public.ota_boost_orders_id_seq;
DROP TABLE IF EXISTS public.ota_boost_orders;
DROP SEQUENCE IF EXISTS public.marketplace_listings_id_seq;
DROP TABLE IF EXISTS public.marketplace_listings;
DROP SEQUENCE IF EXISTS public.maintenance_tickets_id_seq;
DROP TABLE IF EXISTS public.maintenance_tickets;
DROP SEQUENCE IF EXISTS public.ledger_transactions_id_seq;
DROP TABLE IF EXISTS public.ledger_transactions;
DROP SEQUENCE IF EXISTS public.lease_contracts_id_seq;
DROP TABLE IF EXISTS public.lease_contracts;
DROP TABLE IF EXISTS public.job_service_runtime_config;
DROP SEQUENCE IF EXISTS public.job_records_id_seq;
DROP TABLE IF EXISTS public.job_records;
DROP TABLE IF EXISTS public.job_locks;
DROP SEQUENCE IF EXISTS public.invoices_id_seq;
DROP TABLE IF EXISTS public.invoices;
DROP SEQUENCE IF EXISTS public.housekeeping_tasks_id_seq;
DROP TABLE IF EXISTS public.housekeeping_tasks;
DROP SEQUENCE IF EXISTS public.hotel_subscriptions_id_seq;
DROP TABLE IF EXISTS public.hotel_subscriptions;
DROP SEQUENCE IF EXISTS public.host_account_balances_id_seq;
DROP TABLE IF EXISTS public.host_account_balances;
DROP SEQUENCE IF EXISTS public.financial_ledger_id_seq;
DROP TABLE IF EXISTS public.financial_ledger;
DROP SEQUENCE IF EXISTS public.finance_refunds_id_seq;
DROP TABLE IF EXISTS public.finance_refunds;
DROP SEQUENCE IF EXISTS public.finance_journal_lines_id_seq;
DROP TABLE IF EXISTS public.finance_journal_lines;
DROP SEQUENCE IF EXISTS public.finance_journal_entries_id_seq;
DROP TABLE IF EXISTS public.finance_journal_entries;
DROP SEQUENCE IF EXISTS public.finance_fee_tax_configs_id_seq;
DROP TABLE IF EXISTS public.finance_fee_tax_configs;
DROP SEQUENCE IF EXISTS public.finance_accounts_id_seq;
DROP TABLE IF EXISTS public.finance_accounts;
DROP SEQUENCE IF EXISTS public.dynamic_price_rules_id_seq;
DROP TABLE IF EXISTS public.dynamic_price_rules;
DROP SEQUENCE IF EXISTS public.destination_profiles_id_seq;
DROP TABLE IF EXISTS public.destination_profiles;
DROP SEQUENCE IF EXISTS public.customers_id_seq;
DROP TABLE IF EXISTS public.customers;
DROP SEQUENCE IF EXISTS public.commission_rules_id_seq;
DROP TABLE IF EXISTS public.commission_rules;
DROP SEQUENCE IF EXISTS public.cms_banners_id_seq;
DROP TABLE IF EXISTS public.cms_banners;
DROP SEQUENCE IF EXISTS public.bookings_id_seq;
DROP TABLE IF EXISTS public.bookings;
DROP SEQUENCE IF EXISTS public.amenities_id_seq;
DROP TABLE IF EXISTS public.amenities;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: amenities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.amenities (
    id bigint NOT NULL,
    name character varying(128) NOT NULL,
    icon character varying(64) DEFAULT 'fa-check'::character varying,
    category character varying(64) DEFAULT 'CUSTOM'::character varying,
    is_custom boolean DEFAULT false,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    valid_flag integer DEFAULT 1
);


--
-- Name: amenities_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.amenities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: amenities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.amenities_id_seq OWNED BY public.amenities.id;


--
-- Name: bookings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bookings (
    id bigint NOT NULL,
    room_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    booking_type character varying(32) DEFAULT 'DAILY'::character varying NOT NULL,
    check_in_date character varying(32) NOT NULL,
    check_out_date character varying(32),
    total_amount numeric(38,2) NOT NULL,
    deposit numeric(38,2) DEFAULT 0,
    status character varying(32) DEFAULT 'CONFIRMED'::character varying NOT NULL,
    notes character varying(512),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    agent_id bigint,
    property_id bigint,
    base_price numeric(38,2),
    created_by_user character varying(255),
    customer_identity character varying(255),
    customer_name character varying(255),
    customer_phone character varying(255),
    deposit_paid numeric(38,2),
    discount_amount numeric(38,2),
    nights_count integer,
    original_stay_amount numeric(38,2),
    pricing_breakdown text,
    room_number character varying(255),
    updated_by_user character varying(255),
    voucher_code character varying(255),
    auto_processed_by_job boolean,
    cancellation_reason text,
    check_in_time character varying(10),
    check_out_time character varying(10),
    expected_check_in_at timestamp(6) without time zone,
    expected_check_out_at timestamp(6) without time zone,
    booking_source character varying(40),
    customer_email character varying(255),
    vip_discount_amount numeric(38,2),
    valid_flag integer DEFAULT 1,
    host_payout_status character varying(24) DEFAULT 'PENDING'::character varying,
    host_payout_amount numeric(15,2) DEFAULT 0,
    host_payout_at timestamp with time zone,
    platform_no_show_share numeric(19,2) DEFAULT 0
);


--
-- Name: bookings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bookings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bookings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bookings_id_seq OWNED BY public.bookings.id;


--
-- Name: cms_banners; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cms_banners (
    id bigint NOT NULL,
    button_text character varying(80),
    clicks bigint NOT NULL,
    code character varying(40) NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    display_order integer NOT NULL,
    end_date character varying(20),
    image_url character varying(600),
    impressions bigint NOT NULL,
    is_active boolean NOT NULL,
    placement character varying(40) NOT NULL,
    start_date character varying(20),
    subtitle text,
    target_url character varying(300),
    title character varying(250) NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    valid_flag integer DEFAULT 1
);


--
-- Name: cms_banners_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cms_banners_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cms_banners_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cms_banners_id_seq OWNED BY public.cms_banners.id;


--
-- Name: commission_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.commission_rules (
    id bigint NOT NULL,
    name character varying(128) NOT NULL,
    host_id character varying(64),
    commission_type character varying(32) DEFAULT 'PERCENTAGE'::character varying NOT NULL,
    rate_percent numeric(5,2) DEFAULT 0,
    fixed_fee numeric(15,2) DEFAULT 0,
    status character varying(32) DEFAULT 'ACTIVE'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: commission_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.commission_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: commission_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.commission_rules_id_seq OWNED BY public.commission_rules.id;


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id bigint NOT NULL,
    full_name character varying(128) NOT NULL,
    phone character varying(32) NOT NULL,
    email character varying(128),
    identity_card character varying(32),
    address character varying(255),
    license_plate character varying(32),
    nationality character varying(64) DEFAULT 'Việt Nam'::character varying,
    stay_date character varying(32),
    room_number character varying(32),
    tier character varying(32) DEFAULT 'REGULAR'::character varying,
    police_reported boolean DEFAULT true,
    total_stays integer DEFAULT 1,
    total_spend numeric(38,2) DEFAULT 0,
    notes text,
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    valid_flag integer DEFAULT 1
);


--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customers_id_seq OWNED BY public.customers.id;


--
-- Name: destination_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.destination_profiles (
    id bigint NOT NULL,
    city_key character varying(100) NOT NULL,
    city_name character varying(150) NOT NULL,
    code character varying(20),
    highlights character varying(500),
    image_url character varying(1000),
    is_active boolean,
    is_popular boolean,
    region character varying(20),
    season_label character varying(120),
    slogan character varying(500),
    updated_at timestamp(6) without time zone
);


--
-- Name: destination_profiles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.destination_profiles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: destination_profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.destination_profiles_id_seq OWNED BY public.destination_profiles.id;


--
-- Name: dynamic_price_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dynamic_price_rules (
    id bigint NOT NULL,
    name character varying(255),
    weekday_price numeric(38,2),
    weekend_price numeric(38,2),
    is_active boolean DEFAULT true,
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    room_type character varying(255),
    holiday_surcharge_percent integer DEFAULT 20,
    vat_inclusive boolean,
    valid_flag integer DEFAULT 1
);


--
-- Name: dynamic_price_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dynamic_price_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dynamic_price_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dynamic_price_rules_id_seq OWNED BY public.dynamic_price_rules.id;


--
-- Name: finance_accounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.finance_accounts (
    id bigint NOT NULL,
    account_code character varying(30) NOT NULL,
    account_name character varying(120) NOT NULL,
    account_type character varying(20) NOT NULL,
    normal_balance character varying(10) NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: finance_accounts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.finance_accounts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: finance_accounts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.finance_accounts_id_seq OWNED BY public.finance_accounts.id;


--
-- Name: finance_fee_tax_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.finance_fee_tax_configs (
    id bigint NOT NULL,
    item_code character varying(64) NOT NULL,
    item_name character varying(160) NOT NULL,
    item_group character varying(32) DEFAULT 'REVENUE'::character varying NOT NULL,
    account_code character varying(20),
    payer_type character varying(32) DEFAULT 'HOST'::character varying NOT NULL,
    commission_enabled boolean DEFAULT false NOT NULL,
    commission_rate_percent numeric(6,2) DEFAULT 0.00 NOT NULL,
    fixed_fee_amount numeric(15,2) DEFAULT 0.00 NOT NULL,
    tax_enabled boolean DEFAULT false NOT NULL,
    tax_type character varying(32) DEFAULT 'VAT'::character varying NOT NULL,
    tax_rate_percent numeric(6,2) DEFAULT 0.00 NOT NULL,
    tax_inclusive boolean DEFAULT false NOT NULL,
    entity_type character varying(32) DEFAULT 'ALL'::character varying NOT NULL,
    withholding_required boolean DEFAULT false NOT NULL,
    is_system_core boolean DEFAULT false NOT NULL,
    status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: finance_fee_tax_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.finance_fee_tax_configs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: finance_fee_tax_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.finance_fee_tax_configs_id_seq OWNED BY public.finance_fee_tax_configs.id;


--
-- Name: finance_journal_entries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.finance_journal_entries (
    id bigint NOT NULL,
    journal_code character varying(64) NOT NULL,
    reference_type character varying(40) NOT NULL,
    reference_id character varying(128) NOT NULL,
    posting_type character varying(50) NOT NULL,
    description text,
    status character varying(20) DEFAULT 'POSTED'::character varying NOT NULL,
    reversed_by_journal_id bigint,
    total_debit numeric(19,2) DEFAULT 0 NOT NULL,
    total_credit numeric(19,2) DEFAULT 0 NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    posting_date date DEFAULT CURRENT_DATE NOT NULL,
    created_by character varying(64) DEFAULT 'SYSTEM'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: finance_journal_entries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.finance_journal_entries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: finance_journal_entries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.finance_journal_entries_id_seq OWNED BY public.finance_journal_entries.id;


--
-- Name: finance_journal_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.finance_journal_lines (
    id bigint NOT NULL,
    journal_entry_id bigint NOT NULL,
    account_code character varying(30) NOT NULL,
    account_name character varying(120) NOT NULL,
    host_id character varying(64),
    debit numeric(19,2) DEFAULT 0 NOT NULL,
    credit numeric(19,2) DEFAULT 0 NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    memo text,
    CONSTRAINT finance_journal_lines_check CHECK (((debit >= (0)::numeric) AND (credit >= (0)::numeric))),
    CONSTRAINT finance_journal_lines_check1 CHECK ((((debit > (0)::numeric) AND (credit = (0)::numeric)) OR ((credit > (0)::numeric) AND (debit = (0)::numeric))))
);


--
-- Name: finance_journal_lines_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.finance_journal_lines_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: finance_journal_lines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.finance_journal_lines_id_seq OWNED BY public.finance_journal_lines.id;


--
-- Name: finance_refunds; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.finance_refunds (
    id bigint NOT NULL,
    refund_code character varying(64) NOT NULL,
    payment_id bigint NOT NULL,
    payment_transaction_id character varying(64) NOT NULL,
    booking_id character varying(64),
    host_id character varying(64),
    amount numeric(15,2) NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    refund_type character varying(20) DEFAULT 'FULL'::character varying NOT NULL,
    reason text,
    status character varying(24) DEFAULT 'COMPLETED'::character varying NOT NULL,
    idempotency_key character varying(128) NOT NULL,
    journal_entry_id bigint,
    created_by character varying(64) DEFAULT 'superadmin'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    completed_at timestamp with time zone,
    CONSTRAINT finance_refunds_amount_check CHECK ((amount > (0)::numeric))
);


--
-- Name: finance_refunds_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.finance_refunds_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: finance_refunds_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.finance_refunds_id_seq OWNED BY public.finance_refunds.id;


--
-- Name: financial_ledger; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.financial_ledger (
    id bigint NOT NULL,
    transaction_id character varying(64) NOT NULL,
    booking_id character varying(64),
    host_id character varying(64),
    user_id character varying(64),
    transaction_type character varying(64) NOT NULL,
    direction character varying(16) NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    amount numeric(15,2) NOT NULL,
    tax_amount numeric(15,2) DEFAULT 0,
    net_amount numeric(15,2) NOT NULL,
    status character varying(32) NOT NULL,
    reference_type character varying(64),
    reference_id character varying(128),
    description text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: financial_ledger_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.financial_ledger_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: financial_ledger_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.financial_ledger_id_seq OWNED BY public.financial_ledger.id;


--
-- Name: host_account_balances; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.host_account_balances (
    id bigint NOT NULL,
    host_id character varying(64) NOT NULL,
    host_name character varying(128),
    opening_balance numeric(15,2) DEFAULT 0,
    total_gmv numeric(15,2) DEFAULT 0,
    commission_due numeric(15,2) DEFAULT 0,
    tax_due numeric(15,2) DEFAULT 0,
    payment_received numeric(15,2) DEFAULT 0,
    refund_adjustment numeric(15,2) DEFAULT 0,
    net_balance numeric(15,2) DEFAULT 0,
    currency character varying(10) DEFAULT 'VND'::character varying,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    bank_name character varying(128),
    bank_account character varying(64),
    bank_owner character varying(128),
    available_payout_balance numeric(15,2) DEFAULT 0,
    wallet_code character varying(48),
    debt_warning_sent_at timestamp with time zone,
    debt_lock_deadline timestamp with time zone,
    debt_lock_status character varying(24) DEFAULT 'CLEAR'::character varying
);


--
-- Name: host_account_balances_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.host_account_balances_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: host_account_balances_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.host_account_balances_id_seq OWNED BY public.host_account_balances.id;


--
-- Name: hotel_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hotel_subscriptions (
    id bigint NOT NULL,
    subscription_code character varying(64) NOT NULL,
    host_id character varying(64) NOT NULL,
    host_name character varying(128) NOT NULL,
    plan_code character varying(32) NOT NULL,
    plan_name character varying(80) NOT NULL,
    monthly_price numeric(15,2) NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    status character varying(24) DEFAULT 'ACTIVE'::character varying NOT NULL,
    current_period_start date DEFAULT CURRENT_DATE NOT NULL,
    current_period_end date DEFAULT (CURRENT_DATE + 30) NOT NULL,
    auto_renew boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: hotel_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.hotel_subscriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: hotel_subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.hotel_subscriptions_id_seq OWNED BY public.hotel_subscriptions.id;


--
-- Name: housekeeping_tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.housekeeping_tasks (
    id bigint NOT NULL,
    agent_id bigint,
    assigned_staff character varying(255),
    completed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone,
    notes character varying(1024),
    priority character varying(255) NOT NULL,
    property_id bigint,
    room_id bigint,
    room_number character varying(255) NOT NULL,
    status character varying(255) NOT NULL,
    task_type character varying(255) NOT NULL,
    valid_flag integer DEFAULT 1
);


--
-- Name: housekeeping_tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.housekeeping_tasks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: housekeeping_tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.housekeeping_tasks_id_seq OWNED BY public.housekeeping_tasks.id;


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id bigint NOT NULL,
    booking_id bigint,
    room_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    billing_month character varying(16) NOT NULL,
    room_charge numeric(38,2) NOT NULL,
    old_electric_reading integer DEFAULT 0,
    new_electric_reading integer DEFAULT 0,
    electric_cost numeric(38,2) DEFAULT 0,
    old_water_reading integer DEFAULT 0,
    new_water_reading integer DEFAULT 0,
    water_cost numeric(38,2) DEFAULT 0,
    service_fee numeric(38,2) DEFAULT 0,
    total_amount numeric(38,2) NOT NULL,
    status character varying(32) DEFAULT 'PAID'::character varying,
    due_date character varying(32),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    agent_id bigint,
    property_id bigint,
    base_price numeric(38,2),
    created_by_user character varying(255),
    customer_name character varying(255),
    deposit_deducted numeric(38,2),
    discount_amount numeric(38,2),
    holiday_surcharge_percent integer,
    nights_count integer,
    payment_method character varying(255),
    payment_note character varying(255),
    pricing_breakdown text,
    room_number character varying(255),
    service_orders_summary text,
    updated_by_user character varying(255),
    voucher_code character varying(255),
    voucher_id bigint,
    weekend_price numeric(38,2)
);


--
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- Name: job_locks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_locks (
    lock_name character varying(100) NOT NULL,
    locked_by character varying(120),
    locked_until timestamp(6) without time zone NOT NULL
);


--
-- Name: job_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_records (
    id bigint NOT NULL,
    agent_username character varying(100) NOT NULL,
    completed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone,
    error_details_json text,
    error_summary text,
    execution_time_ms bigint,
    failed_count integer,
    file_name character varying(255),
    file_path character varying(500),
    file_size bigint,
    job_code character varying(64) NOT NULL,
    job_type character varying(50) NOT NULL,
    processed_records integer,
    progress_percent integer,
    property_id bigint NOT NULL,
    rollback_on_error boolean,
    started_at timestamp(6) without time zone,
    status character varying(30) NOT NULL,
    success_count integer,
    total_records integer,
    CONSTRAINT job_records_status_check CHECK (((status)::text = ANY ((ARRAY['QUEUED'::character varying, 'PROCESSING'::character varying, 'COMPLETED'::character varying, 'FAILED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: job_records_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.job_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: job_records_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.job_records_id_seq OWNED BY public.job_records.id;


--
-- Name: job_service_runtime_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_service_runtime_config (
    id bigint NOT NULL,
    auto_safe_mode_enabled boolean NOT NULL,
    dispatcher_tick_seconds integer NOT NULL,
    engine_enabled boolean NOT NULL,
    failure_backoff_seconds integer NOT NULL,
    history_retention_days integer NOT NULL,
    max_concurrent_jobs integer NOT NULL,
    max_cpu_load_percent integer NOT NULL,
    max_heap_usage_percent integer NOT NULL,
    max_ram_mb integer NOT NULL,
    max_upload_file_size_mb integer NOT NULL,
    pause_batch_jobs_when_stopped boolean NOT NULL,
    safe_mode_trigger_strikes integer NOT NULL,
    scheduler_pool_size integer NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    updated_by character varying(100),
    worker_core_threads integer NOT NULL,
    worker_max_threads integer NOT NULL
);


--
-- Name: lease_contracts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lease_contracts (
    id bigint NOT NULL,
    contract_code character varying(64) NOT NULL,
    room_number character varying(32) NOT NULL,
    tenant_name character varying(128) NOT NULL,
    phone character varying(32) NOT NULL,
    identity_card character varying(32) NOT NULL,
    start_date character varying(32) NOT NULL,
    end_date character varying(32) NOT NULL,
    monthly_rent numeric(38,2) NOT NULL,
    deposit_amount numeric(38,2) NOT NULL,
    payment_cycle_months integer DEFAULT 1,
    status character varying(32) DEFAULT 'ACTIVE'::character varying NOT NULL,
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    deposit_policy character varying(1024),
    electricity_rate numeric(38,2),
    handover_assets character varying(2048),
    house_rules character varying(2048),
    landlord_name character varying(255),
    landlord_phone character varying(255),
    notice_period_days integer,
    occupants_count integer,
    payment_due_day integer,
    service_fee numeric(38,2),
    tenant_address character varying(512),
    tenant_email character varying(255),
    terms_and_conditions character varying(4000),
    water_rate numeric(38,2),
    valid_flag integer DEFAULT 1,
    landlord_signature text,
    signed_at timestamp(6) without time zone,
    tenant_signature text,
    terms_accepted boolean
);


--
-- Name: lease_contracts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lease_contracts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lease_contracts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lease_contracts_id_seq OWNED BY public.lease_contracts.id;


--
-- Name: ledger_transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ledger_transactions (
    id bigint NOT NULL,
    date character varying(32) NOT NULL,
    description character varying(255) NOT NULL,
    type character varying(32) NOT NULL,
    category character varying(64) NOT NULL,
    amount numeric(38,2) NOT NULL,
    payment_method character varying(32) DEFAULT 'CASH'::character varying,
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    valid_flag integer DEFAULT 1
);


--
-- Name: ledger_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ledger_transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ledger_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ledger_transactions_id_seq OWNED BY public.ledger_transactions.id;


--
-- Name: maintenance_tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.maintenance_tickets (
    id bigint NOT NULL,
    room_number character varying(32) NOT NULL,
    issue_title character varying(255) NOT NULL,
    priority character varying(32) DEFAULT 'NORMAL'::character varying,
    status character varying(32) DEFAULT 'PENDING'::character varying,
    technician_name character varying(128),
    estimated_cost numeric(38,2) DEFAULT 0,
    reported_date character varying(32),
    notes text,
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    category character varying(255),
    valid_flag integer DEFAULT 1
);


--
-- Name: maintenance_tickets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.maintenance_tickets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: maintenance_tickets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.maintenance_tickets_id_seq OWNED BY public.maintenance_tickets.id;


--
-- Name: marketplace_listings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.marketplace_listings (
    id bigint NOT NULL,
    property_id bigint,
    room_id bigint,
    title character varying(255),
    room_number character varying(32),
    property_name character varying(255) NOT NULL,
    property_type character varying(32) NOT NULL,
    room_type character varying(32),
    image_url text,
    gallery_images text,
    video_url text,
    amenities text,
    description text,
    area_m2 double precision,
    max_occupants integer DEFAULT 2,
    direct_price numeric(15,2) DEFAULT 0,
    ota_price numeric(38,2),
    discount_percent integer DEFAULT 0,
    final_online_price numeric(38,2),
    is_listed_online boolean DEFAULT true,
    instant_booking boolean DEFAULT true,
    views_count integer DEFAULT 0,
    wishlist_count integer DEFAULT 0,
    total_bookings_count integer DEFAULT 0,
    rating double precision DEFAULT 5.0,
    reviews_count integer DEFAULT 0,
    rank_badge character varying(64) DEFAULT 'VERIFIED_STAY'::character varying,
    is_featured_boosted boolean DEFAULT false,
    commission_rate_percent integer DEFAULT 10,
    cancellation_policy character varying(32) DEFAULT 'FREE_24H'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    room_type_id bigint NOT NULL,
    room_type_name character varying(128),
    vat_inclusive boolean,
    vat_rate integer,
    boost_expires_at timestamp(6) without time zone,
    boost_extra_commission_percent integer,
    boost_mode character varying(32),
    boost_package_code character varying(32),
    boost_package_price numeric(15,2),
    boost_started_at timestamp(6) without time zone,
    boost_impressions_count integer,
    boost_last_rotated_at timestamp(6) without time zone,
    valid_flag integer DEFAULT 1
);


--
-- Name: marketplace_listings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.marketplace_listings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: marketplace_listings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.marketplace_listings_id_seq OWNED BY public.marketplace_listings.id;


--
-- Name: ota_boost_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ota_boost_orders (
    id bigint NOT NULL,
    agent_id bigint,
    amount_paid numeric(15,2),
    boost_mode character varying(32) NOT NULL,
    created_at timestamp(6) without time zone,
    duration_days integer,
    expires_at timestamp(6) without time zone,
    extra_commission_percent integer,
    listing_id bigint NOT NULL,
    order_code character varying(48) NOT NULL,
    package_code character varying(32) NOT NULL,
    package_label character varying(120),
    payment_method character varying(32),
    property_id bigint,
    property_name character varying(255),
    room_type_name character varying(255),
    started_at timestamp(6) without time zone,
    status character varying(24)
);


--
-- Name: ota_boost_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ota_boost_orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ota_boost_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ota_boost_orders_id_seq OWNED BY public.ota_boost_orders.id;


--
-- Name: partner_tax_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.partner_tax_profiles (
    id bigint NOT NULL,
    host_id character varying(64) NOT NULL,
    legal_name character varying(200) NOT NULL,
    entity_type character varying(32) DEFAULT 'COMPANY'::character varying NOT NULL,
    tax_code character varying(64),
    tax_address text,
    invoice_email character varying(128),
    verification_status character varying(32) DEFAULT 'VERIFIED'::character varying NOT NULL,
    bank_verification_status character varying(32) DEFAULT 'VERIFIED'::character varying NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: partner_tax_profiles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.partner_tax_profiles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: partner_tax_profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.partner_tax_profiles_id_seq OWNED BY public.partner_tax_profiles.id;


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id bigint NOT NULL,
    transaction_id character varying(64) NOT NULL,
    idempotency_key character varying(128) NOT NULL,
    account_id character varying(64) NOT NULL,
    amount numeric(15,2) NOT NULL,
    currency character varying(10) NOT NULL,
    status character varying(32) NOT NULL,
    gateway_reference character varying(128),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: payments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- Name: platform_daily_visitors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.platform_daily_visitors (
    stat_date date NOT NULL,
    visitor_id character varying(96) NOT NULL,
    first_path character varying(255),
    device_type character varying(20),
    first_seen_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: platform_page_traffic; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.platform_page_traffic (
    page_key character varying(64) NOT NULL,
    page_label character varying(160) NOT NULL,
    sample_path character varying(255) NOT NULL,
    total_views bigint DEFAULT 0 NOT NULL,
    views_today bigint DEFAULT 0 NOT NULL,
    last_stat_date date DEFAULT CURRENT_DATE NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: platform_system_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.platform_system_settings (
    id bigint NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    default_commission_rate numeric(5,2) DEFAULT 10.00 NOT NULL,
    vat_tax_rate numeric(5,2) DEFAULT 8.00 NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    auto_payout_enabled boolean DEFAULT false NOT NULL,
    payout_hold_days integer DEFAULT 3 NOT NULL,
    auto_approve_hotel_registration boolean DEFAULT false NOT NULL,
    max_voucher_discount_rate numeric(5,2) DEFAULT 40.00 NOT NULL,
    support_email character varying(128) DEFAULT 'support@smartstay.vn'::character varying,
    support_hotline character varying(32) DEFAULT '1900 8899'::character varying,
    vnpay_enabled boolean DEFAULT true NOT NULL,
    momo_enabled boolean DEFAULT true NOT NULL,
    zalopay_enabled boolean DEFAULT true NOT NULL,
    stripe_enabled boolean DEFAULT true NOT NULL,
    free_cancel_hours integer DEFAULT 48 NOT NULL,
    penalty_percent integer DEFAULT 100 NOT NULL,
    status_flag integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    invalidated_at timestamp with time zone,
    host_payout_time character varying(10) DEFAULT '18:00'::character varying,
    no_show_cancel_host_payout_percent numeric(5,2) DEFAULT 40.00,
    senior_approval_threshold numeric(19,2) DEFAULT 5000000.00,
    require_senior_approval_for_bank_payout boolean DEFAULT true
);


--
-- Name: platform_system_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.platform_system_settings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: platform_system_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.platform_system_settings_id_seq OWNED BY public.platform_system_settings.id;


--
-- Name: platform_traffic_daily; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.platform_traffic_daily (
    stat_date date NOT NULL,
    page_views bigint DEFAULT 0 NOT NULL,
    unique_visitors bigint DEFAULT 0 NOT NULL,
    desktop_views bigint DEFAULT 0 NOT NULL,
    mobile_views bigint DEFAULT 0 NOT NULL,
    tablet_views bigint DEFAULT 0 NOT NULL,
    home_views bigint DEFAULT 0 NOT NULL,
    search_views bigint DEFAULT 0 NOT NULL,
    listing_views bigint DEFAULT 0 NOT NULL,
    destination_views bigint DEFAULT 0 NOT NULL,
    blog_views bigint DEFAULT 0 NOT NULL,
    other_views bigint DEFAULT 0 NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: promotion_vouchers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotion_vouchers (
    id bigint NOT NULL,
    code character varying(64) NOT NULL,
    discount_percent integer NOT NULL,
    max_discount numeric(38,2) NOT NULL,
    min_booking_value numeric(38,2) NOT NULL,
    scope_type character varying(32) NOT NULL,
    usage_limit_type character varying(32) DEFAULT 'TOTAL_TIMES'::character varying NOT NULL,
    max_usage_count integer DEFAULT 100,
    used_count integer DEFAULT 0,
    valid_from character varying(32) NOT NULL,
    valid_until character varying(32) NOT NULL,
    status character varying(32) DEFAULT 'ACTIVE'::character varying NOT NULL,
    applied_target_display character varying(255),
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    campaign_name character varying(255),
    description text,
    geo_scope_type character varying(32),
    target_feature character varying(64),
    target_property_types character varying(255),
    target_province_codes text,
    target_province_names text,
    target_regions character varying(255),
    target_property_ids text,
    target_property_names text,
    target_ward_codes text,
    target_ward_names text,
    stackable_with_vip boolean,
    valid_flag integer DEFAULT 1
);


--
-- Name: promotion_vouchers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotion_vouchers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: promotion_vouchers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotion_vouchers_id_seq OWNED BY public.promotion_vouchers.id;


--
-- Name: properties; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.properties (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    property_type character varying(32) NOT NULL,
    address character varying(255) NOT NULL,
    city character varying(64) NOT NULL,
    phone character varying(32),
    total_rooms integer DEFAULT 0,
    agent_id bigint,
    description text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    valid_flag integer DEFAULT 1
);


--
-- Name: properties_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.properties_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: properties_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.properties_id_seq OWNED BY public.properties.id;


--
-- Name: property_automation_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.property_automation_configs (
    id bigint NOT NULL,
    auto_cancel_noshow_enabled boolean NOT NULL,
    auto_cancel_unpaid_enabled boolean NOT NULL,
    auto_checkout_enabled boolean NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    default_check_in_time character varying(10) NOT NULL,
    default_check_out_time character varying(10) NOT NULL,
    late_checkin_grace_minutes integer NOT NULL,
    late_checkout_action character varying(40) NOT NULL,
    late_checkout_grace_minutes integer NOT NULL,
    pre_checkin_reminder_enabled boolean NOT NULL,
    property_id bigint NOT NULL,
    unpaid_hold_minutes integer NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    updated_by character varying(100),
    auto_assign_online_booking_enabled boolean,
    online_booking_target_room_state character varying(40)
);


--
-- Name: property_automation_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.property_automation_configs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: property_automation_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.property_automation_configs_id_seq OWNED BY public.property_automation_configs.id;


--
-- Name: property_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.property_reviews (
    id bigint NOT NULL,
    booking_id bigint,
    comment text NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    host_reply text,
    hotel_name character varying(200) NOT NULL,
    property_id bigint,
    rating integer NOT NULL,
    replied_at timestamp(6) without time zone,
    replied_by character varying(100),
    room_id bigint,
    status character varying(24) NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    user_name character varying(150) NOT NULL,
    username character varying(100),
    check_in_date character varying(32),
    check_out_date character varying(32),
    guest_email character varying(160),
    guest_phone character varying(40),
    listing_id bigint,
    room_number character varying(50),
    room_type_id bigint,
    room_type_name character varying(180),
    valid_flag integer DEFAULT 1
);


--
-- Name: property_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.property_reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: property_reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.property_reviews_id_seq OWNED BY public.property_reviews.id;


--
-- Name: reconciliation_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reconciliation_records (
    id bigint NOT NULL,
    reconciliation_code character varying(64) NOT NULL,
    period character varying(32) NOT NULL,
    expected_amount numeric(15,2) NOT NULL,
    received_amount numeric(15,2) NOT NULL,
    difference numeric(15,2) NOT NULL,
    status character varying(32) DEFAULT 'MATCHED'::character varying NOT NULL,
    matched_count integer DEFAULT 0,
    mismatched_count integer DEFAULT 0,
    reconciled_by character varying(64),
    reconciled_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    notes text
);


--
-- Name: reconciliation_records_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reconciliation_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reconciliation_records_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reconciliation_records_id_seq OWNED BY public.reconciliation_records.id;


--
-- Name: resource_audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resource_audit_logs (
    id bigint NOT NULL,
    action character varying(64) NOT NULL,
    actor character varying(100) NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    severity character varying(20) NOT NULL,
    summary text NOT NULL,
    target_service character varying(64) NOT NULL
);


--
-- Name: resource_audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.resource_audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: resource_audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.resource_audit_logs_id_seq OWNED BY public.resource_audit_logs.id;


--
-- Name: room_audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.room_audit_logs (
    id bigint NOT NULL,
    actor_role character varying(64),
    actor_type character varying(24) NOT NULL,
    actor_username character varying(100) NOT NULL,
    booking_id bigint,
    created_at timestamp(6) without time zone NOT NULL,
    customer_name character varying(150),
    event_type character varying(50) NOT NULL,
    new_booking_status character varying(32),
    new_room_status character varying(32),
    previous_booking_status character varying(32),
    previous_room_status character varying(32),
    property_id bigint NOT NULL,
    room_id bigint,
    room_number character varying(32),
    summary text NOT NULL
);


--
-- Name: room_audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.room_audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: room_audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.room_audit_logs_id_seq OWNED BY public.room_audit_logs.id;


--
-- Name: room_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.room_types (
    id bigint NOT NULL,
    property_id bigint NOT NULL,
    name character varying(128) NOT NULL,
    base_price numeric(38,2) NOT NULL,
    amenities text,
    description text,
    image_url text,
    gallery_images text,
    video_url text,
    area_m2 double precision,
    max_occupants integer DEFAULT 2,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    vat_inclusive boolean,
    valid_flag integer DEFAULT 1
);


--
-- Name: room_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.room_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: room_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.room_types_id_seq OWNED BY public.room_types.id;


--
-- Name: rooms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rooms (
    id bigint NOT NULL,
    property_id bigint NOT NULL,
    room_number character varying(32) NOT NULL,
    floor integer DEFAULT 1,
    room_type character varying(32),
    status character varying(32) DEFAULT 'AVAILABLE'::character varying NOT NULL,
    base_price numeric(38,2) NOT NULL,
    electricity_rate numeric(38,2) DEFAULT 3500.00,
    water_rate numeric(38,2) DEFAULT 25000.00,
    amenities character varying(512),
    image_url text,
    gallery_images text,
    video_url text,
    description text,
    area_m2 double precision,
    max_occupants integer DEFAULT 2,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    room_type_id bigint,
    valid_flag integer DEFAULT 1
);


--
-- Name: rooms_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rooms_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rooms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rooms_id_seq OWNED BY public.rooms.id;


--
-- Name: scheduled_job_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scheduled_job_configs (
    id bigint NOT NULL,
    description text,
    display_name character varying(150) NOT NULL,
    enabled boolean NOT NULL,
    interval_seconds integer NOT NULL,
    job_type character varying(64) NOT NULL,
    last_affected_count integer,
    last_duration_ms bigint,
    last_message text,
    last_run_at timestamp(6) without time zone,
    last_scanned_count integer,
    last_status character varying(32),
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: scheduled_job_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scheduled_job_configs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scheduled_job_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scheduled_job_configs_id_seq OWNED BY public.scheduled_job_configs.id;


--
-- Name: service_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_items (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    category character varying(32) NOT NULL,
    price numeric(38,2) NOT NULL,
    unit character varying(32) NOT NULL,
    icon character varying(64) NOT NULL,
    description character varying(1024),
    agent_id bigint,
    property_id bigint,
    property_name character varying(255),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    valid_flag integer DEFAULT 1
);


--
-- Name: service_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.service_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: service_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.service_items_id_seq OWNED BY public.service_items.id;


--
-- Name: service_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_orders (
    id bigint NOT NULL,
    room_number character varying(32) NOT NULL,
    customer_name character varying(128) NOT NULL,
    item_name character varying(255) NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    unit_price numeric(38,2) NOT NULL,
    total_price numeric(38,2) NOT NULL,
    ordered_at character varying(32),
    status character varying(32) DEFAULT 'DELIVERED'::character varying NOT NULL,
    agent_id bigint,
    property_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    valid_flag integer DEFAULT 1
);


--
-- Name: service_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.service_orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: service_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.service_orders_id_seq OWNED BY public.service_orders.id;


--
-- Name: service_resource_policies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.service_resource_policies (
    service_key character varying(64) NOT NULL,
    context_path character varying(32),
    display_name character varying(120) NOT NULL,
    max_db_pool integer NOT NULL,
    max_metaspace_mb integer NOT NULL,
    max_ram_mb integer NOT NULL,
    max_threads integer NOT NULL,
    min_ram_mb integer NOT NULL,
    min_viable_max_ram_mb integer NOT NULL,
    port integer NOT NULL,
    run_config_name character varying(120),
    sort_order integer NOT NULL,
    tier character varying(32),
    updated_at timestamp(6) without time zone NOT NULL,
    updated_by character varying(100),
    weight integer NOT NULL
);


--
-- Name: settlements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settlements (
    id bigint NOT NULL,
    settlement_code character varying(64) NOT NULL,
    host_id character varying(64) NOT NULL,
    host_name character varying(128),
    period_start timestamp with time zone NOT NULL,
    period_end timestamp with time zone NOT NULL,
    total_gmv numeric(15,2) DEFAULT 0,
    total_commission numeric(15,2) DEFAULT 0,
    total_tax numeric(15,2) DEFAULT 0,
    amount_due numeric(15,2) NOT NULL,
    payout_amount numeric(15,2) DEFAULT 0,
    payment_method character varying(32) DEFAULT 'VIETQR'::character varying,
    settlement_type character varying(32) DEFAULT 'HOST_PAYABLE_COMMISSION'::character varying NOT NULL,
    status character varying(32) DEFAULT 'PENDING'::character varying NOT NULL,
    due_date timestamp with time zone,
    paid_at timestamp with time zone,
    note text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    bank_name character varying(128),
    bank_account character varying(64),
    bank_owner character varying(128),
    reject_reason text,
    hold_reason text,
    wallet_code character varying(48),
    requires_senior_approval boolean DEFAULT false,
    submitted_by character varying(80),
    submitted_at timestamp without time zone,
    senior_approved_by character varying(80),
    senior_approved_at timestamp without time zone,
    approval_note text
);


--
-- Name: settlements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.settlements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: settlements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.settlements_id_seq OWNED BY public.settlements.id;


--
-- Name: subscription_invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_invoices (
    id bigint NOT NULL,
    invoice_code character varying(64) NOT NULL,
    subscription_id bigint NOT NULL,
    host_id character varying(64) NOT NULL,
    host_name character varying(128),
    plan_code character varying(32) NOT NULL,
    amount numeric(15,2) NOT NULL,
    tax_amount numeric(15,2) DEFAULT 0,
    total_amount numeric(15,2) NOT NULL,
    status character varying(24) DEFAULT 'PAID'::character varying NOT NULL,
    billing_period character varying(64),
    journal_entry_id bigint,
    paid_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: subscription_invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subscription_invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subscription_invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscription_invoices_id_seq OWNED BY public.subscription_invoices.id;


--
-- Name: subscription_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_plans (
    id bigint NOT NULL,
    plan_code character varying(32) NOT NULL,
    name character varying(80) NOT NULL,
    monthly_price numeric(15,2) DEFAULT 0 NOT NULL,
    currency character varying(10) DEFAULT 'VND'::character varying NOT NULL,
    max_rooms integer DEFAULT 20,
    max_staff integer DEFAULT 5,
    features text,
    status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subscription_plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscription_plans_id_seq OWNED BY public.subscription_plans.id;


--
-- Name: tax_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tax_rules (
    id bigint NOT NULL,
    tax_type character varying(32) DEFAULT 'VAT'::character varying NOT NULL,
    rate_percent numeric(5,2) NOT NULL,
    is_inclusive boolean DEFAULT false,
    applicable_service character varying(64) DEFAULT 'PLATFORM_COMMISSION'::character varying NOT NULL,
    country character varying(10) DEFAULT 'VN'::character varying,
    status character varying(32) DEFAULT 'ACTIVE'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    entity_type character varying(32) DEFAULT 'ALL'::character varying,
    withholding_required boolean DEFAULT false
);


--
-- Name: tax_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tax_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tax_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tax_rules_id_seq OWNED BY public.tax_rules.id;


--
-- Name: amenities id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amenities ALTER COLUMN id SET DEFAULT nextval('public.amenities_id_seq'::regclass);


--
-- Name: bookings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings ALTER COLUMN id SET DEFAULT nextval('public.bookings_id_seq'::regclass);


--
-- Name: cms_banners id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cms_banners ALTER COLUMN id SET DEFAULT nextval('public.cms_banners_id_seq'::regclass);


--
-- Name: commission_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_rules ALTER COLUMN id SET DEFAULT nextval('public.commission_rules_id_seq'::regclass);


--
-- Name: customers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers ALTER COLUMN id SET DEFAULT nextval('public.customers_id_seq'::regclass);


--
-- Name: destination_profiles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_profiles ALTER COLUMN id SET DEFAULT nextval('public.destination_profiles_id_seq'::regclass);


--
-- Name: dynamic_price_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dynamic_price_rules ALTER COLUMN id SET DEFAULT nextval('public.dynamic_price_rules_id_seq'::regclass);


--
-- Name: finance_accounts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_accounts ALTER COLUMN id SET DEFAULT nextval('public.finance_accounts_id_seq'::regclass);


--
-- Name: finance_fee_tax_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_fee_tax_configs ALTER COLUMN id SET DEFAULT nextval('public.finance_fee_tax_configs_id_seq'::regclass);


--
-- Name: finance_journal_entries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_journal_entries ALTER COLUMN id SET DEFAULT nextval('public.finance_journal_entries_id_seq'::regclass);


--
-- Name: finance_journal_lines id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_journal_lines ALTER COLUMN id SET DEFAULT nextval('public.finance_journal_lines_id_seq'::regclass);


--
-- Name: finance_refunds id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_refunds ALTER COLUMN id SET DEFAULT nextval('public.finance_refunds_id_seq'::regclass);


--
-- Name: financial_ledger id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.financial_ledger ALTER COLUMN id SET DEFAULT nextval('public.financial_ledger_id_seq'::regclass);


--
-- Name: host_account_balances id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_account_balances ALTER COLUMN id SET DEFAULT nextval('public.host_account_balances_id_seq'::regclass);


--
-- Name: hotel_subscriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel_subscriptions ALTER COLUMN id SET DEFAULT nextval('public.hotel_subscriptions_id_seq'::regclass);


--
-- Name: housekeeping_tasks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.housekeeping_tasks ALTER COLUMN id SET DEFAULT nextval('public.housekeeping_tasks_id_seq'::regclass);


--
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- Name: job_records id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_records ALTER COLUMN id SET DEFAULT nextval('public.job_records_id_seq'::regclass);


--
-- Name: lease_contracts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lease_contracts ALTER COLUMN id SET DEFAULT nextval('public.lease_contracts_id_seq'::regclass);


--
-- Name: ledger_transactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ledger_transactions ALTER COLUMN id SET DEFAULT nextval('public.ledger_transactions_id_seq'::regclass);


--
-- Name: maintenance_tickets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_tickets ALTER COLUMN id SET DEFAULT nextval('public.maintenance_tickets_id_seq'::regclass);


--
-- Name: marketplace_listings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.marketplace_listings ALTER COLUMN id SET DEFAULT nextval('public.marketplace_listings_id_seq'::regclass);


--
-- Name: ota_boost_orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ota_boost_orders ALTER COLUMN id SET DEFAULT nextval('public.ota_boost_orders_id_seq'::regclass);


--
-- Name: partner_tax_profiles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.partner_tax_profiles ALTER COLUMN id SET DEFAULT nextval('public.partner_tax_profiles_id_seq'::regclass);


--
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- Name: platform_system_settings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.platform_system_settings ALTER COLUMN id SET DEFAULT nextval('public.platform_system_settings_id_seq'::regclass);


--
-- Name: promotion_vouchers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotion_vouchers ALTER COLUMN id SET DEFAULT nextval('public.promotion_vouchers_id_seq'::regclass);


--
-- Name: properties id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.properties ALTER COLUMN id SET DEFAULT nextval('public.properties_id_seq'::regclass);


--
-- Name: property_automation_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.property_automation_configs ALTER COLUMN id SET DEFAULT nextval('public.property_automation_configs_id_seq'::regclass);


--
-- Name: property_reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.property_reviews ALTER COLUMN id SET DEFAULT nextval('public.property_reviews_id_seq'::regclass);


--
-- Name: reconciliation_records id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reconciliation_records ALTER COLUMN id SET DEFAULT nextval('public.reconciliation_records_id_seq'::regclass);


--
-- Name: resource_audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_audit_logs ALTER COLUMN id SET DEFAULT nextval('public.resource_audit_logs_id_seq'::regclass);


--
-- Name: room_audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room_audit_logs ALTER COLUMN id SET DEFAULT nextval('public.room_audit_logs_id_seq'::regclass);


--
-- Name: room_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room_types ALTER COLUMN id SET DEFAULT nextval('public.room_types_id_seq'::regclass);


--
-- Name: rooms id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms ALTER COLUMN id SET DEFAULT nextval('public.rooms_id_seq'::regclass);


--
-- Name: scheduled_job_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scheduled_job_configs ALTER COLUMN id SET DEFAULT nextval('public.scheduled_job_configs_id_seq'::regclass);


--
-- Name: service_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_items ALTER COLUMN id SET DEFAULT nextval('public.service_items_id_seq'::regclass);


--
-- Name: service_orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_orders ALTER COLUMN id SET DEFAULT nextval('public.service_orders_id_seq'::regclass);


--
-- Name: settlements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements ALTER COLUMN id SET DEFAULT nextval('public.settlements_id_seq'::regclass);


--
-- Name: subscription_invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_invoices ALTER COLUMN id SET DEFAULT nextval('public.subscription_invoices_id_seq'::regclass);


--
-- Name: subscription_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_plans ALTER COLUMN id SET DEFAULT nextval('public.subscription_plans_id_seq'::regclass);


--
-- Name: tax_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_rules ALTER COLUMN id SET DEFAULT nextval('public.tax_rules_id_seq'::regclass);


--
-- Data for Name: amenities; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.amenities (id, name, icon, category, is_custom, property_id, created_at, valid_flag) FROM stdin;
467	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	14	2026-12-27 10:12:24.923279+07	1
468	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	14	2026-12-27 10:12:24.926841+07	1
469	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	14	2026-12-27 10:12:24.927123+07	1
35	Wifi 5G Siêu Tốc	fa-wifi	GENERAL	f	3	2026-09-12 14:16:54.066161+07	1
36	Điều Hòa 2 Chiều	fa-snowflake	GENERAL	f	3	2026-09-12 14:16:54.066252+07	1
37	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	GENERAL	f	3	2026-09-12 14:16:54.066273+07	1
38	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	GENERAL	f	3	2026-09-12 14:16:54.066289+07	1
39	Thang Máy Hiện Đại	fa-elevator	GENERAL	f	3	2026-09-12 14:16:54.066303+07	1
40	Smart TV (Netflix/Youtube)	fa-tv	GENERAL	f	3	2026-09-12 14:16:54.066378+07	1
41	Tủ Lạnh Minibar	fa-snowflake	GENERAL	f	3	2026-09-12 14:16:54.066459+07	1
42	Đưa Đón Sân Bay	fa-van-shuttle	GENERAL	f	3	2026-09-12 14:16:54.066483+07	1
43	Cho Thuê Xe Gắn Máy	fa-square-parking	GENERAL	f	3	2026-09-12 14:16:54.066502+07	1
44	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	GENERAL	f	3	2026-09-12 14:16:54.066516+07	1
45	Phòng Gym & Fitness	fa-dumbbell	GENERAL	f	3	2026-09-12 14:16:54.066529+07	1
62	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	GENERAL	f	4	2026-09-12 14:38:28.099745+07	1
63	Thang Máy Hiện Đại	fa-elevator	GENERAL	f	4	2026-09-12 14:38:28.09976+07	1
64	Bình Tắm Nóng Lạnh	fa-snowflake	GENERAL	f	4	2026-09-12 14:38:28.099767+07	1
65	Bồn Tắm Sục (Jacuzzi)	fa-bath	GENERAL	f	4	2026-09-12 14:38:28.099778+07	1
66	Khóa Cửa Thông Minh	fa-shield-halved	GENERAL	f	4	2026-09-12 14:38:28.099823+07	1
67	Máy Sấy Tóc & Bàn Ủi	fa-circle-check	GENERAL	f	4	2026-09-12 14:38:28.099835+07	1
68	Smart TV (Netflix/Youtube)	fa-tv	GENERAL	f	4	2026-09-12 14:38:28.099839+07	1
69	Tủ Lạnh Minibar	fa-snowflake	GENERAL	f	4	2026-09-12 14:38:28.099846+07	1
70	Ban Công / View Đẹp	fa-circle-check	GENERAL	f	4	2026-09-12 14:38:28.099856+07	1
74	Có Ghế Sô Pha	fa-couch	CUSTOM	t	4	2026-09-12 14:45:15.637396+07	1
75	Wifi 5G Siêu Tốc	fa-wifi	GENERAL	f	5	2026-09-12 18:25:02.94033+07	1
76	Điều Hòa 2 Chiều	fa-snowflake	GENERAL	f	5	2026-09-12 18:25:02.940343+07	1
77	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	GENERAL	f	5	2026-09-12 18:25:02.940351+07	1
78	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	GENERAL	f	5	2026-09-12 18:25:02.940356+07	1
79	Thang Máy Hiện Đại	fa-elevator	GENERAL	f	5	2026-09-12 18:25:02.940361+07	1
80	Wifi 5G Siêu Tốc	fa-wifi	GENERAL	f	6	2026-09-12 19:04:25.425195+07	1
81	Điều Hòa 2 Chiều	fa-snowflake	GENERAL	f	6	2026-09-12 19:04:25.42522+07	1
82	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	GENERAL	f	6	2026-09-12 19:04:25.425306+07	1
83	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	GENERAL	f	6	2026-09-12 19:04:25.425318+07	1
84	Thang Máy Hiện Đại	fa-elevator	GENERAL	f	6	2026-09-12 19:04:25.42533+07	1
85	Smart TV (Netflix/Youtube)	fa-tv	GENERAL	f	6	2026-09-12 19:04:25.425335+07	1
86	Tủ Lạnh Minibar	fa-snowflake	GENERAL	f	6	2026-09-12 19:04:25.425344+07	1
87	Hồ Bơi / Bể Bơi Vô Cực	fa-person-swimming	GENERAL	f	6	2026-09-12 19:04:25.425396+07	1
88	Phòng Gym & Fitness	fa-dumbbell	GENERAL	f	6	2026-09-12 19:04:25.425412+07	1
89	Wifi 5G Siêu Tốc	fa-wifi	GENERAL	f	7	2026-09-12 19:10:47.452622+07	1
90	Điều Hòa 2 Chiều	fa-snowflake	GENERAL	f	7	2026-09-12 19:10:47.452638+07	1
91	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	GENERAL	f	7	2026-09-12 19:10:47.452645+07	1
92	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	GENERAL	f	7	2026-09-12 19:10:47.45265+07	1
93	Thang Máy Hiện Đại	fa-elevator	GENERAL	f	7	2026-09-12 19:10:47.452657+07	1
95	Wifi 5G Tốc Độ Cao	fa-wifi	ROOM	f	8	2026-11-24 13:42:33.981615+07	1
96	Điều Hòa 2 Chiều	fa-snowflake	ROOM	f	8	2026-11-24 13:42:34.009765+07	1
97	Smart TV 4K	fa-tv	ROOM	f	8	2026-11-24 13:42:34.035788+07	1
98	Bồn Tắm Cao Cấp	fa-bath	ROOM	f	8	2026-11-24 13:42:34.064003+07	1
99	Lễ Tân 24/7	fa-bell-concierge	SERVICE	f	8	2026-11-24 13:42:34.092372+07	1
100	Bãi Đỗ Xe Miễn Phí	fa-square-parking	FACILITY	f	8	2026-11-24 13:42:34.117568+07	1
101	Bữa Sáng Buffet	fa-utensils	DINING	f	8	2026-11-24 13:42:34.1411+07	1
102	Hồ Bơi Ngoài Trời	fa-person-swimming	FACILITY	f	8	2026-11-24 13:42:34.16387+07	1
103	Wifi 5G Tốc Độ Cao	fa-wifi	ROOM	f	9	2026-11-24 13:43:16.271646+07	1
104	Điều Hòa 2 Chiều	fa-snowflake	ROOM	f	9	2026-11-24 13:43:16.293501+07	1
105	Smart TV 4K	fa-tv	ROOM	f	9	2026-11-24 13:43:16.315588+07	1
106	Bồn Tắm Cao Cấp	fa-bath	ROOM	f	9	2026-11-24 13:43:16.339477+07	1
107	Lễ Tân 24/7	fa-bell-concierge	SERVICE	f	9	2026-11-24 13:43:16.361175+07	1
108	Bãi Đỗ Xe Miễn Phí	fa-square-parking	FACILITY	f	9	2026-11-24 13:43:16.388769+07	1
109	Bữa Sáng Buffet	fa-utensils	DINING	f	9	2026-11-24 13:43:16.410836+07	1
110	Hồ Bơi Ngoài Trời	fa-person-swimming	FACILITY	f	9	2026-11-24 13:43:16.43283+07	1
111	Wifi 5G Tốc Độ Cao	fa-wifi	ROOM	f	10	2026-11-24 13:43:17.434256+07	1
112	Điều Hòa 2 Chiều	fa-snowflake	ROOM	f	10	2026-11-24 13:43:17.459228+07	1
113	Smart TV 4K	fa-tv	ROOM	f	10	2026-11-24 13:43:17.482456+07	1
114	Bồn Tắm Cao Cấp	fa-bath	ROOM	f	10	2026-11-24 13:43:17.505682+07	1
115	Lễ Tân 24/7	fa-bell-concierge	SERVICE	f	10	2026-11-24 13:43:17.527625+07	1
116	Bãi Đỗ Xe Miễn Phí	fa-square-parking	FACILITY	f	10	2026-11-24 13:43:17.549111+07	1
117	Bữa Sáng Buffet	fa-utensils	DINING	f	10	2026-11-24 13:43:17.574097+07	1
118	Hồ Bơi Ngoài Trời	fa-person-swimming	FACILITY	f	10	2026-11-24 13:43:17.597346+07	1
119	Wifi 5G Tốc Độ Cao	fa-wifi	ROOM	f	11	2026-11-24 13:43:18.62524+07	1
120	Điều Hòa 2 Chiều	fa-snowflake	ROOM	f	11	2026-11-24 13:43:18.649592+07	1
121	Smart TV 4K	fa-tv	ROOM	f	11	2026-11-24 13:43:18.673132+07	1
122	Bồn Tắm Cao Cấp	fa-bath	ROOM	f	11	2026-11-24 13:43:18.698099+07	1
123	Lễ Tân 24/7	fa-bell-concierge	SERVICE	f	11	2026-11-24 13:43:18.722736+07	1
124	Bãi Đỗ Xe Miễn Phí	fa-square-parking	FACILITY	f	11	2026-11-24 13:43:18.745425+07	1
125	Bữa Sáng Buffet	fa-utensils	DINING	f	11	2026-11-24 13:43:18.768885+07	1
126	Hồ Bơi Ngoài Trời	fa-person-swimming	FACILITY	f	11	2026-11-24 13:43:18.790649+07	1
127	Wifi 5G Tốc Độ Cao	fa-wifi	ROOM	f	12	2026-11-24 13:43:19.812451+07	1
128	Điều Hòa 2 Chiều	fa-snowflake	ROOM	f	12	2026-11-24 13:43:19.838341+07	1
129	Smart TV 4K	fa-tv	ROOM	f	12	2026-11-24 13:43:19.864718+07	1
130	Bồn Tắm Cao Cấp	fa-bath	ROOM	f	12	2026-11-24 13:43:19.886985+07	1
131	Lễ Tân 24/7	fa-bell-concierge	SERVICE	f	12	2026-11-24 13:43:19.910218+07	1
132	Bãi Đỗ Xe Miễn Phí	fa-square-parking	FACILITY	f	12	2026-11-24 13:43:19.938585+07	1
133	Bữa Sáng Buffet	fa-utensils	DINING	f	12	2026-11-24 13:43:19.961182+07	1
134	Hồ Bơi Ngoài Trời	fa-person-swimming	FACILITY	f	12	2026-11-24 13:43:19.983598+07	1
135	Wifi 5G Tốc Độ Cao	fa-wifi	ROOM	f	13	2026-11-24 13:43:20.826438+07	1
136	Điều Hòa 2 Chiều	fa-snowflake	ROOM	f	13	2026-11-24 13:43:20.851718+07	1
137	Smart TV 4K	fa-tv	ROOM	f	13	2026-11-24 13:43:20.875448+07	1
138	Bồn Tắm Cao Cấp	fa-bath	ROOM	f	13	2026-11-24 13:43:20.897217+07	1
139	Lễ Tân 24/7	fa-bell-concierge	SERVICE	f	13	2026-11-24 13:43:20.919177+07	1
140	Bãi Đỗ Xe Miễn Phí	fa-square-parking	FACILITY	f	13	2026-11-24 13:43:20.942196+07	1
141	Bữa Sáng Buffet	fa-utensils	DINING	f	13	2026-11-24 13:43:20.96499+07	1
142	Hồ Bơi Ngoài Trời	fa-person-swimming	FACILITY	f	13	2026-11-24 13:43:20.990429+07	1
470	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	14	2026-12-27 10:12:24.927384+07	1
471	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	14	2026-12-27 10:12:24.927652+07	1
472	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	14	2026-12-27 10:12:24.927895+07	1
473	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	14	2026-12-27 10:12:24.928134+07	1
474	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	14	2026-12-27 10:12:24.928357+07	1
491	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	17	2026-12-27 10:13:06.779872+07	1
492	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	17	2026-12-27 10:13:06.783581+07	1
493	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	17	2026-12-27 10:13:06.784259+07	1
494	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	17	2026-12-27 10:13:06.784718+07	1
495	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	17	2026-12-27 10:13:06.785093+07	1
496	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	17	2026-12-27 10:13:06.785504+07	1
497	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	17	2026-12-27 10:13:06.785888+07	1
498	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	17	2026-12-27 10:13:06.786203+07	1
515	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	20	2026-12-27 10:13:08.852841+07	1
516	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	20	2026-12-27 10:13:08.855209+07	1
517	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	20	2026-12-27 10:13:08.855448+07	1
518	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	20	2026-12-27 10:13:08.855698+07	1
519	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	20	2026-12-27 10:13:08.856019+07	1
520	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	20	2026-12-27 10:13:08.856626+07	1
521	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	20	2026-12-27 10:13:08.856902+07	1
522	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	20	2026-12-27 10:13:08.857161+07	1
539	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	23	2026-12-27 10:13:10.98354+07	1
540	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	23	2026-12-27 10:13:10.984695+07	1
541	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	23	2026-12-27 10:13:10.984864+07	1
542	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	23	2026-12-27 10:13:10.985042+07	1
543	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	23	2026-12-27 10:13:10.985186+07	1
544	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	23	2026-12-27 10:13:10.985323+07	1
545	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	23	2026-12-27 10:13:10.985451+07	1
546	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	23	2026-12-27 10:13:10.985569+07	1
563	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	26	2026-12-27 10:13:13.09389+07	1
564	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	26	2026-12-27 10:13:13.096094+07	1
565	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	26	2026-12-27 10:13:13.097645+07	1
566	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	26	2026-12-27 10:13:13.09791+07	1
567	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	26	2026-12-27 10:13:13.098113+07	1
568	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	26	2026-12-27 10:13:13.098567+07	1
569	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	26	2026-12-27 10:13:13.098768+07	1
570	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	26	2026-12-27 10:13:13.098941+07	1
587	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	29	2026-12-27 10:13:15.370779+07	1
588	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	29	2026-12-27 10:13:15.373682+07	1
589	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	29	2026-12-27 10:13:15.374019+07	1
590	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	29	2026-12-27 10:13:15.374383+07	1
591	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	29	2026-12-27 10:13:15.374995+07	1
592	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	29	2026-12-27 10:13:15.376108+07	1
593	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	29	2026-12-27 10:13:15.37643+07	1
594	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	29	2026-12-27 10:13:15.376667+07	1
611	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	32	2026-12-27 10:13:17.712126+07	1
612	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	32	2026-12-27 10:13:17.715279+07	1
613	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	32	2026-12-27 10:13:17.715637+07	1
614	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	32	2026-12-27 10:13:17.715979+07	1
615	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	32	2026-12-27 10:13:17.716382+07	1
616	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	32	2026-12-27 10:13:17.718964+07	1
617	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	32	2026-12-27 10:13:17.719306+07	1
618	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	32	2026-12-27 10:13:17.719571+07	1
627	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	34	2026-12-27 10:13:19.145781+07	1
628	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	34	2026-12-27 10:13:19.147984+07	1
629	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	34	2026-12-27 10:13:19.148253+07	1
630	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	34	2026-12-27 10:13:19.148551+07	1
631	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	34	2026-12-27 10:13:19.148797+07	1
632	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	34	2026-12-27 10:13:19.149062+07	1
633	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	34	2026-12-27 10:13:19.149331+07	1
634	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	34	2026-12-27 10:13:19.149559+07	1
643	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	36	2026-12-27 10:13:20.4831+07	1
475	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	15	2026-12-27 10:13:05.37882+07	1
476	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	15	2026-12-27 10:13:05.382035+07	1
477	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	15	2026-12-27 10:13:05.382517+07	1
478	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	15	2026-12-27 10:13:05.382826+07	1
479	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	15	2026-12-27 10:13:05.383105+07	1
480	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	15	2026-12-27 10:13:05.383387+07	1
481	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	15	2026-12-27 10:13:05.383612+07	1
482	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	15	2026-12-27 10:13:05.383818+07	1
499	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	18	2026-12-27 10:13:07.462496+07	1
500	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	18	2026-12-27 10:13:07.465112+07	1
501	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	18	2026-12-27 10:13:07.465405+07	1
502	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	18	2026-12-27 10:13:07.465647+07	1
503	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	18	2026-12-27 10:13:07.465996+07	1
504	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	18	2026-12-27 10:13:07.466297+07	1
505	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	18	2026-12-27 10:13:07.46663+07	1
506	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	18	2026-12-27 10:13:07.466976+07	1
523	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	21	2026-12-27 10:13:09.563785+07	1
524	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	21	2026-12-27 10:13:09.566393+07	1
525	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	21	2026-12-27 10:13:09.56786+07	1
526	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	21	2026-12-27 10:13:09.568198+07	1
527	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	21	2026-12-27 10:13:09.568443+07	1
528	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	21	2026-12-27 10:13:09.568678+07	1
529	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	21	2026-12-27 10:13:09.568899+07	1
530	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	21	2026-12-27 10:13:09.569107+07	1
547	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	24	2026-12-27 10:13:11.6745+07	1
548	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	24	2026-12-27 10:13:11.676983+07	1
549	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	24	2026-12-27 10:13:11.677244+07	1
550	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	24	2026-12-27 10:13:11.67747+07	1
551	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	24	2026-12-27 10:13:11.677686+07	1
552	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	24	2026-12-27 10:13:11.677915+07	1
553	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	24	2026-12-27 10:13:11.67816+07	1
554	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	24	2026-12-27 10:13:11.678357+07	1
571	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	27	2026-12-27 10:13:13.901592+07	1
572	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	27	2026-12-27 10:13:13.904158+07	1
573	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	27	2026-12-27 10:13:13.90448+07	1
574	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	27	2026-12-27 10:13:13.904718+07	1
575	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	27	2026-12-27 10:13:13.904949+07	1
576	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	27	2026-12-27 10:13:13.905177+07	1
577	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	27	2026-12-27 10:13:13.905383+07	1
578	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	27	2026-12-27 10:13:13.905574+07	1
595	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	30	2026-12-27 10:13:16.113942+07	1
596	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	30	2026-12-27 10:13:16.123059+07	1
597	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	30	2026-12-27 10:13:16.123337+07	1
598	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	30	2026-12-27 10:13:16.123573+07	1
599	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	30	2026-12-27 10:13:16.123781+07	1
600	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	30	2026-12-27 10:13:16.123997+07	1
601	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	30	2026-12-27 10:13:16.124231+07	1
602	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	30	2026-12-27 10:13:16.124426+07	1
619	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	33	2026-12-27 10:13:18.467223+07	1
620	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	33	2026-12-27 10:13:18.469339+07	1
621	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	33	2026-12-27 10:13:18.46963+07	1
622	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	33	2026-12-27 10:13:18.469885+07	1
623	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	33	2026-12-27 10:13:18.470404+07	1
624	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	33	2026-12-27 10:13:18.470658+07	1
625	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	33	2026-12-27 10:13:18.470915+07	1
626	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	33	2026-12-27 10:13:18.471173+07	1
635	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	35	2026-12-27 10:13:19.815978+07	1
636	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	35	2026-12-27 10:13:19.819195+07	1
637	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	35	2026-12-27 10:13:19.819547+07	1
638	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	35	2026-12-27 10:13:19.819903+07	1
639	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	35	2026-12-27 10:13:19.82025+07	1
640	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	35	2026-12-27 10:13:19.820554+07	1
641	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	35	2026-12-27 10:13:19.820845+07	1
642	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	35	2026-12-27 10:13:19.821087+07	1
644	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	36	2026-12-27 10:13:20.486062+07	1
645	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	36	2026-12-27 10:13:20.486407+07	1
646	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	36	2026-12-27 10:13:20.486732+07	1
647	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	36	2026-12-27 10:13:20.487031+07	1
648	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	36	2026-12-27 10:13:20.487311+07	1
649	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	36	2026-12-27 10:13:20.487583+07	1
650	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	36	2026-12-27 10:13:20.487811+07	1
651	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	37	2026-12-27 10:13:21.171669+07	1
659	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	38	2026-12-27 10:13:21.901619+07	1
483	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	16	2026-12-27 10:13:06.11054+07	1
484	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	16	2026-12-27 10:13:06.112797+07	1
485	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	16	2026-12-27 10:13:06.113074+07	1
486	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	16	2026-12-27 10:13:06.113362+07	1
487	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	16	2026-12-27 10:13:06.11361+07	1
488	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	16	2026-12-27 10:13:06.114084+07	1
489	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	16	2026-12-27 10:13:06.114325+07	1
490	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	16	2026-12-27 10:13:06.114522+07	1
507	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	19	2026-12-27 10:13:08.153187+07	1
508	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	19	2026-12-27 10:13:08.155347+07	1
509	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	19	2026-12-27 10:13:08.155609+07	1
510	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	19	2026-12-27 10:13:08.156154+07	1
511	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	19	2026-12-27 10:13:08.156442+07	1
512	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	19	2026-12-27 10:13:08.156705+07	1
513	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	19	2026-12-27 10:13:08.156949+07	1
514	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	19	2026-12-27 10:13:08.157193+07	1
531	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	22	2026-12-27 10:13:10.282856+07	1
532	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	22	2026-12-27 10:13:10.286822+07	1
533	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	22	2026-12-27 10:13:10.287645+07	1
534	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	22	2026-12-27 10:13:10.288132+07	1
535	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	22	2026-12-27 10:13:10.288462+07	1
536	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	22	2026-12-27 10:13:10.288723+07	1
537	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	22	2026-12-27 10:13:10.289009+07	1
538	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	22	2026-12-27 10:13:10.289255+07	1
555	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	25	2026-12-27 10:13:12.364366+07	1
556	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	25	2026-12-27 10:13:12.366415+07	1
557	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	25	2026-12-27 10:13:12.366864+07	1
558	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	25	2026-12-27 10:13:12.367218+07	1
559	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	25	2026-12-27 10:13:12.367517+07	1
560	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	25	2026-12-27 10:13:12.367801+07	1
561	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	25	2026-12-27 10:13:12.368088+07	1
562	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	25	2026-12-27 10:13:12.368335+07	1
579	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	28	2026-12-27 10:13:14.662109+07	1
580	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	28	2026-12-27 10:13:14.667259+07	1
581	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	28	2026-12-27 10:13:14.667663+07	1
582	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	28	2026-12-27 10:13:14.667951+07	1
583	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	28	2026-12-27 10:13:14.668227+07	1
442	Wifi 5G Siêu Tốc	fa-wifi	GENERAL	f	1	2026-12-26 18:43:32.192664+07	1
443	Điều Hòa 2 Chiều	fa-snowflake	GENERAL	f	1	2026-12-26 18:43:32.192684+07	1
444	Bãi Đỗ Xe	fa-square-parking	GENERAL	f	1	2026-12-26 18:43:32.19269+07	1
445	Quạt Trần	fa-circle-check	GENERAL	f	1	2026-12-26 18:43:32.192695+07	1
446	Bình Tắm Nóng Lạnh	fa-snowflake	GENERAL	f	1	2026-12-26 18:43:32.192698+07	1
447	Máy Sấy Tóc & Bàn Ủi	fa-circle-check	GENERAL	f	1	2026-12-26 18:43:32.192703+07	1
448	Smart TV (Netflix/Youtube)	fa-tv	GENERAL	f	1	2026-12-26 18:43:32.192706+07	1
449	Ban Công / View Đẹp	fa-circle-check	GENERAL	f	1	2026-12-26 18:43:32.192711+07	1
450	Tủ Lạnh Minibar	fa-snowflake	GENERAL	f	1	2026-12-26 18:43:32.192713+07	1
451	Bồn Tắm Sục (Jacuzzi)	fa-bath	GENERAL	f	1	2026-12-26 18:43:32.192716+07	1
452	Khóa Cửa Thông Minh	fa-shield-halved	GENERAL	f	1	2026-12-26 18:43:32.192719+07	1
453	Dọn Phòng Hằng Ngày	fa-broom	GENERAL	f	1	2026-12-26 18:43:32.192723+07	1
454	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	GENERAL	f	1	2026-12-26 18:43:32.192726+07	1
455	Thang Máy Hiện Đại	fa-elevator	GENERAL	f	1	2026-12-26 18:43:32.192729+07	1
456	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	GENERAL	f	1	2026-12-26 18:43:32.192732+07	1
457	Dịch Vụ Giặt Ủi	fa-shirt	GENERAL	f	1	2026-12-26 18:43:32.192735+07	1
458	Nhà Hàng & Quầy Bar	fa-utensils	GENERAL	f	1	2026-12-26 18:43:32.192738+07	1
459	Đưa Đón Sân Bay	fa-van-shuttle	GENERAL	f	1	2026-12-26 18:43:32.192742+07	1
460	Cho Thuê Xe Gắn Máy	fa-square-parking	GENERAL	f	1	2026-12-26 18:43:32.192745+07	1
461	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	GENERAL	f	1	2026-12-26 18:43:32.192749+07	1
462	Hồ Bơi / Bể Bơi Vô Cực	fa-person-swimming	GENERAL	f	1	2026-12-26 18:43:32.192753+07	1
463	Cho Phép Mang Thú Cưng	fa-paw	GENERAL	f	1	2026-12-26 18:43:32.192757+07	1
464	Phòng Gym & Fitness	fa-dumbbell	GENERAL	f	1	2026-12-26 18:43:32.192761+07	1
465	Khu Vui Chơi Trẻ Em	fa-child-reaching	GENERAL	f	1	2026-12-26 18:43:32.192798+07	1
466	Sân Vườn & Khu BBQ	fa-fire-burner	GENERAL	f	1	2026-12-26 18:43:32.192807+07	1
584	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	28	2026-12-27 10:13:14.668493+07	1
585	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	28	2026-12-27 10:13:14.668747+07	1
586	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	28	2026-12-27 10:13:14.668958+07	1
603	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	31	2026-12-27 10:13:16.932859+07	1
604	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	31	2026-12-27 10:13:16.934802+07	1
605	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	31	2026-12-27 10:13:16.935048+07	1
606	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	31	2026-12-27 10:13:16.935274+07	1
607	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	31	2026-12-27 10:13:16.935584+07	1
608	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	31	2026-12-27 10:13:16.955971+07	1
609	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	31	2026-12-27 10:13:16.956565+07	1
610	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	31	2026-12-27 10:13:16.956829+07	1
652	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	37	2026-12-27 10:13:21.173956+07	1
653	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	37	2026-12-27 10:13:21.174371+07	1
654	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	37	2026-12-27 10:13:21.174644+07	1
655	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	37	2026-12-27 10:13:21.174994+07	1
656	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	37	2026-12-27 10:13:21.175331+07	1
657	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	37	2026-12-27 10:13:21.175702+07	1
658	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	37	2026-12-27 10:13:21.175995+07	1
660	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	38	2026-12-27 10:13:21.904489+07	1
661	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	38	2026-12-27 10:13:21.904846+07	1
662	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	38	2026-12-27 10:13:21.905077+07	1
663	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	38	2026-12-27 10:13:21.905336+07	1
664	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	38	2026-12-27 10:13:21.905808+07	1
665	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	38	2026-12-27 10:13:21.906058+07	1
666	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	38	2026-12-27 10:13:21.906252+07	1
667	Wifi 5G Siêu Tốc	fa-wifi	STANDARD	f	39	2026-12-27 10:13:22.624538+07	1
668	Điều Hòa 2 Chiều	fa-snowflake	STANDARD	f	39	2026-12-27 10:13:22.626725+07	1
669	Smart TV (Netflix/Youtube)	fa-tv	STANDARD	f	39	2026-12-27 10:13:22.627051+07	1
670	Ban Công / View Đẹp	fa-mountain-sun	STANDARD	f	39	2026-12-27 10:13:22.627365+07	1
671	Lễ Tân & Bảo Vệ 24/7	fa-shield-halved	STANDARD	f	39	2026-12-27 10:13:22.627845+07	1
672	Bãi Đỗ Xe (Ô tô & Xe máy)	fa-square-parking	STANDARD	f	39	2026-12-27 10:13:22.628155+07	1
673	Bữa Sáng Miễn Phí (Buffet)	fa-utensils	STANDARD	f	39	2026-12-27 10:13:22.629452+07	1
674	Bồn Tắm Sục (Jacuzzi)	fa-bath	STANDARD	f	39	2026-12-27 10:13:22.629764+07	1
\.


--
-- Data for Name: bookings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.bookings (id, room_id, customer_id, booking_type, check_in_date, check_out_date, total_amount, deposit, status, notes, created_at, agent_id, property_id, base_price, created_by_user, customer_identity, customer_name, customer_phone, deposit_paid, discount_amount, nights_count, original_stay_amount, pricing_breakdown, room_number, updated_by_user, voucher_code, auto_processed_by_job, cancellation_reason, check_in_time, check_out_time, expected_check_in_at, expected_check_out_at, booking_source, customer_email, vip_discount_amount, valid_flag, host_payout_status, host_payout_amount, host_payout_at, platform_no_show_share) FROM stdin;
6	37	6	DAILY	2026-11-12	2026-11-15	5550000.00	1665000.00	CHECKED_OUT	Đặt hạng phòng Deluxe Ocean View King qua SmartStay OTA	2026-11-24 13:43:15.91316+07	22	8	1850000.00	ngoc_hoang	048196007812	Hoàng Bảo Ngọc	0935667723	1665000.00	0.00	3	5550000.00	\N	201	host_danang	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	1458416.67	2026-12-30 17:51:55.5387+07	0.00
22	85	22	DAILY	2026-12-01	2026-12-03	1560000.00	468000.00	NO_SHOW	Đặt hạng phòng Mediterranean Sea Breeze qua SmartStay OTA	2026-11-24 13:43:21.665324+07	37	13	780000.00	mai_do	068199006543	Đỗ Thanh Mai	0966443345	468000.00	0.00	2	1560000.00	\N	202	host_nhatrang	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	172224.00	2026-12-30 17:51:55.5387+07	258336.00
16	68	16	DAILY	2026-12-01 +07	2026-12-03 +07	3300000.00	990000.00	CANCELLED	Đặt hạng phòng Tropical Garden Bungalow qua SmartStay OTA | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.	2026-11-24 13:43:19.58484+07	31	11	1650000.00	minh_nguyen	001198004512	Nguyễn Minh Anh	0912889901	990000.00	0.00	2	3300000.00	\N	202	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	364320.00	2026-12-30 17:51:55.5387+07	546480.00
25	92	25	DAILY	2026-12-01 +07	2026-12-03 +07	1300000.00	390000.00	CANCELLED	Đặt hạng phòng Standard City Double qua SmartStay OTA | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 30 phút (giờ nhận phòng 14:00, hạn chót 14:30) & trả phòng về trống.	2026-11-24 13:43:22.595646+07	17	3	650000.00	mai_do	068199006543	Đỗ Thanh Mai	0966443345	390000.00	0.00	2	1300000.00	\N	202	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 30 phút (giờ nhận phòng 14:00, hạn chót 14:30) & trả phòng về trống.	14:00	12:00	2026-12-01 14:00:00	2026-12-03 12:00:00	\N	\N	\N	1	PAID_NOSHOW_CANCEL	143520.00	2026-12-30 17:51:55.5387+07	215280.00
43	108	34	DAILY	2026-12-26 +07	2026-12-27 +07	2376500.00	712950.00	NO_SHOW	Đặt hạng phòng Grand Opera Suite qua SmartStay Storefront	2026-12-26 11:48:20.974434+07	21	7	2450000.00	nguyenvietnhat557	222222	nhật nguyễn	0934436572	712950.00	73500.00	1	2450000.00	1 đêm | VIP SILVER -3% | VAT 10%	301	\N	\N	f	\N	14:00	12:00	2026-12-26 14:00:00	2026-12-27 12:00:00	ONLINE_MARKETPLACE	nguyenvietnhat557@gmail.com	73500.00	1	PAID_NOSHOW_CANCEL	262366.00	2026-12-30 17:51:55.5387+07	393548.00
23	86	23	DAILY	2026-12-12	2026-12-15	2340000.00	702000.00	NO_SHOW	Đặt hạng phòng Mediterranean Sea Breeze qua SmartStay OTA	2026-11-24 13:43:21.774272+07	37	13	780000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	0.00	0.00	3	2340000.00	\N	203	host_nhatrang	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	258336.00	2026-12-30 17:51:55.5387+07	387504.00
5	24	5	DAILY	2026-09-20	2026-09-23	2250000.00	500000.00	CHECKED_OUT	Khách đã trả phòng và thanh toán đủ tiền mặt	2026-09-27 11:54:24.944869+07	2	1	750000.00	admin	025091008899	Phạm Thu Trang	0978998877	500000.00	0.00	3	2250000.00	\N	1006	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PENDING	0.00	\N	0.00
17	69	17	DAILY	2026-12-12 +07	2026-12-15 +07	4950000.00	1485000.00	CANCELLED	Đặt hạng phòng Tropical Garden Bungalow qua SmartStay OTA | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.	2026-11-24 13:43:19.674335+07	31	11	1650000.00	tuan_vo	079095003421	Võ Anh Tuấn	0908776612	0.00	0.00	3	4950000.00	\N	203	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	546480.00	2026-12-30 17:51:55.5387+07	819720.00
26	93	26	DAILY	2026-12-12 +07	2026-12-15 +07	1950000.00	585000.00	CANCELLED	Đặt hạng phòng Standard City Double qua SmartStay OTA | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 30 phút (giờ nhận phòng 14:00, hạn chót 14:30) & trả phòng về trống.	2026-11-24 13:43:22.686649+07	17	3	650000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	0.00	0.00	3	1950000.00	\N	203	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 30 phút (giờ nhận phòng 14:00, hạn chót 14:30) & trả phòng về trống.	14:00	12:00	2026-12-12 14:00:00	2026-12-15 12:00:00	\N	\N	\N	1	PAID_NOSHOW_CANCEL	215280.00	2026-12-30 17:51:55.5387+07	322920.00
44	25	35	DAILY	2026-12-28 +07	2026-12-29 +07	534600.00	160380.00	CANCELLED	Đặt hạng phòng Superior Queen Balcony qua SmartStay Storefront | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 15 phút (giờ nhận phòng 14:00, hạn chót 14:15) & trả phòng về trống.	2026-12-27 17:20:58.701818+07	2	1	495000.00	nguyenquochuan34	123456798765	Huân Nguyễn Quốc	0978987655	160380.00	0.00	1	495000.00	1 đêm | Cộng thêm VAT 8% (+39600đ)	1007	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 15 phút (giờ nhận phòng 14:00, hạn chót 14:15) & trả phòng về trống.	14:00	12:00	2026-12-28 14:00:00	2026-12-29 12:00:00	ONLINE_MARKETPLACE	nguyenquochuan34@gmail.com	0.00	1	PAID_NOSHOW_CANCEL	59020.00	2026-12-30 17:51:55.5387+07	88530.00
1	25	1	DAILY	2026-09-25 +07	2026-09-28 +07	1500000.00	500000.00	CHECKED_OUT	Khách VIP yêu cầu phòng tầng cao yên tĩnh, bổ sung thêm khăn tắm	2026-09-27 11:54:24.944869+07	2	1	550000.00	admin	001095012345	Nguyễn Văn Minh	0912345678	500000.00	150000.00	3	1650000.00	\N	1007	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PENDING	0.00	\N	0.00
3	27	2	DAILY	2026-09-28 +07	2026-09-30 +07	1800000.00	500000.00	CANCELLED	Đặt trước qua sàn Online, yêu cầu dọn phòng sạch sẽ trước 14:00 | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 120 phút (giờ nhận phòng 14:00, hạn chót 16:00) & trả phòng về trống.	2026-09-27 11:54:24.944869+07	2	1	950000.00	admin	048192003456	Trần Thị Bích Ngọc	0987654321	500000.00	100000.00	2	1900000.00	\N	2001	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 120 phút (giờ nhận phòng 14:00, hạn chót 16:00) & trả phòng về trống.	14:00	12:00	2026-09-28 14:00:00	2026-09-30 12:00:00	\N	\N	\N	1	PENDING	0.00	\N	0.00
28	99	28	DAILY	2026-12-01	2026-12-03	2700000.00	810000.00	NO_SHOW	Đặt hạng phòng Luxury King Suite qua SmartStay OTA	2026-11-24 13:43:23.238913+07	18	4	1350000.00	ngoc_hoang	048196007812	Hoàng Bảo Ngọc	0935667723	810000.00	0.00	2	2700000.00	\N	202	hoanksn	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	298080.00	2026-12-30 17:51:55.5387+07	447120.00
31	105	31	DAILY	2026-12-01	2026-12-03	2400000.00	720000.00	NO_SHOW	Đặt hạng phòng Old Quarter Classic qua SmartStay OTA	2026-11-24 13:43:24.035084+07	21	7	1200000.00	linh_pham	001198004512	Phạm Khánh Linh	0912889901	720000.00	0.00	2	2400000.00	\N	202	khanh2002	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	264960.00	2026-12-30 17:51:55.5387+07	397440.00
29	100	29	DAILY	2026-12-12	2026-12-15	4050000.00	1215000.00	NO_SHOW	Đặt hạng phòng Luxury King Suite qua SmartStay OTA	2026-11-24 13:43:23.327682+07	18	4	1350000.00	tuan_vo	079095003421	Võ Anh Tuấn	0908776612	0.00	0.00	3	4050000.00	\N	203	hoanksn	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	447120.00	2026-12-30 17:51:55.5387+07	670680.00
32	106	32	DAILY	2026-12-12	2026-12-15	3600000.00	1080000.00	NO_SHOW	Đặt hạng phòng Old Quarter Classic qua SmartStay OTA	2026-11-24 13:43:24.120665+07	21	7	1200000.00	minh_nguyen	001198004512	Nguyễn Minh Anh	0912889901	0.00	0.00	3	3600000.00	\N	203	khanh2002	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	397440.00	2026-12-30 17:51:55.5387+07	596160.00
2	31	3	DAILY	2026-09-26 +07	2026-09-29 +07	5400000.00	1000000.00	CHECKED_OUT	Khách quốc tế, Check-in muộn lúc 22:00, cần hóa đơn VAT công ty	2026-09-27 11:54:24.944869+07	2	1	1800000.00	admin	P98452109	Michael Jonathan Smith	0933112233	1000000.00	0.00	3	5400000.00	\N	2005	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PENDING	0.00	\N	0.00
4	36	4	DAILY	2026-09-29 +07	2026-10-01 +07	4400000.00	1000000.00	CANCELLED	Penthouse VIP đoàn công tác, chuẩn bị minibar đầy đủ | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 120 phút (giờ nhận phòng 14:00, hạn chót 16:00) & trả phòng về trống.	2026-09-27 11:54:24.944869+07	2	1	2200000.00	admin	036089004567	Lê Hoàng Long	0905123987	1000000.00	0.00	2	4400000.00	\N	3001	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 120 phút (giờ nhận phòng 14:00, hạn chót 16:00) & trả phòng về trống.	14:00	12:00	2026-09-29 14:00:00	2026-10-01 12:00:00	\N	\N	\N	1	PENDING	0.00	\N	0.00
30	104	30	DAILY	2026-11-12	2026-11-15	3600000.00	1080000.00	CHECKED_OUT	Đặt hạng phòng Old Quarter Classic qua SmartStay OTA	2026-11-24 13:43:23.944068+07	21	7	1200000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	1080000.00	0.00	3	3600000.00	\N	201	khanh2002	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	946000.00	2026-12-30 17:51:55.5387+07	0.00
39	19	1	DAILY	2026-12-04 +07	2026-12-05 +07	500000.00	200000.00	CHECKED_OUT	Khách lưu trú 1 đêm - dùng để test Quá giờ Check-out, Chuông thông báo & Xuất hóa đơn | [AUTO-JOB OVERSTAY] Khách lưu trú quá giờ Check-out 64 phút (giờ chuẩn 12:00, gia hạn +15p) — Lễ tân cần liên hệ gia hạn hoặc thu phụ thu.	2026-12-04 12:55:51.205599+07	2	1	500000.00	nhuan465	048095001234	Nguyễn Văn Minh	0912345678	200000.00	0.00	1	500000.00	\N	1001	SYSTEM AUTO-JOB	\N	t	\N	14:00	12:00	2026-12-04 14:00:00	2026-12-05 12:00:00	DIRECT_FRONT_DESK	minh.nguyen@example.com	\N	1	PENDING	0.00	\N	0.00
40	20	2	DAILY	2026-12-05 +07	2026-12-07 +07	1000000.00	300000.00	CANCELLED	Khách hẹn nhận phòng 10:00 hôm nay - dùng để test Nhận phòng hoặc chỉnh trễ +1h/+2h để Auto Hủy No-Show | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 240 phút (giờ nhận phòng 10:00, hạn chót 14:00) & trả phòng về trống.	2026-12-05 09:55:51.205599+07	2	1	500000.00	nhuan465	001198005678	Trần Thị Bích Ngọc	0987654321	300000.00	0.00	2	1000000.00	\N	1002	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 240 phút (giờ nhận phòng 10:00, hạn chót 14:00) & trả phòng về trống.	10:00	12:00	2026-12-05 10:00:00	2026-12-07 12:00:00	DIRECT_FRONT_DESK	bichngoc.tran@example.com	\N	1	PENDING	0.00	\N	0.00
52	111	43	DAILY	2027-01-02 +07	2027-01-03 +07	1450000.00	0.00	CANCELLED	\N	2027-01-02 12:43:22.853919+07	2	14	1450000.00	host_danang	001200009999	E2E Smoke Test Guest	0900000099	0.00	\N	1	1450000.00	\N	201	host_danang	\N	f	\N	14:00	12:00	2027-01-02 14:00:00	2027-01-03 12:00:00	DIRECT_FRONT_DESK	\N	\N	2	PENDING	0.00	\N	0.00
7	38	7	DAILY	2026-12-01	2026-12-03	3700000.00	1110000.00	NO_SHOW	Đặt hạng phòng Deluxe Ocean View King qua SmartStay OTA	2026-11-24 13:43:16.029035+07	22	8	1850000.00	tuan_vo	079095003421	Võ Anh Tuấn	0908776612	1110000.00	0.00	2	3700000.00	\N	202	host_danang	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	408480.00	2026-12-30 17:51:55.5387+07	612720.00
10	47	10	DAILY	2026-12-01	2026-12-03	1900000.00	570000.00	NO_SHOW	Đặt hạng phòng Urban Studio City View qua SmartStay OTA	2026-11-24 13:43:17.223842+07	25	9	950000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	570000.00	0.00	2	1900000.00	\N	202	host_saigon	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	209760.00	2026-12-30 17:51:55.5387+07	314640.00
9	46	9	DAILY	2026-11-12	2026-11-15	2850000.00	855000.00	CHECKED_OUT	Đặt hạng phòng Urban Studio City View qua SmartStay OTA	2026-11-24 13:43:17.12402+07	25	9	950000.00	ngoc_hoang	048196007812	Hoàng Bảo Ngọc	0935667723	855000.00	0.00	3	2850000.00	\N	201	host_saigon	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	748916.67	2026-12-30 17:51:55.5387+07	0.00
12	57	12	DAILY	2026-11-12	2026-11-15	2040000.00	612000.00	CHECKED_OUT	Đặt hạng phòng Cozy Pine Attic Room qua SmartStay OTA	2026-11-24 13:43:18.296336+07	28	10	680000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	612000.00	0.00	3	2040000.00	\N	201	host_dalat	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	536066.67	2026-12-30 17:51:55.5387+07	0.00
15	67	15	DAILY	2026-11-12	2026-11-15	4950000.00	1485000.00	CHECKED_OUT	Đặt hạng phòng Tropical Garden Bungalow qua SmartStay OTA	2026-11-24 13:43:19.491564+07	31	11	1650000.00	linh_pham	001198004512	Phạm Khánh Linh	0912889901	1485000.00	0.00	3	4950000.00	\N	201	host_phuquoc	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	1300750.00	2026-12-30 17:51:55.5387+07	0.00
18	76	18	DAILY	2026-11-12	2026-11-15	3450000.00	1035000.00	CHECKED_OUT	Đặt hạng phòng Superior Bay Twin qua SmartStay OTA	2026-11-24 13:43:20.521105+07	34	12	1150000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	1035000.00	0.00	3	3450000.00	\N	201	host_halong	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	906583.33	2026-12-30 17:51:55.5387+07	0.00
21	84	21	DAILY	2026-11-12	2026-11-15	2340000.00	702000.00	CHECKED_OUT	Đặt hạng phòng Mediterranean Sea Breeze qua SmartStay OTA	2026-11-24 13:43:21.563916+07	37	13	780000.00	linh_pham	001198004512	Phạm Khánh Linh	0912889901	702000.00	0.00	3	2340000.00	\N	201	host_nhatrang	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	614900.00	2026-12-30 17:51:55.5387+07	0.00
24	91	24	DAILY	2026-11-12	2026-11-15	1950000.00	585000.00	CHECKED_OUT	Đặt hạng phòng Standard City Double qua SmartStay OTA	2026-11-24 13:43:22.494936+07	17	3	650000.00	linh_pham	001198004512	Phạm Khánh Linh	0912889901	585000.00	0.00	3	1950000.00	\N	201	host_an6564	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	512416.67	2026-12-30 17:51:55.5387+07	0.00
27	98	27	DAILY	2026-11-12	2026-11-15	4050000.00	1215000.00	CHECKED_OUT	Đặt hạng phòng Luxury King Suite qua SmartStay OTA	2026-11-24 13:43:23.147411+07	18	4	1350000.00	minh_nguyen	001198004512	Nguyễn Minh Anh	0912889901	1215000.00	0.00	3	4050000.00	\N	201	hoanksn	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_CHECKIN	1064250.00	2026-12-30 17:51:55.5387+07	0.00
42	27	5	DAILY	2026-12-05 +07	2026-12-06 +07	950000.00	500000.00	CHECKED_OUT	Khách đang lưu trú trong hạn (trả 12:00 ngày mai) - đối chứng không bị Auto-Job quét nhầm | [AUTO-JOB OVERSTAY] Khách lưu trú quá giờ Check-out 10175 phút (giờ chuẩn 12:00, gia hạn +15p) — Lễ tân cần liên hệ gia hạn hoặc thu phụ thu.	2026-12-05 11:55:51.205599+07	2	1	950000.00	nhuan465	038196007890	Phạm Thu Trang	0978998877	500000.00	0.00	1	950000.00	\N	2001	SYSTEM AUTO-JOB	\N	t	\N	14:00	12:00	2026-12-05 14:00:00	2026-12-06 12:00:00	DIRECT_FRONT_DESK	thutrang.pham@example.com	\N	1	PENDING	0.00	\N	0.00
13	58	13	DAILY	2026-12-01	2026-12-03	1360000.00	408000.00	NO_SHOW	Đặt hạng phòng Cozy Pine Attic Room qua SmartStay OTA	2026-11-24 13:43:18.402572+07	28	10	680000.00	linh_pham	001198004512	Phạm Khánh Linh	0912889901	408000.00	0.00	2	1360000.00	\N	202	host_dalat	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	150144.00	2026-12-30 17:51:55.5387+07	225216.00
19	77	19	DAILY	2026-12-01	2026-12-03	2300000.00	690000.00	NO_SHOW	Đặt hạng phòng Superior Bay Twin qua SmartStay OTA	2026-11-24 13:43:20.619712+07	34	12	1150000.00	tuan_vo	079095003421	Võ Anh Tuấn	0908776612	690000.00	0.00	2	2300000.00	\N	202	host_halong	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	253920.00	2026-12-30 17:51:55.5387+07	380880.00
34	67	33	DAILY	2026-12-05 +07	2026-12-07 +07	3960000.00	960000.00	CHECKED_OUT	Đặt hạng phòng qua SmartStay Storefront | [AUTO-JOB CHECKOUT] Tự động chốt Check-out quá hạn 8735 phút (giờ trả phòng 12:00) & chuyển phòng sang trạng thái dọn dẹp.	2026-11-24 16:05:13.041193+07	31	11	1650000.00	host_phuquoc	079095112233	Phạm Hoàng Minh (Đặt Sàn OTA)	0918889999	960000.00	0.00	2	3960000.00	{"checkInDate":"2026-12-05T07:00:00.000Z","checkOutDate":"2026-12-07T07:00:00.000Z","nightsCount":2,"nightlyDetails":[{"date":"2026-12-05T07:00:00.000Z","dateStr":"2026-12-05","dayOfWeek":6,"dayName":"Thứ Bảy","isWeekend":true,"isHoliday":false,"basePrice":1980000,"surchargePercent":0,"finalPrice":1980000},{"date":"2026-12-06T07:00:00.000Z","dateStr":"2026-12-06","dayOfWeek":0,"dayName":"Chủ Nhật","isWeekend":true,"isHoliday":false,"basePrice":1980000,"surchargePercent":0,"finalPrice":1980000}],"totalStayPrice":3960000,"weekendNightsCount":2,"holidayNightsCount":0,"appliedVoucher":null,"discountAmount":0,"finalAmount":3960000}	201	SYSTEM AUTO-JOB	\N	t	\N	14:00	12:00	2026-12-05 14:00:00	2026-12-07 12:00:00	ONLINE_MARKETPLACE	minh.ota@smartstay.vn	\N	1	PAID_CHECKIN	840888.89	2026-12-30 17:51:55.5387+07	0.00
41	24	4	DAILY	2026-12-06 +07	2026-12-08 +07	1500000.00	500000.00	CANCELLED	Đơn đặt sàn OTA chưa thanh toán cọc (đã giữ 45 phút) - bật Giữ Chỗ Đơn Chưa Cọc (30p) để test tự hủy | [AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 240 phút (giờ nhận phòng 14:00, hạn chót 18:00) & trả phòng về trống.	2026-12-05 12:10:51.205599+07	2	1	750000.00	guest_ota	049092003456	Lê Hoàng Long	0905123987	0.00	0.00	2	1500000.00	\N	1006	SYSTEM AUTO-JOB	\N	t	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 240 phút (giờ nhận phòng 14:00, hạn chót 18:00) & trả phòng về trống.	14:00	12:00	2026-12-06 14:00:00	2026-12-08 12:00:00	ONLINE_MARKETPLACE	hoanglong.le@example.com	\N	1	PAID_NOSHOW_CANCEL	184000.00	2026-12-30 17:51:55.5387+07	276000.00
8	39	8	DAILY	2026-12-12	2026-12-15	5550000.00	1665000.00	NO_SHOW	Đặt hạng phòng Deluxe Ocean View King qua SmartStay OTA	2026-11-24 13:43:16.140075+07	22	8	1850000.00	duc_bui	046094001298	Bùi Trung Đức	0977554434	0.00	0.00	3	5550000.00	\N	203	host_danang	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	612720.00	2026-12-30 17:51:55.5387+07	919080.00
11	48	11	DAILY	2026-12-12	2026-12-15	2850000.00	855000.00	NO_SHOW	Đặt hạng phòng Urban Studio City View qua SmartStay OTA	2026-11-24 13:43:17.313728+07	25	9	950000.00	minh_nguyen	001198004512	Nguyễn Minh Anh	0912889901	0.00	0.00	3	2850000.00	\N	203	host_saigon	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	314640.00	2026-12-30 17:51:55.5387+07	471960.00
14	59	14	DAILY	2026-12-12	2026-12-15	2040000.00	612000.00	NO_SHOW	Đặt hạng phòng Cozy Pine Attic Room qua SmartStay OTA	2026-11-24 13:43:18.505707+07	28	10	680000.00	ngoc_hoang	048196007812	Hoàng Bảo Ngọc	0935667723	0.00	0.00	3	2040000.00	\N	203	host_dalat	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	225216.00	2026-12-30 17:51:55.5387+07	337824.00
20	78	20	DAILY	2026-12-12	2026-12-15	3450000.00	1035000.00	NO_SHOW	Đặt hạng phòng Superior Bay Twin qua SmartStay OTA	2026-11-24 13:43:20.714024+07	34	12	1150000.00	linh_pham	001198004512	Phạm Khánh Linh	0912889901	0.00	0.00	3	3450000.00	\N	203	host_halong	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	PAID_NOSHOW_CANCEL	380880.00	2026-12-30 17:51:55.5387+07	571320.00
\.


--
-- Data for Name: cms_banners; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cms_banners (id, button_text, clicks, code, created_at, display_order, end_date, image_url, impressions, is_active, placement, start_date, subtitle, target_url, title, updated_at, valid_flag) FROM stdin;
1	Khám Phá Ngay	4326	BN-101	2026-12-13 13:31:35.575034	1	2026-12-31	https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1000&auto=format&fit=crop&q=70	54111	t	HERO_HOME	2026-01-01	Ưu đãi đặc biệt cho hàng trăm khách sạn, villa và homestay cao cấp tại Đà Nẵng, Nha Trang, Phú Quốc, Đà Lạt.	/search	Chào Hè Rực Rỡ — Giảm Đến 35% Toàn Sàn	2026-12-31 18:03:06.504965	1
2	Xem Ưu Đãi	1854	BN-102	2026-12-13 13:31:35.607034	2	2026-12-31	https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1000&auto=format&fit=crop&q=70	21211	t	DEALS_SECTION	2026-01-01	Áp dụng cho chuỗi Boutique Hotel & Homestay mới gia nhập SmartStay Enterprise.	/search	Tuần Lễ Đối Tác Boutique — Hoàn Tiền 10%	2026-12-31 18:03:06.505058	1
3	Tìm Phòng Ngay	315	BN-103	2026-12-13 13:31:35.608097	1	2026-12-31		12511	t	ANNOUNCEMENT_BAR	2026-01-01	Đặt phòng trực tiếp với Chủ cơ sở, không phí ẩn, tích điểm ưu đãi thành viên.	/search	SmartStay đảm bảo giá tốt nhất — Hỗ trợ 24/7 & Xác nhận đặt phòng tức thì	2026-12-31 18:03:17.438673	1
4	Khám Phá	0	BN-901094	2026-12-26 13:59:56.230205	1	2028-12-31	/api/v1/stay-manager/cms/banners/media/cms-767c7bed1097.png	0	f	POPUP_MODAL	2025-01-01	Scheduled for 2029	/search	Test Future Popup	2026-12-26 14:01:56.74757	2
5	Khám Phá	1	BN-FA24C4	2026-12-26 14:01:56.824121	2	2028-12-31	/api/v1/stay-manager/cms/banners/media/cms-676d78beb2a5.png	1	f	POPUP_MODAL	2025-01-01	Scheduled for 2029	/search	Test Future Popup	2026-12-26 14:01:56.912858	2
6	Khám Phá	0	BN-58160A	2026-12-26 14:01:56.904911	3	2028-12-31	/api/v1/stay-manager/cms/banners/media/cms-676d78beb2a5.png	0	f	POPUP_MODAL	2025-01-01	Scheduled for 2029	/search	Test Future Popup (Bản sao)	2026-12-26 14:01:56.920859	2
\.


--
-- Data for Name: commission_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.commission_rules (id, name, host_id, commission_type, rate_percent, fixed_fee, status, created_at) FROM stdin;
1	Tiêu chuẩn Sàn SmartStay (5%)	\N	PERCENTAGE	5.00	0.00	ACTIVE	2026-09-26 18:27:32.939439+07
2	Đối tác Chiến lược VIP (5%)	\N	PERCENTAGE	5.00	0.00	ACTIVE	2026-09-26 18:27:32.940688+07
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.customers (id, full_name, phone, email, identity_card, address, license_plate, nationality, stay_date, room_number, tier, police_reported, total_stays, total_spend, notes, agent_id, property_id, created_at, valid_flag) FROM stdin;
35	Huân Nguyễn Quốc	0978987655	nguyenquochuan34@gmail.com	123456798765	\N	\N	\N	2026-12-28	1007	REGULAR	f	1	495000.00	Đặt trực tuyến trên sàn OTA · Tự động gán Phòng #1007	2	1	2026-12-27 17:20:58.588196+07	1
1	Nguyễn Văn Minh	0912345678	minh.nguyen@gmail.com	048095001234	Quận 1, TP. Hồ Chí Minh	\N	Việt Nam	2026-12-04	1001	VIP	t	5	12500000.00	\N	2	1	2026-09-12 12:07:19.546312+07	1
3	Michael Jonathan Smith	0933112233	michael.smith@travel.us	US987654321	California, USA	\N	Hoa Kỳ	\N	401	PLATINUM	t	3	21000000.00	\N	\N	1	2026-09-12 12:07:19.546312+07	1
6	Hoàng Bảo Ngọc	0935667723	ngoc.hoang@gmail.com	048196007812	Số 88 Đường Bạch Đằng, Phường Hải Châu, Thành phố Đà Nẵng (50206)	\N	Việt Nam	2026-11-12	201	VIP	t	3	5550000.00	Khách đặt online qua SmartStay	22	8	2026-11-24 13:43:15.880042+07	1
7	Võ Anh Tuấn	0908776612	tuan.vo@gmail.com	079095003421	Số 45 Đường Pasteur, Phường Sài Gòn, Thành phố Hồ Chí Minh (71016)	\N	Việt Nam	2026-12-01	202	VIP	t	4	3700000.00	Khách đặt online qua SmartStay	22	8	2026-11-24 13:43:16.004874+07	1
8	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-12-12	203	VIP	t	3	5550000.00	Khách đặt online qua SmartStay	22	8	2026-11-24 13:43:16.114415+07	1
9	Hoàng Bảo Ngọc	0935667723	ngoc.hoang@gmail.com	048196007812	Số 88 Đường Bạch Đằng, Phường Hải Châu, Thành phố Đà Nẵng (50206)	\N	Việt Nam	2026-11-12	201	VIP	t	5	2850000.00	Khách đặt online qua SmartStay	25	9	2026-11-24 13:43:17.10157+07	1
10	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-12-01	202	VIP	t	1	1900000.00	Khách đặt online qua SmartStay	25	9	2026-11-24 13:43:17.201026+07	1
11	Nguyễn Minh Anh	0912889901	minh.nguyen@gmail.com	001198004512	Số 68 Phố Tràng Tiền, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	\N	Việt Nam	2026-12-12	203	VIP	t	1	2850000.00	Khách đặt online qua SmartStay	25	9	2026-11-24 13:43:17.291049+07	1
12	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-11-12	201	VIP	t	2	2040000.00	Khách đặt online qua SmartStay	28	10	2026-11-24 13:43:18.274798+07	1
13	Phạm Khánh Linh	0912889901	linh.pham@gmail.com	001198004512	Số 12 Phố Phan Đình Phùng, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	Việt Nam	2026-12-01	202	VIP	t	3	1360000.00	Khách đặt online qua SmartStay	28	10	2026-11-24 13:43:18.377997+07	1
14	Hoàng Bảo Ngọc	0935667723	ngoc.hoang@gmail.com	048196007812	Số 88 Đường Bạch Đằng, Phường Hải Châu, Thành phố Đà Nẵng (50206)	\N	Việt Nam	2026-12-12	203	VIP	t	5	2040000.00	Khách đặt online qua SmartStay	28	10	2026-11-24 13:43:18.483405+07	1
15	Phạm Khánh Linh	0912889901	linh.pham@gmail.com	001198004512	Số 12 Phố Phan Đình Phùng, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	Việt Nam	2026-11-12	201	VIP	t	1	4950000.00	Khách đặt online qua SmartStay	31	11	2026-11-24 13:43:19.468684+07	1
16	Nguyễn Minh Anh	0912889901	minh.nguyen@gmail.com	001198004512	Số 68 Phố Tràng Tiền, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	\N	Việt Nam	2026-12-01	202	VIP	t	2	3300000.00	Khách đặt online qua SmartStay	31	11	2026-11-24 13:43:19.561772+07	1
17	Võ Anh Tuấn	0908776612	tuan.vo@gmail.com	079095003421	Số 45 Đường Pasteur, Phường Sài Gòn, Thành phố Hồ Chí Minh (71016)	\N	Việt Nam	2026-12-12	203	VIP	t	4	4950000.00	Khách đặt online qua SmartStay	31	11	2026-11-24 13:43:19.653653+07	1
18	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-11-12	201	VIP	t	2	3450000.00	Khách đặt online qua SmartStay	34	12	2026-11-24 13:43:20.497626+07	1
19	Võ Anh Tuấn	0908776612	tuan.vo@gmail.com	079095003421	Số 45 Đường Pasteur, Phường Sài Gòn, Thành phố Hồ Chí Minh (71016)	\N	Việt Nam	2026-12-01	202	VIP	t	1	2300000.00	Khách đặt online qua SmartStay	34	12	2026-11-24 13:43:20.597125+07	1
20	Phạm Khánh Linh	0912889901	linh.pham@gmail.com	001198004512	Số 12 Phố Phan Đình Phùng, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	Việt Nam	2026-12-12	203	VIP	t	4	3450000.00	Khách đặt online qua SmartStay	34	12	2026-11-24 13:43:20.692339+07	1
21	Phạm Khánh Linh	0912889901	linh.pham@gmail.com	001198004512	Số 12 Phố Phan Đình Phùng, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	Việt Nam	2026-11-12	201	VIP	t	4	2340000.00	Khách đặt online qua SmartStay	37	13	2026-11-24 13:43:21.542625+07	1
22	Đỗ Thanh Mai	0966443345	mai.do@gmail.com	068199006543	Số 33 Đường Phan Đình Phùng, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	\N	Việt Nam	2026-12-01	202	VIP	t	1	1560000.00	Khách đặt online qua SmartStay	37	13	2026-11-24 13:43:21.636309+07	1
23	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-12-12	203	VIP	t	1	2340000.00	Khách đặt online qua SmartStay	37	13	2026-11-24 13:43:21.748449+07	1
24	Phạm Khánh Linh	0912889901	linh.pham@gmail.com	001198004512	Số 12 Phố Phan Đình Phùng, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	Việt Nam	2026-11-12	201	VIP	t	4	1950000.00	Khách đặt online qua SmartStay	17	3	2026-11-24 13:43:22.469046+07	1
25	Đỗ Thanh Mai	0966443345	mai.do@gmail.com	068199006543	Số 33 Đường Phan Đình Phùng, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	\N	Việt Nam	2026-12-01	202	VIP	t	5	1300000.00	Khách đặt online qua SmartStay	17	3	2026-11-24 13:43:22.569895+07	1
26	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-12-12	203	VIP	t	2	1950000.00	Khách đặt online qua SmartStay	17	3	2026-11-24 13:43:22.663687+07	1
27	Nguyễn Minh Anh	0912889901	minh.nguyen@gmail.com	001198004512	Số 68 Phố Tràng Tiền, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	\N	Việt Nam	2026-11-12	201	VIP	t	4	4050000.00	Khách đặt online qua SmartStay	18	4	2026-11-24 13:43:23.12433+07	1
28	Hoàng Bảo Ngọc	0935667723	ngoc.hoang@gmail.com	048196007812	Số 88 Đường Bạch Đằng, Phường Hải Châu, Thành phố Đà Nẵng (50206)	\N	Việt Nam	2026-12-01	202	VIP	t	4	2700000.00	Khách đặt online qua SmartStay	18	4	2026-11-24 13:43:23.215698+07	1
29	Võ Anh Tuấn	0908776612	tuan.vo@gmail.com	079095003421	Số 45 Đường Pasteur, Phường Sài Gòn, Thành phố Hồ Chí Minh (71016)	\N	Việt Nam	2026-12-12	203	VIP	t	3	4050000.00	Khách đặt online qua SmartStay	18	4	2026-11-24 13:43:23.305149+07	1
30	Bùi Trung Đức	0977554434	duc.bui@gmail.com	046094001298	Số 25 Đường Lê Lợi, Phường Thuận Hoá, Thành phố Huế (49135)	\N	Việt Nam	2026-11-12	201	VIP	t	4	3600000.00	Khách đặt online qua SmartStay	21	7	2026-11-24 13:43:23.92282+07	1
31	Phạm Khánh Linh	0912889901	linh.pham@gmail.com	001198004512	Số 12 Phố Phan Đình Phùng, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	Việt Nam	2026-12-01	202	VIP	t	5	2400000.00	Khách đặt online qua SmartStay	21	7	2026-11-24 13:43:24.014412+07	1
32	Nguyễn Minh Anh	0912889901	minh.nguyen@gmail.com	001198004512	Số 68 Phố Tràng Tiền, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	\N	Việt Nam	2026-12-12	203	VIP	t	3	3600000.00	Khách đặt online qua SmartStay	21	7	2026-11-24 13:43:24.100542+07	1
33	Phạm Hoàng Minh (Đặt Sàn OTA)	0918889999	minh.ota@smartstay.vn	079095112233	\N	\N	\N	2026-12-05	201	REGULAR	f	1	3200000.00	Đặt trực tuyến trên sàn OTA · Tự động gán Phòng #201	31	11	2026-11-24 16:05:13.041193+07	1
2	Trần Thị Bích Ngọc	0987654321	bichngoc.tran@yahoo.com	001198005678	Ba Đình, Hà Nội	\N	Việt Nam	2026-12-05	1002	REGULAR	t	2	4800000.00	\N	2	1	2026-09-12 12:07:19.546312+07	1
4	Lê Hoàng Long	0905123987	long.le@fpt.com.vn	049092003456	Hải Châu, Đà Nẵng	\N	Việt Nam	2026-12-06	1006	VIP	t	4	9800000.00	\N	2	1	2026-09-12 12:07:19.546312+07	1
5	Phạm Thu Trang	0978998877	thutrang.pham@vcb.com.vn	038196007890	Ninh Kiều, Cần Thơ	\N	Việt Nam	2026-12-05	2001	REGULAR	t	1	1500000.00	\N	2	1	2026-09-12 12:07:19.546312+07	1
34	nhật nguyễn	0934436572	nguyenvietnhat557@gmail.com	222222	\N	\N	\N	2026-12-26	301	REGULAR	f	1	2020025.00	Đặt trực tuyến trên sàn OTA · Tự động gán Phòng #301	21	7	2026-12-26 11:48:20.867461+07	1
43	E2E Smoke Test Guest	0900000099	\N	001200009999	\N	\N	Việt Nam	2027-01-02	201	REGULAR	t	1	1450000.00	\N	2	14	2027-01-02 12:43:22.791296+07	1
\.


--
-- Data for Name: destination_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.destination_profiles (id, city_key, city_name, code, highlights, image_url, is_active, is_popular, region, season_label, slogan, updated_at) FROM stdin;
2	bac-ninh	Bắc Ninh	BNH	Dân ca Quan họ, Chùa Bút Tháp – Chùa Dâu, Làng tranh Đông Hồ	http://localhost:8080/api/v1/media/images/destinations/bac-ninh.jpg	t	f	NORTH	T1 – T4	Miền quan họ trù phú & di sản chùa cổ Kinh Bắc	2026-12-27 11:50:20.558803
3	ca-mau	Cà Mau	CMU	Mũi Cà Mau cực Nam, Rừng U Minh Hạ, Cua biển Năm Căn	http://localhost:8080/api/v1/media/images/destinations/ca-mau.jpg	t	f	SOUTH	T12 – T4	Đất Mũi cực Nam Tổ quốc & rừng ngập mặn U Minh nguyên sinh	2026-12-27 11:50:20.56164
4	can-tho	Cần Thơ	VCA	Chợ nổi Cái Răng, Bến Ninh Kiều, Vườn trái cây miệt vườn	http://localhost:8080/api/v1/media/images/destinations/can-tho.jpg	t	t	SOUTH	Quanh năm	Chợ nổi Cái Răng bình minh & nét hiền hòa sông Hậu	2026-12-27 11:50:20.565157
5	cao-bang	Cao Bằng	CBG	Thác Bản Giốc, Hồ Thang Hen, Suối Lê-nin Pác Bó	http://localhost:8080/api/v1/media/images/destinations/cao-bang.jpg	t	t	NORTH	T9 – T12	Thác Bản Giốc hùng vĩ & non nước biên cương xanh ngọc	2026-12-27 11:50:20.567611
6	da-nang	Đà Nẵng	DAD	Biển Mỹ Khê, Cầu Rồng & Bà Nà, Phố cổ Hội An	http://localhost:8080/api/v1/media/images/destinations/da-nang.jpg	t	t	CENTRAL	T3 – T8	Thành phố biển năng động, cầu Rồng rực rỡ & di sản Hội An	2026-12-27 11:50:20.570767
8	dong-nai	Đồng Nai	DNI	VQG Cát Tiên, Hồ Trị An chèo SUP, Glamping rừng xanh	http://localhost:8080/api/v1/media/images/destinations/dong-nai.jpg	t	f	SOUTH	T11 – T4	Hồ Trị An bình yên & rừng nguyên sinh Cát Tiên gần Sài Gòn	2026-12-27 11:50:20.580908
9	dong-thap	Đồng Tháp	DTP	Làng hoa Sa Đéc, VQG Tràm Chim, Ẩm thực đồng sen	http://localhost:8080/api/v1/media/images/destinations/dong-thap.jpg	t	f	SOUTH	T12 – T3	Làng hoa Sa Đéc rực rỡ & cánh đồng sen miệt vườn sông nước	2026-12-27 11:50:20.586495
10	gia-lai	Gia Lai	PXU	Kỳ Co – Eo Gió, Biển Quy Nhơn, Biển Hồ Pleiku	http://localhost:8080/api/v1/media/images/destinations/gia-lai.jpg	t	f	CENTRAL	T3 – T9	Biển Hồ đại ngàn xanh biếc & cung đường biển Quy Nhơn – Eo Gió	2026-12-27 11:50:20.589402
11	ha-noi	Hà Nội	HAN	Hồ Hoàn Kiếm, Phố cổ 36 phố phường, Ẩm thực đường phố	http://localhost:8080/api/v1/media/images/destinations/ha-noi.jpg	t	t	NORTH	Thu – Đông (T9–T12)	Nghìn năm văn hiến, Hồ Hoàn Kiếm & nét thanh lịch 36 phố cổ	2026-12-27 11:50:20.591823
12	hai-phong	Hải Phòng	HPH	Đảo Cát Bà, Vịnh Lan Hạ, Food tour Hải Phòng	http://localhost:8080/api/v1/media/images/destinations/hai-phong.jpg	t	t	NORTH	T4 – T9	Thành phố hoa phượng đỏ, đảo Cát Bà & vịnh Lan Hạ xanh biếc	2026-12-27 11:50:20.594545
13	ho-chi-minh	Hồ Chí Minh	SGN	Phố đi bộ Nguyễn Huệ, Landmark 81 & sông Sài Gòn, Ẩm thực đêm	http://localhost:8080/api/v1/media/images/destinations/ho-chi-minh.jpg	t	t	SOUTH	Quanh năm	Nhịp sống hiện đại rực rỡ giữa lòng đô thị phương Nam	2026-12-27 11:50:20.596795
14	hue	Huế	HUI	Đại Nội Cố Đô, Sông Hương – Chùa Thiên Mụ, Ẩm thực cung đình	http://localhost:8080/api/v1/media/images/destinations/hue.jpg	t	t	CENTRAL	T2 – T8	Cố đô trầm mặc bên dòng Hương Giang thơ mộng & di sản cung đình	2026-12-27 11:50:20.601315
15	khanh-hoa	Khánh Hoà	CXR	Vịnh Nha Trang, Lặn ngắm san hô, Tắm bùn khoáng	http://localhost:8080/api/v1/media/images/destinations/khanh-hoa.jpg	t	t	CENTRAL	T2 – T9	Vịnh biển Nha Trang ngọc bích & nắng vàng rực rỡ quanh năm	2026-12-27 11:50:20.604843
16	lam-dong	Lâm Đồng	DLI	Hồ Xuân Hương Đà Lạt, Săn mây Cầu Đất, Đồi thông & cà phê	http://localhost:8080/api/v1/media/images/destinations/lam-dong.jpg	t	t	CENTRAL	T11 – T4	Cao nguyên sương mù Đà Lạt, đồi thông lộng gió & ngàn hoa	2026-12-27 11:50:20.609367
17	lao-cai	Lào Cai	SAP	Đỉnh Fansipan, Ruộng bậc thang Mường Hoa, Bản Cát Cát	http://localhost:8080/api/v1/media/images/destinations/lao-cai.jpg	t	t	NORTH	T9 – T4	Thị trấn trong mây Sa Pa, đỉnh Fansipan & ruộng bậc thang Tây Bắc	2026-12-27 11:50:20.612362
18	nghe-an	Nghệ An	VII	Biển Cửa Lò, Đảo chè Thanh Chương, VQG Pù Mát	http://localhost:8080/api/v1/media/images/destinations/nghe-an.jpg	t	f	CENTRAL	T4 – T8	Biển Cửa Lò êm dịu, đảo chè Thanh Chương & quê hương đậm tình	2026-12-27 11:50:20.614905
19	ninh-binh	Ninh Bình	NBH	Di sản Tràng An, Tam Cốc mùa lúa, Đỉnh Hang Múa	http://localhost:8080/api/v1/media/images/destinations/ninh-binh.jpg	t	t	NORTH	T2 – T6	Non nước hữu tình, di sản Tràng An & Tam Cốc mùa lúa vàng	2026-12-27 11:50:20.617422
20	phu-tho	Phú Thọ	PTO	Đền Hùng đất Tổ, Đồi chè Long Cốc, Khoáng nóng Thanh Thủy	http://localhost:8080/api/v1/media/images/destinations/phu-tho.jpg	t	f	NORTH	Quanh năm	Đất Tổ Đền Hùng linh thiêng, đồi chè Long Cốc & khoáng nóng	2026-12-27 11:50:20.620035
21	quang-ngai	Quảng Ngãi	QNG	Đảo Lý Sơn – Cổng Tò Vò, Rừng thông Măng Đen, Săn mây đại ngàn	http://localhost:8080/api/v1/media/images/destinations/quang-ngai.jpg	t	f	CENTRAL	T11 – T5	Đảo ngọc Lý Sơn nguyên sơ & rừng thông Măng Đen se lạnh	2026-12-27 11:50:20.621925
22	quang-ninh	Quảng Ninh	VDO	Vịnh Hạ Long, Du thuyền qua đêm, Non thiêng Yên Tử	http://localhost:8080/api/v1/media/images/destinations/quang-ninh.jpg	t	t	NORTH	T4 – T10	Kỳ quan thiên nhiên Vịnh Hạ Long hùng vĩ & non thiêng Yên Tử	2026-12-27 11:50:20.623538
23	quang-tri	Quảng Trị	VDH	Động Phong Nha – Kẻ Bàng, Biển Nhật Lệ, Dòng sông Son	http://localhost:8080/api/v1/media/images/destinations/quang-tri.jpg	t	f	CENTRAL	T3 – T8	Vương quốc hang động Phong Nha – Kẻ Bàng & biển Nhật Lệ	2026-12-27 11:50:20.62916
24	son-la	Sơn La	SLA	Đồi chè Mộc Châu, Săn mây Tà Xùa, Mùa hoa mận trắng	http://localhost:8080/api/v1/media/images/destinations/son-la.jpg	t	t	NORTH	T10 – T3	Thảo nguyên Mộc Châu xanh ngát, đồi chè & biển mây Tà Xùa	2026-12-27 11:50:20.632111
25	tay-ninh	Tây Ninh	TNI	Đỉnh núi Bà Đen, Tòa Thánh Tây Ninh, Hồ Dầu Tiếng	http://localhost:8080/api/v1/media/images/destinations/tay-ninh.jpg	t	f	SOUTH	T12 – T4	Đỉnh núi Bà Đen săn mây, hồ Dầu Tiếng & hành trình an nhiên	2026-12-27 11:50:20.634213
26	thanh-hoa	Thanh Hoá	THD	Ruộng bậc thang Pù Luông, Biển Sầm Sơn, Thành nhà Hồ	http://localhost:8080/api/v1/media/images/destinations/thanh-hoa.jpg	t	f	CENTRAL	T5 – T10	Ruộng bậc thang Pù Luông thanh bình & bãi biển Sầm Sơn	2026-12-27 11:50:20.636462
27	tuyen-quang	Tuyên Quang	TQG	Sông Nho Quế – Mã Pí Lèng, Cao nguyên đá, Hồ Na Hang	http://localhost:8080/api/v1/media/images/destinations/tuyen-quang.jpg	t	t	NORTH	T10 – T3	Cao nguyên đá hùng vĩ, sông Nho Quế xanh ngọc & hồ Na Hang	2026-12-27 11:50:20.638732
7	dak-lak	Đắk Lắk	BMV	Hồ Lắk hoàng hôn, Cà phê Buôn Ma Thuột, Thác Dray Nur	http://localhost:8080/api/v1/media/images/destinations/dak-lak.jpg	t	f	CENTRAL	T1 – T8	Hương cà phê đại ngàn, hồ Lắk & bờ biển Gành Đá Đĩa	2026-12-27 12:21:42.810058
1	an-giang	An Giang	AGG	Đảo ngọc Phú Quốc, Rừng tràm Trà Sư, Hoàng hôn biển Tây	http://localhost:8080/api/v1/media/images/destinations/an-giang.jpg	t	t	SOUTH	T11 – T4	Đảo ngọc Phú Quốc & rừng tràm Trà Sư bình yên đất Chín Rồng	2026-12-27 12:21:51.198423
\.


--
-- Data for Name: dynamic_price_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dynamic_price_rules (id, name, weekday_price, weekend_price, is_active, agent_id, property_id, created_at, room_type, holiday_surcharge_percent, vat_inclusive, valid_flag) FROM stdin;
95	\N	1850000.00	2220000.00	t	22	8	2027-01-02 12:45:15.501776+07	Deluxe Ocean View King	15	\N	1
96	\N	3100000.00	3720000.00	t	22	8	2027-01-02 12:45:15.501776+07	Premier Family Suite	15	\N	1
97	\N	5800000.00	6960000.00	t	22	8	2027-01-02 12:45:15.501776+07	Oceanfront Pool Villa	15	\N	1
7	\N	750000.00	900000.00	t	2	1	2026-09-19 15:38:37.106395+07	Deluxe King View Sông Hương	15	\N	1
8	\N	950000.00	1140000.00	t	2	1	2026-09-19 15:38:37.106395+07	Executive Business Suite	15	\N	1
9	\N	3000000.00	3600000.00	t	2	1	2026-09-19 15:38:37.106395+07	Presidential Penthouse 360	15	\N	1
11	\N	1800000.00	2160000.00	t	2	1	2026-09-19 15:38:37.106395+07	Royal Suite Jacuzzi	15	\N	1
10	\N	500000.00	550000.00	t	2	1	2026-09-19 15:38:37.106395+07	Standard Double	10	\N	1
6	\N	550000.00	660000.00	t	2	1	2026-09-19 15:38:37.106395+07	Superior Queen Balcony	15	f	1
12	\N	1650000.00	1980000.00	t	31	11	2026-11-24 14:03:44.557446+07	Tropical Garden Bungalow	15	\N	1
13	\N	2850000.00	3420000.00	t	31	11	2026-11-24 14:03:44.557446+07	Sunset Beachfront Suite	15	\N	1
14	\N	6200000.00	7440000.00	t	31	11	2026-11-24 14:03:44.557446+07	Grand Island Pool Villa	15	\N	1
15	\N	650000.00	780000.00	t	17	3	2026-12-21 16:21:39.125673+07	Standard City Double	15	\N	1
16	\N	980000.00	1176000.00	t	17	3	2026-12-21 16:21:39.125673+07	Deluxe Balcony King	15	\N	1
17	Biểu giá Deluxe Panorama	1450000.00	1740000.00	t	101	14	2026-12-27 10:13:04.741218+07	Deluxe Panorama	15	t	1
18	Biểu giá Premier Executive Suite	2100000.00	2520000.00	t	101	14	2026-12-27 10:13:04.950412+07	Premier Executive Suite	15	t	1
19	Biểu giá Grand Signature Villa	3120000.00	3740000.00	t	101	14	2026-12-27 10:13:05.124604+07	Grand Signature Villa	15	t	1
20	Biểu giá Deluxe Panorama	750000.00	900000.00	t	102	15	2026-12-27 10:13:05.461319+07	Deluxe Panorama	15	t	1
21	Biểu giá Premier Executive Suite	1090000.00	1310000.00	t	102	15	2026-12-27 10:13:05.65181+07	Premier Executive Suite	15	t	1
22	Biểu giá Grand Signature Villa	1610000.00	1930000.00	t	102	15	2026-12-27 10:13:05.844008+07	Grand Signature Villa	15	t	1
23	Biểu giá Deluxe Panorama	1350000.00	1620000.00	t	103	16	2026-12-27 10:13:06.185904+07	Deluxe Panorama	15	t	1
24	Biểu giá Premier Executive Suite	1960000.00	2350000.00	t	103	16	2026-12-27 10:13:06.352693+07	Premier Executive Suite	15	t	1
25	Biểu giá Grand Signature Villa	2900000.00	3480000.00	t	103	16	2026-12-27 10:13:06.531988+07	Grand Signature Villa	15	t	1
26	Biểu giá Deluxe Panorama	820000.00	980000.00	t	104	17	2026-12-27 10:13:06.858305+07	Deluxe Panorama	15	t	1
27	Biểu giá Premier Executive Suite	1190000.00	1430000.00	t	104	17	2026-12-27 10:13:07.046403+07	Premier Executive Suite	15	t	1
28	Biểu giá Grand Signature Villa	1760000.00	2110000.00	t	104	17	2026-12-27 10:13:07.214787+07	Grand Signature Villa	15	t	1
29	Biểu giá Deluxe Panorama	1650000.00	1980000.00	t	105	18	2026-12-27 10:13:07.540952+07	Deluxe Panorama	15	t	1
30	Biểu giá Premier Executive Suite	2390000.00	2870000.00	t	105	18	2026-12-27 10:13:07.716886+07	Premier Executive Suite	15	t	1
31	Biểu giá Grand Signature Villa	3550000.00	4260000.00	t	105	18	2026-12-27 10:13:07.900398+07	Grand Signature Villa	15	t	1
32	Biểu giá Deluxe Panorama	1950000.00	2340000.00	t	106	19	2026-12-27 10:13:08.225383+07	Deluxe Panorama	15	t	1
33	Biểu giá Premier Executive Suite	2830000.00	3400000.00	t	106	19	2026-12-27 10:13:08.407675+07	Premier Executive Suite	15	t	1
34	Biểu giá Grand Signature Villa	4190000.00	5030000.00	t	106	19	2026-12-27 10:13:08.601413+07	Grand Signature Villa	15	t	1
35	Biểu giá Deluxe Panorama	1150000.00	1380000.00	t	107	20	2026-12-27 10:13:08.932383+07	Deluxe Panorama	15	t	1
36	Biểu giá Premier Executive Suite	1670000.00	2000000.00	t	107	20	2026-12-27 10:13:09.1162+07	Premier Executive Suite	15	t	1
37	Biểu giá Grand Signature Villa	2470000.00	2960000.00	t	107	20	2026-12-27 10:13:09.300725+07	Grand Signature Villa	15	t	1
38	Biểu giá Deluxe Panorama	980000.00	1180000.00	t	108	21	2026-12-27 10:13:09.644905+07	Deluxe Panorama	15	t	1
39	Biểu giá Premier Executive Suite	1420000.00	1700000.00	t	108	21	2026-12-27 10:13:09.834936+07	Premier Executive Suite	15	t	1
40	Biểu giá Grand Signature Villa	2110000.00	2530000.00	t	108	21	2026-12-27 10:13:10.035062+07	Grand Signature Villa	15	t	1
41	Biểu giá Deluxe Panorama	780000.00	940000.00	t	109	22	2026-12-27 10:13:10.359238+07	Deluxe Panorama	15	t	1
42	Biểu giá Premier Executive Suite	1130000.00	1360000.00	t	109	22	2026-12-27 10:13:10.548522+07	Premier Executive Suite	15	t	1
43	Biểu giá Grand Signature Villa	1680000.00	2020000.00	t	109	22	2026-12-27 10:13:10.740064+07	Grand Signature Villa	15	t	1
44	Biểu giá Deluxe Panorama	1050000.00	1260000.00	t	110	23	2026-12-27 10:13:11.072546+07	Deluxe Panorama	15	t	1
45	Biểu giá Premier Executive Suite	1520000.00	1820000.00	t	110	23	2026-12-27 10:13:11.263062+07	Premier Executive Suite	15	t	1
46	Biểu giá Grand Signature Villa	2260000.00	2710000.00	t	110	23	2026-12-27 10:13:11.431277+07	Grand Signature Villa	15	t	1
47	Biểu giá Deluxe Panorama	1550000.00	1860000.00	t	111	24	2026-12-27 10:13:11.745751+07	Deluxe Panorama	15	t	1
48	Biểu giá Premier Executive Suite	2250000.00	2700000.00	t	111	24	2026-12-27 10:13:11.91175+07	Premier Executive Suite	15	t	1
49	Biểu giá Grand Signature Villa	3330000.00	4000000.00	t	111	24	2026-12-27 10:13:12.102307+07	Grand Signature Villa	15	t	1
50	Biểu giá Deluxe Panorama	1420000.00	1700000.00	t	112	25	2026-12-27 10:13:12.436675+07	Deluxe Panorama	15	t	1
51	Biểu giá Premier Executive Suite	2060000.00	2470000.00	t	112	25	2026-12-27 10:13:12.629852+07	Premier Executive Suite	15	t	1
52	Biểu giá Grand Signature Villa	3050000.00	3660000.00	t	112	25	2026-12-27 10:13:12.813024+07	Grand Signature Villa	15	t	1
53	Biểu giá Deluxe Panorama	1120000.00	1340000.00	t	113	26	2026-12-27 10:13:13.195633+07	Deluxe Panorama	15	t	1
54	Biểu giá Premier Executive Suite	1620000.00	1940000.00	t	113	26	2026-12-27 10:13:13.391183+07	Premier Executive Suite	15	t	1
55	Biểu giá Grand Signature Villa	2410000.00	2890000.00	t	113	26	2026-12-27 10:13:13.605902+07	Grand Signature Villa	15	t	1
56	Biểu giá Deluxe Panorama	1280000.00	1540000.00	t	114	27	2026-12-27 10:13:13.988984+07	Deluxe Panorama	15	t	1
57	Biểu giá Premier Executive Suite	1860000.00	2230000.00	t	114	27	2026-12-27 10:13:14.203328+07	Premier Executive Suite	15	t	1
58	Biểu giá Grand Signature Villa	2750000.00	3300000.00	t	114	27	2026-12-27 10:13:14.412241+07	Grand Signature Villa	15	t	1
59	Biểu giá Deluxe Panorama	1720000.00	2060000.00	t	115	28	2026-12-27 10:13:14.74516+07	Deluxe Panorama	15	t	1
60	Biểu giá Premier Executive Suite	2490000.00	2990000.00	t	115	28	2026-12-27 10:13:14.924022+07	Premier Executive Suite	15	t	1
61	Biểu giá Grand Signature Villa	3700000.00	4440000.00	t	115	28	2026-12-27 10:13:15.121507+07	Grand Signature Villa	15	t	1
62	Biểu giá Deluxe Panorama	890000.00	1070000.00	t	116	29	2026-12-27 10:13:15.446188+07	Deluxe Panorama	15	t	1
63	Biểu giá Premier Executive Suite	1290000.00	1550000.00	t	116	29	2026-12-27 10:13:15.646056+07	Premier Executive Suite	15	t	1
64	Biểu giá Grand Signature Villa	1910000.00	2290000.00	t	116	29	2026-12-27 10:13:15.820931+07	Grand Signature Villa	15	t	1
65	Biểu giá Deluxe Panorama	1880000.00	2260000.00	t	117	30	2026-12-27 10:13:16.205422+07	Deluxe Panorama	15	t	1
66	Biểu giá Premier Executive Suite	2730000.00	3280000.00	t	117	30	2026-12-27 10:13:16.408309+07	Premier Executive Suite	15	t	1
67	Biểu giá Grand Signature Villa	4040000.00	4850000.00	t	117	30	2026-12-27 10:13:16.607981+07	Grand Signature Villa	15	t	1
68	Biểu giá Deluxe Panorama	1080000.00	1300000.00	t	118	31	2026-12-27 10:13:17.027114+07	Deluxe Panorama	15	t	1
69	Biểu giá Premier Executive Suite	1570000.00	1880000.00	t	118	31	2026-12-27 10:13:17.221843+07	Premier Executive Suite	15	t	1
70	Biểu giá Grand Signature Villa	2320000.00	2780000.00	t	118	31	2026-12-27 10:13:17.438261+07	Grand Signature Villa	15	t	1
71	Biểu giá Deluxe Panorama	1360000.00	1630000.00	t	119	32	2026-12-27 10:13:17.800047+07	Deluxe Panorama	15	t	1
72	Biểu giá Premier Executive Suite	1970000.00	2360000.00	t	119	32	2026-12-27 10:13:18.023034+07	Premier Executive Suite	15	t	1
73	Biểu giá Grand Signature Villa	2920000.00	3500000.00	t	119	32	2026-12-27 10:13:18.21091+07	Grand Signature Villa	15	t	1
74	Biểu giá Deluxe Panorama	760000.00	910000.00	t	120	33	2026-12-27 10:13:18.550407+07	Deluxe Panorama	15	t	1
75	Biểu giá Premier Executive Suite	1100000.00	1320000.00	t	120	33	2026-12-27 10:13:18.72001+07	Premier Executive Suite	15	t	1
76	Biểu giá Grand Signature Villa	1630000.00	1960000.00	t	120	33	2026-12-27 10:13:18.893352+07	Grand Signature Villa	15	t	1
77	Biểu giá Deluxe Panorama	1520000.00	1820000.00	t	121	34	2026-12-27 10:13:19.21654+07	Deluxe Panorama	15	t	1
78	Biểu giá Premier Executive Suite	2200000.00	2640000.00	t	121	34	2026-12-27 10:13:19.396115+07	Premier Executive Suite	15	t	1
79	Biểu giá Grand Signature Villa	3270000.00	3920000.00	t	121	34	2026-12-27 10:13:19.574428+07	Grand Signature Villa	15	t	1
80	Biểu giá Deluxe Panorama	960000.00	1150000.00	t	122	35	2026-12-27 10:13:19.893316+07	Deluxe Panorama	15	t	1
81	Biểu giá Premier Executive Suite	1390000.00	1670000.00	t	122	35	2026-12-27 10:13:20.06238+07	Premier Executive Suite	15	t	1
82	Biểu giá Grand Signature Villa	2060000.00	2470000.00	t	122	35	2026-12-27 10:13:20.231029+07	Grand Signature Villa	15	t	1
83	Biểu giá Deluxe Panorama	880000.00	1060000.00	t	123	36	2026-12-27 10:13:20.557385+07	Deluxe Panorama	15	t	1
84	Biểu giá Premier Executive Suite	1280000.00	1540000.00	t	123	36	2026-12-27 10:13:20.737535+07	Premier Executive Suite	15	t	1
85	Biểu giá Grand Signature Villa	1890000.00	2270000.00	t	123	36	2026-12-27 10:13:20.910588+07	Grand Signature Villa	15	t	1
86	Biểu giá Deluxe Panorama	1240000.00	1490000.00	t	124	37	2026-12-27 10:13:21.245965+07	Deluxe Panorama	15	t	1
87	Biểu giá Premier Executive Suite	1800000.00	2160000.00	t	124	37	2026-12-27 10:13:21.424708+07	Premier Executive Suite	15	t	1
88	Biểu giá Grand Signature Villa	2670000.00	3200000.00	t	124	37	2026-12-27 10:13:21.626206+07	Grand Signature Villa	15	t	1
89	Biểu giá Deluxe Panorama	790000.00	950000.00	t	125	38	2026-12-27 10:13:21.981006+07	Deluxe Panorama	15	t	1
90	Biểu giá Premier Executive Suite	1150000.00	1380000.00	t	125	38	2026-12-27 10:13:22.176105+07	Premier Executive Suite	15	t	1
91	Biểu giá Grand Signature Villa	1700000.00	2040000.00	t	125	38	2026-12-27 10:13:22.357335+07	Grand Signature Villa	15	t	1
92	Biểu giá Deluxe Panorama	920000.00	1100000.00	t	126	39	2026-12-27 10:13:22.707878+07	Deluxe Panorama	15	t	1
93	Biểu giá Premier Executive Suite	1330000.00	1600000.00	t	126	39	2026-12-27 10:13:22.887862+07	Premier Executive Suite	15	t	1
94	Biểu giá Grand Signature Villa	1980000.00	2380000.00	t	126	39	2026-12-27 10:13:23.096853+07	Grand Signature Villa	15	t	1
\.


--
-- Data for Name: finance_accounts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.finance_accounts (id, account_code, account_name, account_type, normal_balance, currency, description, is_active) FROM stdin;
1	1000	Gateway Clearing	ASSET	DEBIT	VND	Tiền chờ cổng thanh toán (VNPay/MoMo/Stripe) đối soát về ngân hàng	t
2	1010	Bank Account	ASSET	DEBIT	VND	Tài khoản ngân hàng thanh toán của nền tảng	t
3	1100	Platform Receivable	ASSET	DEBIT	VND	Phải thu từ đối tác khách sạn (hoa hồng tiền mặt, hoàn ứng)	t
4	2000	Hotel Payable	LIABILITY	CREDIT	VND	Phải trả khách sạn từ các đơn đặt phòng đã thu hộ	t
5	2010	Customer Refund Payable	LIABILITY	CREDIT	VND	Phải trả hoàn tiền cho khách hàng	t
6	2020	Tax Payable	LIABILITY	CREDIT	VND	Thuế GTGT / khấu trừ thuế phải nộp cơ quan thuế	t
7	2030	Deferred Subscription Revenue	LIABILITY	CREDIT	VND	Doanh thu gói thuê bao nhận trước chưa phân bổ	t
8	4000	Commission Revenue	REVENUE	CREDIT	VND	Doanh thu hoa hồng môi giới đặt phòng	t
9	4010	Subscription Revenue	REVENUE	CREDIT	VND	Doanh thu gói phần mềm / thuê bao khách sạn	t
10	4020	Cancellation Fee Revenue	REVENUE	CREDIT	VND	Doanh thu phí hủy phòng theo chính sách	t
11	5000	Payment Gateway Fee	EXPENSE	DEBIT	VND	Chi phí giao dịch cổng thanh toán	t
12	5010	Refund Expense	EXPENSE	DEBIT	VND	Chi phí xử lý hoàn tiền / bù trừ chênh lệch	t
13	5020	Operating Expense	EXPENSE	DEBIT	VND	Chi phí vận hành tài chính nền tảng	t
80	2040	Host Electronic Wallet	LIABILITY	CREDIT	VND	Số dư ví điện tử định danh của Host trên sàn SmartStay chờ rút về ngân hàng	t
\.


--
-- Data for Name: finance_fee_tax_configs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.finance_fee_tax_configs (id, item_code, item_name, item_group, account_code, payer_type, commission_enabled, commission_rate_percent, fixed_fee_amount, tax_enabled, tax_type, tax_rate_percent, tax_inclusive, entity_type, withholding_required, is_system_core, status, description, created_at, updated_at) FROM stdin;
6	VIP_PASS	Gói thành viên VIP Khách hàng	REVENUE	4010	CUSTOMER	f	0.00	0.00	t	VAT	8.00	t	ALL	f	t	ACTIVE	Doanh thu bán gói hội viên VIP ưu đãi giảm giá đặt phòng cho khách hàng.	2026-12-31 17:06:26.858302	2026-12-31 17:06:26.858302
8	CUSTOMER_SERVICE_FEE	Phí dịch vụ thu từ Khách hàng	COST_FEE	4020	CUSTOMER	f	0.00	0.00	f	NONE	0.00	f	ALL	f	t	ACTIVE	Phí dịch vụ nền tảng thu thêm từ khách đặt phòng (hiện 0% miễn phí; có thể bật và cấu hình thuế).	2026-12-31 17:06:26.858302	2026-12-31 17:06:26.858302
9	PAYMENT_GATEWAY_FEE	Phí Cổng thanh toán (VNPay / MoMo / VietQR)	COST_FEE	5000	PLATFORM	t	1.50	1650.00	t	VAT	10.00	f	COMPANY	f	t	ACTIVE	Chi phí thu hộ cổng thanh toán trực tuyến theo tỷ lệ % và/hoặc phí cố định mỗi giao dịch.	2026-12-31 17:06:26.858302	2026-12-31 17:06:26.858302
11	REFUND_FEE	Chi phí xử lý Hoàn tiền & Tranh chấp	COST_FEE	5010	PLATFORM	f	0.00	0.00	f	NONE	0.00	f	ALL	f	t	ACTIVE	Chi phí hoàn tiền cổng thanh toán hoặc bù trừ chênh lệch khi hủy/hoàn đơn.	2026-12-31 17:06:26.858302	2026-12-31 17:06:26.858302
12	OPERATING_EXPENSE	Chi phí Vận hành & Khuyến mãi tài trợ Sàn	COST_FEE	5020	PLATFORM	f	0.00	0.00	f	NONE	0.00	f	ALL	f	t	ACTIVE	Chi phí voucher sàn tự tài trợ, thưởng đối tác Host và chi phí vận hành tài chính nền tảng.	2026-12-31 17:06:26.858302	2026-12-31 17:06:26.858302
4	CANCELLATION_NOSHOW	Ăn chia No-Show / Phí hủy phòng	REVENUE	4020	SHARED	t	60.00	0.00	f	NONE	0.00	f	ALL	f	t	ACTIVE	Ăn chia No-Show / Hủy phòng tính trên tiền sau thuế VAT (không trừ hoa hồng sàn). Mặc định Host 40% / Sàn 60%.	2026-12-31 17:06:26.858302	2026-12-31 17:06:26.858302
10	WITHDRAWAL_FEE	Phí rút Ví Host → Tài khoản Ngân hàng	COST_FEE	5020	HOST	f	0.00	0.00	f	NONE	0.00	f	ALL	f	t	ACTIVE	Phí chuyển khoản khi Host rút tiền từ Ví điện tử về Ngân hàng (mặc định 0đ miễn phí 24/7).	2026-12-31 17:06:26.858302	2026-12-31 17:18:05.545922
5	OTA_BOOST	Đẩy top / Quảng cáo hạng phòng OTA	REVENUE	4000	HOST	f	0.00	0.00	f	NONE	0.00	f	ALL	f	t	ACTIVE	Doanh thu quảng cáo ưu tiên hiển thị hạng phòng (hoa hồng cộng thêm hoặc gói cố định).	2026-12-31 17:06:26.858302	2026-12-31 17:20:05.345291
7	ROOM_EXTRAS	Dịch vụ phòng, Minibar & F&B	REVENUE	2000	CUSTOMER	f	0.00	0.00	f	NONE	0.00	t	ALL	f	t	ACTIVE	Dịch vụ bổ sung phát sinh tại cơ sở lưu trú (minibar, ăn uống, giặt ủi, đưa đón).	2026-12-31 17:06:26.858302	2026-12-31 17:21:02.954328
1	ROOM_SERVICE	Tiền phòng lưu trú (Booking GMV)	REVENUE	2000	CUSTOMER	t	5.00	0.00	t	VAT	8.00	t	ALL	f	t	ACTIVE	Tiền phòng khách thanh toán; Host có thể cấu hình đã gồm hoặc chưa gồm VAT trên từng hạng phòng.	2026-12-31 17:06:26.858302	2026-12-31 17:21:48.541682
2	PLATFORM_COMMISSION	Hoa hồng môi giới đặt phòng	REVENUE	4000	HOST	t	5.00	0.00	t	VAT	8.00	f	ALL	f	t	ACTIVE	Doanh thu hoa hồng sàn thu trên mỗi đơn đặt phòng thành công; đồng bộ 2 chiều với Cấu hình sàn.	2026-12-31 17:06:26.858302	2026-12-31 17:21:48.541682
3	SUBSCRIPTION	Gói thuê bao Khách sạn (SaaS)	REVENUE	4010	HOST	f	0.00	0.00	t	VAT	8.00	f	ALL	f	t	ACTIVE	Phí thuê bao quản lý phòng & nhân sự hàng tháng (Free / Basic / Standard / Premium / Enterprise).	2026-12-31 17:06:26.858302	2026-12-31 17:21:48.541682
\.


--
-- Data for Name: finance_journal_entries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.finance_journal_entries (id, journal_code, reference_type, reference_id, posting_type, description, status, reversed_by_journal_id, total_debit, total_credit, currency, posting_date, created_by, created_at) FROM stdin;
1	JE-2026-0001	BOOKING_PAYMENT	BK-2026-9205	PAYMENT_CAPTURED	Thu tiền Online Visa/Stripe 12,000,000đ · Ghi nhận Phải trả KS & Hoa hồng + VAT	POSTED	\N	12000000.00	12000000.00	VND	2026-12-21	SYSTEM	2026-12-21 13:09:36.925343+07
2	JE-2026-0002	GATEWAY_SETTLEMENT	STRIPE-BATCH-09	GATEWAY_REMITTANCE	Cổng Stripe đối soát tiền về Ngân hàng nền tảng (phí cổng 180,000đ)	POSTED	\N	12000000.00	12000000.00	VND	2026-12-22	SYSTEM	2026-12-22 13:09:36.927911+07
3	JE-2026-0003	BOOKING_PAYMENT	BK-2026-9301	PAYMENT_CAPTURED	Thu tiền Online MoMo 8,000,000đ · Ghi nhận Phải trả KS Biển Xanh & Hoa hồng	POSTED	\N	8000000.00	8000000.00	VND	2026-12-22	SYSTEM	2026-12-22 13:09:36.92913+07
4	JE-2026-0004	HOTEL_PAYOUT	ST-PO-2026-02	PAYOUT_COMPLETED	Giải ngân Payout cho Host #20 (Khách Sạn Biển Xanh) qua Techcombank	POSTED	\N	7120000.00	7120000.00	VND	2026-12-26	superadmin	2026-12-26 13:09:36.930665+07
5	JE-2026-0005	SUBSCRIPTION	SUB-INV-2026-001	SUBSCRIPTION_REVENUE	Thu phí gói thuê bao Premium & Standard tháng hiện tại (Ocean Luxury + Biển Xanh)	POSTED	\N	1498000.00	1498000.00	VND	2026-12-25	SYSTEM	2026-12-25 13:09:36.932037+07
6	JE-20261230-CA8BB8	MONTHLY_DEBT_COLLECTION	ST-MTH-EAEB33EB	RECEIVABLE_AUTO_DEBITED	Thu công nợ cuối tháng tự động từ Ví SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))	POSTED	\N	325000.00	325000.00	VND	2026-12-30	SYSTEM	2026-12-30 17:51:45.22291+07
7	JE-20261230-EC2CDF	MONTHLY_DEBT_COLLECTION	ST-MTH-6FEF227B	RECEIVABLE_AUTO_DEBITED	Thu công nợ cuối tháng tự động từ Ví SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))	POSTED	\N	508000.00	508000.00	VND	2026-12-30	SYSTEM	2026-12-30 17:51:45.267136+07
8	JE-20261230-31ABAF	MONTHLY_DEBT_COLLECTION	ST-MTH-7C6BBD08	RECEIVABLE_AUTO_DEBITED	Thu công nợ cuối tháng tự động từ Ví SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))	POSTED	\N	1580000.00	1580000.00	VND	2026-12-30	SYSTEM	2026-12-30 17:51:45.274746+07
9	JE-20261230-5CB8BA	HOST_WALLET_CREDIT	ST-WL-8218E3FF	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0022-F3E300 (Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng))	POSTED	\N	1458416.67	1458416.67	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.596027+07
10	JE-20261230-8F7666	HOST_WALLET_CREDIT	ST-WL-94B15832	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0025-655BA9 (Thảo Vy Nguyễn (Saigon Skyline Serviced Residence))	POSTED	\N	748916.67	748916.67	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.618813+07
11	JE-20261230-206353	HOST_WALLET_CREDIT	ST-WL-41067CA8	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))	POSTED	\N	536066.67	536066.67	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.633989+07
12	JE-20261230-9F566F	HOST_WALLET_CREDIT	ST-WL-706CAF18	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))	POSTED	\N	1300750.00	1300750.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.648607+07
13	JE-20261230-199A63	HOST_WALLET_CREDIT	ST-WL-8E1E6210	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0034-FFF560 (Thu Trang Vũ (Ha Long Emerald Bay Hotel))	POSTED	\N	906583.33	906583.33	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.662663+07
14	JE-20261230-DA047D	HOST_WALLET_CREDIT	ST-WL-0B00D467	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0037-B5C986 (Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro))	POSTED	\N	614900.00	614900.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.676109+07
15	JE-20261230-DDB07B	HOST_WALLET_CREDIT	ST-WL-C6485793	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0017-D51A40 (AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique))	POSTED	\N	512416.67	512416.67	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.689545+07
16	JE-20261230-3A813E	HOST_WALLET_CREDIT	ST-WL-5B234DE2	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))	POSTED	\N	1064250.00	1064250.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.706829+07
17	JE-20261230-11D8EC	HOST_WALLET_CREDIT	ST-WL-3B7471DB	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))	POSTED	\N	946000.00	946000.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.723129+07
18	JE-20261230-5CBE86	HOST_WALLET_CREDIT	ST-WL-0E0EC7CE	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0022-F3E300 (Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng))	POSTED	\N	388911.00	388911.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.740563+07
19	JE-20261230-1C60E7	HOST_WALLET_CREDIT	ST-WL-4243C7A0	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0025-655BA9 (Thảo Vy Nguyễn (Saigon Skyline Serviced Residence))	POSTED	\N	199711.00	199711.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.754827+07
20	JE-20261230-B47933	HOST_WALLET_CREDIT	ST-WL-13C303F8	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))	POSTED	\N	142951.00	142951.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.768239+07
21	JE-20261230-B26DFB	HOST_WALLET_CREDIT	ST-WL-8C4B94DC	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0034-FFF560 (Thu Trang Vũ (Ha Long Emerald Bay Hotel))	POSTED	\N	241756.00	241756.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.784181+07
22	JE-20261230-A92DC2	HOST_WALLET_CREDIT	ST-WL-286BD3D8	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0037-B5C986 (Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro))	POSTED	\N	163973.00	163973.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.798858+07
23	JE-20261230-958120	HOST_WALLET_CREDIT	ST-WL-3DDE2658	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))	POSTED	\N	283800.00	283800.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.812455+07
24	JE-20261230-1EE32E	HOST_WALLET_CREDIT	ST-WL-F0F88CC0	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))	POSTED	\N	252267.00	252267.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.82592+07
25	JE-20261230-D27912	HOST_WALLET_CREDIT	ST-WL-89A4E9A9	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))	POSTED	\N	346867.00	346867.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.838409+07
26	JE-20261230-319BF0	HOST_WALLET_CREDIT	ST-WL-24ADE056	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0017-D51A40 (AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique))	POSTED	\N	136644.00	136644.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.851742+07
27	JE-20261230-B6EA7C	HOST_WALLET_CREDIT	ST-WL-AF2E7B4B	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))	POSTED	\N	840888.89	840888.89	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.865111+07
28	JE-20261230-10ECEF	HOST_WALLET_CREDIT	ST-WL-C60982F6	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))	POSTED	\N	175185.00	175185.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.876612+07
29	JE-20261230-485AC6	HOST_WALLET_CREDIT	ST-WL-F7620DE1	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0022-F3E300 (Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng))	POSTED	\N	583367.00	583367.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.897734+07
30	JE-20261230-268DBD	HOST_WALLET_CREDIT	ST-WL-C3178765	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0025-655BA9 (Thảo Vy Nguyễn (Saigon Skyline Serviced Residence))	POSTED	\N	299567.00	299567.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.909175+07
31	JE-20261230-A710C2	HOST_WALLET_CREDIT	ST-WL-C93264D8	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))	POSTED	\N	214427.00	214427.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.92083+07
32	JE-20261230-A5A3A4	HOST_WALLET_CREDIT	ST-WL-322EDAAD	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0034-FFF560 (Thu Trang Vũ (Ha Long Emerald Bay Hotel))	POSTED	\N	362633.00	362633.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.934395+07
33	JE-20261230-C3C573	HOST_WALLET_CREDIT	ST-WL-B41AB0E0	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0037-B5C986 (Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro))	POSTED	\N	245960.00	245960.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.949247+07
34	JE-20261230-B61D3F	HOST_WALLET_CREDIT	ST-WL-EE036902	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))	POSTED	\N	425700.00	425700.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.966465+07
35	JE-20261230-9ACE8C	HOST_WALLET_CREDIT	ST-WL-D8263D79	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))	POSTED	\N	378400.00	378400.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.978716+07
36	JE-20261230-12CFB8	HOST_WALLET_CREDIT	ST-WL-7E411E33	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))	POSTED	\N	520300.00	520300.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:55.990811+07
37	JE-20261230-69AD6C	HOST_WALLET_CREDIT	ST-WL-8DF21213	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0017-D51A40 (AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique))	POSTED	\N	204967.00	204967.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:56.00297+07
38	JE-20261230-743B9B	HOST_WALLET_CREDIT	ST-WL-67947549	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))	POSTED	\N	249797.00	249797.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:56.01559+07
39	JE-20261230-A6D30C	HOST_WALLET_CREDIT	ST-WL-A5C5FDBF	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))	POSTED	\N	56192.00	56192.00	VND	2026-12-30	ADMIN	2026-12-30 17:51:56.0266+07
40	JE-20261231-3A38C2	HOST_WALLET_CREDIT	ST-WL-44BFFFD0	WALLET_CREDITED	Sàn chi trả vào Ví điện tử SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))	POSTED	\N	945000.00	945000.00	VND	2026-12-31	ADMIN	2026-12-31 16:50:19.899658+07
41	JE-20270102-0C692D	HOST_SETTLEMENT	ST-2026-09-06	RECEIVABLE_COLLECTED	Thu công nợ hoa hồng ST-2026-09-06 từ Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	POSTED	\N	275000.00	275000.00	VND	2027-01-02	ADMIN	2027-01-02 09:53:52.36791+07
42	JE-20270102-91E472	HOST_SETTLEMENT	ST-2026-09-05	RECEIVABLE_COLLECTED	Thu công nợ hoa hồng ST-2026-09-05 từ Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	POSTED	\N	550000.00	550000.00	VND	2027-01-02	ADMIN	2027-01-02 09:53:53.139749+07
43	JE-20270102-B97F3C	HOST_SETTLEMENT	ST-2026-09-04	RECEIVABLE_COLLECTED	Thu công nợ hoa hồng ST-2026-09-04 từ Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	POSTED	\N	484000.00	484000.00	VND	2027-01-02	ADMIN	2027-01-02 09:53:54.150128+07
44	JE-20270102-908DF6	OFFLINE_CHECKOUT_DEBT	BK-39	COMMISSION_RECEIVABLE_POSTED	Ghi nợ hoa hồng & VAT đơn Offline BK-39 cho Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	POSTED	\N	27000.00	27000.00	VND	2027-01-02	SYSTEM	2027-01-02 12:29:07.801291+07
45	JE-20270102-F8556B	OFFLINE_CHECKOUT_DEBT	BK-42	COMMISSION_RECEIVABLE_POSTED	Ghi nợ hoa hồng & VAT đơn Offline BK-42 cho Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	POSTED	\N	61560.00	61560.00	VND	2027-01-02	SYSTEM	2027-01-02 12:29:47.740972+07
46	JE-20270102-FB2B13	MONTHLY_DEBT_COLLECTION	ST-MTH-09C00F16	RECEIVABLE_AUTO_DEBITED	Thu công nợ cuối tháng tự động từ Ví SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))	POSTED	\N	88560.00	88560.00	VND	2027-01-02	SYSTEM	2027-01-02 12:32:00.710679+07
\.


--
-- Data for Name: finance_journal_lines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.finance_journal_lines (id, journal_entry_id, account_code, account_name, host_id, debit, credit, currency, memo) FROM stdin;
5	2	1010	Bank Account	\N	11820000.00	0.00	VND	Tiền về TK Ngân hàng SmartStay
6	2	5000	Payment Gateway Fee	\N	180000.00	0.00	VND	Phí xử lý cổng thanh toán 1.5%
7	2	1000	Gateway Clearing	\N	0.00	12000000.00	VND	Tất toán số dư chờ đối soát cổng
8	3	1000	Gateway Clearing	20	8000000.00	0.00	VND	Thu hộ MoMo BK-2026-9301
9	3	2000	Hotel Payable	20	0.00	7136000.00	VND	Phải trả Host #20
10	3	4000	Commission Revenue	20	0.00	800000.00	VND	Doanh thu hoa hồng sàn 10%
11	3	2020	Tax Payable	20	0.00	64000.00	VND	Thuế VAT 8% trên hoa hồng
12	4	2000	Hotel Payable	20	7120000.00	0.00	VND	Giảm công nợ phải trả Host #20
13	4	1010	Bank Account	20	0.00	7120000.00	VND	Chuyển khoản ngân hàng ST-PO-2026-02
14	5	1010	Bank Account	\N	1498000.00	0.00	VND	Thu phí thuê bao SaaS kỳ tháng
15	5	4010	Subscription Revenue	\N	0.00	1498000.00	VND	Ghi nhận doanh thu Subscription MRR
86	41	1010	Bank Account	20	275000.00	0.00	VND	Nhận tiền hoa hồng từ Host Nu Nguyen Van (Nu Boutique Residence Tây Hồ)
87	41	1100	Platform Receivable	20	0.00	275000.00	VND	Tất toán công nợ phải thu ST-2026-09-06
90	43	1010	Bank Account	28	484000.00	0.00	VND	Nhận tiền hoa hồng từ Host Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)
91	43	1100	Platform Receivable	28	0.00	484000.00	VND	Tất toán công nợ phải thu ST-2026-09-04
1	1	1000	Gateway Clearing	2	12000000.00	0.00	VND	Thu hộ Stripe BK-2026-9205
2	1	2000	Hotel Payable	2	0.00	10704000.00	VND	Phải trả Host #6 (sau HH 10% & VAT 8%)
3	1	4000	Commission Revenue	2	0.00	1200000.00	VND	Doanh thu hoa hồng sàn 10%
4	1	2020	Tax Payable	2	0.00	96000.00	VND	Thuế VAT 8% trên hoa hồng sàn
16	6	2040	Host Electronic Wallet	2	325000.00	0.00	VND	Khấu trừ tự động công nợ cuối tháng từ Ví SSW-H0002-43D57D
17	6	1100	Platform Receivable	2	0.00	325000.00	VND	Tất toán công nợ phải thu cuối tháng ST-MTH-EAEB33EB
18	7	2040	Host Electronic Wallet	28	508000.00	0.00	VND	Khấu trừ tự động công nợ cuối tháng từ Ví SSW-H0028-9897F6
19	7	1100	Platform Receivable	28	0.00	508000.00	VND	Tất toán công nợ phải thu cuối tháng ST-MTH-6FEF227B
20	8	2040	Host Electronic Wallet	18	1580000.00	0.00	VND	Khấu trừ tự động công nợ cuối tháng từ Ví SSW-H0018-C4A4AC
21	8	1100	Platform Receivable	18	0.00	1580000.00	VND	Tất toán công nợ phải thu cuối tháng ST-MTH-7C6BBD08
22	9	2000	Hotel Payable	22	1458416.67	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0022-F3E300 (Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng))
23	9	2040	Host Electronic Wallet	22	0.00	1458416.67	VND	Ghi có Ví điện tử SSW-H0022-F3E300 — phiếu ST-WL-8218E3FF
24	10	2000	Hotel Payable	25	748916.67	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0025-655BA9 (Thảo Vy Nguyễn (Saigon Skyline Serviced Residence))
25	10	2040	Host Electronic Wallet	25	0.00	748916.67	VND	Ghi có Ví điện tử SSW-H0025-655BA9 — phiếu ST-WL-94B15832
26	11	2000	Hotel Payable	28	536066.67	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))
27	11	2040	Host Electronic Wallet	28	0.00	536066.67	VND	Ghi có Ví điện tử SSW-H0028-9897F6 — phiếu ST-WL-41067CA8
28	12	2000	Hotel Payable	31	1300750.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))
29	12	2040	Host Electronic Wallet	31	0.00	1300750.00	VND	Ghi có Ví điện tử SSW-H0031-CBDE76 — phiếu ST-WL-706CAF18
30	13	2000	Hotel Payable	34	906583.33	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0034-FFF560 (Thu Trang Vũ (Ha Long Emerald Bay Hotel))
31	13	2040	Host Electronic Wallet	34	0.00	906583.33	VND	Ghi có Ví điện tử SSW-H0034-FFF560 — phiếu ST-WL-8E1E6210
32	14	2000	Hotel Payable	37	614900.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0037-B5C986 (Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro))
33	14	2040	Host Electronic Wallet	37	0.00	614900.00	VND	Ghi có Ví điện tử SSW-H0037-B5C986 — phiếu ST-WL-0B00D467
34	15	2000	Hotel Payable	17	512416.67	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0017-D51A40 (AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique))
35	15	2040	Host Electronic Wallet	17	0.00	512416.67	VND	Ghi có Ví điện tử SSW-H0017-D51A40 — phiếu ST-WL-C6485793
36	16	2000	Hotel Payable	18	1064250.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))
37	16	2040	Host Electronic Wallet	18	0.00	1064250.00	VND	Ghi có Ví điện tử SSW-H0018-C4A4AC — phiếu ST-WL-5B234DE2
38	17	2000	Hotel Payable	21	946000.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))
39	17	2040	Host Electronic Wallet	21	0.00	946000.00	VND	Ghi có Ví điện tử SSW-H0021-9F8E7A — phiếu ST-WL-3B7471DB
40	18	2000	Hotel Payable	22	388911.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0022-F3E300 (Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng))
41	18	2040	Host Electronic Wallet	22	0.00	388911.00	VND	Ghi có Ví điện tử SSW-H0022-F3E300 — phiếu ST-WL-0E0EC7CE
42	19	2000	Hotel Payable	25	199711.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0025-655BA9 (Thảo Vy Nguyễn (Saigon Skyline Serviced Residence))
43	19	2040	Host Electronic Wallet	25	0.00	199711.00	VND	Ghi có Ví điện tử SSW-H0025-655BA9 — phiếu ST-WL-4243C7A0
44	20	2000	Hotel Payable	28	142951.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))
93	44	4000	Commission Revenue	2	0.00	25000.00	VND	Doanh thu hoa hồng sàn đơn Offline BK-39
94	44	2020	Tax Payable	2	0.00	2000.00	VND	Thuế VAT trên phí hoa hồng đơn Offline BK-39
45	20	2040	Host Electronic Wallet	28	0.00	142951.00	VND	Ghi có Ví điện tử SSW-H0028-9897F6 — phiếu ST-WL-13C303F8
46	21	2000	Hotel Payable	34	241756.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0034-FFF560 (Thu Trang Vũ (Ha Long Emerald Bay Hotel))
47	21	2040	Host Electronic Wallet	34	0.00	241756.00	VND	Ghi có Ví điện tử SSW-H0034-FFF560 — phiếu ST-WL-8C4B94DC
48	22	2000	Hotel Payable	37	163973.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0037-B5C986 (Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro))
49	22	2040	Host Electronic Wallet	37	0.00	163973.00	VND	Ghi có Ví điện tử SSW-H0037-B5C986 — phiếu ST-WL-286BD3D8
50	23	2000	Hotel Payable	18	283800.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))
51	23	2040	Host Electronic Wallet	18	0.00	283800.00	VND	Ghi có Ví điện tử SSW-H0018-C4A4AC — phiếu ST-WL-3DDE2658
52	24	2000	Hotel Payable	21	252267.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))
53	24	2040	Host Electronic Wallet	21	0.00	252267.00	VND	Ghi có Ví điện tử SSW-H0021-9F8E7A — phiếu ST-WL-F0F88CC0
54	25	2000	Hotel Payable	31	346867.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))
55	25	2040	Host Electronic Wallet	31	0.00	346867.00	VND	Ghi có Ví điện tử SSW-H0031-CBDE76 — phiếu ST-WL-89A4E9A9
56	26	2000	Hotel Payable	17	136644.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0017-D51A40 (AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique))
57	26	2040	Host Electronic Wallet	17	0.00	136644.00	VND	Ghi có Ví điện tử SSW-H0017-D51A40 — phiếu ST-WL-24ADE056
58	27	2000	Hotel Payable	31	840888.89	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))
59	27	2040	Host Electronic Wallet	31	0.00	840888.89	VND	Ghi có Ví điện tử SSW-H0031-CBDE76 — phiếu ST-WL-AF2E7B4B
60	28	2000	Hotel Payable	2	175185.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))
61	28	2040	Host Electronic Wallet	2	0.00	175185.00	VND	Ghi có Ví điện tử SSW-H0002-43D57D — phiếu ST-WL-C60982F6
62	29	2000	Hotel Payable	22	583367.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0022-F3E300 (Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng))
63	29	2040	Host Electronic Wallet	22	0.00	583367.00	VND	Ghi có Ví điện tử SSW-H0022-F3E300 — phiếu ST-WL-F7620DE1
64	30	2000	Hotel Payable	25	299567.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0025-655BA9 (Thảo Vy Nguyễn (Saigon Skyline Serviced Residence))
65	30	2040	Host Electronic Wallet	25	0.00	299567.00	VND	Ghi có Ví điện tử SSW-H0025-655BA9 — phiếu ST-WL-C3178765
66	31	2000	Hotel Payable	28	214427.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0028-9897F6 (Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay))
67	31	2040	Host Electronic Wallet	28	0.00	214427.00	VND	Ghi có Ví điện tử SSW-H0028-9897F6 — phiếu ST-WL-C93264D8
68	32	2000	Hotel Payable	34	362633.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0034-FFF560 (Thu Trang Vũ (Ha Long Emerald Bay Hotel))
69	32	2040	Host Electronic Wallet	34	0.00	362633.00	VND	Ghi có Ví điện tử SSW-H0034-FFF560 — phiếu ST-WL-322EDAAD
70	33	2000	Hotel Payable	37	245960.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0037-B5C986 (Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro))
71	33	2040	Host Electronic Wallet	37	0.00	245960.00	VND	Ghi có Ví điện tử SSW-H0037-B5C986 — phiếu ST-WL-B41AB0E0
72	34	2000	Hotel Payable	18	425700.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0018-C4A4AC (HOAN NGUYEN (Hoan Luxury Hotel Hà Nội))
73	34	2040	Host Electronic Wallet	18	0.00	425700.00	VND	Ghi có Ví điện tử SSW-H0018-C4A4AC — phiếu ST-WL-EE036902
74	35	2000	Hotel Payable	21	378400.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))
75	35	2040	Host Electronic Wallet	21	0.00	378400.00	VND	Ghi có Ví điện tử SSW-H0021-9F8E7A — phiếu ST-WL-D8263D79
76	36	2000	Hotel Payable	31	520300.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0031-CBDE76 (Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc))
77	36	2040	Host Electronic Wallet	31	0.00	520300.00	VND	Ghi có Ví điện tử SSW-H0031-CBDE76 — phiếu ST-WL-7E411E33
78	37	2000	Hotel Payable	17	204967.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0017-D51A40 (AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique))
79	37	2040	Host Electronic Wallet	17	0.00	204967.00	VND	Ghi có Ví điện tử SSW-H0017-D51A40 — phiếu ST-WL-8DF21213
80	38	2000	Hotel Payable	21	249797.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0021-9F8E7A (KHANH NGUYEN VAN (Hà Thành Grand Hotel))
81	38	2040	Host Electronic Wallet	21	0.00	249797.00	VND	Ghi có Ví điện tử SSW-H0021-9F8E7A — phiếu ST-WL-67947549
82	39	2000	Hotel Payable	2	56192.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))
83	39	2040	Host Electronic Wallet	2	0.00	56192.00	VND	Ghi có Ví điện tử SSW-H0002-43D57D — phiếu ST-WL-A5C5FDBF
84	40	2000	Hotel Payable	2	945000.00	0.00	VND	Chuyển công nợ phải trả sang Ví điện tử SSW-H0002-43D57D (Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế))
85	40	2040	Host Electronic Wallet	2	0.00	945000.00	VND	Ghi có Ví điện tử SSW-H0002-43D57D — phiếu ST-WL-44BFFFD0
88	42	1010	Bank Account	2	550000.00	0.00	VND	Nhận tiền hoa hồng từ Host Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)
89	42	1100	Platform Receivable	2	0.00	550000.00	VND	Tất toán công nợ phải thu ST-2026-09-05
92	44	1100	Platform Receivable	2	27000.00	0.00	VND	Ghi nợ công nợ đơn Offline BK-39 (thu cuối tháng)
95	45	1100	Platform Receivable	2	61560.00	0.00	VND	Ghi nợ công nợ đơn Offline BK-42 (thu cuối tháng)
96	45	4000	Commission Revenue	2	0.00	57000.00	VND	Doanh thu hoa hồng sàn đơn Offline BK-42
97	45	2020	Tax Payable	2	0.00	4560.00	VND	Thuế VAT trên phí hoa hồng đơn Offline BK-42
98	46	2040	Host Electronic Wallet	2	88560.00	0.00	VND	Khấu trừ tự động công nợ cuối tháng từ Ví SSW-H0002-43D57D
99	46	1100	Platform Receivable	2	0.00	88560.00	VND	Tất toán công nợ phải thu cuối tháng ST-MTH-09C00F16
\.


--
-- Data for Name: finance_refunds; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.finance_refunds (id, refund_code, payment_id, payment_transaction_id, booking_id, host_id, amount, currency, refund_type, reason, status, idempotency_key, journal_entry_id, created_by, created_at, completed_at) FROM stdin;
\.


--
-- Data for Name: financial_ledger; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.financial_ledger (id, transaction_id, booking_id, host_id, user_id, transaction_type, direction, currency, amount, tax_amount, net_amount, status, reference_type, reference_id, description, created_at, updated_at) FROM stdin;
53	NOSHOW-PLT-19-1798627915775	BK-19	34	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	380880.00	0.00	380880.00	SETTLED	BOOKING	BK-19	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-19 · Host nhận 40% (241756đ)	2026-12-30 17:51:55.775197+07	2026-12-30 17:51:55.775198+07
55	NOSHOW-PLT-22-1798627915789	BK-22	37	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	258336.00	0.00	258336.00	SETTLED	BOOKING	BK-22	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-22 · Host nhận 40% (163973đ)	2026-12-30 17:51:55.789253+07	2026-12-30 17:51:55.789254+07
57	NOSHOW-PLT-28-1798627915803	BK-28	18	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	447120.00	0.00	447120.00	SETTLED	BOOKING	BK-28	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-28 · Host nhận 40% (283800đ)	2026-12-30 17:51:55.803594+07	2026-12-30 17:51:55.803597+07
5	TX-LEDGER-005	BK-2026-9410	18	105	BOOKING_PAYMENT	CREDIT	VND	4200000.00	0.00	4200000.00	SETTLED	BOOKING_ONLINE	BK-2026-9410	Thanh toán trực tuyến VNPay phòng 4,200,000 VND	2026-09-22 18:46:52.333526+07	2026-09-22 18:46:52.333526+07
6	TX-LEDGER-006	BK-2026-9410	18	105	COMMISSION	CREDIT	VND	420000.00	42000.00	462000.00	SETTLED	COMMISSION	BK-2026-9410	Thu phí hoa hồng 10% và thuế VAT sàn 10%	2026-09-22 18:46:52.333726+07	2026-09-22 18:46:52.333726+07
7	TX-LEDGER-007	BK-2026-9301	20	106	BOOKING_PAYMENT	CREDIT	VND	8000000.00	0.00	8000000.00	SETTLED	BOOKING_ONLINE	BK-2026-9301	Thanh toán MoMo phòng VIP Resort	2026-09-21 18:46:52.333914+07	2026-09-21 18:46:52.333914+07
8	TX-LEDGER-008	BK-2026-9301	20	106	COMMISSION	CREDIT	VND	800000.00	80000.00	880000.00	SETTLED	COMMISSION	BK-2026-9301	Phí dịch vụ nền tảng 10%	2026-09-21 18:46:52.334087+07	2026-09-21 18:46:52.334087+07
59	NOSHOW-PLT-31-1798627915816	BK-31	21	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	397440.00	0.00	397440.00	SETTLED	BOOKING	BK-31	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-31 · Host nhận 40% (252267đ)	2026-12-30 17:51:55.816511+07	2026-12-30 17:51:55.816513+07
61	NOSHOW-PLT-16-1798627915830	BK-16	31	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	546480.00	0.00	546480.00	SETTLED	BOOKING	BK-16	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-16 · Host nhận 40% (346867đ)	2026-12-30 17:51:55.830028+07	2026-12-30 17:51:55.830031+07
63	NOSHOW-PLT-25-1798627915843	BK-25	17	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	215280.00	0.00	215280.00	SETTLED	BOOKING	BK-25	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-25 · Host nhận 40% (136644đ)	2026-12-30 17:51:55.843223+07	2026-12-30 17:51:55.843224+07
12	TXN-SEED-8-6	6	22	ngoc_hoang	BOOKING_PAYMENT	IN	VND	5550000.00	555000.00	4995000.00	COMPLETED	BOOKING	6	Thanh toán đặt phòng #6 (Deluxe Ocean View King) - Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:43:15.974872+07	2026-11-24 13:43:15.974872+07
13	TXN-SEED-8-7	7	22	tuan_vo	BOOKING_PAYMENT	IN	VND	3700000.00	370000.00	3330000.00	COMPLETED	BOOKING	7	Thanh toán đặt phòng #7 (Deluxe Ocean View King) - Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:43:16.086434+07	2026-11-24 13:43:16.086434+07
14	TXN-SEED-9-9	9	25	ngoc_hoang	BOOKING_PAYMENT	IN	VND	2850000.00	285000.00	2565000.00	COMPLETED	BOOKING	9	Thanh toán đặt phòng #9 (Urban Studio City View) - Saigon Skyline Serviced Residence	2026-11-24 13:43:17.175863+07	2026-11-24 13:43:17.175863+07
15	TXN-SEED-9-10	10	25	duc_bui	BOOKING_PAYMENT	IN	VND	1900000.00	190000.00	1710000.00	COMPLETED	BOOKING	10	Thanh toán đặt phòng #10 (Urban Studio City View) - Saigon Skyline Serviced Residence	2026-11-24 13:43:17.270894+07	2026-11-24 13:43:17.270894+07
16	TXN-SEED-10-12	12	28	duc_bui	BOOKING_PAYMENT	IN	VND	2040000.00	204000.00	1836000.00	COMPLETED	BOOKING	12	Thanh toán đặt phòng #12 (Cozy Pine Attic Room) - Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:18.346182+07	2026-11-24 13:43:18.346182+07
17	TXN-SEED-10-13	13	28	linh_pham	BOOKING_PAYMENT	IN	VND	1360000.00	136000.00	1224000.00	COMPLETED	BOOKING	13	Thanh toán đặt phòng #13 (Cozy Pine Attic Room) - Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:18.460641+07	2026-11-24 13:43:18.460641+07
18	TXN-SEED-11-15	15	31	linh_pham	BOOKING_PAYMENT	IN	VND	4950000.00	495000.00	4455000.00	COMPLETED	BOOKING	15	Thanh toán đặt phòng #15 (Tropical Garden Bungalow) - Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:19.539715+07	2026-11-24 13:43:19.539715+07
19	TXN-SEED-11-16	16	31	minh_nguyen	BOOKING_PAYMENT	IN	VND	3300000.00	330000.00	2970000.00	COMPLETED	BOOKING	16	Thanh toán đặt phòng #16 (Tropical Garden Bungalow) - Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:19.630713+07	2026-11-24 13:43:19.630713+07
20	TXN-SEED-12-18	18	34	duc_bui	BOOKING_PAYMENT	IN	VND	3450000.00	345000.00	3105000.00	COMPLETED	BOOKING	18	Thanh toán đặt phòng #18 (Superior Bay Twin) - Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.57332+07	2026-11-24 13:43:20.57332+07
21	TXN-SEED-12-19	19	34	tuan_vo	BOOKING_PAYMENT	IN	VND	2300000.00	230000.00	2070000.00	COMPLETED	BOOKING	19	Thanh toán đặt phòng #19 (Superior Bay Twin) - Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.669394+07	2026-11-24 13:43:20.669394+07
22	TXN-SEED-13-21	21	37	linh_pham	BOOKING_PAYMENT	IN	VND	2340000.00	234000.00	2106000.00	COMPLETED	BOOKING	21	Thanh toán đặt phòng #21 (Mediterranean Sea Breeze) - Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.612218+07	2026-11-24 13:43:21.612218+07
23	TXN-SEED-13-22	22	37	mai_do	BOOKING_PAYMENT	IN	VND	1560000.00	156000.00	1404000.00	COMPLETED	BOOKING	22	Thanh toán đặt phòng #22 (Mediterranean Sea Breeze) - Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.713193+07	2026-11-24 13:43:21.713193+07
24	TXN-SEED-3-24	24	17	linh_pham	BOOKING_PAYMENT	IN	VND	1950000.00	195000.00	1755000.00	COMPLETED	BOOKING	24	Thanh toán đặt phòng #24 (Standard City Double) - Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:22.548368+07	2026-11-24 13:43:22.548368+07
25	TXN-SEED-3-25	25	17	mai_do	BOOKING_PAYMENT	IN	VND	1300000.00	130000.00	1170000.00	COMPLETED	BOOKING	25	Thanh toán đặt phòng #25 (Standard City Double) - Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:22.642131+07	2026-11-24 13:43:22.642131+07
26	TXN-SEED-4-27	27	18	minh_nguyen	BOOKING_PAYMENT	IN	VND	4050000.00	405000.00	3645000.00	COMPLETED	BOOKING	27	Thanh toán đặt phòng #27 (Luxury King Suite) - Hoan Luxury Hotel Hà Nội	2026-11-24 13:43:23.193776+07	2026-11-24 13:43:23.193776+07
27	TXN-SEED-4-28	28	18	ngoc_hoang	BOOKING_PAYMENT	IN	VND	2700000.00	270000.00	2430000.00	COMPLETED	BOOKING	28	Thanh toán đặt phòng #28 (Luxury King Suite) - Hoan Luxury Hotel Hà Nội	2026-11-24 13:43:23.284237+07	2026-11-24 13:43:23.284237+07
28	TXN-SEED-7-30	30	21	duc_bui	BOOKING_PAYMENT	IN	VND	3600000.00	360000.00	3240000.00	COMPLETED	BOOKING	30	Thanh toán đặt phòng #30 (Old Quarter Classic) - Hà Thành Grand Hotel	2026-11-24 13:43:23.993147+07	2026-11-24 13:43:23.993147+07
29	TXN-SEED-7-31	31	21	linh_pham	BOOKING_PAYMENT	IN	VND	2400000.00	240000.00	2160000.00	COMPLETED	BOOKING	31	Thanh toán đặt phòng #31 (Old Quarter Classic) - Hà Thành Grand Hotel	2026-11-24 13:43:24.079588+07	2026-11-24 13:43:24.079588+07
4	TX-LEDGER-004	BK-2026-9520	20	104	HOST_PAYABLE	DEBIT	VND	250000.00	25000.00	275000.00	SETTLED	BOOKING_CASH	BK-2026-9520	Khách trả tiền mặt 2,500,000 VND - Chờ Host thanh toán VietQR	2026-09-26 15:46:52.333344+07	2026-12-19 12:23:59.201132+07
30	TX-RCV-B098A6AA	BK-2026-9520	20	\N	HOST_SETTLEMENT	CREDIT	VND	275000.00	0.00	275000.00	SETTLED	RECEIVABLE_CONFIRM	ST-RCV-45D15E92	Admin xác nhận đã thu công nợ tiền mặt đơn BK-2026-9520	2026-12-19 12:23:59.201132+07	2026-12-19 12:23:59.201132+07
66	NOSHOW-PLT-41-1798627915868	BK-41	2	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	276000.00	0.00	276000.00	SETTLED	BOOKING	BK-41	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-41 · Host nhận 40% (175185đ)	2026-12-30 17:51:55.868427+07	2026-12-30 17:51:55.868428+07
9	TX-LEDGER-009	BK-2026-9205	2	107	BOOKING_PAYMENT	CREDIT	VND	12000000.00	0.00	12000000.00	SETTLED	BOOKING_ONLINE	BK-2026-9205	Thanh toán trực tuyến thẻ Visa/Mastercard Stripe	2026-09-20 18:46:52.334249+07	2026-09-20 18:46:52.334249+07
10	TX-LEDGER-010	BK-2026-9205	2	107	COMMISSION	CREDIT	VND	1200000.00	120000.00	132000.00	SETTLED	COMMISSION	BK-2026-9205	Phí hoa hồng nền tảng	2026-09-20 18:46:52.334409+07	2026-09-20 18:46:52.334409+07
47	NOSHOW-PLT-7-1798627915729	BK-7	22	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	612720.00	0.00	612720.00	SETTLED	BOOKING	BK-7	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-7 · Host nhận 40% (388911đ)	2026-12-30 17:51:55.730422+07	2026-12-30 17:51:55.730424+07
49	NOSHOW-PLT-10-1798627915745	BK-10	25	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	314640.00	0.00	314640.00	SETTLED	BOOKING	BK-10	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-10 · Host nhận 40% (199711đ)	2026-12-30 17:51:55.745834+07	2026-12-30 17:51:55.745835+07
51	NOSHOW-PLT-13-1798627915759	BK-13	28	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	225216.00	0.00	225216.00	SETTLED	BOOKING	BK-13	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-13 · Host nhận 40% (142951đ)	2026-12-30 17:51:55.75957+07	2026-12-30 17:51:55.759571+07
68	NOSHOW-PLT-8-1798627915881	BK-8	22	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	919080.00	0.00	919080.00	SETTLED	BOOKING	BK-8	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-8 · Host nhận 40% (583367đ)	2026-12-30 17:51:55.881576+07	2026-12-30 17:51:55.881577+07
70	NOSHOW-PLT-11-1798627915901	BK-11	25	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	471960.00	0.00	471960.00	SETTLED	BOOKING	BK-11	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-11 · Host nhận 40% (299567đ)	2026-12-30 17:51:55.901893+07	2026-12-30 17:51:55.901895+07
72	NOSHOW-PLT-14-1798627915912	BK-14	28	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	337824.00	0.00	337824.00	SETTLED	BOOKING	BK-14	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-14 · Host nhận 40% (214427đ)	2026-12-30 17:51:55.91284+07	2026-12-30 17:51:55.912841+07
11	TX-LEDGER-011	\N	2	\N	HOST_SETTLEMENT	CREDIT	VND	6000000.00	0.00	6000000.00	SETTLED	SETTLEMENT	ST-2026-09-01	Host Nguyễn Văn A nộp hoa hồng tiền mặt qua VietQR	2026-09-19 18:46:52.334635+07	2026-09-19 18:46:52.334635+07
2	TX-LEDGER-002	BK-2026-9784	2	102	HOST_PAYABLE	DEBIT	VND	180000.00	18000.00	198000.00	SETTLED	BOOKING_CASH	BK-2026-9784	Khách trả tiền mặt 1,800,000 VND - Ghi nhận công nợ hoa hồng 10% + VAT 10% Host nộp Sàn	2026-09-24 18:46:52.332923+07	2026-12-19 12:24:00.30411+07
32	TX-RCV-49501A30	BK-2026-9784	2	\N	HOST_SETTLEMENT	CREDIT	VND	198000.00	0.00	198000.00	SETTLED	RECEIVABLE_CONFIRM	ST-RCV-1DE3CF2A	Admin xác nhận đã thu công nợ tiền mặt đơn BK-2026-9784	2026-12-19 12:24:00.30411+07	2026-12-19 12:24:00.30411+07
1	TX-LEDGER-001	BK-2026-9812	2	101	HOST_PAYABLE	DEBIT	VND	320000.00	32000.00	352000.00	SETTLED	BOOKING_CASH	BK-2026-9812	Khách trả tiền mặt 3,200,000 VND - Ghi nhận công nợ hoa hồng 10% + VAT 10% Host nộp Sàn	2026-09-25 18:46:52.331447+07	2026-12-19 12:24:00.893847+07
33	TX-RCV-10E79593	BK-2026-9812	2	\N	HOST_SETTLEMENT	CREDIT	VND	352000.00	0.00	352000.00	SETTLED	RECEIVABLE_CONFIRM	ST-RCV-E6775D21	Admin xác nhận đã thu công nợ tiền mặt đơn BK-2026-9812	2026-12-19 12:24:00.893847+07	2026-12-19 12:24:00.893847+07
3	TX-LEDGER-003	BK-2026-9650	28	103	HOST_PAYABLE	DEBIT	VND	440000.00	44000.00	484000.00	SETTLED	BOOKING_CASH	BK-2026-9650	Khách trả tiền mặt 5,500,000 VND - Công nợ quá hạn 4 ngày chưa đối soát VietQR	2026-09-17 18:46:52.333148+07	2026-12-19 12:23:59.819066+07
31	TX-RCV-6EC02796	BK-2026-9650	28	\N	HOST_SETTLEMENT	CREDIT	VND	484000.00	0.00	484000.00	SETTLED	RECEIVABLE_CONFIRM	ST-RCV-DDA53F0C	Admin xác nhận đã thu công nợ tiền mặt đơn BK-2026-9650	2026-12-19 12:23:59.819066+07	2026-12-19 12:23:59.819066+07
34	TX-MTH-624261E5	\N	2	\N	HOST_SETTLEMENT	CREDIT	VND	325000.00	0.00	325000.00	SETTLED	MONTHLY_WALLET_DEBIT	ST-MTH-EAEB33EB	Sàn tự động thu 325000.00 VND phí hoa hồng & VAT cuối tháng từ Ví SSW-H0002-43D57D	2026-12-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07
35	TX-MTH-A479A46D	\N	28	\N	HOST_SETTLEMENT	CREDIT	VND	508000.00	0.00	508000.00	SETTLED	MONTHLY_WALLET_DEBIT	ST-MTH-6FEF227B	Sàn tự động thu 508000.00 VND phí hoa hồng & VAT cuối tháng từ Ví SSW-H0028-9897F6	2026-12-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07
36	TX-MTH-43C7D8C3	\N	18	\N	HOST_SETTLEMENT	CREDIT	VND	1580000.00	0.00	1580000.00	SETTLED	MONTHLY_WALLET_DEBIT	ST-MTH-7C6BBD08	Sàn tự động thu 1580000.00 VND phí hoa hồng & VAT cuối tháng từ Ví SSW-H0018-C4A4AC	2026-12-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07
37	TX-APR-B3AC7976	\N	22	\N	WALLET_CREDIT	CREDIT	VND	1458416.67	0.00	1458416.67	SETTLED	SETTLEMENT	ST-WL-8218E3FF	Sàn chi trả +1458416.67 VND vào Ví điện tử SSW-H0022-F3E300 (Host #22)	2026-12-30 17:51:55.583425+07	2026-12-30 17:51:55.583425+07
38	TX-APR-A5230440	\N	25	\N	WALLET_CREDIT	CREDIT	VND	748916.67	0.00	748916.67	SETTLED	SETTLEMENT	ST-WL-94B15832	Sàn chi trả +748916.67 VND vào Ví điện tử SSW-H0025-655BA9 (Host #25)	2026-12-30 17:51:55.611537+07	2026-12-30 17:51:55.611537+07
39	TX-APR-2710C0AA	\N	28	\N	WALLET_CREDIT	CREDIT	VND	536066.67	0.00	536066.67	SETTLED	SETTLEMENT	ST-WL-41067CA8	Sàn chi trả +536066.67 VND vào Ví điện tử SSW-H0028-9897F6 (Host #28)	2026-12-30 17:51:55.628296+07	2026-12-30 17:51:55.628296+07
40	TX-APR-C05952BE	\N	31	\N	WALLET_CREDIT	CREDIT	VND	1300750.00	0.00	1300750.00	SETTLED	SETTLEMENT	ST-WL-706CAF18	Sàn chi trả +1300750.00 VND vào Ví điện tử SSW-H0031-CBDE76 (Host #31)	2026-12-30 17:51:55.642965+07	2026-12-30 17:51:55.642965+07
41	TX-APR-4286895C	\N	34	\N	WALLET_CREDIT	CREDIT	VND	906583.33	0.00	906583.33	SETTLED	SETTLEMENT	ST-WL-8E1E6210	Sàn chi trả +906583.33 VND vào Ví điện tử SSW-H0034-FFF560 (Host #34)	2026-12-30 17:51:55.657823+07	2026-12-30 17:51:55.657823+07
42	TX-APR-A866A8F4	\N	37	\N	WALLET_CREDIT	CREDIT	VND	614900.00	0.00	614900.00	SETTLED	SETTLEMENT	ST-WL-0B00D467	Sàn chi trả +614900.00 VND vào Ví điện tử SSW-H0037-B5C986 (Host #37)	2026-12-30 17:51:55.671701+07	2026-12-30 17:51:55.671701+07
43	TX-APR-7B4D8B97	\N	17	\N	WALLET_CREDIT	CREDIT	VND	512416.67	0.00	512416.67	SETTLED	SETTLEMENT	ST-WL-C6485793	Sàn chi trả +512416.67 VND vào Ví điện tử SSW-H0017-D51A40 (Host #17)	2026-12-30 17:51:55.684437+07	2026-12-30 17:51:55.684437+07
44	TX-APR-6DDE8E33	\N	18	\N	WALLET_CREDIT	CREDIT	VND	1064250.00	0.00	1064250.00	SETTLED	SETTLEMENT	ST-WL-5B234DE2	Sàn chi trả +1064250.00 VND vào Ví điện tử SSW-H0018-C4A4AC (Host #18)	2026-12-30 17:51:55.699479+07	2026-12-30 17:51:55.699479+07
45	TX-APR-1735BA8C	\N	21	\N	WALLET_CREDIT	CREDIT	VND	946000.00	0.00	946000.00	SETTLED	SETTLEMENT	ST-WL-3B7471DB	Sàn chi trả +946000.00 VND vào Ví điện tử SSW-H0021-9F8E7A (Host #21)	2026-12-30 17:51:55.718377+07	2026-12-30 17:51:55.718377+07
46	TX-APR-5EAF223C	\N	22	\N	WALLET_CREDIT	CREDIT	VND	388911.00	0.00	388911.00	SETTLED	SETTLEMENT	ST-WL-0E0EC7CE	Sàn chi trả +388911.00 VND vào Ví điện tử SSW-H0022-F3E300 (Host #22)	2026-12-30 17:51:55.735924+07	2026-12-30 17:51:55.735924+07
48	TX-APR-385F1737	\N	25	\N	WALLET_CREDIT	CREDIT	VND	199711.00	0.00	199711.00	SETTLED	SETTLEMENT	ST-WL-4243C7A0	Sàn chi trả +199711.00 VND vào Ví điện tử SSW-H0025-655BA9 (Host #25)	2026-12-30 17:51:55.750666+07	2026-12-30 17:51:55.750666+07
50	TX-APR-8843A4CC	\N	28	\N	WALLET_CREDIT	CREDIT	VND	142951.00	0.00	142951.00	SETTLED	SETTLEMENT	ST-WL-13C303F8	Sàn chi trả +142951.00 VND vào Ví điện tử SSW-H0028-9897F6 (Host #28)	2026-12-30 17:51:55.76423+07	2026-12-30 17:51:55.76423+07
52	TX-APR-78DE9256	\N	34	\N	WALLET_CREDIT	CREDIT	VND	241756.00	0.00	241756.00	SETTLED	SETTLEMENT	ST-WL-8C4B94DC	Sàn chi trả +241756.00 VND vào Ví điện tử SSW-H0034-FFF560 (Host #34)	2026-12-30 17:51:55.779439+07	2026-12-30 17:51:55.779439+07
54	TX-APR-B0A4873F	\N	37	\N	WALLET_CREDIT	CREDIT	VND	163973.00	0.00	163973.00	SETTLED	SETTLEMENT	ST-WL-286BD3D8	Sàn chi trả +163973.00 VND vào Ví điện tử SSW-H0037-B5C986 (Host #37)	2026-12-30 17:51:55.793612+07	2026-12-30 17:51:55.793612+07
56	TX-APR-BBB5C071	\N	18	\N	WALLET_CREDIT	CREDIT	VND	283800.00	0.00	283800.00	SETTLED	SETTLEMENT	ST-WL-3DDE2658	Sàn chi trả +283800.00 VND vào Ví điện tử SSW-H0018-C4A4AC (Host #18)	2026-12-30 17:51:55.808036+07	2026-12-30 17:51:55.808036+07
58	TX-APR-A0E1933A	\N	21	\N	WALLET_CREDIT	CREDIT	VND	252267.00	0.00	252267.00	SETTLED	SETTLEMENT	ST-WL-F0F88CC0	Sàn chi trả +252267.00 VND vào Ví điện tử SSW-H0021-9F8E7A (Host #21)	2026-12-30 17:51:55.821452+07	2026-12-30 17:51:55.821452+07
60	TX-APR-BE99BAB7	\N	31	\N	WALLET_CREDIT	CREDIT	VND	346867.00	0.00	346867.00	SETTLED	SETTLEMENT	ST-WL-89A4E9A9	Sàn chi trả +346867.00 VND vào Ví điện tử SSW-H0031-CBDE76 (Host #31)	2026-12-30 17:51:55.834701+07	2026-12-30 17:51:55.834701+07
62	TX-APR-3CE13E96	\N	17	\N	WALLET_CREDIT	CREDIT	VND	136644.00	0.00	136644.00	SETTLED	SETTLEMENT	ST-WL-24ADE056	Sàn chi trả +136644.00 VND vào Ví điện tử SSW-H0017-D51A40 (Host #17)	2026-12-30 17:51:55.847503+07	2026-12-30 17:51:55.847503+07
64	TX-APR-9BC70E9B	\N	31	\N	WALLET_CREDIT	CREDIT	VND	840888.89	0.00	840888.89	SETTLED	SETTLEMENT	ST-WL-AF2E7B4B	Sàn chi trả +840888.89 VND vào Ví điện tử SSW-H0031-CBDE76 (Host #31)	2026-12-30 17:51:55.860356+07	2026-12-30 17:51:55.860356+07
65	TX-APR-02D9070B	\N	2	\N	WALLET_CREDIT	CREDIT	VND	175185.00	0.00	175185.00	SETTLED	SETTLEMENT	ST-WL-C60982F6	Sàn chi trả +175185.00 VND vào Ví điện tử SSW-H0002-43D57D (Host #2)	2026-12-30 17:51:55.873011+07	2026-12-30 17:51:55.873011+07
67	TX-APR-78DCDA14	\N	22	\N	WALLET_CREDIT	CREDIT	VND	583367.00	0.00	583367.00	SETTLED	SETTLEMENT	ST-WL-F7620DE1	Sàn chi trả +583367.00 VND vào Ví điện tử SSW-H0022-F3E300 (Host #22)	2026-12-30 17:51:55.886018+07	2026-12-30 17:51:55.886018+07
69	TX-APR-A29BB62D	\N	25	\N	WALLET_CREDIT	CREDIT	VND	299567.00	0.00	299567.00	SETTLED	SETTLEMENT	ST-WL-C3178765	Sàn chi trả +299567.00 VND vào Ví điện tử SSW-H0025-655BA9 (Host #25)	2026-12-30 17:51:55.905971+07	2026-12-30 17:51:55.905971+07
71	TX-APR-24E84378	\N	28	\N	WALLET_CREDIT	CREDIT	VND	214427.00	0.00	214427.00	SETTLED	SETTLEMENT	ST-WL-C93264D8	Sàn chi trả +214427.00 VND vào Ví điện tử SSW-H0028-9897F6 (Host #28)	2026-12-30 17:51:55.917102+07	2026-12-30 17:51:55.917102+07
73	TX-APR-1A55A990	\N	34	\N	WALLET_CREDIT	CREDIT	VND	362633.00	0.00	362633.00	SETTLED	SETTLEMENT	ST-WL-322EDAAD	Sàn chi trả +362633.00 VND vào Ví điện tử SSW-H0034-FFF560 (Host #34)	2026-12-30 17:51:55.930662+07	2026-12-30 17:51:55.930662+07
75	TX-APR-BEDAE7A0	\N	37	\N	WALLET_CREDIT	CREDIT	VND	245960.00	0.00	245960.00	SETTLED	SETTLEMENT	ST-WL-B41AB0E0	Sàn chi trả +245960.00 VND vào Ví điện tử SSW-H0037-B5C986 (Host #37)	2026-12-30 17:51:55.943291+07	2026-12-30 17:51:55.943291+07
77	TX-APR-650089FD	\N	18	\N	WALLET_CREDIT	CREDIT	VND	425700.00	0.00	425700.00	SETTLED	SETTLEMENT	ST-WL-EE036902	Sàn chi trả +425700.00 VND vào Ví điện tử SSW-H0018-C4A4AC (Host #18)	2026-12-30 17:51:55.962319+07	2026-12-30 17:51:55.962319+07
79	TX-APR-BE930DAB	\N	21	\N	WALLET_CREDIT	CREDIT	VND	378400.00	0.00	378400.00	SETTLED	SETTLEMENT	ST-WL-D8263D79	Sàn chi trả +378400.00 VND vào Ví điện tử SSW-H0021-9F8E7A (Host #21)	2026-12-30 17:51:55.974635+07	2026-12-30 17:51:55.974635+07
81	TX-APR-AA96D04D	\N	31	\N	WALLET_CREDIT	CREDIT	VND	520300.00	0.00	520300.00	SETTLED	SETTLEMENT	ST-WL-7E411E33	Sàn chi trả +520300.00 VND vào Ví điện tử SSW-H0031-CBDE76 (Host #31)	2026-12-30 17:51:55.987248+07	2026-12-30 17:51:55.987248+07
83	TX-APR-3D99A384	\N	17	\N	WALLET_CREDIT	CREDIT	VND	204967.00	0.00	204967.00	SETTLED	SETTLEMENT	ST-WL-8DF21213	Sàn chi trả +204967.00 VND vào Ví điện tử SSW-H0017-D51A40 (Host #17)	2026-12-30 17:51:55.998896+07	2026-12-30 17:51:55.998896+07
85	TX-APR-B5D7CEE0	\N	21	\N	WALLET_CREDIT	CREDIT	VND	249797.00	0.00	249797.00	SETTLED	SETTLEMENT	ST-WL-67947549	Sàn chi trả +249797.00 VND vào Ví điện tử SSW-H0021-9F8E7A (Host #21)	2026-12-30 17:51:56.011939+07	2026-12-30 17:51:56.011939+07
87	TX-APR-116DA259	\N	2	\N	WALLET_CREDIT	CREDIT	VND	56192.00	0.00	56192.00	SETTLED	SETTLEMENT	ST-WL-A5C5FDBF	Sàn chi trả +56192.00 VND vào Ví điện tử SSW-H0002-43D57D (Host #2)	2026-12-30 17:51:56.023307+07	2026-12-30 17:51:56.023307+07
89	TX-APR-A4AF32B7	\N	2	\N	WALLET_CREDIT	CREDIT	VND	945000.00	0.00	945000.00	SETTLED	SETTLEMENT	ST-WL-44BFFFD0	Sàn chi trả +945000.00 VND vào Ví điện tử SSW-H0002-43D57D (Host #2)	2026-12-31 16:50:19.872215+07	2026-12-31 16:50:19.872215+07
74	NOSHOW-PLT-20-1798627915926	BK-20	34	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	571320.00	0.00	571320.00	SETTLED	BOOKING	BK-20	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-20 · Host nhận 40% (362633đ)	2026-12-30 17:51:55.926252+07	2026-12-30 17:51:55.926254+07
76	NOSHOW-PLT-23-1798627915938	BK-23	37	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	387504.00	0.00	387504.00	SETTLED	BOOKING	BK-23	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-23 · Host nhận 40% (245960đ)	2026-12-30 17:51:55.938956+07	2026-12-30 17:51:55.938957+07
78	NOSHOW-PLT-29-1798627915954	BK-29	18	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	670680.00	0.00	670680.00	SETTLED	BOOKING	BK-29	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-29 · Host nhận 40% (425700đ)	2026-12-30 17:51:55.95417+07	2026-12-30 17:51:55.954171+07
80	NOSHOW-PLT-32-1798627915970	BK-32	21	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	596160.00	0.00	596160.00	SETTLED	BOOKING	BK-32	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-32 · Host nhận 40% (378400đ)	2026-12-30 17:51:55.970588+07	2026-12-30 17:51:55.970589+07
82	NOSHOW-PLT-17-1798627915983	BK-17	31	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	819720.00	0.00	819720.00	SETTLED	BOOKING	BK-17	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-17 · Host nhận 40% (520300đ)	2026-12-30 17:51:55.983311+07	2026-12-30 17:51:55.983312+07
84	NOSHOW-PLT-26-1798627915994	BK-26	17	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	322920.00	0.00	322920.00	SETTLED	BOOKING	BK-26	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-26 · Host nhận 40% (204967đ)	2026-12-30 17:51:55.994538+07	2026-12-30 17:51:55.99454+07
86	NOSHOW-PLT-43-1798627916007	BK-43	21	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	393548.00	0.00	393548.00	SETTLED	BOOKING	BK-43	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-43 · Host nhận 40% (249797đ)	2026-12-30 17:51:56.007848+07	2026-12-30 17:51:56.007849+07
88	NOSHOW-PLT-44-1798627916019	BK-44	2	\N	NOSHOW_PLATFORM_SHARE	CREDIT	VND	88530.00	0.00	88530.00	SETTLED	BOOKING	BK-44	Auto-Job phần Sàn giữ lại (60% sau VAT & HH) đơn No-Show/Hủy BK-44 · Host nhận 40% (56192đ)	2026-12-30 17:51:56.019425+07	2026-12-30 17:51:56.019427+07
90	TX-APR-9BB44AD3	\N	20	\N	HOST_SETTLEMENT	CREDIT	VND	275000.00	0.00	275000.00	SETTLED	SETTLEMENT	ST-2026-09-06	Admin duyệt tất toán thu hoa hồng 275000.00 VND từ Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	2027-01-02 09:53:52.344809+07	2027-01-02 09:53:52.344809+07
91	TX-APR-8AF8F42D	\N	2	\N	HOST_SETTLEMENT	CREDIT	VND	550000.00	0.00	550000.00	SETTLED	SETTLEMENT	ST-2026-09-05	Admin duyệt tất toán thu hoa hồng 550000.00 VND từ Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2027-01-02 09:53:53.133208+07	2027-01-02 09:53:53.133208+07
92	TX-APR-6ED679FD	\N	28	\N	HOST_SETTLEMENT	CREDIT	VND	484000.00	0.00	484000.00	SETTLED	SETTLEMENT	ST-2026-09-04	Admin duyệt tất toán thu hoa hồng 484000.00 VND từ Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	2027-01-02 09:53:54.141871+07	2027-01-02 09:53:54.141871+07
93	TX-DEBT-B41B0AB1	BK-39	2	\N	HOST_PAYABLE	DEBIT	VND	25000.00	2000.00	27000.00	SETTLED	OFFLINE_CHECKOUT	BK-39	Ghi nợ hoa hồng (5.00%) & VAT (8.00%) đơn Offline BK-39 · Phòng #1001 — Sàn thu vào cuối tháng	2027-01-02 12:29:07.789137+07	2027-01-02 12:32:00.669948+07
94	TX-DEBT-304EB41D	BK-42	2	\N	HOST_PAYABLE	DEBIT	VND	57000.00	4560.00	61560.00	SETTLED	OFFLINE_CHECKOUT	BK-42	Ghi nợ hoa hồng (5.00%) & VAT (8.00%) đơn Offline BK-42 · Phòng #2001 — Sàn thu vào cuối tháng	2027-01-02 12:29:47.729182+07	2027-01-02 12:32:00.669948+07
95	TX-MTH-CAAA4624	\N	2	\N	HOST_SETTLEMENT	CREDIT	VND	88560.00	0.00	88560.00	SETTLED	MONTHLY_WALLET_DEBIT	ST-MTH-09C00F16	Sàn tự động thu 88560.00 VND phí hoa hồng & VAT cuối tháng từ Ví SSW-H0002-43D57D	2027-01-02 12:32:00.669948+07	2027-01-02 12:32:00.669948+07
\.


--
-- Data for Name: host_account_balances; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.host_account_balances (id, host_id, host_name, opening_balance, total_gmv, commission_due, tax_due, payment_received, refund_adjustment, net_balance, currency, updated_at, bank_name, bank_account, bank_owner, available_payout_balance, wallet_code, debt_warning_sent_at, debt_lock_deadline, debt_lock_status) FROM stdin;
5	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	0.00	64140000.00	6332000.00	631560.00	7513560.00	0.00	0.00	VND	2027-01-02 12:32:00.669948+07	Vietcombank (VCB)	102938476	NGUYEN QUOC HUAN	50387817.00	SSW-H0002-43D57D	\N	\N	CLEAR
1	20	Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	0.00	45000000.00	4500000.00	450000.00	5500000.00	0.00	0.00	VND	2027-01-02 09:53:52.344809+07	Vietcombank (VCB)	1029384720	host_nu (Khách Sạn Biển Xanh)	35100000.00	SSW-H0020-5CCA90	\N	\N	CLEAR
2	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	0.00	28000000.00	2800000.00	280000.00	3080000.00	0.00	0.00	VND	2026-12-30 17:51:55.962319+07	Vietcombank (VCB)	1029384718	hoanksn (Dalat Pine Forest Villa)	23613750.00	SSW-H0018-C4A4AC	\N	\N	CLEAR
29	37	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	0.00	6240000.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384737	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	1024833.00	SSW-H0037-B5C986	\N	\N	CLEAR
16	19	Long NGUYEN VAN K (Khách Sạn 10J Heritage)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	1029384719	Long NGUYEN VAN K (Khách Sạn 10J Heritage)	0.00	SSW-H0019-A23C1A	\N	\N	CLEAR
28	17	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	0.00	5200000.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384717	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	854027.67	SSW-H0017-D51A40	\N	\N	CLEAR
23	21	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	0.00	11976500.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384721	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	1826464.00	SSW-H0021-9F8E7A	\N	\N	CLEAR
17	101	Minh Hoàng (Sapa Cloud Horizon Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847101	Minh Hoàng (Sapa Cloud Horizon Resort)	0.00	SSW-H0101-F34E5D	\N	\N	CLEAR
24	102	Thảo Lò Thị (Bản Cát Cát Timber Homestay)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847102	Thảo Lò Thị (Bản Cát Cát Timber Homestay)	0.00	SSW-H0102-57B0D6	\N	\N	CLEAR
39	103	Đức Phạm (Tràng An Lotus Retreat & Spa)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847103	Đức Phạm (Tràng An Lotus Retreat & Spa)	0.00	SSW-H0103-E9DB6F	\N	\N	CLEAR
33	104	Lan Vũ Thị (Tam Cốc Valley Eco Lodge)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847104	Lan Vũ Thị (Tam Cốc Valley Eco Lodge)	0.00	SSW-H0104-CCBD90	\N	\N	CLEAR
13	105	Hải Nguyễn (Lan Hạ Bay Grand Hotel)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847105	Hải Nguyễn (Lan Hạ Bay Grand Hotel)	0.00	SSW-H0105-7876D3	\N	\N	CLEAR
4	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	0.00	34000000.00	2720000.00	272000.00	3476000.00	0.00	0.00	VND	2027-01-02 09:53:54.141871+07	Vietcombank (VCB)	102938477	HOANG BAO LE	29393444.67	SSW-H0028-9897F6	\N	\N	CLEAR
32	106	Cường Đỗ (Cát Bà Cliffside Residence)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847106	Cường Đỗ (Cát Bà Cliffside Residence)	0.00	SSW-H0106-E4957E	\N	\N	CLEAR
15	107	Hương Lê Thu (Mộc Châu Tea Hill Boutique Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847107	Hương Lê Thu (Mộc Châu Tea Hill Boutique Resort)	0.00	SSW-H0107-EB035D	\N	\N	CLEAR
27	108	Kiên Nông (Bản Giốc Waterfall Heritage Lodge)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847108	Kiên Nông (Bản Giốc Waterfall Heritage Lodge)	0.00	SSW-H0108-15E41F	\N	\N	CLEAR
30	22	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	0.00	14800000.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384722	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	2430694.67	SSW-H0022-F3E300	\N	\N	CLEAR
31	118	Yến Lâm (Eo Gió Coastal Boutique Hotel)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847118	Yến Lâm (Eo Gió Coastal Boutique Hotel)	0.00	SSW-H0118-B7689C	\N	\N	CLEAR
11	119	Đạt Nguyễn (Gành Đá Đĩa Oceanfront Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847119	Đạt Nguyễn (Gành Đá Đĩa Oceanfront Resort)	0.00	SSW-H0119-22B149	\N	\N	CLEAR
26	109	Tú Bùi (Hà Giang Stone Plateau Retreat)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847109	Tú Bùi (Hà Giang Stone Plateau Retreat)	0.00	SSW-H0109-51C759	\N	\N	CLEAR
36	110	Nam Trần (Kinh Bắc Executive Hotel & Suites)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847110	Nam Trần (Kinh Bắc Executive Hotel & Suites)	0.00	SSW-H0110-39DD42	\N	\N	CLEAR
34	111	Sơn Đinh (Thanh Thủy Mineral Onsen Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847111	Sơn Đinh (Thanh Thủy Mineral Onsen Resort)	0.00	SSW-H0111-468F81	\N	\N	CLEAR
14	120	Hạnh H'Hen (Ban Mê Coffee Garden Lodge)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847120	Hạnh H'Hen (Ban Mê Coffee Garden Lodge)	0.00	SSW-H0120-D20620	\N	\N	CLEAR
7	121	Long Trần (Bãi Sau Grand Marina Hotel)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847121	Long Trần (Bãi Sau Grand Marina Hotel)	0.00	SSW-H0121-9F2365	\N	\N	CLEAR
19	122	Quốc Lý (Trị An Lakefront Glamping & Villa)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847122	Quốc Lý (Trị An Lakefront Glamping & Villa)	0.00	SSW-H0122-74F1E1	\N	\N	CLEAR
37	123	Phúc Huỳnh (Núi Bà Đen Sunrise Boutique Hotel)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847123	Phúc Huỳnh (Núi Bà Đen Sunrise Boutique Hotel)	0.00	SSW-H0123-DF922E	\N	\N	CLEAR
35	124	Thảo Nguyễn (Ninh Kiều Riverside Heritage Hotel)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847124	Thảo Nguyễn (Ninh Kiều Riverside Heritage Hotel)	0.00	SSW-H0124-41CEA5	\N	\N	CLEAR
10	125	Tài Lê Minh (Sa Đéc Flower Village Eco Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847125	Tài Lê Minh (Sa Đéc Flower Village Eco Resort)	0.00	SSW-H0125-4D1ED9	\N	\N	CLEAR
38	126	Vũ Trương (Đất Mũi Mangrove Boutique Hotel)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847126	Vũ Trương (Đất Mũi Mangrove Boutique Hotel)	0.00	SSW-H0126-481449	\N	\N	CLEAR
25	112	Hùng Lê Văn (Pù Luông Terraced Valley Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847112	Hùng Lê Văn (Pù Luông Terraced Valley Resort)	0.00	SSW-H0112-A265C3	\N	\N	CLEAR
12	113	Phương Nguyễn (Cửa Lò Pearl Bay Hotel & Spa)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847113	Phương Nguyễn (Cửa Lò Pearl Bay Hotel & Spa)	0.00	SSW-H0113-BF0D57	\N	\N	CLEAR
22	114	Trung Hoàng (Phong Nha Jungle Riverside Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847114	Trung Hoàng (Phong Nha Jungle Riverside Resort)	0.00	SSW-H0114-11E12B	\N	\N	CLEAR
21	115	Ngọc Trương (Hội An Lantern Riverfront Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847115	Ngọc Trương (Hội An Lantern Riverfront Resort)	0.00	SSW-H0115-DE294D	\N	\N	CLEAR
18	25	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	0.00	7600000.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384725	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	1248194.67	SSW-H0025-655BA9	\N	\N	CLEAR
9	34	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	0.00	9200000.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384734	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	1510972.33	SSW-H0034-FFF560	\N	\N	CLEAR
20	31	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	0.00	17160000.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-31 17:21:48.541682+07	Vietcombank (VCB)	1029384731	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	3008805.89	SSW-H0031-CBDE76	\N	\N	CLEAR
6	116	Khoa Phan (Măng Đen Pine Mist Villa & Homestay)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847116	Khoa Phan (Măng Đen Pine Mist Villa & Homestay)	0.00	SSW-H0116-1A375C	\N	\N	CLEAR
8	117	Tâm Võ Minh (Quy Nhơn Kỳ Co Cliffside Resort)	0.00	0.00	0.00	0.00	0.00	0.00	0.00	VND	2026-12-27 15:50:57.01766+07	Vietcombank (VCB)	10293847117	Tâm Võ Minh (Quy Nhơn Kỳ Co Cliffside Resort)	0.00	SSW-H0117-3558C5	\N	\N	CLEAR
\.


--
-- Data for Name: hotel_subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hotel_subscriptions (id, subscription_code, host_id, host_name, plan_code, plan_name, monthly_price, currency, status, current_period_start, current_period_end, auto_renew, created_at, updated_at) FROM stdin;
38	SUB-HTL-126	126	Vũ Trương (Đất Mũi Mangrove Boutique Hotel)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
34	SUB-HTL-122	122	Quốc Lý (Trị An Lakefront Glamping & Villa)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
32	SUB-HTL-120	120	Hạnh H'Hen (Ban Mê Coffee Garden Lodge)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
28	SUB-HTL-116	116	Khoa Phan (Măng Đen Pine Mist Villa & Homestay)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
21	SUB-HTL-109	109	Tú Bùi (Hà Giang Stone Plateau Retreat)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
20	SUB-HTL-108	108	Kiên Nông (Bản Giốc Waterfall Heritage Lodge)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
18	SUB-HTL-106	106	Cường Đỗ (Cát Bà Cliffside Residence)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
16	SUB-HTL-104	104	Lan Vũ Thị (Tam Cốc Valley Eco Lodge)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
14	SUB-HTL-102	102	Thảo Lò Thị (Bản Cát Cát Timber Homestay)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
6	SUB-HTL-019	19	Long NGUYEN VAN K (Khách Sạn 10J Heritage)	FREE	Free	0.00	VND	ACTIVE	2026-12-19	2027-12-27	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
1	SUB-HTL-001	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	FREE	Free	0.00	VND	ACTIVE	2026-12-27	2027-12-27	t	2026-12-27 13:09:36.939468+07	2026-12-31 17:21:48.541682+07
37	SUB-HTL-125	125	Tài Lê Minh (Sa Đéc Flower Village Eco Resort)	BASIC	Basic	199000.00	VND	RENEWAL_DUE	2026-11-24	2026-12-24	f	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
35	SUB-HTL-123	123	Phúc Huỳnh (Núi Bà Đen Sunrise Boutique Hotel)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
31	SUB-HTL-119	119	Đạt Nguyễn (Gành Đá Đĩa Oceanfront Resort)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
30	SUB-HTL-118	118	Yến Lâm (Eo Gió Coastal Boutique Hotel)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
24	SUB-HTL-112	112	Hùng Lê Văn (Pù Luông Terraced Valley Resort)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
19	SUB-HTL-107	107	Hương Lê Thu (Mộc Châu Tea Hill Boutique Resort)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
12	SUB-HTL-037	37	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
5	SUB-HTL-017	17	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
2	SUB-HTL-002	20	Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-15	2027-01-14	t	2026-12-27 13:09:36.940358+07	2026-12-31 17:21:48.541682+07
4	SUB-HTL-004	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	BASIC	Basic	199000.00	VND	ACTIVE	2026-12-17	2027-01-16	f	2026-12-27 13:09:36.941359+07	2026-12-31 17:21:48.541682+07
36	SUB-HTL-124	124	Thảo Nguyễn (Ninh Kiều Riverside Heritage Hotel)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
29	SUB-HTL-117	117	Tâm Võ Minh (Quy Nhơn Kỳ Co Cliffside Resort)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
25	SUB-HTL-113	113	Phương Nguyễn (Cửa Lò Pearl Bay Hotel & Spa)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
23	SUB-HTL-111	111	Sơn Đinh (Thanh Thủy Mineral Onsen Resort)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
22	SUB-HTL-110	110	Nam Trần (Kinh Bắc Executive Hotel & Suites)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
15	SUB-HTL-103	103	Đức Phạm (Tràng An Lotus Retreat & Spa)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
11	SUB-HTL-034	34	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
7	SUB-HTL-021	21	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
3	SUB-HTL-003	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	STANDARD	Standard	499000.00	VND	ACTIVE	2026-12-22	2027-01-05	t	2026-12-27 13:09:36.940824+07	2026-12-31 17:21:48.541682+07
33	SUB-HTL-121	121	Long Trần (Bãi Sau Grand Marina Hotel)	PREMIUM	Premium	999000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
27	SUB-HTL-115	115	Ngọc Trương (Hội An Lantern Riverfront Resort)	PREMIUM	Premium	999000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
17	SUB-HTL-105	105	Hải Nguyễn (Lan Hạ Bay Grand Hotel)	PREMIUM	Premium	999000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
13	SUB-HTL-101	101	Minh Hoàng (Sapa Cloud Horizon Resort)	PREMIUM	Premium	999000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
9	SUB-HTL-025	25	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	PREMIUM	Premium	999000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
10	SUB-HTL-031	31	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	ENTERPRISE	Enterprise	2490000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
8	SUB-HTL-022	22	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	ENTERPRISE	Enterprise	2490000.00	VND	ACTIVE	2026-12-19	2027-01-18	t	2026-12-27 15:50:57.01766+07	2026-12-31 17:21:48.541682+07
26	SUB-HTL-114	114	Trung Hoàng (Phong Nha Jungle Riverside Resort)	BASIC	Basic	199000.00	VND	PAST_DUE	2026-12-19	2027-01-02	t	2026-12-27 15:50:57.01766+07	2027-01-02 12:24:54.560712+07
\.


--
-- Data for Name: housekeeping_tasks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.housekeeping_tasks (id, agent_id, assigned_staff, completed_at, created_at, notes, priority, property_id, room_id, room_number, status, task_type, valid_flag) FROM stdin;
1	\N	\N	\N	2026-12-21 14:27:23.35118	Phòng đang ở trạng thái chờ dọn dẹp	HIGH	11	67	201	PENDING	CHECK_OUT_CLEANING	1
3	2	Đức (Buồng Phòng) Vũ Minh	2026-12-21 16:04:50.849354	2026-12-21 16:04:03.684859		URGENT	1	36	3001	COMPLETED	CHECK_OUT_CLEANING	1
4	2	Đức (Buồng Phòng) Vũ Minh	2026-12-21 16:05:33.865937	2026-12-21 16:05:10.961974		URGENT	1	25	1007	COMPLETED	DEEP_CLEANING	1
5	2	Thanh Hằng (Kế Toán) Trần Thị	2026-12-21 16:07:10.314836	2026-12-21 16:07:01.362175		NORMAL	1	24	1006	COMPLETED	DEEP_CLEANING	1
10	\N	Đức (Buồng Phòng) Vũ Minh	2027-01-02 12:30:40.243341	2027-01-02 12:29:47.687284	Khách trả phòng & thanh toán hóa đơn — cần dọn dẹp chuẩn bị đón khách mới	HIGH	1	27	2001	COMPLETED	CHECK_OUT_CLEANING	1
6	2	Đức (Buồng Phòng) Vũ Minh	2026-12-21 16:09:59.666374	2026-12-21 16:08:34.932856		URGENT	1	30	2004	COMPLETED	DEEP_CLEANING	1
9	\N	Đức (Buồng Phòng) Vũ Minh	2027-01-02 12:30:41.038292	2027-01-02 12:29:07.708233	Khách trả phòng & thanh toán hóa đơn — cần dọn dẹp chuẩn bị đón khách mới	HIGH	1	19	1001	COMPLETED	CHECK_OUT_CLEANING	1
8	\N	\N	\N	2026-12-21 16:42:34.583816	Test valid_flag soft delete	NORMAL	\N	\N	VF-TEST-1	PENDING	DAILY_CLEANING	2
7	2	Trâm (CSKH & Hỗ Trợ) Phạm Bảo	2026-12-26 17:08:33.641963	2026-12-21 16:11:16.287629		URGENT	1	26	1008	COMPLETED	DEEP_CLEANING	1
\.


--
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoices (id, booking_id, room_id, customer_id, billing_month, room_charge, old_electric_reading, new_electric_reading, electric_cost, old_water_reading, new_water_reading, water_cost, service_fee, total_amount, status, due_date, created_at, agent_id, property_id, base_price, created_by_user, customer_name, deposit_deducted, discount_amount, holiday_surcharge_percent, nights_count, payment_method, payment_note, pricing_breakdown, room_number, service_orders_summary, updated_by_user, voucher_code, voucher_id, weekend_price) FROM stdin;
2	\N	32	1	2026-09	550000.00	\N	\N	0.00	\N	\N	0.00	0.00	550000.00	PAID	2026-09-30 +07	2026-09-27 10:37:32.830063+07	2	1	500000.00	nhuan465	Nguyễn Văn Khách	0.00	0.00	15	1	BANK_TRANSFER	Thanh toán trả phòng #2006	[{"date":"2026-09-27T00:00:00.000Z","dateStr":"2026-09-27","dayOfWeek":0,"dayName":"Chủ Nhật","isWeekend":true,"isHoliday":false,"basePrice":550000,"surchargePercent":0,"finalPrice":550000}]	2006	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	600000.00
3	\N	28	1	2026-09	2160000.00	\N	\N	0.00	\N	\N	0.00	0.00	2160000.00	PAID	2026-09-30 +07	2026-09-27 10:49:27.974335+07	2	1	1800000.00	nhuan465	Nguyễn Văn Khách	0.00	0.00	15	1	CASH	Thanh toán trả phòng #2002	[{"date":"2026-09-27T00:00:00.000Z","dateStr":"2026-09-27","dayOfWeek":0,"dayName":"Chủ Nhật","isWeekend":true,"isHoliday":false,"basePrice":2160000,"surchargePercent":0,"finalPrice":2160000}]	2002	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	2160000.00
4	\N	31	1	2026-09	2160000.00	\N	\N	0.00	\N	\N	0.00	0.00	2160000.00	PAID	2026-09-30 +07	2026-09-27 11:46:56.611742+07	2	1	1800000.00	nhuan465	Nguyễn Văn Khách	0.00	0.00	15	1	CASH	Thanh toán trả phòng #2005	[{"date":"2026-09-27T00:00:00.000Z","dateStr":"2026-09-27","dayOfWeek":0,"dayName":"Chủ Nhật","isWeekend":true,"isHoliday":false,"basePrice":2160000,"surchargePercent":0,"finalPrice":2160000}]	2005	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	2160000.00
1	\N	28	1	2026-09	2160000.00	\N	\N	0.00	\N	\N	0.00	0.00	2370000.00	PAID	2026-09-29 +07	2026-09-26 17:55:48.064018+07	2	1	1800000.00	nhuan465	Nguyễn Văn Khách	0.00	0.00	15	1	BANK_TRANSFER	Thanh toán trả phòng #2002	[{"date":"2026-09-26T00:00:00.000Z","dateStr":"2026-09-26","dayOfWeek":6,"dayName":"Thứ Bảy","isWeekend":true,"isHoliday":false,"basePrice":2160000,"surchargePercent":0,"finalPrice":2160000}]	2002	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	2160000.00
5	6	37	6	2026-11	5550000.00	0	0	0.00	0	0	0.00	0.00	5550000.00	PAID	2026-11-15	2026-11-24 13:43:15.948248+07	22	8	1850000.00	host_danang	Hoàng Bảo Ngọc	1665000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_danang	\N	\N	\N
6	7	38	7	2026-12	3700000.00	0	0	0.00	0	0	0.00	0.00	3700000.00	PAID	2026-12-03	2026-11-24 13:43:16.056+07	22	8	1850000.00	host_danang	Võ Anh Tuấn	1110000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_danang	\N	\N	\N
7	8	39	8	2026-12	5550000.00	0	0	0.00	0	0	0.00	0.00	5550000.00	UNPAID	2026-12-15	2026-11-24 13:43:16.171065+07	22	8	1850000.00	host_danang	Bùi Trung Đức	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_danang	\N	\N	\N
8	9	46	9	2026-11	2850000.00	0	0	0.00	0	0	0.00	0.00	2850000.00	PAID	2026-11-15	2026-11-24 13:43:17.151469+07	25	9	950000.00	host_saigon	Hoàng Bảo Ngọc	855000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_saigon	\N	\N	\N
9	10	47	10	2026-12	1900000.00	0	0	0.00	0	0	0.00	0.00	1900000.00	PAID	2026-12-03	2026-11-24 13:43:17.248131+07	25	9	950000.00	host_saigon	Bùi Trung Đức	570000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_saigon	\N	\N	\N
10	11	48	11	2026-12	2850000.00	0	0	0.00	0	0	0.00	0.00	2850000.00	UNPAID	2026-12-15	2026-11-24 13:43:17.340711+07	25	9	950000.00	host_saigon	Nguyễn Minh Anh	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_saigon	\N	\N	\N
11	12	57	12	2026-11	2040000.00	0	0	0.00	0	0	0.00	0.00	2040000.00	PAID	2026-11-15	2026-11-24 13:43:18.321756+07	28	10	680000.00	host_dalat	Bùi Trung Đức	612000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_dalat	\N	\N	\N
12	13	58	13	2026-12	1360000.00	0	0	0.00	0	0	0.00	0.00	1360000.00	PAID	2026-12-03	2026-11-24 13:43:18.429094+07	28	10	680000.00	host_dalat	Phạm Khánh Linh	408000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_dalat	\N	\N	\N
13	14	59	14	2026-12	2040000.00	0	0	0.00	0	0	0.00	0.00	2040000.00	UNPAID	2026-12-15	2026-11-24 13:43:18.531775+07	28	10	680000.00	host_dalat	Hoàng Bảo Ngọc	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_dalat	\N	\N	\N
14	15	67	15	2026-11	4950000.00	0	0	0.00	0	0	0.00	0.00	4950000.00	PAID	2026-11-15	2026-11-24 13:43:19.516362+07	31	11	1650000.00	host_phuquoc	Phạm Khánh Linh	1485000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_phuquoc	\N	\N	\N
15	16	68	16	2026-12	3300000.00	0	0	0.00	0	0	0.00	0.00	3300000.00	PAID	2026-12-03	2026-11-24 13:43:19.607699+07	31	11	1650000.00	host_phuquoc	Nguyễn Minh Anh	990000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_phuquoc	\N	\N	\N
16	17	69	17	2026-12	4950000.00	0	0	0.00	0	0	0.00	0.00	4950000.00	UNPAID	2026-12-15	2026-11-24 13:43:19.698212+07	31	11	1650000.00	host_phuquoc	Võ Anh Tuấn	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_phuquoc	\N	\N	\N
17	18	76	18	2026-11	3450000.00	0	0	0.00	0	0	0.00	0.00	3450000.00	PAID	2026-11-15	2026-11-24 13:43:20.547144+07	34	12	1150000.00	host_halong	Bùi Trung Đức	1035000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_halong	\N	\N	\N
18	19	77	19	2026-12	2300000.00	0	0	0.00	0	0	0.00	0.00	2300000.00	PAID	2026-12-03	2026-11-24 13:43:20.643975+07	34	12	1150000.00	host_halong	Võ Anh Tuấn	690000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_halong	\N	\N	\N
19	20	78	20	2026-12	3450000.00	0	0	0.00	0	0	0.00	0.00	3450000.00	UNPAID	2026-12-15	2026-11-24 13:43:20.736958+07	34	12	1150000.00	host_halong	Phạm Khánh Linh	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_halong	\N	\N	\N
20	21	84	21	2026-11	2340000.00	0	0	0.00	0	0	0.00	0.00	2340000.00	PAID	2026-11-15	2026-11-24 13:43:21.588632+07	37	13	780000.00	host_nhatrang	Phạm Khánh Linh	702000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_nhatrang	\N	\N	\N
21	22	85	22	2026-12	1560000.00	0	0	0.00	0	0	0.00	0.00	1560000.00	PAID	2026-12-03	2026-11-24 13:43:21.689766+07	37	13	780000.00	host_nhatrang	Đỗ Thanh Mai	468000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_nhatrang	\N	\N	\N
22	23	86	23	2026-12	2340000.00	0	0	0.00	0	0	0.00	0.00	2340000.00	UNPAID	2026-12-15	2026-11-24 13:43:21.801772+07	37	13	780000.00	host_nhatrang	Bùi Trung Đức	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_nhatrang	\N	\N	\N
23	24	91	24	2026-11	1950000.00	0	0	0.00	0	0	0.00	0.00	1950000.00	PAID	2026-11-15	2026-11-24 13:43:22.522128+07	17	3	650000.00	host_an6564	Phạm Khánh Linh	585000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	host_an6564	\N	\N	\N
24	25	92	25	2026-12	1300000.00	0	0	0.00	0	0	0.00	0.00	1300000.00	PAID	2026-12-03	2026-11-24 13:43:22.618864+07	17	3	650000.00	host_an6564	Đỗ Thanh Mai	390000.00	0.00	\N	2	MOMO	\N	\N	202	\N	host_an6564	\N	\N	\N
25	26	93	26	2026-12	1950000.00	0	0	0.00	0	0	0.00	0.00	1950000.00	UNPAID	2026-12-15	2026-11-24 13:43:22.711066+07	17	3	650000.00	host_an6564	Bùi Trung Đức	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	host_an6564	\N	\N	\N
26	27	98	27	2026-11	4050000.00	0	0	0.00	0	0	0.00	0.00	4050000.00	PAID	2026-11-15	2026-11-24 13:43:23.170849+07	18	4	1350000.00	hoanksn	Nguyễn Minh Anh	1215000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	hoanksn	\N	\N	\N
27	28	99	28	2026-12	2700000.00	0	0	0.00	0	0	0.00	0.00	2700000.00	PAID	2026-12-03	2026-11-24 13:43:23.261889+07	18	4	1350000.00	hoanksn	Hoàng Bảo Ngọc	810000.00	0.00	\N	2	MOMO	\N	\N	202	\N	hoanksn	\N	\N	\N
28	29	100	29	2026-12	4050000.00	0	0	0.00	0	0	0.00	0.00	4050000.00	UNPAID	2026-12-15	2026-11-24 13:43:23.351791+07	18	4	1350000.00	hoanksn	Võ Anh Tuấn	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	hoanksn	\N	\N	\N
29	30	104	30	2026-11	3600000.00	0	0	0.00	0	0	0.00	0.00	3600000.00	PAID	2026-11-15	2026-11-24 13:43:23.96756+07	21	7	1200000.00	khanh2002	Bùi Trung Đức	1080000.00	0.00	\N	3	VNPAY	\N	\N	201	\N	khanh2002	\N	\N	\N
30	31	105	31	2026-12	2400000.00	0	0	0.00	0	0	0.00	0.00	2400000.00	PAID	2026-12-03	2026-11-24 13:43:24.057485+07	21	7	1200000.00	khanh2002	Phạm Khánh Linh	720000.00	0.00	\N	2	MOMO	\N	\N	202	\N	khanh2002	\N	\N	\N
31	32	106	32	2026-12	3600000.00	0	0	0.00	0	0	0.00	0.00	3600000.00	UNPAID	2026-12-15	2026-11-24 13:43:24.142927+07	21	7	1200000.00	khanh2002	Nguyễn Minh Anh	0.00	0.00	\N	3	PAY_AT_CHECKIN	\N	\N	203	\N	khanh2002	\N	\N	\N
32	2	31	3	2026-11	6120000.00	\N	\N	0.00	\N	\N	0.00	0.00	5120000.00	PAID	2026-12-03 +07	2026-11-30 17:18:15.594884+07	2	1	1800000.00	nhuan465	Michael Jonathan Smith	1000000.00	0.00	15	3	CASH	Thanh toán trả phòng #2005	[{"date":"2026-09-26T00:00:00.000Z","dateStr":"2026-09-26","dayOfWeek":6,"dayName":"Thứ Bảy","isWeekend":true,"isHoliday":false,"basePrice":2160000,"surchargePercent":0,"finalPrice":2160000},{"date":"2026-09-27T00:00:00.000Z","dateStr":"2026-09-27","dayOfWeek":0,"dayName":"Chủ Nhật","isWeekend":true,"isHoliday":false,"basePrice":2160000,"surchargePercent":0,"finalPrice":2160000},{"date":"2026-09-28T00:00:00.000Z","dateStr":"2026-09-28","dayOfWeek":1,"dayName":"Thứ Hai","isWeekend":false,"isHoliday":false,"basePrice":1800000,"surchargePercent":0,"finalPrice":1800000}]	2005	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	2160000.00
33	1	25	1	2026-11	1870000.00	\N	\N	0.00	\N	\N	0.00	0.00	1357600.00	PAID	2026-12-03 +07	2026-11-30 17:18:25.19376+07	2	1	550000.00	nhuan465	Nguyễn Văn Minh	500000.00	150000.00	15	3	CASH	Thanh toán trả phòng #1007	[{"date":"2026-09-25T00:00:00.000Z","dateStr":"2026-09-25","dayOfWeek":5,"dayName":"Thứ Sáu","isWeekend":false,"isHoliday":false,"basePrice":550000,"surchargePercent":0,"finalPrice":550000},{"date":"2026-09-26T00:00:00.000Z","dateStr":"2026-09-26","dayOfWeek":6,"dayName":"Thứ Bảy","isWeekend":true,"isHoliday":false,"basePrice":660000,"surchargePercent":0,"finalPrice":660000},{"date":"2026-09-27T00:00:00.000Z","dateStr":"2026-09-27","dayOfWeek":0,"dayName":"Chủ Nhật","isWeekend":true,"isHoliday":false,"basePrice":660000,"surchargePercent":0,"finalPrice":660000}]	1007	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	660000.00
34	39	19	1	2027-01	500000.00	\N	\N	0.00	\N	\N	0.00	120000.00	420000.00	PAID	2027-01-05 +07	2027-01-02 12:29:07.690078+07	2	1	500000.00	nhuan465	Nguyễn Văn Minh	200000.00	0.00	15	1	BANK_TRANSFER	Thanh toán trả phòng #1001	[{"date":"2026-12-04T00:00:00.000Z","dateStr":"2026-12-04","dayOfWeek":5,"dayName":"Thứ Sáu","isWeekend":false,"isHoliday":false,"basePrice":500000,"surchargePercent":0,"finalPrice":500000}]	1001	Giặt Ủi Nhanh (Lấy trong ngày) (x1): 50000đ; Bia Heineken Silver (x2): 70000đ	nhuan465	\N	\N	600000.00
35	42	27	5	2027-01	1140000.00	\N	\N	0.00	\N	\N	0.00	0.00	640000.00	PAID	2027-01-05 +07	2027-01-02 12:29:47.675292+07	2	1	950000.00	nhuan465	Phạm Thu Trang	500000.00	0.00	15	1	BANK_TRANSFER	Thanh toán trả phòng #2001	[{"date":"2026-12-05T00:00:00.000Z","dateStr":"2026-12-05","dayOfWeek":6,"dayName":"Thứ Bảy","isWeekend":true,"isHoliday":false,"basePrice":1140000,"surchargePercent":0,"finalPrice":1140000}]	2001	Không sử dụng dịch vụ phụ	nhuan465	\N	\N	1140000.00
\.


--
-- Data for Name: job_locks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.job_locks (lock_name, locked_by, locked_until) FROM stdin;
AUTO_JOB:VOUCHER_EXPIRE_SWEEP	Huans-MacBook-Pro.local:AutoJob-1	2027-01-02 11:58:30.077529
AUTO_JOB:OTA_BOOST_SWEEP	Huans-MacBook-Pro.local:AutoJob-1	2027-01-02 12:48:53.928028
AUTO_JOB:HOST_DAILY_CHECKIN_PAYOUT	Huans-MacBook-Pro.local:AutoJob-2	2027-01-02 12:50:53.964999
AUTO_JOB:BOOKING_CHECKOUT_EXPIRED	Huans-MacBook-Pro.local:AutoJob-1	2027-01-02 12:51:54.023428
AUTO_JOB:BOOKING_NOSHOW_AUTO_CANCEL	Huans-MacBook-Pro.local:AutoJob-2	2027-01-02 12:51:54.023351
AUTO_JOB:BOOKING_UNPAID_EXPIRE	Huans-MacBook-Pro.local:AutoJob-1	2027-01-02 12:52:54.051931
AUTO_JOB:FINANCE_DAILY_SETTLEMENT_BATCH	Huans-MacBook-Pro.local:AutoJob-1	2027-01-02 12:40:53.793796
AUTO_JOB:FINANCE_SUBSCRIPTION_AUTO_RENEW	Huans-MacBook-Pro.local:AutoJob-2	2027-01-02 12:24:53.581549
AUTO_JOB:FINANCE_MONTHLY_DEBT_COLLECTION	Huans-MacBook-Pro.local:http-nio-8085-exec-3	2027-01-02 11:56:48.742754
AUTO_JOB:FINANCE_THREE_WAY_RECONCILIATION	Huans-MacBook-Pro.local:AutoJob-1	2027-01-02 12:16:53.320935
\.


--
-- Data for Name: job_records; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.job_records (id, agent_username, completed_at, created_at, error_details_json, error_summary, execution_time_ms, failed_count, file_name, file_path, file_size, job_code, job_type, processed_records, progress_percent, property_id, rollback_on_error, started_at, status, success_count, total_records) FROM stdin;
1616	system-scheduler	2026-12-28 16:55:15.864427	2026-12-28 16:55:15.864379	\N	\N	40	0	Đã quét 1 đơn chờ nhận phòng, tự hủy 1 đơn No-Show quá hạn.	\N	\N	AUTO-BOOKING_-A8EC72	BOOKING_NOSHOW_AUTO_CANCEL	1	100	0	t	2026-12-28 16:55:15.824355	COMPLETED	1	1
1622	system-scheduler	2026-12-31 17:48:58.706464	2026-12-31 17:48:58.706451	\N	\N	63	0	Auto-Job đối soát 3 chiều hoàn tất: MISMATCH (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-36CC65	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2026-12-31 17:48:58.643446	COMPLETED	1	1
1617	system-scheduler	2026-12-30 17:51:45.283046	2026-12-30 17:51:45.283028	\N	\N	119	0	Auto-Job đã quét công nợ phí sàn cuối tháng (tự trừ ví Host / cảnh báo 2 ngày / khóa quá hạn).	\N	\N	AUTO-FINANCE_-3558EA	FINANCE_MONTHLY_DEBT_COLLECTION	1	100	0	t	2026-12-30 17:51:45.164005	COMPLETED	3	1
1623	system-scheduler	2026-12-31 17:55:58.811404	2026-12-31 17:55:58.811399	\N	\N	38	0	Auto-Job quét 1 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 0 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-44A610	FINANCE_SUBSCRIPTION_AUTO_RENEW	1	100	0	t	2026-12-31 17:55:58.773391	COMPLETED	1	1
1618	system-scheduler	2026-12-30 18:00:45.375295	2026-12-30 18:00:45.375287	\N	\N	43	0	Auto-Job đối soát 3 chiều hoàn tất: MISMATCH (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-64AA58	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2026-12-30 18:00:45.332279	COMPLETED	1	1
1624	system-scheduler	2027-01-01 10:57:58.442825	2027-01-01 10:57:58.442818	\N	\N	48	0	Đã kiểm tra 16 mã khuyến mãi, chuyển 7 mã hết hạn sang EXPIRED.	\N	\N	AUTO-VOUCHER_-529A12	VOUCHER_EXPIRE_SWEEP	16	100	0	t	2027-01-01 10:57:58.394803	COMPLETED	7	16
1619	system-scheduler	2026-12-30 18:15:17.383617	2026-12-30 18:15:17.383595	\N	\N	27	0	Auto-Job quét 1 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 0 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-72D583	FINANCE_SUBSCRIPTION_AUTO_RENEW	1	100	0	t	2026-12-30 18:15:17.356569	COMPLETED	1	1
1625	system-scheduler	2027-01-01 11:15:58.707585	2027-01-01 11:15:58.707575	\N	\N	88	0	Auto-Job đối soát 3 chiều hoàn tất: MISMATCH (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-57673E	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2027-01-01 11:15:58.619562	COMPLETED	1	1
1620	system-scheduler	2026-12-31 16:44:57.672802	2026-12-31 16:44:57.672776	\N	\N	54	0	Auto-Job đối soát 3 chiều hoàn tất: MISMATCH (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-3339A2	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2026-12-31 16:44:57.618747	COMPLETED	1	1
1621	system-scheduler	2026-12-31 16:50:57.77107	2026-12-31 16:50:57.771055	\N	\N	16	0	Auto-Job quét 1 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 0 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-406A87	FINANCE_SUBSCRIPTION_AUTO_RENEW	1	100	0	t	2026-12-31 16:50:57.755046	COMPLETED	1	1
1626	system-scheduler	2027-01-01 11:17:58.695083	2027-01-01 11:17:58.695072	\N	\N	52	0	Auto-Job quét 1 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 0 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-5322D5	FINANCE_SUBSCRIPTION_AUTO_RENEW	1	100	0	t	2027-01-01 11:17:58.643066	COMPLETED	1	1
1627	system-scheduler	2027-01-02 10:10:57.610377	2027-01-02 10:10:57.610233	\N	\N	55	0	Auto-Job đối soát 3 chiều hoàn tất: MATCHED (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-C44DA8	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2027-01-02 10:10:57.555108	COMPLETED	1	1
1628	system-scheduler	2027-01-02 10:16:57.691637	2027-01-02 10:16:57.691626	\N	\N	59	0	Auto-Job quét 2 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 2 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-85D00E	FINANCE_SUBSCRIPTION_AUTO_RENEW	2	100	0	t	2027-01-02 10:16:57.632593	COMPLETED	3	2
1629	system-scheduler	2027-01-02 11:13:58.315792	2027-01-02 11:13:58.315785	\N	\N	46	0	Auto-Job đối soát 3 chiều hoàn tất: MATCHED (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-412A66	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2027-01-02 11:13:58.269753	COMPLETED	1	1
1630	system-scheduler	2027-01-02 11:19:58.384121	2027-01-02 11:19:58.384101	\N	\N	37	0	Auto-Job quét 2 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 2 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-AA069A	FINANCE_SUBSCRIPTION_AUTO_RENEW	2	100	0	t	2027-01-02 11:19:58.347064	COMPLETED	3	2
1631	admin	2027-01-02 11:32:46.736776	2027-01-02 11:32:46.715392	\N	\N	21	0	Auto-Job quét 0 đơn Online: xử lý 0 đơn (0 nhận phòng 100%, 0 hủy/no-show [0 tự chốt NO_SHOW] chia Host 40% / Sàn 60%) · Trả Ví Host: 0đ · Sàn hưởng No-Show: 0đ	reports/HOST_DAILY_CHECKIN_PAYOUT/2027/01/02/HOST_DAILY_CHECKIN_PAYOUT_2027-01-02_113246_MANUAL_AUTO-HOST_DAI-E2A0DB_scanned-0_affected-0_disbursed-0VND.csv	\N	AUTO-HOST_DAI-E2A0DB	HOST_DAILY_CHECKIN_PAYOUT	0	100	0	t	2027-01-02 11:32:46.715368	COMPLETED	0	1
1632	admin	2027-01-02 11:32:46.803814	2027-01-02 11:32:46.779345	\N	\N	24	0	Thu công nợ cuối tháng: Tự trừ Ví 0 Host (0đ) · Cảnh báo hạn 2 ngày 0 Host · Khóa quá hạn 0 Host.	reports/FINANCE_MONTHLY_DEBT_COLLECTION/2027/01/02/FINANCE_MONTHLY_DEBT_COLLECTION_2027-01-02_113246_MANUAL_AUTO-FINANCE_-B667B0_collected-0_warned-0_locked-0_amount-0VND.csv	\N	AUTO-FINANCE_-B667B0	FINANCE_MONTHLY_DEBT_COLLECTION	0	100	0	t	2027-01-02 11:32:46.779335	COMPLETED	0	1
1633	admin	2027-01-02 11:56:49.645204	2027-01-02 11:56:49.589326	\N	\N	56	0	Auto-Job quét 0 đơn Online: xử lý 0 đơn (0 nhận phòng 100%, 0 hủy/no-show [0 tự chốt NO_SHOW] chia Host 40% / Sàn 60%) · Trả Ví Host: 0đ · Sàn hưởng No-Show: 0đ	reports/HOST_DAILY_CHECKIN_PAYOUT/2027/01/02/payout_2027-01-02_115649.csv	\N	AUTO-HOST_DAI-49F203	HOST_DAILY_CHECKIN_PAYOUT	0	100	0	t	2027-01-02 11:56:49.589301	COMPLETED	0	1
1634	admin	2027-01-02 11:56:49.732757	2027-01-02 11:56:49.691969	\N	\N	41	0	Thu công nợ cuối tháng: Tự trừ Ví 0 Host (0đ) · Cảnh báo hạn 2 ngày 0 Host · Khóa quá hạn 0 Host.	reports/FINANCE_MONTHLY_DEBT_COLLECTION/2027/01/02/debt_collection_2027-01-02_115649.csv	\N	AUTO-FINANCE_-CD862B	FINANCE_MONTHLY_DEBT_COLLECTION	0	100	0	t	2027-01-02 11:56:49.691961	COMPLETED	0	1
1635	admin	2027-01-02 12:05:26.918345	2027-01-02 12:05:26.87602	\N	\N	43	0	Auto-Job quét 0 đơn Online: xử lý 0 đơn (0 nhận phòng 100%, 0 hủy/no-show [0 tự chốt NO_SHOW] chia Host 40% / Sàn 60%) · Trả Ví Host: 0đ · Sàn hưởng No-Show: 0đ	reports/HOST_DAILY_CHECKIN_PAYOUT/2027/01/02/payout_2027-01-02_120526.csv	\N	AUTO-HOST_DAI-49D3B1	HOST_DAILY_CHECKIN_PAYOUT	0	100	0	t	2027-01-02 12:05:26.876001	COMPLETED	0	1
1636	admin	2027-01-02 12:14:16.789626	2027-01-02 12:14:16.770789	\N	\N	19	0	Đã quét 0 đơn đang lưu trú (bỏ qua 2 phòng đã cảnh báo quá giờ trước đó), xử lý 0 đơn mới.	\N	\N	AUTO-BOOKING_-66238F	BOOKING_CHECKOUT_EXPIRED	0	100	0	t	2027-01-02 12:14:16.770769	COMPLETED	0	1
1637	system-scheduler	2027-01-02 12:16:54.313976	2027-01-02 12:16:54.313971	\N	\N	53	0	Auto-Job đối soát 3 chiều hoàn tất: MATCHED (Lệch: 0đ)	\N	\N	AUTO-FINANCE_-81B834	FINANCE_THREE_WAY_RECONCILIATION	1	100	0	t	2027-01-02 12:16:54.260954	COMPLETED	1	1
1638	system-scheduler	2027-01-02 12:24:54.574115	2027-01-02 12:24:54.574111	\N	\N	131	0	Auto-Job quét 2 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 2 KS · tắt auto-renew chờ tự gia hạn 1 KS.	\N	\N	AUTO-FINANCE_-740A49	FINANCE_SUBSCRIPTION_AUTO_RENEW	2	100	0	t	2027-01-02 12:24:54.443103	COMPLETED	3	2
1599	system-scheduler	2026-12-05 13:04:26.347872	2026-12-05 13:04:26.347868	\N	\N	440	0	Đã kiểm tra 11 mã khuyến mãi, chuyển 1 mã hết hạn sang EXPIRED.	\N	\N	AUTO-VOUCHER_-76A42F	VOUCHER_EXPIRE_SWEEP	11	100	0	t	2026-12-05 13:04:25.907859	COMPLETED	1	11
1601	system-scheduler	2026-12-05 13:04:26.347697	2026-12-05 13:04:26.347686	\N	\N	435	0	Đã quét 4 đơn chờ nhận phòng, tự hủy 1 đơn No-Show quá hạn.	\N	\N	AUTO-BOOKING_-4C2F75	BOOKING_NOSHOW_AUTO_CANCEL	4	100	0	t	2026-12-05 13:04:25.91267	COMPLETED	1	4
1600	system-scheduler	2026-12-05 13:04:26.345688	2026-12-05 13:04:26.345671	\N	\N	439	0	Đã quét 3 đơn đang lưu trú, xử lý 1 đơn quá giờ Check-out.	\N	\N	AUTO-BOOKING_-654D71	BOOKING_CHECKOUT_EXPIRED	3	100	0	t	2026-12-05 13:04:25.906648	COMPLETED	1	3
1602	manual-trigger	2026-12-05 13:05:09.234155	2026-12-05 13:05:09.200036	\N	\N	35	0	Đã quét 1 đơn đang lưu trú (bỏ qua 1 phòng đã cảnh báo quá giờ trước đó), xử lý 0 đơn mới.	\N	\N	AUTO-BOOKING_-2F8F4C	BOOKING_CHECKOUT_EXPIRED	1	100	1	t	2026-12-05 13:05:09.200026	COMPLETED	0	1
1603	system-scheduler	2026-12-13 13:35:01.573475	2026-12-13 13:35:01.573462	\N	\N	45	0	Đã quét 2 đơn đang lưu trú (bỏ qua 1 phòng đã cảnh báo quá giờ trước đó), xử lý 2 đơn mới.	\N	\N	AUTO-BOOKING_-84AED5	BOOKING_CHECKOUT_EXPIRED	2	100	0	t	2026-12-13 13:35:01.528445	COMPLETED	2	2
1604	system-scheduler	2026-12-13 13:35:01.579571	2026-12-13 13:35:01.579567	\N	\N	51	0	Đã quét 3 đơn chờ nhận phòng, tự hủy 3 đơn No-Show quá hạn.	\N	\N	AUTO-BOOKING_-CE544B	BOOKING_NOSHOW_AUTO_CANCEL	3	100	0	t	2026-12-13 13:35:01.52856	COMPLETED	3	3
1605	nhuan465	2026-12-21 14:03:39.611096	2026-12-21 14:03:39.54651	\N	\N	65	0	Đã quét 9 tin Đẩy Top: tắt 0 gói hết hạn, cập nhật pacing xoay vòng cho 0 tin.	\N	\N	AUTO-OTA_BOOS-03B79E	OTA_BOOST_SWEEP	9	100	1	t	2026-12-21 14:03:39.546489	COMPLETED	0	9
1606	nhuan465	2026-12-21 14:03:39.938583	2026-12-21 14:03:39.923512	\N	\N	15	0	Đã kiểm tra 16 mã khuyến mãi, chuyển 0 mã hết hạn sang EXPIRED.	\N	\N	AUTO-VOUCHER_-9AA089	VOUCHER_EXPIRE_SWEEP	16	100	1	t	2026-12-21 14:03:39.923498	COMPLETED	0	16
1607	nhuan465	2026-12-21 14:03:40.380934	2026-12-21 14:03:40.367475	\N	\N	13	0	Không có cơ sở nào đang bật tự hủy đơn chưa thanh toán cọc.	\N	\N	AUTO-BOOKING_-816A05	BOOKING_UNPAID_EXPIRE	0	100	1	t	2026-12-21 14:03:40.367454	COMPLETED	0	1
1608	nhuan465	2026-12-21 14:03:41.104788	2026-12-21 14:03:41.082797	\N	\N	22	0	Đã quét 0 đơn đang lưu trú (bỏ qua 2 phòng đã cảnh báo quá giờ trước đó), xử lý 0 đơn mới.	\N	\N	AUTO-BOOKING_-3A10EC	BOOKING_CHECKOUT_EXPIRED	0	100	1	t	2026-12-21 14:03:41.082785	COMPLETED	0	1
1609	nhuan465	2026-12-21 14:03:41.717581	2026-12-21 14:03:41.699886	\N	\N	18	0	Đã quét 0 đơn chờ nhận phòng, tự hủy 0 đơn No-Show quá hạn.	\N	\N	AUTO-BOOKING_-CDF893	BOOKING_NOSHOW_AUTO_CANCEL	0	100	1	t	2026-12-21 14:03:41.699872	COMPLETED	0	1
1610	host_an6564	2026-12-21 16:23:56.798584	2026-12-21 16:23:56.781095	\N	\N	18	0	Không có cơ sở nào đang bật tự động hủy No-Show.	\N	\N	AUTO-BOOKING_-16CB2A	BOOKING_NOSHOW_AUTO_CANCEL	0	100	3	t	2026-12-21 16:23:56.781077	COMPLETED	0	1
1611	host_an6564	2026-12-21 16:23:57.188364	2026-12-21 16:23:57.178862	\N	\N	10	0	Chưa bật công tắc 'Tự Động Xử Lý Khi Hết Hạn Giờ Check-out' (nhớ bấm Lưu Cấu Hình Auto-Job sau khi bật).	\N	\N	AUTO-BOOKING_-DB967B	BOOKING_CHECKOUT_EXPIRED	0	100	3	t	2026-12-21 16:23:57.17884	COMPLETED	0	1
1612	host_an6564	2026-12-21 16:23:57.651679	2026-12-21 16:23:57.640409	\N	\N	11	0	Không có cơ sở nào đang bật tự hủy đơn chưa thanh toán cọc.	\N	\N	AUTO-BOOKING_-0AFEB9	BOOKING_UNPAID_EXPIRE	0	100	3	t	2026-12-21 16:23:57.6404	COMPLETED	0	1
1613	host_an6564	2026-12-21 16:23:58.684854	2026-12-21 16:23:58.672923	\N	\N	12	0	Đã kiểm tra 16 mã khuyến mãi, chuyển 0 mã hết hạn sang EXPIRED.	\N	\N	AUTO-VOUCHER_-09808B	VOUCHER_EXPIRE_SWEEP	16	100	3	t	2026-12-21 16:23:58.672915	COMPLETED	0	16
1614	host_an6564	2026-12-21 16:23:59.100872	2026-12-21 16:23:59.083832	\N	\N	17	0	Đã quét 9 tin Đẩy Top: tắt 0 gói hết hạn, cập nhật pacing xoay vòng cho 0 tin.	\N	\N	AUTO-OTA_BOOS-DB3CC8	OTA_BOOST_SWEEP	9	100	3	t	2026-12-21 16:23:59.083827	COMPLETED	0	9
1615	system-scheduler	2026-12-21 16:30:49.307291	2026-12-21 16:30:49.307285	\N	\N	31	0	Đã quét 2 đơn chờ nhận phòng, tự hủy 2 đơn No-Show quá hạn.	\N	\N	AUTO-BOOKING_-0E1B5A	BOOKING_NOSHOW_AUTO_CANCEL	2	100	0	t	2026-12-21 16:30:49.276245	COMPLETED	2	2
\.


--
-- Data for Name: job_service_runtime_config; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.job_service_runtime_config (id, auto_safe_mode_enabled, dispatcher_tick_seconds, engine_enabled, failure_backoff_seconds, history_retention_days, max_concurrent_jobs, max_cpu_load_percent, max_heap_usage_percent, max_ram_mb, max_upload_file_size_mb, pause_batch_jobs_when_stopped, safe_mode_trigger_strikes, scheduler_pool_size, updated_at, updated_by, worker_core_threads, worker_max_threads) FROM stdin;
1	t	60	t	120	30	2	70	75	624	20	f	3	2	2026-12-21 16:22:46.078317	admin	2	4
\.


--
-- Data for Name: lease_contracts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lease_contracts (id, contract_code, room_number, tenant_name, phone, identity_card, start_date, end_date, monthly_rent, deposit_amount, payment_cycle_months, status, agent_id, property_id, created_at, deposit_policy, electricity_rate, handover_assets, house_rules, landlord_name, landlord_phone, notice_period_days, occupants_count, payment_due_day, service_fee, tenant_address, tenant_email, terms_and_conditions, water_rate, valid_flag, landlord_signature, signed_at, tenant_signature, terms_accepted) FROM stdin;
1	HD-MT-2026-001	302	Lê Hoàng Long	0905123987	049092003456	2026-09-01	2027-08-31	12000000.00	24000000.00	3	ACTIVE	\N	1	2026-09-12 12:07:19.546312+07	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	\N	\N	\N	\N
2	HD-MT-2026-002	103	Nguyễn Thị Bích Huệ	0935114477	048197003322	2026-08-15	2027-02-14	8500000.00	17000000.00	1	ACTIVE	\N	1	2026-09-12 12:07:19.546312+07	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	\N	\N	\N	\N
5	HD-TEST-849684	999-TEST	Nguyen Test Sign	0909888777	079200012345	2026-12-21	2027-06-21	5500000.00	5500000.00	1	ACTIVE	2	1	2026-12-21 17:41:24.028039+07	\N	3500.00	\N	\N	Chu Co So A	\N	30	1	5	0.00	\N	\N	\N	20000.00	2	data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==	2026-12-21 17:41:24.027253	data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==	t
\.


--
-- Data for Name: ledger_transactions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ledger_transactions (id, date, description, type, category, amount, payment_method, agent_id, property_id, created_at, valid_flag) FROM stdin;
1	2026-09-12	Thu tiền cọc phòng 102 - Khách Nguyễn Văn Minh	INCOME	BOOKING_DEPOSIT	500000.00	BANK_TRANSFER	\N	1	2026-09-12 12:07:19.546312+07	1
2	2026-09-11	Thu cọc phòng 201 - Khách Trần Thị Bích Ngọc	INCOME	BOOKING_DEPOSIT	1000000.00	VNPAY_QR	\N	1	2026-09-12 12:07:19.546312+07	1
3	2026-09-10	Thanh toán tiền điện chiếu sáng & máy lạnh tháng 8	EXPENSE	UTILITIES	4250000.00	BANK_TRANSFER	\N	1	2026-09-12 12:07:19.546312+07	1
4	2026-09-09	Mua bổ sung minibar: Nước suối, nước ngọt, snack	EXPENSE	MINIBAR_RESTOCK	1800000.00	CASH	\N	1	2026-09-12 12:07:19.546312+07	1
5	2026-09-08	Thu tiền hợp đồng thuê dài hạn phòng 302 (Kỳ 1)	INCOME	LONG_TERM_RENT	36000000.00	BANK_TRANSFER	\N	1	2026-09-12 12:07:19.546312+07	1
7	2026-12-13	Mua Gói Đẩy Top 15 Ngày (BST-13-736661) cho hạng phòng: Cho thuê Presidential Penthouse 360 siêu đẹp	EXPENSE	OTA_BOOST_MARKETING	349000.00	HOST_WALLET	2	1	2026-12-13 16:22:16.657378+07	1
8	2026-12-13	Mua Gói Đẩy Top 7 Ngày (BST-13-859639) cho hạng phòng: Cho thuê Presidential Penthouse 360 siêu đẹp	EXPENSE	OTA_BOOST_MARKETING	199000.00	BANK_TRANSFER	2	1	2026-12-13 16:24:19.629869+07	1
\.


--
-- Data for Name: maintenance_tickets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.maintenance_tickets (id, room_number, issue_title, priority, status, technician_name, estimated_cost, reported_date, notes, agent_id, property_id, created_at, category, valid_flag) FROM stdin;
2	101	Kiểm tra áp lực nước vòi sen tắm đứng	NORMAL	COMPLETED	KTV. Lê Minh Quân	50000.00	2026-09-10	Đã thay ron cao su và vệ sinh đầu vòi	\N	1	2026-09-12 12:07:19.546312+07	\N	1
4	402	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	22	8	2026-11-24 13:43:16.201271+07	\N	1
5	402	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	25	9	2026-11-24 13:43:17.36393+07	\N	1
6	402	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	28	10	2026-11-24 13:43:18.5598+07	\N	1
7	402	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	31	11	2026-11-24 13:43:19.742682+07	\N	1
8	303	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	34	12	2026-11-24 13:43:20.760056+07	\N	1
9	303	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	37	13	2026-11-24 13:43:21.828613+07	\N	1
10	303	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	17	3	2026-11-24 13:43:22.736732+07	\N	1
11	302	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	18	4	2026-11-24 13:43:23.375847+07	\N	1
12	303	Bảo dưỡng định kỳ điều hòa & vệ sinh lưới lọc	MEDIUM	OPEN	Kỹ thuật viên nội bộ	250000.00	2026-11-24	Kiểm tra định kỳ trước mùa cao điểm du lịch	21	7	2026-11-24 13:43:24.165883+07	\N	1
3	401	Bảo trì bồn sục Jacuzzi định kỳ quý 3	NORMAL	RESOLVED	KTV. Trần Văn Đức	500000.00	2026-09-11	Lên lịch kiểm tra máy bơm thủy lực vào sáng thứ 2	\N	1	2026-09-12 12:07:19.546312+07	\N	1
1	203	Bảo dưỡng vệ sinh dàn lạnh điều hòa Daikin	HIGH	RESOLVED	KTV. Trần Văn Đức	250000.00	2026-09-12	Đang nạp gas lạnh R32 và vệ sinh lưới lọc	\N	1	2026-09-12 12:07:19.546312+07	\N	1
\.


--
-- Data for Name: marketplace_listings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.marketplace_listings (id, property_id, room_id, title, room_number, property_name, property_type, room_type, image_url, gallery_images, video_url, amenities, description, area_m2, max_occupants, direct_price, ota_price, discount_percent, final_online_price, is_listed_online, instant_booking, views_count, wishlist_count, total_bookings_count, rating, reviews_count, rank_badge, is_featured_boosted, commission_rate_percent, cancellation_policy, created_at, room_type_id, room_type_name, vat_inclusive, vat_rate, boost_expires_at, boost_extra_commission_percent, boost_mode, boost_package_code, boost_package_price, boost_started_at, boost_impressions_count, boost_last_rotated_at, valid_flag) FROM stdin;
12	1	\N	Cho thuê Superior Queen Balcony siêu đẹp	\N	Khách Sạn Mường Thanh Luxury Huế	HOTEL	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_4_d98d7b84.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]		Wifi 5G, Điều hòa, Smart TV, Minibar, Ban công	Phòng Superior ban công đón gió tự nhiên thoáng mát.	28	2	0.00	550000.00	10	495000.00	t	t	0	0	1	5	0	Tiêu chuẩn	f	10	FREE_24H	2026-09-19 17:15:35.699363+07	2	Superior Queen Balcony	\N	\N	\N	0	NONE	\N	0.00	2026-12-13 16:16:37.986952	\N	\N	1
16	8	37	Deluxe Ocean View King – Oceania Bay Resort & Spa Đà Nẵng	201	Oceania Bay Resort & Spa Đà Nẵng	HOTEL	Deluxe Ocean View King	http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Ban công hướng biển, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet	Phòng Deluxe hướng biển Mỹ Khê trực diện, ban công rộng đón bình minh.	38	2	1850000.00	1850000.00	15	1572500.00	t	t	260	39	32	4.9	128	TOP_RATED	t	10	FREE_24H	2026-11-24 13:43:15.597618+07	7	Deluxe Ocean View King	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
18	8	44	Oceanfront Pool Villa – Oceania Bay Resort & Spa Đà Nẵng	401	Oceania Bay Resort & Spa Đà Nẵng	HOTEL	Oceanfront Pool Villa	http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Hồ bơi riêng, Bồn tắm Jacuzzi, Bếp riêng, Ban công biển, Đưa đón sân bay	Biệt thự sát biển có hồ bơi nước mặn riêng và khu BBQ sân vườn.	120	6	5800000.00	5800000.00	12	5104000.00	t	t	453	28	49	5	54	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:15.831604+07	9	Oceanfront Pool Villa	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
20	9	51	Executive 1BR Apartment – Saigon Skyline Serviced Residence	301	Saigon Skyline Serviced Residence	RENTAL_HOUSE	Executive 1BR Apartment	http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Phòng khách riêng, Bếp đầy đủ, Ban công, Smart TV, Gym	Căn hộ 1 phòng ngủ rộng rãi, cửa kính chạm trần nhìn toàn cảnh trung tâm.	52	3	1550000.00	1722000.00	10	1550000.00	t	t	567	63	40	4.9	92	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:16.949474+07	11	Executive 1BR Apartment	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
21	9	55	Skyline Duplex Loft – Saigon Skyline Serviced Residence	401	Saigon Skyline Serviced Residence	RENTAL_HOUSE	Skyline Duplex Loft	http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Thông tầng Duplex, Bồn tắm, Bếp đảo, Ban công panorama	Căn hộ thông tầng sang trọng tầng cao nhất với tầm nhìn 270 độ về Landmark.	88	4	2900000.00	3412000.00	15	2900000.00	t	t	487	82	29	4.9	41	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:17.050682+07	12	Skyline Duplex Loft	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
22	10	57	Cozy Pine Attic Room – Đà Lạt Pine Valley Villa & Homestay	201	Đà Lạt Pine Valley Villa & Homestay	HOMESTAY	Cozy Pine Attic Room	http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Máy sưởi, Ban công rừng thông, Smart TV, Trà chiều miễn phí	Phòng áp mái gỗ thông ấm cúng, view thẳng thung lũng sương mù.	26	2	680000.00	756000.00	10	680000.00	t	t	252	21	28	4.9	142	TOP_RATED	t	10	FREE_24H	2026-11-24 13:43:17.955845+07	13	Cozy Pine Attic Room	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
28	12	76	Superior Bay Twin – Ha Long Emerald Bay Hotel	201	Ha Long Emerald Bay Hotel	HOTEL	Superior Bay Twin	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	32	2	1150000.00	1278000.00	10	1150000.00	t	t	355	29	40	4.7	98	VERIFIED_STAY	t	10	FREE_24H	2026-11-24 13:43:20.338284+07	19	Superior Bay Twin	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
25	11	67	Tropical Garden Bungalow – Pearl Island Beach Resort Phú Quốc	201	Pearl Island Beach Resort Phú Quốc	HOTEL	Tropical Garden Bungalow	http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Sân hiên vườn dừa, Bồn tắm ngoài trời, Ăn sáng Buffet, Bãi biển riêng	Bungalow mái lá nhiệt đới bao quanh bởi vườn dừa xanh mát, cách biển 50m.	44	2	1650000.00	1650000.00	18	1353000.00	t	t	377	20	65	4.9	110	TOP_RATED	t	10	FREE_24H	2026-11-24 13:43:19.185334+07	16	Tropical Garden Bungalow	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
26	11	71	Sunset Beachfront Suite – Pearl Island Beach Resort Phú Quốc	301	Pearl Island Beach Resort Phú Quốc	HOTEL	Sunset Beachfront Suite	http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, View biển hoàng hôn, Ban công rộng, Bồn tắm, Minibar, Đưa đón sân bay	Suite sát biển đón trọn ánh hoàng hôn Phú Quốc ngay từ ban công riêng.	60	3	2850000.00	2850000.00	15	2422500.00	t	t	366	77	56	5	84	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:19.32759+07	17	Sunset Beachfront Suite	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
17	8	41	Premier Family Suite – Oceania Bay Resort & Spa Đà Nẵng	301	Oceania Bay Resort & Spa Đà Nẵng	HOTEL	Premier Family Suite	http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, 2 Giường King, Phòng khách riêng, Bồn tắm, Ban công, Hồ bơi	Suite gia đình rộng 62m² tách biệt phòng khách và phòng ngủ sang trọng.	62	4	3100000.00	3100000.00	10	2790000.00	t	t	850	89	26	4.8	76	VERIFIED_STAY	f	10	FREE_24H	2026-11-24 13:43:15.731199+07	8	Premier Family Suite	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
13	1	\N	Cho thuê Presidential Penthouse 360 siêu đẹp	\N	Khách Sạn Mường Thanh Luxury Huế	HOTEL	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #4"}]		Wifi 5G, Điều hòa, Smart TV 75 inch, Minibar, Phòng họp mini, Jacuzzi, Ban công panorama	Penthouse Tổng Thống VIP với ban công panorama 360 độ ngắm toàn thành phố.	75	4	0.00	3000000.00	0	3000000.00	t	t	0	0	0	5	0	Tiêu chuẩn	f	5	FREE_24H	2026-09-27 14:18:47.054609+07	6	Presidential Penthouse 360	t	8	\N	0	NONE	\N	0.00	2026-12-13 16:24:19.632255	\N	\N	1
14	1	\N	Cho thuê Deluxe King View Sông Hương siêu đẹp	\N	Khách Sạn Mường Thanh Luxury Huế	HOTEL	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_3_1cb2da8c.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]		Wifi 5G, Điều hòa, Smart TV 55 inch, Minibar, Bồn tắm nằm, Ban công, Quạt Trần, Bãi Đỗ Xe, Điều Hòa 2 Chiều, Wifi 5G Siêu Tốc	Phòng Deluxe view sông thơ mộng, bồn tắm nằm cao cấp.	34	2	0.00	750000.00	0	750000.00	t	t	0	0	0	5	0	NEW_LISTING	f	5	FREE_24H	2026-09-27 14:20:05.837751+07	3	Deluxe King View Sông Hương	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
15	1	\N	Cho thuê Executive Business Suite siêu đẹp	\N	Khách Sạn Mường Thanh Luxury Huế	HOTEL	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]		Wifi 5G, Điều hòa 2 chiều, TV 55 inch, Minibar, Bàn làm việc, Bồn tắm, Wifi 5G Siêu Tốc, Bãi Đỗ Xe, Quạt Trần	Phòng Executive tầng cao dành cho chuyên gia và doanh nhân.	40	2	0.00	950000.00	0	950000.00	t	t	0	0	0	5	0	NEW_LISTING	f	5	FREE_24H	2026-09-27 15:39:25.705732+07	4	Executive Business Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
19	9	46	Urban Studio City View – Saigon Skyline Serviced Residence	201	Saigon Skyline Serviced Residence	RENTAL_HOUSE	Urban Studio City View	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	32	2	950000.00	1033000.00	8	950000.00	t	t	495	29	48	4.8	164	VERIFIED_STAY	t	10	FREE_24H	2026-11-24 13:43:16.808915+07	10	Urban Studio City View	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
23	10	61	Garden View Wooden Bungalow – Đà Lạt Pine Valley Villa & Homestay	301	Đà Lạt Pine Valley Villa & Homestay	HOMESTAY	Garden View Wooden Bungalow	http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Bồn tắm gỗ, Sân vườn riêng, Ban công, Khu BBQ, Smart TV	Bungalow độc lập giữa vườn cẩm tú cầu, có bồn tắm ngâm thảo dược.	42	3	1250000.00	1420000.00	12	1250000.00	t	t	323	87	60	4.9	89	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:18.123014+07	14	Garden View Wooden Bungalow	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
24	10	65	Pine Valley Private Villa 3BR – Đà Lạt Pine Valley Villa & Homestay	401	Đà Lạt Pine Valley Villa & Homestay	HOMESTAY	Pine Valley Private Villa 3BR	http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, 3 Phòng ngủ, Lò sưởi, Bếp riêng, Sân BBQ, View thung lũng, Bãi đỗ ô tô	Biệt thự nguyên căn 3 phòng ngủ dành cho gia đình hoặc nhóm bạn nghỉ dưỡng Đà Lạt.	140	6	3600000.00	4235000.00	15	3600000.00	t	t	852	62	47	5	63	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:18.227828+07	15	Pine Valley Private Villa 3BR	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
29	12	81	Emerald Panorama Suite – Ha Long Emerald Bay Hotel	301	Ha Long Emerald Bay Hotel	HOTEL	Emerald Panorama Suite	http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Ban công view Vịnh, Bồn tắm, Minibar, Hồ bơi, Sky Bar	Suite tầng cao tầm nhìn toàn cảnh Vịnh Hạ Long và cầu Bãi Cháy về đêm.	56	3	2350000.00	2733000.00	14	2350000.00	t	t	886	36	27	4.9	67	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:20.454227+07	20	Emerald Panorama Suite	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
30	13	84	Mediterranean Sea Breeze – Nha Trang Coastal Homestay & Bistro	201	Nha Trang Coastal Homestay & Bistro	HOMESTAY	Mediterranean Sea Breeze	http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Ban công đón gió biển, Smart TV, Café sáng miễn phí	Phòng phong cách Santorini trắng xanh tươi trẻ, tặng 2 ly café Bistro mỗi sáng.	28	2	780000.00	867000.00	10	780000.00	t	t	636	39	19	4.8	115	VERIFIED_STAY	t	10	FREE_24H	2026-11-24 13:43:21.369335+07	21	Mediterranean Sea Breeze	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
31	13	88	Coastal Family Loft – Nha Trang Coastal Homestay & Bistro	301	Nha Trang Coastal Homestay & Bistro	HOMESTAY	Coastal Family Loft	http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, 2 Giường lớn, Góc bếp nhỏ, Ban công, Smart TV, Thuê xe máy	Phòng gia đình 2 giường lớn phù hợp nhóm bạn đi biển Nha Trang.	48	4	1480000.00	1682000.00	12	1480000.00	t	t	917	43	53	4.9	61	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:21.499758+07	22	Coastal Family Loft	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
34	4	98	Luxury King Suite – Hoan Luxury Hotel Hà Nội	201	Hoan Luxury Hotel Hà Nội	HOTEL	Luxury King Suite	http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet, Bãi đỗ ô tô	Phòng Suite cao cấp với thiết kế tân cổ điển thanh lịch.	42	2	1350000.00	1534000.00	12	1350000.00	t	t	811	24	63	4.8	64	VERIFIED_STAY	t	10	FREE_24H	2026-11-24 13:43:22.98633+07	25	Luxury King Suite	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
35	4	102	Executive Corner Suite – Hoan Luxury Hotel Hà Nội	301	Hoan Luxury Hotel Hà Nội	HOTEL	Executive Corner Suite	http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, 2 Mặt thoáng, Bồn tắm Jacuzzi, Phòng khách, Minibar	Phòng góc 2 mặt kính rộng thoáng với khu tiếp khách riêng.	58	3	2100000.00	2471000.00	15	2100000.00	t	t	191	67	21	4.9	31	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:23.077728+07	26	Executive Corner Suite	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
36	7	104	Old Quarter Classic – Hà Thành Grand Hotel	201	Hà Thành Grand Hotel	HOTEL	Old Quarter Classic	http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, View phố cổ, Smart TV, Minibar, Ăn sáng Buffet	Phòng phong cách Đông Dương ngay trung tâm Hoàn Kiếm, đi bộ ra Hồ Gươm.	32	2	1200000.00	1333000.00	10	1200000.00	t	t	510	81	68	4.9	95	TOP_RATED	t	10	FREE_24H	2026-11-24 13:43:23.759354+07	27	Old Quarter Classic	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
27	11	74	Grand Island Pool Villa – Pearl Island Beach Resort Phú Quốc	401	Pearl Island Beach Resort Phú Quốc	HOTEL	Grand Island Pool Villa	http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Hồ bơi riêng 35m², 2 Phòng ngủ lớn, Phòng khách, Bếp, Quản gia riêng	Biệt thự hồ bơi cao cấp nhất khu nghỉ dưỡng với dịch vụ quản gia riêng 24/7.	135	6	6200000.00	6200000.00	20	4960000.00	t	t	659	74	20	5	39	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:19.420987+07	18	Grand Island Pool Villa	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
32	3	91	Standard City Double – Khách Sạn Sơn Lam Boutique	201	Khách Sạn Sơn Lam Boutique	HOTEL	Standard City Double	http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Smart TV, Bàn làm việc, Thang máy, Lễ tân 24/7	Phòng tiêu chuẩn gọn gàng sạch sẽ ngay trung tâm Cầu Giấy, phù hợp khách công tác.	26	2	650000.00	650000.00	10	585000.00	t	t	628	83	12	4.7	52	VERIFIED_STAY	t	10	FREE_24H	2026-11-24 13:43:22.297573+07	23	Standard City Double	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
33	3	95	Deluxe Balcony King – Khách Sạn Sơn Lam Boutique	301	Khách Sạn Sơn Lam Boutique	HOTEL	Deluxe Balcony King	http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Ban công, Bồn tắm, Minibar, Smart TV, Ăn sáng	Phòng Deluxe có ban công thoáng mát, nội thất gỗ ấm áp sang trọng.	35	2	980000.00	980000.00	12	862400.00	t	t	684	71	21	4.8	38	VERIFIED_STAY	f	10	FREE_24H	2026-11-24 13:43:22.419919+07	24	Deluxe Balcony King	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
37	7	108	Grand Opera Suite – Hà Thành Grand Hotel	301	Hà Thành Grand Hotel	HOTEL	Grand Opera Suite	http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Wifi 5G, Điều hòa, Ban công phố Lý Thường Kiệt, Bồn tắm, Sky Bar, Đưa đón sân bay	Suite hạng sang nhìn ra kiến trúc Pháp cổ tuyệt đẹp của quận Hoàn Kiếm.	55	3	2450000.00	2882000.00	15	2450000.00	t	t	218	60	68	5	47	TOP_RATED	f	10	FREE_24H	2026-11-24 13:43:23.878885+07	28	Grand Opera Suite	t	10	\N	\N	\N	\N	\N	\N	\N	\N	1
38	14	111	Deluxe Panorama – Sapa Cloud Horizon Resort	\N	Sapa Cloud Horizon Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	34	2	1450000.00	1450000.00	20	1160000.00	t	t	281	86	55	4.94	13	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:04.865275+07	29	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
39	14	114	Premier Executive Suite – Sapa Cloud Horizon Resort	\N	Sapa Cloud Horizon Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	52	3	2100000.00	2100000.00	0	2100000.00	t	t	981	44	20	4.91	48	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:05.044645+07	30	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
40	14	117	Grand Signature Villa – Sapa Cloud Horizon Resort	\N	Sapa Cloud Horizon Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	85	4	3120000.00	3120000.00	0	3120000.00	t	t	773	63	37	4.87	45	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:05.225443+07	31	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
41	15	120	Deluxe Panorama – Bản Cát Cát Timber Homestay	\N	Bản Cát Cát Timber Homestay	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	34	2	750000.00	750000.00	12	660000.00	t	t	370	45	33	4.92	32	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:05.573795+07	32	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
42	15	123	Premier Executive Suite – Bản Cát Cát Timber Homestay	\N	Bản Cát Cát Timber Homestay	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	52	3	1090000.00	1090000.00	10	981000.00	t	t	1079	33	16	4.9	37	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:05.764956+07	33	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
43	15	126	Grand Signature Villa – Bản Cát Cát Timber Homestay	\N	Bản Cát Cát Timber Homestay	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	85	4	1610000.00	1610000.00	15	1368000.00	t	t	857	79	10	4.68	21	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:05.965439+07	34	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
44	16	129	Deluxe Panorama – Tràng An Lotus Retreat & Spa	\N	Tràng An Lotus Retreat & Spa	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	34	2	1350000.00	1350000.00	10	1215000.00	t	t	994	117	25	4.83	21	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:06.284802+07	35	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
45	16	132	Premier Executive Suite – Tràng An Lotus Retreat & Spa	\N	Tràng An Lotus Retreat & Spa	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	52	3	1960000.00	1960000.00	10	1764000.00	t	t	1217	89	68	4.76	27	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:06.452022+07	36	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
46	16	135	Grand Signature Villa – Tràng An Lotus Retreat & Spa	\N	Tràng An Lotus Retreat & Spa	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	85	4	2900000.00	2900000.00	15	2465000.00	t	t	559	16	71	4.68	45	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:06.629463+07	37	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
47	17	138	Deluxe Panorama – Tam Cốc Valley Eco Lodge	\N	Tam Cốc Valley Eco Lodge	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	34	2	820000.00	820000.00	0	820000.00	t	t	667	63	56	4.96	15	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:06.972941+07	38	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
48	17	141	Premier Executive Suite – Tam Cốc Valley Eco Lodge	\N	Tam Cốc Valley Eco Lodge	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	52	3	1190000.00	1190000.00	10	1071000.00	t	t	680	94	71	4.8	16	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:07.14073+07	39	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
49	17	144	Grand Signature Villa – Tam Cốc Valley Eco Lodge	\N	Tam Cốc Valley Eco Lodge	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	85	4	1760000.00	1760000.00	10	1584000.00	t	t	456	68	34	4.78	12	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:07.310421+07	40	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
50	18	147	Deluxe Panorama – Lan Hạ Bay Grand Hotel	\N	Lan Hạ Bay Grand Hotel	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	34	2	1650000.00	1650000.00	0	1650000.00	t	t	359	115	26	4.91	48	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:07.644937+07	41	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
51	18	150	Premier Executive Suite – Lan Hạ Bay Grand Hotel	\N	Lan Hạ Bay Grand Hotel	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	52	3	2390000.00	2390000.00	0	2390000.00	t	t	704	28	56	4.98	47	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:07.830826+07	42	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
52	18	153	Grand Signature Villa – Lan Hạ Bay Grand Hotel	\N	Lan Hạ Bay Grand Hotel	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	85	4	3550000.00	3550000.00	10	3195000.00	t	t	406	62	48	4.75	14	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:08.007221+07	43	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
53	19	156	Deluxe Panorama – Cát Bà Cliffside Residence	\N	Cát Bà Cliffside Residence	RENTAL_HOUSE	Deluxe Panorama	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	34	2	1950000.00	1950000.00	20	1560000.00	t	t	1348	103	20	4.68	20	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:08.32855+07	44	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
54	19	159	Premier Executive Suite – Cát Bà Cliffside Residence	\N	Cát Bà Cliffside Residence	RENTAL_HOUSE	Premier Executive Suite	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	52	3	2830000.00	2830000.00	0	2830000.00	t	t	459	121	15	4.68	30	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:08.516386+07	45	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
55	19	162	Grand Signature Villa – Cát Bà Cliffside Residence	\N	Cát Bà Cliffside Residence	RENTAL_HOUSE	Grand Signature Villa	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	85	4	4190000.00	4190000.00	10	3771000.00	t	t	246	82	56	4.95	17	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:08.698694+07	46	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
56	20	165	Deluxe Panorama – Mộc Châu Tea Hill Boutique Resort	\N	Mộc Châu Tea Hill Boutique Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	34	2	1150000.00	1150000.00	12	1012000.00	t	t	646	20	46	4.7	25	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:09.040594+07	47	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
57	20	168	Premier Executive Suite – Mộc Châu Tea Hill Boutique Resort	\N	Mộc Châu Tea Hill Boutique Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	52	3	1670000.00	1670000.00	15	1420000.00	t	t	424	108	52	4.65	26	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:09.216703+07	48	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
58	20	171	Grand Signature Villa – Mộc Châu Tea Hill Boutique Resort	\N	Mộc Châu Tea Hill Boutique Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	85	4	2470000.00	2470000.00	20	1976000.00	t	t	160	27	31	4.9	34	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:09.414472+07	49	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
59	21	174	Deluxe Panorama – Bản Giốc Waterfall Heritage Lodge	\N	Bản Giốc Waterfall Heritage Lodge	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	34	2	980000.00	980000.00	0	980000.00	t	t	771	52	43	4.75	28	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:09.765792+07	50	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
60	21	177	Premier Executive Suite – Bản Giốc Waterfall Heritage Lodge	\N	Bản Giốc Waterfall Heritage Lodge	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	52	3	1420000.00	1420000.00	12	1250000.00	t	t	474	124	29	4.92	10	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:09.936337+07	51	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
61	21	180	Grand Signature Villa – Bản Giốc Waterfall Heritage Lodge	\N	Bản Giốc Waterfall Heritage Lodge	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	85	4	2110000.00	2110000.00	12	1857000.00	t	t	1051	85	13	4.91	44	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:10.12947+07	52	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
62	22	183	Deluxe Panorama – Hà Giang Stone Plateau Retreat	\N	Hà Giang Stone Plateau Retreat	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	34	2	780000.00	780000.00	0	780000.00	t	t	756	67	40	4.92	42	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:10.464469+07	53	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
63	22	186	Premier Executive Suite – Hà Giang Stone Plateau Retreat	\N	Hà Giang Stone Plateau Retreat	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	52	3	1130000.00	1130000.00	20	904000.00	t	t	1292	57	37	4.94	35	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:10.657541+07	54	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
64	22	189	Grand Signature Villa – Hà Giang Stone Plateau Retreat	\N	Hà Giang Stone Plateau Retreat	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	85	4	1680000.00	1680000.00	10	1512000.00	t	t	803	84	47	4.94	20	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:10.834382+07	55	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
65	23	192	Deluxe Panorama – Kinh Bắc Executive Hotel & Suites	\N	Kinh Bắc Executive Hotel & Suites	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	34	2	1050000.00	1050000.00	0	1050000.00	t	t	353	84	64	4.75	28	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:11.181583+07	56	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
66	23	195	Premier Executive Suite – Kinh Bắc Executive Hotel & Suites	\N	Kinh Bắc Executive Hotel & Suites	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	52	3	1520000.00	1520000.00	12	1338000.00	t	t	318	76	65	4.81	41	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:11.357794+07	57	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
67	23	198	Grand Signature Villa – Kinh Bắc Executive Hotel & Suites	\N	Kinh Bắc Executive Hotel & Suites	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	85	4	2260000.00	2260000.00	15	1921000.00	t	t	588	51	24	4.7	26	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:11.531812+07	58	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
68	24	201	Deluxe Panorama – Thanh Thủy Mineral Onsen Resort	\N	Thanh Thủy Mineral Onsen Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	34	2	1550000.00	1550000.00	15	1318000.00	t	t	862	14	47	4.71	37	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:11.841182+07	59	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
69	24	204	Premier Executive Suite – Thanh Thủy Mineral Onsen Resort	\N	Thanh Thủy Mineral Onsen Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	52	3	2250000.00	2250000.00	20	1800000.00	t	t	168	82	58	4.86	13	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:12.025276+07	60	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
70	24	207	Grand Signature Villa – Thanh Thủy Mineral Onsen Resort	\N	Thanh Thủy Mineral Onsen Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	85	4	3330000.00	3330000.00	10	2997000.00	t	t	948	86	66	4.92	35	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:12.199221+07	61	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
71	25	210	Deluxe Panorama – Pù Luông Terraced Valley Resort	\N	Pù Luông Terraced Valley Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	34	2	1420000.00	1420000.00	15	1207000.00	t	t	397	116	21	4.94	44	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:12.554862+07	62	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
72	25	213	Premier Executive Suite – Pù Luông Terraced Valley Resort	\N	Pù Luông Terraced Valley Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	52	3	2060000.00	2060000.00	12	1813000.00	t	t	1172	44	8	4.73	16	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:12.738693+07	63	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
73	25	216	Grand Signature Villa – Pù Luông Terraced Valley Resort	\N	Pù Luông Terraced Valley Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	85	4	3050000.00	3050000.00	0	3050000.00	t	t	615	20	37	4.83	27	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:12.918195+07	64	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
74	26	219	Deluxe Panorama – Cửa Lò Pearl Bay Hotel & Spa	\N	Cửa Lò Pearl Bay Hotel & Spa	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	34	2	1120000.00	1120000.00	20	896000.00	t	t	1243	91	27	4.68	9	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:13.289506+07	65	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
75	26	222	Premier Executive Suite – Cửa Lò Pearl Bay Hotel & Spa	\N	Cửa Lò Pearl Bay Hotel & Spa	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	52	3	1620000.00	1620000.00	20	1296000.00	t	t	958	18	40	4.71	23	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:13.503221+07	66	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
76	26	225	Grand Signature Villa – Cửa Lò Pearl Bay Hotel & Spa	\N	Cửa Lò Pearl Bay Hotel & Spa	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	85	4	2410000.00	2410000.00	0	2410000.00	t	t	1256	66	22	4.77	25	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:13.72775+07	67	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
77	27	228	Deluxe Panorama – Phong Nha Jungle Riverside Resort	\N	Phong Nha Jungle Riverside Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	34	2	1280000.00	1280000.00	0	1280000.00	t	t	230	46	54	4.71	24	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:14.104061+07	68	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
78	27	231	Premier Executive Suite – Phong Nha Jungle Riverside Resort	\N	Phong Nha Jungle Riverside Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	52	3	1860000.00	1860000.00	15	1581000.00	t	t	729	65	53	4.75	47	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:14.321905+07	69	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
79	27	234	Grand Signature Villa – Phong Nha Jungle Riverside Resort	\N	Phong Nha Jungle Riverside Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	85	4	2750000.00	2750000.00	0	2750000.00	t	t	225	117	29	4.91	42	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:14.511304+07	70	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
80	28	237	Deluxe Panorama – Hội An Lantern Riverfront Resort	\N	Hội An Lantern Riverfront Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	34	2	1720000.00	1720000.00	10	1548000.00	t	t	738	18	18	4.95	32	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:14.848824+07	71	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
81	28	240	Premier Executive Suite – Hội An Lantern Riverfront Resort	\N	Hội An Lantern Riverfront Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	52	3	2490000.00	2490000.00	15	2116000.00	t	t	666	12	17	4.97	17	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:15.034064+07	72	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
82	28	243	Grand Signature Villa – Hội An Lantern Riverfront Resort	\N	Hội An Lantern Riverfront Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	85	4	3700000.00	3700000.00	15	3145000.00	t	t	1231	51	37	4.8	22	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:15.226116+07	73	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
83	29	246	Deluxe Panorama – Măng Đen Pine Mist Villa & Homestay	\N	Măng Đen Pine Mist Villa & Homestay	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	34	2	890000.00	890000.00	15	756000.00	t	t	883	92	18	4.81	21	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:15.556564+07	74	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
84	29	249	Premier Executive Suite – Măng Đen Pine Mist Villa & Homestay	\N	Măng Đen Pine Mist Villa & Homestay	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	52	3	1290000.00	1290000.00	0	1290000.00	t	t	196	115	30	4.93	20	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:15.747339+07	75	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
85	29	252	Grand Signature Villa – Măng Đen Pine Mist Villa & Homestay	\N	Măng Đen Pine Mist Villa & Homestay	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	85	4	1910000.00	1910000.00	10	1719000.00	t	t	1223	56	36	4.97	18	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:15.93554+07	76	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
86	30	255	Deluxe Panorama – Quy Nhơn Kỳ Co Cliffside Resort	\N	Quy Nhơn Kỳ Co Cliffside Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	34	2	1880000.00	1880000.00	0	1880000.00	t	t	468	28	33	4.9	43	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:16.321259+07	77	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
87	30	258	Premier Executive Suite – Quy Nhơn Kỳ Co Cliffside Resort	\N	Quy Nhơn Kỳ Co Cliffside Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	52	3	2730000.00	2730000.00	15	2320000.00	t	t	401	87	58	4.65	34	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:16.528137+07	78	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
88	30	261	Grand Signature Villa – Quy Nhơn Kỳ Co Cliffside Resort	\N	Quy Nhơn Kỳ Co Cliffside Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	85	4	4040000.00	4040000.00	15	3434000.00	t	t	1031	107	44	4.76	7	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:16.716204+07	79	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
89	31	264	Deluxe Panorama – Eo Gió Coastal Boutique Hotel	\N	Eo Gió Coastal Boutique Hotel	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	34	2	1080000.00	1080000.00	0	1080000.00	t	t	734	117	18	4.71	21	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:17.141572+07	80	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
90	31	267	Premier Executive Suite – Eo Gió Coastal Boutique Hotel	\N	Eo Gió Coastal Boutique Hotel	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	52	3	1570000.00	1570000.00	0	1570000.00	t	t	789	24	19	4.71	41	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:17.342919+07	81	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
91	31	270	Grand Signature Villa – Eo Gió Coastal Boutique Hotel	\N	Eo Gió Coastal Boutique Hotel	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	85	4	2320000.00	2320000.00	0	2320000.00	t	t	575	111	26	4.65	20	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:17.552267+07	82	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
92	32	273	Deluxe Panorama – Gành Đá Đĩa Oceanfront Resort	\N	Gành Đá Đĩa Oceanfront Resort	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	34	2	1360000.00	1360000.00	10	1224000.00	t	t	231	120	25	4.85	37	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:17.947118+07	83	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
93	32	276	Premier Executive Suite – Gành Đá Đĩa Oceanfront Resort	\N	Gành Đá Đĩa Oceanfront Resort	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	52	3	1970000.00	1970000.00	0	1970000.00	t	t	1228	52	45	4.78	44	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:18.127626+07	84	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
94	32	279	Grand Signature Villa – Gành Đá Đĩa Oceanfront Resort	\N	Gành Đá Đĩa Oceanfront Resort	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	85	4	2920000.00	2920000.00	0	2920000.00	t	t	776	75	31	4.78	39	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:18.315986+07	85	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
95	33	282	Deluxe Panorama – Ban Mê Coffee Garden Lodge	\N	Ban Mê Coffee Garden Lodge	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	34	2	760000.00	760000.00	0	760000.00	t	t	1210	102	63	4.89	42	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:18.64728+07	86	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
96	33	285	Premier Executive Suite – Ban Mê Coffee Garden Lodge	\N	Ban Mê Coffee Garden Lodge	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	52	3	1100000.00	1100000.00	15	935000.00	t	t	1066	20	31	4.77	11	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:18.818194+07	87	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
97	33	288	Grand Signature Villa – Ban Mê Coffee Garden Lodge	\N	Ban Mê Coffee Garden Lodge	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	85	4	1630000.00	1630000.00	0	1630000.00	t	t	1056	108	29	4.92	36	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:18.992225+07	88	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
98	34	291	Deluxe Panorama – Bãi Sau Grand Marina Hotel	\N	Bãi Sau Grand Marina Hotel	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	34	2	1520000.00	1520000.00	0	1520000.00	t	t	1219	78	15	4.92	18	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:19.317469+07	89	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
99	34	294	Premier Executive Suite – Bãi Sau Grand Marina Hotel	\N	Bãi Sau Grand Marina Hotel	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	52	3	2200000.00	2200000.00	0	2200000.00	t	t	668	13	64	4.83	24	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:19.49987+07	90	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
100	34	297	Grand Signature Villa – Bãi Sau Grand Marina Hotel	\N	Bãi Sau Grand Marina Hotel	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	85	4	3270000.00	3270000.00	0	3270000.00	t	t	392	101	49	4.68	43	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:19.673032+07	91	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
101	35	300	Deluxe Panorama – Trị An Lakefront Glamping & Villa	\N	Trị An Lakefront Glamping & Villa	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	34	2	960000.00	960000.00	0	960000.00	t	t	657	58	40	4.82	43	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:19.987988+07	92	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
102	35	303	Premier Executive Suite – Trị An Lakefront Glamping & Villa	\N	Trị An Lakefront Glamping & Villa	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	52	3	1390000.00	1390000.00	0	1390000.00	t	t	436	81	38	4.67	27	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:20.161287+07	93	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
103	35	306	Grand Signature Villa – Trị An Lakefront Glamping & Villa	\N	Trị An Lakefront Glamping & Villa	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	85	4	2060000.00	2060000.00	10	1854000.00	t	t	200	27	18	4.74	27	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:20.333201+07	94	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
104	36	309	Deluxe Panorama – Núi Bà Đen Sunrise Boutique Hotel	\N	Núi Bà Đen Sunrise Boutique Hotel	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	34	2	880000.00	880000.00	15	748000.00	t	t	441	125	42	4.95	13	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:20.660745+07	95	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
105	36	312	Premier Executive Suite – Núi Bà Đen Sunrise Boutique Hotel	\N	Núi Bà Đen Sunrise Boutique Hotel	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	52	3	1280000.00	1280000.00	20	1024000.00	t	t	1308	27	28	4.66	18	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:20.834406+07	96	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
106	36	315	Grand Signature Villa – Núi Bà Đen Sunrise Boutique Hotel	\N	Núi Bà Đen Sunrise Boutique Hotel	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	85	4	1890000.00	1890000.00	10	1701000.00	t	t	893	65	37	4.83	15	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:21.013851+07	97	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
107	37	318	Deluxe Panorama – Ninh Kiều Riverside Heritage Hotel	\N	Ninh Kiều Riverside Heritage Hotel	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	34	2	1240000.00	1240000.00	0	1240000.00	t	t	786	28	23	4.66	12	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:21.355074+07	98	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
108	37	321	Premier Executive Suite – Ninh Kiều Riverside Heritage Hotel	\N	Ninh Kiều Riverside Heritage Hotel	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	52	3	1800000.00	1800000.00	15	1530000.00	t	t	229	57	42	4.93	17	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:21.537379+07	99	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
109	37	324	Grand Signature Villa – Ninh Kiều Riverside Heritage Hotel	\N	Ninh Kiều Riverside Heritage Hotel	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	85	4	2670000.00	2670000.00	12	2350000.00	t	t	1427	70	60	4.86	45	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:21.740814+07	100	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
110	38	327	Deluxe Panorama – Sa Đéc Flower Village Eco Resort	\N	Sa Đéc Flower Village Eco Resort	HOMESTAY	Deluxe Panorama	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	34	2	790000.00	790000.00	20	632000.00	t	t	1335	58	67	4.76	26	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:22.09284+07	101	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
111	38	330	Premier Executive Suite – Sa Đéc Flower Village Eco Resort	\N	Sa Đéc Flower Village Eco Resort	HOMESTAY	Premier Executive Suite	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	52	3	1150000.00	1150000.00	12	1012000.00	t	t	584	78	22	4.93	9	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:22.284107+07	102	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
112	38	333	Grand Signature Villa – Sa Đéc Flower Village Eco Resort	\N	Sa Đéc Flower Village Eco Resort	HOMESTAY	Grand Signature Villa	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	85	4	1700000.00	1700000.00	15	1445000.00	t	t	1279	87	49	4.91	36	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:22.466968+07	103	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
113	39	336	Deluxe Panorama – Đất Mũi Mangrove Boutique Hotel	\N	Đất Mũi Mangrove Boutique Hotel	HOTEL	Deluxe Panorama	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	34	2	920000.00	920000.00	0	920000.00	t	t	764	43	67	4.81	33	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:22.809199+07	104	Deluxe Panorama	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
114	39	339	Premier Executive Suite – Đất Mũi Mangrove Boutique Hotel	\N	Đất Mũi Mangrove Boutique Hotel	HOTEL	Premier Executive Suite	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	52	3	1330000.00	1330000.00	15	1130000.00	t	t	1058	36	59	4.65	31	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:22.99412+07	105	Premier Executive Suite	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
115	39	342	Grand Signature Villa – Đất Mũi Mangrove Boutique Hotel	\N	Đất Mũi Mangrove Boutique Hotel	HOTEL	Grand Signature Villa	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	85	4	1980000.00	1980000.00	0	1980000.00	t	t	238	98	26	4.72	42	VERIFIED_STAY	f	5	FREE_24H	2026-12-27 10:13:23.206552+07	106	Grand Signature Villa	t	8	\N	\N	\N	\N	\N	\N	\N	\N	1
\.


--
-- Data for Name: ota_boost_orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ota_boost_orders (id, agent_id, amount_paid, boost_mode, created_at, duration_days, expires_at, extra_commission_percent, listing_id, order_code, package_code, package_label, payment_method, property_id, property_name, room_type_name, started_at, status) FROM stdin;
3	2	349000.00	PREPAID_PACKAGE	2026-12-13 16:22:16.661394	15	2026-12-28 16:22:16.658418	0	13	BST-13-736661	PKG_15D	Gói Đẩy Top 15 Ngày	HOST_WALLET	1	Khách Sạn Mường Thanh Luxury Huế	Cho thuê Presidential Penthouse 360 siêu đẹp	2026-12-13 16:22:16.658418	STOPPED
4	2	199000.00	PREPAID_PACKAGE	2026-12-13 16:24:19.640318	7	2026-12-20 16:24:19.632255	0	13	BST-13-859639	PKG_7D	Gói Đẩy Top 7 Ngày	VIETQR	1	Khách Sạn Mường Thanh Luxury Huế	Cho thuê Presidential Penthouse 360 siêu đẹp	2026-12-13 16:24:19.632255	STOPPED
\.


--
-- Data for Name: partner_tax_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.partner_tax_profiles (id, host_id, legal_name, entity_type, tax_code, tax_address, invoice_email, verification_status, bank_verification_status, updated_at) FROM stdin;
4	28	CÔNG TY TNHH ĐÀ LẠT PINE VALLEY VILLA & HOMESTAY	INDIVIDUAL	079188002314	Phường 3, TP. Đà Lạt, Lâm Đồng	bao.pinevalley@smartstay.vn	PENDING_VERIFY	VERIFIED	2026-12-27 15:50:57.01766+07
3	18	CÔNG TY TNHH HOAN LUXURY HOTEL HÀ NỘI	COMPANY	5801442018	Phường 10, TP. Đà Lạt, Lâm Đồng	hoan@gmail.com	VERIFIED	VERIFIED	2026-12-27 15:50:57.01766+07
2	20	HỘ KINH DOANH NU BOUTIQUE RESIDENCE TÂY HỒ	HOUSEHOLD	8245110923	Đường Võ Nguyên Giáp, Quận Sơn Trà, Đà Nẵng	nu@gmail.com	VERIFIED	VERIFIED	2026-12-27 15:50:57.01766+07
9	2	KHÁCH SẠN MƯỜNG THANH LUXURY HUẾ	HOUSEHOLD	0100112437	Phường Thuận Hoá, Thành phố Huế	muongthanhhue@gmail.com	VERIFIED	VERIFIED	2026-12-31 17:21:48.541682+07
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, transaction_id, idempotency_key, account_id, amount, currency, status, gateway_reference, created_at, updated_at) FROM stdin;
1	TX-VNPAY-001	IDEM-9410	105	4200000.00	VND	COMPLETED	VNPAY-REF-88910	2026-09-22 18:46:52.33794+07	2026-09-22 18:46:52.33794+07
2	TX-MOMO-002	IDEM-9301	106	8000000.00	VND	COMPLETED	MOMO-REF-77123	2026-09-21 18:46:52.339426+07	2026-09-21 18:46:52.339426+07
3	TX-STRIPE-003	IDEM-9205	107	12000000.00	VND	COMPLETED	ch_3Nxy123Stripe	2026-09-20 18:46:52.33974+07	2026-09-20 18:46:52.33974+07
\.


--
-- Data for Name: platform_daily_visitors; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.platform_daily_visitors (stat_date, visitor_id, first_path, device_type, first_seen_at) FROM stdin;
2026-12-30	verify_visitor_001	/destinations	DESKTOP	2026-12-30 17:21:15.588396
2026-12-30	v_my9zk64b_qsz6iofu	/	DESKTOP	2026-12-30 17:22:12.756004
2026-12-30	v_my9zm2td_xyg1kxzc	/	DESKTOP	2026-12-30 17:23:41.780797
2026-12-30	v_mya0ebib_6ine6fwk	/	DESKTOP	2026-12-30 17:45:39.407646
2026-12-31	v_mya0ebib_6ine6fwk	/	DESKTOP	2026-12-31 16:29:34.791552
2026-12-31	v_my9zk64b_qsz6iofu	/	DESKTOP	2026-12-31 18:03:06.394327
2027-01-02	v_my9zk64b_qsz6iofu	/	DESKTOP	2027-01-02 11:31:03.367452
2027-01-02	v_mydzwtiq_chs6tt8i	/	DESKTOP	2027-01-02 12:43:07.654358
2027-01-02	v_mydzx5kp_7w69lofb	/smartstay/admin	DESKTOP	2027-01-02 12:43:23.265157
2027-01-02	v_mydzy73h_c1vs7nu0	/	DESKTOP	2027-01-02 12:44:11.893654
2027-01-02	v_mydzzlpv_bsw6yyq3	/smart-stay-enterprise/agent	DESKTOP	2027-01-02 12:45:17.51228
2027-01-02	v_mye013dc_iilufzir	/profile	DESKTOP	2027-01-02 12:46:27.0485
2027-01-02	v_mye01wf4_cj2z0cae	/smart-stay-enterprise/agent	DESKTOP	2027-01-02 12:47:04.684215
2027-01-02	v_mye0379v_dkr7ucji	/smart-stay-enterprise/agent	DESKTOP	2027-01-02 12:48:05.405515
\.


--
-- Data for Name: platform_page_traffic; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.platform_page_traffic (page_key, page_label, sample_path, total_views, views_today, last_stat_date, updated_at) FROM stdin;
HOME	Trang chủ SmartStay	/	19157	8	2027-01-02	2027-01-02 12:44:11.898586
SEARCH	Tìm kiếm & Lọc phòng	/search	16991	3	2027-01-02	2027-01-02 12:44:13.41233
LISTING_DETAIL	Chi tiết hạng phòng & Cơ sở	/listings	18405	1	2027-01-02	2027-01-02 12:44:15.690041
BLOG	Cẩm nang & Tin tức Du lịch	/blog	5662	2	2027-01-02	2027-01-02 12:44:18.235959
DESTINATIONS	Khám phá Điểm đến Toàn quốc	/destinations	7790	2	2027-01-02	2027-01-02 12:44:20.216601
OTHER	Tài khoản, Ưu đãi & Trang khác	/profile	2848	13	2027-01-02	2027-01-02 12:48:05.410129
\.


--
-- Data for Name: platform_system_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.platform_system_settings (id, version, default_commission_rate, vat_tax_rate, currency, auto_payout_enabled, payout_hold_days, auto_approve_hotel_registration, max_voucher_discount_rate, support_email, support_hotline, vnpay_enabled, momo_enabled, zalopay_enabled, stripe_enabled, free_cancel_hours, penalty_percent, status_flag, created_at, invalidated_at, host_payout_time, no_show_cancel_host_payout_percent, senior_approval_threshold, require_senior_approval_for_bank_payout) FROM stdin;
4	4	5.00	8.00	VND	t	3	f	45.00	support@smartstay.vn	1900 8899	t	t	t	t	48	100	1	2026-09-26 18:45:09.437818+07	\N	18:00	40.00	5000000.00	f
\.


--
-- Data for Name: platform_traffic_daily; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.platform_traffic_daily (stat_date, page_views, unique_visitors, desktop_views, mobile_views, tablet_views, home_views, search_views, listing_views, destination_views, blog_views, other_views, updated_at) FROM stdin;
2026-12-01	1779	836	996	658	125	480	427	463	196	142	71	2026-12-30 17:20:02.718766
2026-12-02	1932	889	1082	715	135	522	464	502	213	155	76	2026-12-30 17:20:02.720052
2026-12-03	1932	869	1082	715	135	522	464	502	213	155	76	2026-12-30 17:20:02.720498
2026-12-04	2426	1067	1359	898	169	655	582	631	267	194	97	2026-12-30 17:20:02.720944
2026-12-05	2316	996	1297	857	162	625	556	602	255	185	93	2026-12-30 17:20:02.721414
2026-12-06	2442	1148	1368	904	170	659	586	635	269	195	98	2026-12-30 17:20:02.72184
2026-12-07	1999	920	1119	740	140	540	480	520	220	160	79	2026-12-30 17:20:02.722369
2026-12-08	2084	938	1167	771	146	563	500	542	229	167	83	2026-12-30 17:20:02.722863
2026-12-09	1989	875	1114	736	139	537	477	517	219	159	80	2026-12-30 17:20:02.72324
2026-12-10	1850	796	1036	685	129	500	444	481	204	148	73	2026-12-30 17:20:02.723607
2026-12-11	2504	1177	1402	926	176	676	601	651	275	200	101	2026-12-30 17:20:02.723982
2026-12-12	2741	1261	1535	1014	192	740	658	713	302	219	109	2026-12-30 17:20:02.724318
2026-12-13	2960	1332	1658	1095	207	799	710	770	326	237	118	2026-12-30 17:20:02.724687
2026-12-14	2177	958	1219	805	153	588	522	566	239	174	88	2026-12-30 17:20:02.725034
2026-12-15	2022	869	1132	748	142	546	485	526	222	162	81	2026-12-30 17:20:02.725522
2026-12-16	1939	911	1086	717	136	524	465	504	213	155	78	2026-12-30 17:20:02.725964
2026-12-17	2055	945	1151	760	144	555	493	534	226	164	83	2026-12-30 17:20:02.72626
2026-12-18	3049	1372	1707	1128	214	823	732	793	335	244	122	2026-12-30 17:20:02.726549
2026-12-19	3155	1388	1767	1167	221	852	757	820	347	252	127	2026-12-30 17:20:02.726855
2026-12-20	2992	1287	1676	1107	209	808	718	778	329	239	120	2026-12-30 17:20:02.727267
2026-12-21	2067	971	1158	765	144	558	496	537	227	165	84	2026-12-30 17:20:02.728464
2026-12-22	2090	961	1170	773	147	564	502	543	230	167	84	2026-12-30 17:20:02.728812
2026-12-23	2291	1031	1283	848	160	619	550	596	252	183	91	2026-12-30 17:20:02.72914
2026-12-24	2460	1082	1378	910	172	664	590	640	271	197	98	2026-12-30 17:20:02.729459
2026-12-25	3262	1403	1827	1207	228	881	783	848	359	261	130	2026-12-30 17:20:02.72975
2026-12-26	3021	1420	1692	1118	211	816	725	785	332	242	121	2026-12-30 17:20:02.730025
2026-12-27	2913	1340	1631	1078	204	787	699	757	320	233	117	2026-12-30 17:20:02.730315
2026-12-28	2303	1036	1290	852	161	622	553	599	253	184	92	2026-12-30 17:20:02.730743
2026-12-29	2528	1112	1416	935	177	683	607	657	278	202	101	2026-12-30 17:20:02.731093
2026-12-30	1533	651	871	557	105	430	361	391	167	120	64	2026-12-30 19:02:39.357439
2026-12-31	13	2	13	0	0	11	1	1	0	0	0	2026-12-31 18:03:32.259711
2027-01-02	29	8	29	0	0	8	3	1	2	2	13	2027-01-02 12:48:05.408179
\.


--
-- Data for Name: promotion_vouchers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.promotion_vouchers (id, code, discount_percent, max_discount, min_booking_value, scope_type, usage_limit_type, max_usage_count, used_count, valid_from, valid_until, status, applied_target_display, agent_id, property_id, created_at, campaign_name, description, geo_scope_type, target_feature, target_property_types, target_province_codes, target_province_names, target_regions, target_property_ids, target_property_names, target_ward_codes, target_ward_names, stackable_with_vip, valid_flag) FROM stdin;
17	MUONGTHANH15	15	300000.00	500000.00	ALL_ROOMS	LIMITED	50	3	2026-12-01	2026-12-31	EXPIRED	Toàn bộ tính năng · Toàn quốc (Apply All)	2	1	2026-12-05 12:55:51.205599+07	Toàn bộ phòng Khách Sạn Mường Thanh	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
19	SMARTSTAY10	10	300000.00	500000.00	ALL_ROOMS	LIMITED	500	12	2026-01-01	2026-12-31	EXPIRED	Toàn bộ tính năng · Toàn quốc (Apply All)	\N	\N	2026-12-13 14:38:05.469047+07	Ưu Đãi Toàn Quốc SmartStay (Apply All)	Áp dụng cho toàn bộ tính năng và toàn bộ tỉnh/thành trên hệ thống.	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
20	MIENTRUNG20	20	600000.00	1200000.00	ALL_ROOMS	LIMITED	300	28	2026-01-01	2026-12-31	EXPIRED	Đặt phòng lưu trú · Đà Nẵng, Huế, Khánh Hoà	\N	\N	2026-12-13 14:38:05.474836+07	Biển Xanh Miền Trung — Đà Nẵng, Huế & Khánh Hoà	Chiến dịch kích cầu đặt phòng nghỉ dưỡng tại Đà Nẵng, Huế và Khánh Hoà.	BY_PROVINCE	ROOM_BOOKING	HOTEL,RESORT,VILLA	48,46,56	Đà Nẵng,Huế,Khánh Hoà	\N	\N	\N	\N	\N	\N	1
21	BACFLASH15	15	450000.00	800000.00	ALL_ROOMS	LIMITED	250	19	2026-01-01	2026-12-31	EXPIRED	Flash Sale · Miền Bắc	\N	\N	2026-12-13 14:38:05.476706+07	Khám Phá Miền Bắc — Flash Sale Cuối Tuần	Giảm giá Flash Sale cuối tuần cho toàn bộ cơ sở khu vực Miền Bắc.	BY_REGION	FLASH_DEAL	ALL	\N	\N	NORTH	\N	\N	\N	\N	\N	1
22	LEASE_NAM12	12	1200000.00	3000000.00	ALL_ROOMS	LIMITED	150	7	2026-01-01	2026-12-31	EXPIRED	Thuê dài hạn · Miền Nam	\N	\N	2026-12-13 14:38:05.478339+07	Thuê Dài Hạn Miền Nam — TP.HCM & Cần Thơ	Hỗ trợ ưu đãi hợp đồng thuê dài hạn tại khu vực Miền Nam.	BY_REGION	LONG_TERM_LEASE	RENTAL_HOUSE,HOMESTAY	\N	\N	SOUTH	\N	\N	\N	\N	\N	1
23	SERVICE25	25	250000.00	300000.00	ALL_ROOMS	LIMITED	400	34	2026-01-01	2026-12-31	EXPIRED	Dịch vụ phụ trợ · Toàn quốc (Apply All)	\N	\N	2026-12-13 14:38:05.479899+07	Combo Dịch Vụ Đưa Đón & Spa Toàn Quốc	Giảm 25% cho các dịch vụ phụ trợ (đưa đón sân bay, ăn sáng, spa) trên toàn quốc.	ALL_VIETNAM	SERVICE_ADDON	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
24	VIPCLUB20	20	800000.00	800000.00	ALL_ROOMS	LIMITED	500	14	2026-01-01	2026-12-31	EXPIRED	Khách hàng VIP · Toàn quốc (Apply All)	\N	\N	2026-12-13 15:20:40.199078+07	Đặc Quyền Hội Viên VIP Club — Giảm 20% Toàn Sàn	Ưu đãi độc quyền dành riêng cho thành viên từ hạng VIP Bạc (Silver) trở lên.	ALL_VIETNAM	VIP_LOYALTY	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
6	DANANG15	15	600000.00	1500000.00	PROPERTY	LIMITED	100	18	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	22	8	2026-11-24 13:42:34.368682+07	Oceania Bay Resort & Spa Đà Nẵng	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
7	SAIGON10	10	400000.00	900000.00	PROPERTY	LIMITED	100	15	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	25	9	2026-11-24 13:43:16.639884+07	Saigon Skyline Serviced Residence	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
8	DALATCHILL	15	500000.00	1000000.00	PROPERTY	LIMITED	100	21	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	28	10	2026-11-24 13:43:17.815894+07	Đà Lạt Pine Valley Villa & Homestay	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
9	PHUQUOC20	20	1000000.00	2000000.00	PROPERTY	LIMITED	100	6	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	31	11	2026-11-24 13:43:19.018643+07	Pearl Island Beach Resort Phú Quốc	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
10	HALONG15	15	500000.00	1200000.00	PROPERTY	LIMITED	100	13	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	34	12	2026-11-24 13:43:20.180499+07	Ha Long Emerald Bay Hotel	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
11	NHATRANG12	12	350000.00	800000.00	PROPERTY	LIMITED	100	17	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	37	13	2026-11-24 13:43:21.206611+07	Nha Trang Coastal Homestay & Bistro	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
12	SONLAM10	10	250000.00	600000.00	PROPERTY	LIMITED	100	22	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	17	3	2026-11-24 13:43:22.138996+07	Khách Sạn Sơn Lam Boutique	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
13	HOANLUX15	15	450000.00	1200000.00	PROPERTY	LIMITED	100	15	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	18	4	2026-11-24 13:43:22.849586+07	Hoan Luxury Hotel Hà Nội	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
14	HANOIGRAND	12	500000.00	1000000.00	PROPERTY	LIMITED	100	21	2026-11-09	2027-05-23	ACTIVE	Toàn bộ tính năng · Toàn quốc (Apply All)	21	7	2026-11-24 13:43:23.623953+07	Hà Thành Grand Hotel	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
18	THU2026OLD	10	200000.00	300000.00	ALL_ROOMS	LIMITED	20	5	2026-10-01	2026-12-04	EXPIRED	Toàn bộ tính năng · Toàn quốc (Apply All)	2	1	2026-12-05 12:55:51.205599+07	Voucher quá hạn dùng để test VOUCHER_EXPIRE_SWEEP	\N	ALL_VIETNAM	ALL_FEATURES	ALL	\N	\N	\N	\N	\N	\N	\N	\N	1
\.


--
-- Data for Name: properties; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.properties (id, name, property_type, address, city, phone, total_rooms, agent_id, description, created_at, valid_flag) FROM stdin;
1	Khách Sạn Mường Thanh Luxury Huế	HOTEL	Số 56 Đường Lê Lợi, Tổ dân phố 1, Phường Thuận Hoá, Thành phố Huế (49135)	Huế	0234 382 5555	10	2	Khách sạn 4 sao cao cấp tọa lạc bên dòng sông Hương thơ mộng trung tâm Thành phố Huế, đầy đủ hồ bơi, nhà hàng và hội nghị.	2026-09-12 12:07:19.546312+07	1
14	Sapa Cloud Horizon Resort	HOTEL	Đường Mường Hoa, Phường Sa Pa, Lào Cai	Lào Cai	0912301001	9	101	Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	2026-12-27 10:12:24.873375+07	1
10	Đà Lạt Pine Valley Villa & Homestay	HOMESTAY	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	Lâm Đồng	0263 382 6677	10	28	Quần thể villa và homestay gỗ thông ẩn mình giữa rừng thông Đà Lạt, có sân vườn BBQ, lò sưởi và góc săn mây buổi sáng.	2026-11-24 13:42:32.58967+07	1
15	Bản Cát Cát Timber Homestay	HOMESTAY	Thôn Cát Cát, Xã Hoàng Liên, Lào Cai	Lào Cai	0912301002	9	102	Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	2026-12-27 10:13:05.328743+07	1
16	Tràng An Lotus Retreat & Spa	HOTEL	Xã Ninh Xuân, Hoa Lư, Ninh Bình	Ninh Bình	0912301003	9	103	Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	2026-12-27 10:13:06.064583+07	1
17	Tam Cốc Valley Eco Lodge	HOMESTAY	Bến thuyền Tam Cốc, Ninh Hải, Ninh Bình	Ninh Bình	0912301004	9	104	Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	2026-12-27 10:13:06.727228+07	1
18	Lan Hạ Bay Grand Hotel	HOTEL	Đường 1/4, Thị trấn Cát Bà, Hải Phòng	Hải Phòng	0912301005	9	105	Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	2026-12-27 10:13:07.405412+07	1
8	Oceania Bay Resort & Spa Đà Nẵng	HOTEL	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	Đà Nẵng	0236 395 8899	9	22	Khu nghỉ dưỡng 5 sao mặt biển Mỹ Khê với hồ bơi vô cực hướng biển, spa thảo dược và nhà hàng hải sản cao cấp.	2026-11-24 13:42:32.066553+07	1
19	Cát Bà Cliffside Residence	RENTAL_HOUSE	Bãi Cát Cò 2, Đặc khu Cát Hải, Hải Phòng	Hải Phòng	0912301006	9	106	Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	2026-12-27 10:13:08.10842+07	1
5	Khách Sạn 10J Heritage	HOTEL	Số 123 Đường Nguyễn Tri Phương, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	Hà Nội	024 3733 5522	10	19	Khách sạn gần khu di tích Hoàng Thành Thăng Long và Lăng Bác, không gian yên tĩnh và tiện nghi hiện đại.	2026-09-12 18:25:02.862335+07	1
6	Nu Boutique Residence Tây Hồ	RENTAL_HOUSE	Số 45 Phố Quảng An, Tổ dân phố 2, Phường Tây Hồ, Thành phố Hà Nội (11214)	Hà Nội	024 3718 9966	10	20	Khu căn hộ dịch vụ cao cấp view Hồ Tây lộng gió, thiết kế tối giản chuẩn Nhật, đầy đủ bếp riêng.	2026-09-12 19:04:25.360959+07	1
20	Mộc Châu Tea Hill Boutique Resort	HOTEL	Tiểu khu Chè Đồi, Mộc Châu, Sơn La	Sơn La	0912301007	9	107	Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	2026-12-27 10:13:08.803495+07	1
11	Pearl Island Beach Resort Phú Quốc	HOTEL	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	An Giang	0297 399 8855	9	31	Resort nghỉ dưỡng ven bãi Trường Phú Quốc nổi tiếng ngắm hoàng hôn đẹp nhất đảo ngọc, bãi biển riêng và hồ bơi tràn bờ.	2026-11-24 13:42:32.874735+07	1
9	Saigon Skyline Serviced Residence	RENTAL_HOUSE	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	Hồ Chí Minh	028 3822 9966	11	25	Tổ hợp căn hộ dịch vụ cao cấp ngay trung tâm Bến Thành, trang bị bếp từ, máy giặt riêng và phòng gym tầng thượng.	2026-11-24 13:42:32.313845+07	1
12	Ha Long Emerald Bay Hotel	HOTEL	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	Quảng Ninh	0203 384 9988	8	34	Khách sạn 4 sao trung tâm Bãi Cháy nhìn thẳng ra Vịnh Hạ Long kỳ quan, gần Sun World và cảng tàu du lịch quốc tế.	2026-11-24 13:42:33.14423+07	1
13	Nha Trang Coastal Homestay & Bistro	HOMESTAY	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	Khánh Hoà	0258 352 7788	7	37	Homestay phong cách Địa Trung Hải kết hợp Bistro café ngay trục đường biển Trần Phú Nha Trang, đi bộ 2 phút ra bãi tắm.	2026-11-24 13:42:33.432537+07	1
3	Khách Sạn Sơn Lam Boutique	HOTEL	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	Hà Nội	024 3791 6688	7	17	Khách sạn boutique hiện đại khu vực Cầu Giấy, thuận tiện di chuyển sân bay Nội Bài và trung tâm thương mại.	2026-09-12 14:16:54.039316+07	1
4	Hoan Luxury Hotel Hà Nội	HOTEL	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	Hà Nội	024 3664 8899	6	18	Khách sạn sang trọng phong cách Á-Âu với hệ thống phòng Suite cao cấp, bãi đỗ xe rộng rãi và lễ tân 24/7.	2026-09-12 14:30:28.01834+07	1
7	Hà Thành Grand Hotel	HOTEL	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	Hà Nội	024 3936 7788	7	21	Khách sạn trung tâm Hoàn Kiếm chỉ cách Hồ Gươm 5 phút đi bộ, nổi tiếng với bữa sáng buffet và Sky Bar.	2026-09-12 19:10:47.418913+07	1
21	Bản Giốc Waterfall Heritage Lodge	HOTEL	Xã Đàm Thủy, Trùng Khánh, Cao Bằng	Cao Bằng	0912301008	9	108	Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	2026-12-27 10:13:09.515463+07	1
22	Hà Giang Stone Plateau Retreat	HOMESTAY	Khu vực Cao nguyên đá, Tuyên Quang	Tuyên Quang	0912301009	9	109	Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	2026-12-27 10:13:10.233283+07	1
23	Kinh Bắc Executive Hotel & Suites	HOTEL	Đường Lý Thái Tổ, TP Bắc Ninh, Bắc Ninh	Bắc Ninh	0912301010	9	110	Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	2026-12-27 10:13:10.930965+07	1
24	Thanh Thủy Mineral Onsen Resort	HOTEL	Khu khoáng nóng Thanh Thủy, Phú Thọ	Phú Thọ	0912301011	9	111	Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	2026-12-27 10:13:11.628701+07	1
25	Pù Luông Terraced Valley Resort	HOTEL	Bản Đôn, Xã Thành Lâm, Thanh Hoá	Thanh Hoá	0912301012	9	112	Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	2026-12-27 10:13:12.319465+07	1
26	Cửa Lò Pearl Bay Hotel & Spa	HOTEL	Đường Bình Minh, Biển Cửa Lò, Nghệ An	Nghệ An	0912301013	9	113	Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	2026-12-27 10:13:13.03547+07	1
27	Phong Nha Jungle Riverside Resort	HOTEL	Bên bờ sông Son, Phong Nha, Quảng Trị	Quảng Trị	0912301014	9	114	Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	2026-12-27 10:13:13.85566+07	1
28	Hội An Lantern Riverfront Resort	HOTEL	Đường Huyền Trân Công Chúa, Hội An, Đà Nẵng	Đà Nẵng	0912301015	9	115	Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	2026-12-27 10:13:14.609454+07	1
29	Măng Đen Pine Mist Villa & Homestay	HOMESTAY	Đường Phạm Văn Đồng, Măng Đen, Quảng Ngãi	Quảng Ngãi	0912301016	9	116	Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	2026-12-27 10:13:15.323579+07	1
30	Quy Nhơn Kỳ Co Cliffside Resort	HOTEL	Bán đảo Phương Mai, Quy Nhơn, Gia Lai	Gia Lai	0912301017	9	117	Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	2026-12-27 10:13:16.058038+07	1
31	Eo Gió Coastal Boutique Hotel	HOTEL	Đường Xuân Diệu, Biển Quy Nhơn, Gia Lai	Gia Lai	0912301018	9	118	Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	2026-12-27 10:13:16.84896+07	1
32	Gành Đá Đĩa Oceanfront Resort	HOTEL	Đường Độc Lập, Tuy Hòa, Đắk Lắk	Đắk Lắk	0912301019	9	119	Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	2026-12-27 10:13:17.65542+07	1
33	Ban Mê Coffee Garden Lodge	HOMESTAY	Buôn Cô Thôn, Buôn Ma Thuột, Đắk Lắk	Đắk Lắk	0912301020	9	120	Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	2026-12-27 10:13:18.417804+07	1
34	Bãi Sau Grand Marina Hotel	HOTEL	Đường Thùy Vân, Vũng Tàu, Hồ Chí Minh	Hồ Chí Minh	0912301021	9	121	Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	2026-12-27 10:13:19.093656+07	1
35	Trị An Lakefront Glamping & Villa	HOMESTAY	Ven hồ Trị An, Vĩnh Cửu, Đồng Nai	Đồng Nai	0912301022	9	122	Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	2026-12-27 10:13:19.770826+07	1
36	Núi Bà Đen Sunrise Boutique Hotel	HOTEL	Đường 30/4, TP Tây Ninh, Tây Ninh	Tây Ninh	0912301023	9	123	Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	2026-12-27 10:13:20.431648+07	1
37	Ninh Kiều Riverside Heritage Hotel	HOTEL	Bến Ninh Kiều, Quận Ninh Kiều, Cần Thơ	Cần Thơ	0912301024	9	124	Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	2026-12-27 10:13:21.118476+07	1
38	Sa Đéc Flower Village Eco Resort	HOMESTAY	Làng hoa Tân Quy Đông, Sa Đéc, Đồng Tháp	Đồng Tháp	0912301025	9	125	Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	2026-12-27 10:13:21.849475+07	1
39	Đất Mũi Mangrove Boutique Hotel	HOTEL	Đường Trần Hưng Đạo, TP Cà Mau, Cà Mau	Cà Mau	0912301026	9	126	Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	2026-12-27 10:13:22.570631+07	1
\.


--
-- Data for Name: property_automation_configs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.property_automation_configs (id, auto_cancel_noshow_enabled, auto_cancel_unpaid_enabled, auto_checkout_enabled, created_at, default_check_in_time, default_check_out_time, late_checkin_grace_minutes, late_checkout_action, late_checkout_grace_minutes, pre_checkin_reminder_enabled, property_id, unpaid_hold_minutes, updated_at, updated_by, auto_assign_online_booking_enabled, online_booking_target_room_state) FROM stdin;
1	t	t	t	2026-11-24 14:57:02.311296	14:00	12:00	90	AUTO_CHECKOUT_AND_CLEANING	45	t	11	30	2026-11-24 14:57:02.418522	host_phuquoc	\N	\N
2	t	f	t	2026-11-30 11:21:16.342198	14:00	12:00	15	NOTIFY_OVERSTAY_ONLY	15	t	1	30	2026-12-27 16:51:21.559565	nhuan465	t	BOOKED_READY_CHECKIN
3	f	f	f	2026-12-13 16:39:08.401621	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	8	30	2026-12-13 16:39:08.401621	\N	t	BOOKED_READY_CHECKIN
4	f	f	f	2026-12-19 11:58:52.352787	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	10	30	2026-12-19 11:58:52.352787	\N	t	BOOKED_READY_CHECKIN
5	f	f	f	2026-12-19 12:30:20.408705	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	4	30	2026-12-19 12:30:20.408705	\N	t	BOOKED_READY_CHECKIN
6	f	f	f	2026-12-19 12:31:13.193094	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	7	30	2026-12-19 12:31:13.193094	\N	t	BOOKED_READY_CHECKIN
8	f	f	f	2026-12-21 16:25:41.815252	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	5	30	2026-12-21 16:25:41.815252	\N	t	BOOKED_READY_CHECKIN
9	f	f	f	2026-12-21 16:25:41.821079	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	6	30	2026-12-21 16:25:41.821079	\N	t	BOOKED_READY_CHECKIN
10	f	f	f	2026-12-21 16:25:41.82915	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	9	30	2026-12-21 16:25:41.82915	\N	t	BOOKED_READY_CHECKIN
11	f	f	f	2026-12-21 16:25:41.833619	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	12	30	2026-12-21 16:25:41.833619	\N	t	BOOKED_READY_CHECKIN
12	f	f	f	2026-12-21 16:25:41.837546	14:00	12:00	120	AUTO_CHECKOUT_AND_CLEANING	60	t	13	30	2026-12-21 16:25:41.837546	\N	t	BOOKED_READY_CHECKIN
7	t	f	t	2026-12-21 16:22:23.581141	14:00	12:00	30	AUTO_CHECKOUT_AND_CLEANING	0	t	3	30	2026-12-21 16:29:59.558452	host_an6564	t	BOOKED_READY_CHECKIN
13	t	t	t	2026-12-27 10:13:04.681852	14:00	12:00	180	NOTIFY_ONLY	60	t	14	30	2026-12-27 10:13:04.681852	host_sapa_cloud	t	BOOKED
14	t	t	t	2026-12-27 10:13:05.408446	14:00	12:00	180	NOTIFY_ONLY	60	t	15	30	2026-12-27 10:13:05.408446	host_sapa_catcat	t	BOOKED
15	t	t	t	2026-12-27 10:13:06.135189	14:00	12:00	180	NOTIFY_ONLY	60	t	16	30	2026-12-27 10:13:06.135189	host_ninhbinh_lotus	t	BOOKED
16	t	t	t	2026-12-27 10:13:06.808834	14:00	12:00	180	NOTIFY_ONLY	60	t	17	30	2026-12-27 10:13:06.808834	host_ninhbinh_tamcoc	t	BOOKED
17	t	t	t	2026-12-27 10:13:07.49081	14:00	12:00	180	NOTIFY_ONLY	60	t	18	30	2026-12-27 10:13:07.49081	host_haiphong_lanha	t	BOOKED
18	t	t	t	2026-12-27 10:13:08.17858	14:00	12:00	180	NOTIFY_ONLY	60	t	19	30	2026-12-27 10:13:08.17858	host_haiphong_villa	t	BOOKED
19	t	t	t	2026-12-27 10:13:08.878711	14:00	12:00	180	NOTIFY_ONLY	60	t	20	30	2026-12-27 10:13:08.878711	host_sonla_mocchau	t	BOOKED
20	t	t	t	2026-12-27 10:13:09.592086	14:00	12:00	180	NOTIFY_ONLY	60	t	21	30	2026-12-27 10:13:09.592086	host_caobang_bangioc	t	BOOKED
21	t	t	t	2026-12-27 10:13:10.310549	14:00	12:00	180	NOTIFY_ONLY	60	t	22	30	2026-12-27 10:13:10.310549	host_tuyenquang_plateau	t	BOOKED
22	t	t	t	2026-12-27 10:13:11.00649	14:00	12:00	180	NOTIFY_ONLY	60	t	23	30	2026-12-27 10:13:11.00649	host_bacninh_quanho	t	BOOKED
23	t	t	t	2026-12-27 10:13:11.69845	14:00	12:00	180	NOTIFY_ONLY	60	t	24	30	2026-12-27 10:13:11.69845	host_phutho_wyndham	t	BOOKED
24	t	t	t	2026-12-27 10:13:12.388313	14:00	12:00	180	NOTIFY_ONLY	60	t	25	30	2026-12-27 10:13:12.388313	host_thanhhoa_puluong	t	BOOKED
25	t	t	t	2026-12-27 10:13:13.129938	14:00	12:00	180	NOTIFY_ONLY	60	t	26	30	2026-12-27 10:13:13.129938	host_nghean_cualo	t	BOOKED
26	t	t	t	2026-12-27 10:13:13.936652	14:00	12:00	180	NOTIFY_ONLY	60	t	27	30	2026-12-27 10:13:13.936652	host_quangtri_phongnha	t	BOOKED
27	t	t	t	2026-12-27 10:13:14.689687	14:00	12:00	180	NOTIFY_ONLY	60	t	28	30	2026-12-27 10:13:14.689687	host_danang_hoian	t	BOOKED
28	t	t	t	2026-12-27 10:13:15.39746	14:00	12:00	180	NOTIFY_ONLY	60	t	29	30	2026-12-27 10:13:15.39746	host_quangngai_mangden	t	BOOKED
29	t	t	t	2026-12-27 10:13:16.150556	14:00	12:00	180	NOTIFY_ONLY	60	t	30	30	2026-12-27 10:13:16.150556	host_gialai_quynhon	t	BOOKED
30	t	t	t	2026-12-27 10:13:16.977299	14:00	12:00	180	NOTIFY_ONLY	60	t	31	30	2026-12-27 10:13:16.977299	host_gialai_eogio	t	BOOKED
31	t	t	t	2026-12-27 10:13:17.744042	14:00	12:00	180	NOTIFY_ONLY	60	t	32	30	2026-12-27 10:13:17.744042	host_daklak_phuyen	t	BOOKED
32	t	t	t	2026-12-27 10:13:18.495246	14:00	12:00	180	NOTIFY_ONLY	60	t	33	30	2026-12-27 10:13:18.495246	host_daklak_banme	t	BOOKED
33	t	t	t	2026-12-27 10:13:19.169591	14:00	12:00	180	NOTIFY_ONLY	60	t	34	30	2026-12-27 10:13:19.169591	host_hcm_vungtau	t	BOOKED
34	t	t	t	2026-12-27 10:13:19.845406	14:00	12:00	180	NOTIFY_ONLY	60	t	35	30	2026-12-27 10:13:19.845406	host_dongnai_trian	t	BOOKED
35	t	t	t	2026-12-27 10:13:20.508459	14:00	12:00	180	NOTIFY_ONLY	60	t	36	30	2026-12-27 10:13:20.508459	host_tayninh_baden	t	BOOKED
36	t	t	t	2026-12-27 10:13:21.197449	14:00	12:00	180	NOTIFY_ONLY	60	t	37	30	2026-12-27 10:13:21.197449	host_cantho_ninhkieu	t	BOOKED
37	t	t	t	2026-12-27 10:13:21.931784	14:00	12:00	180	NOTIFY_ONLY	60	t	38	30	2026-12-27 10:13:21.931784	host_dongthap_sadec	t	BOOKED
38	t	t	t	2026-12-27 10:13:22.654887	14:00	12:00	180	NOTIFY_ONLY	60	t	39	30	2026-12-27 10:13:22.654887	host_camau_datmui	t	BOOKED
\.


--
-- Data for Name: property_reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.property_reviews (id, booking_id, comment, created_at, host_reply, hotel_name, property_id, rating, replied_at, replied_by, room_id, status, updated_at, user_name, username, check_in_date, check_out_date, guest_email, guest_phone, listing_id, room_number, room_type_id, room_type_name, valid_flag) FROM stdin;
1	\N	Phòng cực kỳ sạch sẽ, view đẹp, lễ tân hỗ trợ check-in nhanh và thân thiện. Chắc chắn sẽ quay lại!	2026-12-11 13:31:35.973523	Cảm ơn chị Minh Anh đã tin tưởng lựa chọn SmartStay! Hẹn gặp lại chị trong kỳ nghỉ tới.	Khách Sạn Mường Thanh Luxury Huế	1	5	2026-12-12 13:31:35.973507	host	36	PUBLISHED	2026-12-13 16:47:30.442497	Nguyễn Minh Anh	khach_hang_1	\N	\N	\N	\N	\N	3001	6	Presidential Penthouse 360	1
2	\N	Vị trí trung tâm thuận tiện di chuyển, wifi mạnh, điều hòa êm. Bãi đỗ xe hơi nhỏ vào cuối tuần.	2026-12-09 13:31:35.973536	\N	Khách Sạn Mường Thanh Luxury Huế	1	4	\N	\N	26	PUBLISHED	2026-12-13 16:47:30.46976	Trần Quốc Bảo	khach_hang_2	\N	\N	\N	\N	\N	1008	4	Executive Business Suite	1
3	\N	Không gian yên tĩnh, thiết kế hiện đại đúng như hình đăng. Giá hợp lý khi áp mã khuyến mãi.	2026-12-13 07:31:35.973542	\N	Đà Lạt Pine Valley Villa & Homestay	10	5	\N	\N	59	PUBLISHED	2027-01-02 11:13:46.657509	Lê Thảo Vy	khach_hang_3	\N	\N	\N	\N	\N	203	13	Cozy Pine Attic Room	1
4	\N	Nhận phòng hơi chậm so với giờ dự kiến do dọn phòng chưa kịp, mong cơ sở cải thiện quy trình.	2026-12-12 13:31:35.97355	\N	Đà Lạt Pine Valley Villa & Homestay	10	2	\N	\N	60	PUBLISHED	2027-01-02 11:13:49.805526	Phạm Đức Huy	khach_hang_4	\N	\N	\N	\N	\N	204	13	Cozy Pine Attic Room	1
5	\N	oki lắm nha	2026-12-19 12:28:44.243147	\N	Đà Lạt Pine Valley Villa & Homestay	10	5	\N	\N	24	PUBLISHED	2026-12-21 14:49:26.358585	nguyễn nhật	nguyenvietnhat557	\N	\N	\N	\N	\N	1006	3	Deluxe King View Sông Hương	1
6	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:04.898897	\N	Sapa Cloud Horizon Resort	14	5	\N	\N	\N	APPROVED	2026-12-27 10:13:04.898897	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	38	\N	29	Deluxe Panorama	1
7	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:05.069301	\N	Sapa Cloud Horizon Resort	14	5	\N	\N	\N	APPROVED	2026-12-27 10:13:05.069301	Trần Bảo Ngọc	\N	\N	\N	\N	\N	39	\N	30	Premier Executive Suite	1
8	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:05.596254	\N	Bản Cát Cát Timber Homestay	15	5	\N	\N	\N	APPROVED	2026-12-27 10:13:05.596254	Trần Bảo Ngọc	\N	\N	\N	\N	\N	41	\N	32	Deluxe Panorama	1
9	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:05.79451	\N	Bản Cát Cát Timber Homestay	15	4	\N	\N	\N	APPROVED	2026-12-27 10:13:05.79451	Lê Hoàng Nam	\N	\N	\N	\N	\N	42	\N	33	Premier Executive Suite	1
10	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:06.306868	\N	Tràng An Lotus Retreat & Spa	16	4	\N	\N	\N	APPROVED	2026-12-27 10:13:06.306868	Lê Hoàng Nam	\N	\N	\N	\N	\N	44	\N	35	Deluxe Panorama	1
11	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:06.476995	\N	Tràng An Lotus Retreat & Spa	16	5	\N	\N	\N	APPROVED	2026-12-27 10:13:06.476995	Phạm Thu Trang	\N	\N	\N	\N	\N	45	\N	36	Premier Executive Suite	1
12	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:06.999259	\N	Tam Cốc Valley Eco Lodge	17	5	\N	\N	\N	APPROVED	2026-12-27 10:13:06.999259	Phạm Thu Trang	\N	\N	\N	\N	\N	47	\N	38	Deluxe Panorama	1
13	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:07.167997	\N	Tam Cốc Valley Eco Lodge	17	5	\N	\N	\N	APPROVED	2026-12-27 10:13:07.167997	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	48	\N	39	Premier Executive Suite	1
14	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:07.669119	\N	Lan Hạ Bay Grand Hotel	18	5	\N	\N	\N	APPROVED	2026-12-27 10:13:07.669119	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	50	\N	41	Deluxe Panorama	1
15	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:07.853922	\N	Lan Hạ Bay Grand Hotel	18	5	\N	\N	\N	APPROVED	2026-12-27 10:13:07.853922	Trần Bảo Ngọc	\N	\N	\N	\N	\N	51	\N	42	Premier Executive Suite	1
16	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:08.353314	\N	Cát Bà Cliffside Residence	19	5	\N	\N	\N	APPROVED	2026-12-27 10:13:08.353314	Trần Bảo Ngọc	\N	\N	\N	\N	\N	53	\N	44	Deluxe Panorama	1
17	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:08.551103	\N	Cát Bà Cliffside Residence	19	4	\N	\N	\N	APPROVED	2026-12-27 10:13:08.551103	Lê Hoàng Nam	\N	\N	\N	\N	\N	54	\N	45	Premier Executive Suite	1
18	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:09.066142	\N	Mộc Châu Tea Hill Boutique Resort	20	4	\N	\N	\N	APPROVED	2026-12-27 10:13:09.066142	Lê Hoàng Nam	\N	\N	\N	\N	\N	56	\N	47	Deluxe Panorama	1
19	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:09.248816	\N	Mộc Châu Tea Hill Boutique Resort	20	5	\N	\N	\N	APPROVED	2026-12-27 10:13:09.248816	Phạm Thu Trang	\N	\N	\N	\N	\N	57	\N	48	Premier Executive Suite	1
20	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:09.785061	\N	Bản Giốc Waterfall Heritage Lodge	21	5	\N	\N	\N	APPROVED	2026-12-27 10:13:09.785061	Phạm Thu Trang	\N	\N	\N	\N	\N	59	\N	50	Deluxe Panorama	1
21	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:09.964995	\N	Bản Giốc Waterfall Heritage Lodge	21	5	\N	\N	\N	APPROVED	2026-12-27 10:13:09.964995	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	60	\N	51	Premier Executive Suite	1
22	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:10.494342	\N	Hà Giang Stone Plateau Retreat	22	5	\N	\N	\N	APPROVED	2026-12-27 10:13:10.494342	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	62	\N	53	Deluxe Panorama	1
23	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:10.68269	\N	Hà Giang Stone Plateau Retreat	22	5	\N	\N	\N	APPROVED	2026-12-27 10:13:10.68269	Trần Bảo Ngọc	\N	\N	\N	\N	\N	63	\N	54	Premier Executive Suite	1
24	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:11.212949	\N	Kinh Bắc Executive Hotel & Suites	23	5	\N	\N	\N	APPROVED	2026-12-27 10:13:11.212949	Trần Bảo Ngọc	\N	\N	\N	\N	\N	65	\N	56	Deluxe Panorama	1
25	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:11.382377	\N	Kinh Bắc Executive Hotel & Suites	23	4	\N	\N	\N	APPROVED	2026-12-27 10:13:11.382377	Lê Hoàng Nam	\N	\N	\N	\N	\N	66	\N	57	Premier Executive Suite	1
26	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:11.864278	\N	Thanh Thủy Mineral Onsen Resort	24	4	\N	\N	\N	APPROVED	2026-12-27 10:13:11.864278	Lê Hoàng Nam	\N	\N	\N	\N	\N	68	\N	59	Deluxe Panorama	1
27	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:12.048659	\N	Thanh Thủy Mineral Onsen Resort	24	5	\N	\N	\N	APPROVED	2026-12-27 10:13:12.048659	Phạm Thu Trang	\N	\N	\N	\N	\N	69	\N	60	Premier Executive Suite	1
28	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:12.57829	\N	Pù Luông Terraced Valley Resort	25	5	\N	\N	\N	APPROVED	2026-12-27 10:13:12.57829	Phạm Thu Trang	\N	\N	\N	\N	\N	71	\N	62	Deluxe Panorama	1
29	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:12.76184	\N	Pù Luông Terraced Valley Resort	25	5	\N	\N	\N	APPROVED	2026-12-27 10:13:12.76184	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	72	\N	63	Premier Executive Suite	1
30	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:13.321852	\N	Cửa Lò Pearl Bay Hotel & Spa	26	5	\N	\N	\N	APPROVED	2026-12-27 10:13:13.321852	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	74	\N	65	Deluxe Panorama	1
31	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:13.54073	\N	Cửa Lò Pearl Bay Hotel & Spa	26	5	\N	\N	\N	APPROVED	2026-12-27 10:13:13.54073	Trần Bảo Ngọc	\N	\N	\N	\N	\N	75	\N	66	Premier Executive Suite	1
32	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:14.137304	\N	Phong Nha Jungle Riverside Resort	27	5	\N	\N	\N	APPROVED	2026-12-27 10:13:14.137304	Trần Bảo Ngọc	\N	\N	\N	\N	\N	77	\N	68	Deluxe Panorama	1
33	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:14.35336	\N	Phong Nha Jungle Riverside Resort	27	4	\N	\N	\N	APPROVED	2026-12-27 10:13:14.35336	Lê Hoàng Nam	\N	\N	\N	\N	\N	78	\N	69	Premier Executive Suite	1
34	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:14.87689	\N	Hội An Lantern Riverfront Resort	28	4	\N	\N	\N	APPROVED	2026-12-27 10:13:14.87689	Lê Hoàng Nam	\N	\N	\N	\N	\N	80	\N	71	Deluxe Panorama	1
35	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:15.059506	\N	Hội An Lantern Riverfront Resort	28	5	\N	\N	\N	APPROVED	2026-12-27 10:13:15.059506	Phạm Thu Trang	\N	\N	\N	\N	\N	81	\N	72	Premier Executive Suite	1
36	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:15.589508	\N	Măng Đen Pine Mist Villa & Homestay	29	5	\N	\N	\N	APPROVED	2026-12-27 10:13:15.589508	Phạm Thu Trang	\N	\N	\N	\N	\N	83	\N	74	Deluxe Panorama	1
37	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:15.77084	\N	Măng Đen Pine Mist Villa & Homestay	29	5	\N	\N	\N	APPROVED	2026-12-27 10:13:15.77084	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	84	\N	75	Premier Executive Suite	1
38	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:16.348864	\N	Quy Nhơn Kỳ Co Cliffside Resort	30	5	\N	\N	\N	APPROVED	2026-12-27 10:13:16.348864	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	86	\N	77	Deluxe Panorama	1
39	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:16.558614	\N	Quy Nhơn Kỳ Co Cliffside Resort	30	5	\N	\N	\N	APPROVED	2026-12-27 10:13:16.558614	Trần Bảo Ngọc	\N	\N	\N	\N	\N	87	\N	78	Premier Executive Suite	1
40	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:17.165913	\N	Eo Gió Coastal Boutique Hotel	31	5	\N	\N	\N	APPROVED	2026-12-27 10:13:17.165913	Trần Bảo Ngọc	\N	\N	\N	\N	\N	89	\N	80	Deluxe Panorama	1
41	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:17.368246	\N	Eo Gió Coastal Boutique Hotel	31	4	\N	\N	\N	APPROVED	2026-12-27 10:13:17.368246	Lê Hoàng Nam	\N	\N	\N	\N	\N	90	\N	81	Premier Executive Suite	1
42	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:17.973515	\N	Gành Đá Đĩa Oceanfront Resort	32	4	\N	\N	\N	APPROVED	2026-12-27 10:13:17.973515	Lê Hoàng Nam	\N	\N	\N	\N	\N	92	\N	83	Deluxe Panorama	1
43	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:18.154651	\N	Gành Đá Đĩa Oceanfront Resort	32	5	\N	\N	\N	APPROVED	2026-12-27 10:13:18.154651	Phạm Thu Trang	\N	\N	\N	\N	\N	93	\N	84	Premier Executive Suite	1
44	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:18.671189	\N	Ban Mê Coffee Garden Lodge	33	5	\N	\N	\N	APPROVED	2026-12-27 10:13:18.671189	Phạm Thu Trang	\N	\N	\N	\N	\N	95	\N	86	Deluxe Panorama	1
45	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:18.84328	\N	Ban Mê Coffee Garden Lodge	33	5	\N	\N	\N	APPROVED	2026-12-27 10:13:18.84328	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	96	\N	87	Premier Executive Suite	1
46	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:19.340091	\N	Bãi Sau Grand Marina Hotel	34	5	\N	\N	\N	APPROVED	2026-12-27 10:13:19.340091	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	98	\N	89	Deluxe Panorama	1
47	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:19.523183	\N	Bãi Sau Grand Marina Hotel	34	5	\N	\N	\N	APPROVED	2026-12-27 10:13:19.523183	Trần Bảo Ngọc	\N	\N	\N	\N	\N	99	\N	90	Premier Executive Suite	1
48	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:20.012459	\N	Trị An Lakefront Glamping & Villa	35	5	\N	\N	\N	APPROVED	2026-12-27 10:13:20.012459	Trần Bảo Ngọc	\N	\N	\N	\N	\N	101	\N	92	Deluxe Panorama	1
49	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:20.183554	\N	Trị An Lakefront Glamping & Villa	35	4	\N	\N	\N	APPROVED	2026-12-27 10:13:20.183554	Lê Hoàng Nam	\N	\N	\N	\N	\N	102	\N	93	Premier Executive Suite	1
50	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:20.68455	\N	Núi Bà Đen Sunrise Boutique Hotel	36	4	\N	\N	\N	APPROVED	2026-12-27 10:13:20.68455	Lê Hoàng Nam	\N	\N	\N	\N	\N	104	\N	95	Deluxe Panorama	1
51	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:20.857881	\N	Núi Bà Đen Sunrise Boutique Hotel	36	5	\N	\N	\N	APPROVED	2026-12-27 10:13:20.857881	Phạm Thu Trang	\N	\N	\N	\N	\N	105	\N	96	Premier Executive Suite	1
52	\N	View bình minh tuyệt đẹp, giường ngủ êm ái, phòng tắm hiện đại. Chủ cơ sở hỗ trợ nhiệt tình từ lúc đặt phòng đến lúc check-out.	2026-12-27 10:13:21.374326	\N	Ninh Kiều Riverside Heritage Hotel	37	5	\N	\N	\N	APPROVED	2026-12-27 10:13:21.374326	Phạm Thu Trang	\N	\N	\N	\N	\N	107	\N	98	Deluxe Panorama	1
53	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:21.563057	\N	Ninh Kiều Riverside Heritage Hotel	37	5	\N	\N	\N	APPROVED	2026-12-27 10:13:21.563057	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	108	\N	99	Premier Executive Suite	1
54	\N	Phòng cực kỳ sạch sẽ, tầm nhìn đẹp đúng như ảnh niêm yết. Nhân viên thân thiện, check-in siêu nhanh và bữa sáng rất ngon!	2026-12-27 10:13:22.119493	\N	Sa Đéc Flower Village Eco Resort	38	5	\N	\N	\N	APPROVED	2026-12-27 10:13:22.119493	Nguyễn Minh Khôi	\N	\N	\N	\N	\N	110	\N	101	Deluxe Panorama	1
55	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:22.308789	\N	Sa Đéc Flower Village Eco Resort	38	5	\N	\N	\N	APPROVED	2026-12-27 10:13:22.308789	Trần Bảo Ngọc	\N	\N	\N	\N	\N	111	\N	102	Premier Executive Suite	1
56	\N	Không gian yên tĩnh, thiết kế tinh tế, vị trí thuận tiện đi tham quan. Chắc chắn sẽ quay lại trong chuyến đi tới.	2026-12-27 10:13:22.834487	\N	Đất Mũi Mangrove Boutique Hotel	39	5	\N	\N	\N	APPROVED	2026-12-27 10:13:22.834487	Trần Bảo Ngọc	\N	\N	\N	\N	\N	113	\N	104	Deluxe Panorama	1
57	\N	Trải nghiệm nghỉ dưỡng rất đáng tiền, tiện ích đầy đủ, quy trình đặt phòng và thanh toán online trên SmartStay cực mượt.	2026-12-27 10:13:23.02225	\N	Đất Mũi Mangrove Boutique Hotel	39	4	\N	\N	\N	APPROVED	2026-12-27 10:13:23.02225	Lê Hoàng Nam	\N	\N	\N	\N	\N	114	\N	105	Premier Executive Suite	1
\.


--
-- Data for Name: reconciliation_records; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reconciliation_records (id, reconciliation_code, period, expected_amount, received_amount, difference, status, matched_count, mismatched_count, reconciled_by, reconciled_at, notes) FROM stdin;
1	RC-2026-09-01	01/09/2026 - 15/09/2026	12450000.00	12450000.00	0.00	MATCHED	45	0	superadmin	2026-09-21 18:46:52.337025+07	Đã khớp 100% sao kê ngân hàng và VietQR với Ledger tài chính
6	RC-20261231-7320	17/12/2026 - 31/12/2026	2783000.00	2783000.00	0.00	MISMATCH	46	1	superadmin	2026-12-31 17:48:58.687557+07	Phát hiện 1 khoản công nợ/quyết toán chưa tất toán với chênh lệch 0.00 VND.
3	RC-20261219-2F30	05/12/2026 - 19/12/2026	2783000.00	2783000.00	0.00	MISMATCH	11	1	superadmin	2026-12-19 14:46:17.811922+07	Phát hiện 1 khoản công nợ/quyết toán chưa tất toán với chênh lệch 0.00 VND.
4	RC-20261230-F8F8	16/12/2026 - 30/12/2026	2783000.00	2783000.00	0.00	MISMATCH	45	1	superadmin	2026-12-30 18:00:45.368488+07	Phát hiện 1 khoản công nợ/quyết toán chưa tất toán với chênh lệch 0.00 VND.
5	RC-20261231-2C97	17/12/2026 - 31/12/2026	2783000.00	2783000.00	0.00	MISMATCH	46	1	superadmin	2026-12-31 16:44:57.652054+07	Phát hiện 1 khoản công nợ/quyết toán chưa tất toán với chênh lệch 0.00 VND.
7	RC-20270101-B28A	18/12/2026 - 01/01/2027	2783000.00	2783000.00	0.00	MISMATCH	46	1	superadmin	2027-01-01 11:15:58.673803+07	Phát hiện 1 khoản công nợ/quyết toán chưa tất toán với chênh lệch 0.00 VND.
8	RC-20270102-DB79	19/12/2026 - 02/01/2027	2783000.00	2783000.00	0.00	MATCHED	49	0	superadmin	2027-01-02 10:10:57.60124+07	Đối soát tự động khớp 100% giữa Sổ Cái Kép và các kỳ Quyết toán.
9	RC-20270102-3CA7	19/12/2026 - 02/01/2027	2783000.00	2783000.00	0.00	MATCHED	49	0	superadmin	2027-01-02 11:13:58.309633+07	Đối soát tự động khớp 100% giữa Sổ Cái Kép và các kỳ Quyết toán.
10	RC-20270102-51D7	19/12/2026 - 02/01/2027	2783000.00	2783000.00	0.00	MATCHED	49	0	superadmin	2027-01-02 12:16:54.289162+07	Đối soát tự động khớp 100% giữa Sổ Cái Kép và các kỳ Quyết toán.
\.


--
-- Data for Name: resource_audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resource_audit_logs (id, action, actor, created_at, severity, summary, target_service) FROM stdin;
1	ENGINE_START	admin	2026-12-13 13:34:58.453675	INFO	Super Admin đã BẬT Job Service Engine (RAM trần 256 MB, CPU ≤ 70%).	job-service
2	DB_CLEANUP	auto-retention-cleaner	2026-12-13 13:35:01.498761	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
3	CONFIG_UPDATE	admin	2026-12-13 13:36:40.999132	INFO	Cập nhật giới hạn: RAM=256MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
4	FLEET_POLICY_UPDATE	admin	2026-12-13 13:36:41.000565	INFO	Đặt giới hạn RAM job-service: Min=64MB (-Xms), Max=256MB (-Xmx), Metaspace=128MB, Threads=24, DBPool=5	job-service
5	FLEET_SYNC	admin	2026-12-13 13:37:03.985596	INFO	Đã đồng bộ giới hạn RAM Min/Max vào 8 file pom.xml, 8 cấu hình IntelliJ Run và docker-compose.yml! Khởi động lại service để áp dụng trần RAM cứng mới.	all-services
6	ENGINE_STOP	admin	2026-12-13 13:37:13.69527	INFO	Super Admin đã TẮT Job Service Engine — dừng toàn bộ tác vụ nền (0% CPU).	job-service
7	MEMORY_GC	admin	2026-12-13 13:37:25.768626	INFO	Đã kích hoạt giải phóng bộ nhớ JVM: 48 MB → 37 MB (giải phóng ~11 MB).	job-service
8	MEMORY_GC	admin	2026-12-13 13:37:55.216523	INFO	Đã kích hoạt giải phóng bộ nhớ JVM: 47 MB → 37 MB (giải phóng ~10 MB).	job-service
9	CONFIG_UPDATE	admin	2026-12-13 13:39:41.460041	INFO	Cập nhật giới hạn: RAM=256MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
10	FLEET_POLICY_UPDATE	admin	2026-12-13 13:39:41.464086	INFO	Đặt giới hạn RAM job-service: Min=64MB (-Xms), Max=256MB (-Xmx), Metaspace=128MB, Threads=24, DBPool=5	job-service
11	CONFIG_UPDATE	admin	2026-12-13 13:39:45.251436	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
12	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:45.256681	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
13	CONFIG_UPDATE	admin	2026-12-13 13:39:47.333058	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
14	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:47.339427	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
15	CONFIG_UPDATE	admin	2026-12-13 13:39:47.849541	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
16	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:47.855843	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
17	CONFIG_UPDATE	admin	2026-12-13 13:39:48.009881	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
18	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:48.013457	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
19	CONFIG_UPDATE	admin	2026-12-13 13:39:54.123257	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
20	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:54.132561	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
21	CONFIG_UPDATE	admin	2026-12-13 13:39:56.803425	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
22	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:56.808512	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
23	CONFIG_UPDATE	admin	2026-12-13 13:39:57.633192	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
24	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:57.635886	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
25	CONFIG_UPDATE	admin	2026-12-13 13:39:58.532399	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
26	FLEET_AUTO_TUNE	admin	2026-12-13 13:39:58.536101	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
27	CONFIG_UPDATE	admin	2026-12-13 13:40:00.451337	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
28	FLEET_AUTO_TUNE	admin	2026-12-13 13:40:00.456015	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
29	CONFIG_UPDATE	admin	2026-12-13 13:40:00.930858	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
30	FLEET_AUTO_TUNE	admin	2026-12-13 13:40:00.939356	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
31	CONFIG_UPDATE	admin	2026-12-13 13:40:01.632605	INFO	Cập nhật giới hạn: RAM=272MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
32	FLEET_AUTO_TUNE	admin	2026-12-13 13:40:01.637548	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ ECO (tổng mục tiêu ~2294 MB).	all-services
33	CONFIG_UPDATE	admin	2026-12-13 13:40:02.834285	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
34	FLEET_AUTO_TUNE	admin	2026-12-13 13:40:02.838904	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
35	CONFIG_UPDATE	admin	2026-12-13 13:40:04.030035	INFO	Cập nhật giới hạn: RAM=272MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
36	FLEET_AUTO_TUNE	admin	2026-12-13 13:40:04.035703	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ ECO (tổng mục tiêu ~2294 MB).	all-services
37	CONFIG_UPDATE	admin	2026-12-13 13:41:25.900813	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
38	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:25.904467	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
39	CONFIG_UPDATE	admin	2026-12-13 13:41:26.513977	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
40	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:26.517921	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
41	CONFIG_UPDATE	admin	2026-12-13 13:41:27.21033	INFO	Cập nhật giới hạn: RAM=272MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
42	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:27.215672	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ ECO (tổng mục tiêu ~2294 MB).	all-services
43	CONFIG_UPDATE	admin	2026-12-13 13:41:27.718756	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
44	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:27.723165	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
45	CONFIG_UPDATE	admin	2026-12-13 13:41:28.46661	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
46	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:28.471342	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
47	CONFIG_UPDATE	admin	2026-12-13 13:41:28.97425	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
48	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:28.978481	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
49	CONFIG_UPDATE	admin	2026-12-13 13:41:30.251388	INFO	Cập nhật giới hạn: RAM=272MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
50	FLEET_AUTO_TUNE	admin	2026-12-13 13:41:30.255388	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ ECO (tổng mục tiêu ~2294 MB).	all-services
51	FLEET_SYNC	admin	2026-12-13 13:41:36.059154	INFO	Đã đồng bộ giới hạn RAM Min/Max vào 8 file pom.xml, 8 cấu hình IntelliJ Run và docker-compose.yml! Khởi động lại service để áp dụng trần RAM cứng mới.	all-services
52	CONFIG_UPDATE	admin	2026-12-13 15:28:14.498863	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
53	FLEET_AUTO_TUNE	admin	2026-12-13 15:28:14.506534	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
54	CONFIG_UPDATE	admin	2026-12-13 15:28:17.18137	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
55	FLEET_AUTO_TUNE	admin	2026-12-13 15:28:17.185456	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
56	CONFIG_UPDATE	admin	2026-12-13 15:28:18.008507	INFO	Cập nhật giới hạn: RAM=272MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
57	FLEET_AUTO_TUNE	admin	2026-12-13 15:28:18.012224	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ ECO (tổng mục tiêu ~2294 MB).	all-services
58	CONFIG_UPDATE	admin	2026-12-13 15:28:18.4365	INFO	Cập nhật giới hạn: RAM=400MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
59	FLEET_AUTO_TUNE	admin	2026-12-13 15:28:18.441224	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ BALANCED (tổng mục tiêu ~3277 MB).	all-services
60	CONFIG_UPDATE	admin	2026-12-13 15:28:18.825162	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
61	FLEET_AUTO_TUNE	admin	2026-12-13 15:28:18.831138	INFO	Tự động chia RAM toàn bộ 8 services theo phần cứng (16 GB RAM) — Chế độ HIGH (tổng mục tiêu ~5243 MB).	all-services
62	MEMORY_GC	admin	2026-12-13 15:28:22.300969	INFO	Đã kích hoạt giải phóng bộ nhớ JVM: 77 MB → 37 MB (giải phóng ~40 MB).	job-service
63	MEMORY_GC	admin	2026-12-19 12:11:19.078787	INFO	Đã kích hoạt giải phóng bộ nhớ JVM: 100 MB → 37 MB (giải phóng ~63 MB).	job-service
64	ENGINE_START	admin	2026-12-21 14:04:03.374738	INFO	Super Admin đã BẬT Job Service Engine (RAM trần 624 MB, CPU ≤ 70%).	job-service
65	FLEET_SYNC	admin	2026-12-21 14:04:05.6711	INFO	Đã đồng bộ giới hạn RAM Min/Max vào 9 file pom.xml, 8 cấu hình IntelliJ Run và docker-compose.yml! Khởi động lại service để áp dụng trần RAM cứng mới.	all-services
66	DB_CLEANUP	auto-retention-cleaner	2026-12-21 14:04:06.404212	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
67	CONFIG_UPDATE	admin	2026-12-21 14:04:14.826738	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
68	FLEET_POLICY_UPDATE	admin	2026-12-21 14:04:14.828894	INFO	Đặt giới hạn RAM job-service: Min=224MB (-Xms), Max=624MB (-Xmx), Metaspace=128MB, Threads=24, DBPool=5	job-service
69	CONFIG_UPDATE	admin	2026-12-21 14:04:16.461803	INFO	Cập nhật giới hạn: RAM=624MB (75%), CPU=70%, Threads=2/4, Concurrent=2, Tick=60s, SafeMode=true (3 strikes), Retention=30d	job-service
70	FLEET_POLICY_UPDATE	admin	2026-12-21 14:04:16.464751	INFO	Đặt giới hạn RAM job-service: Min=224MB (-Xms), Max=624MB (-Xmx), Metaspace=128MB, Threads=24, DBPool=5	job-service
71	MEMORY_GC	admin	2026-12-21 14:04:31.030173	INFO	Đã kích hoạt giải phóng bộ nhớ JVM: 52 MB → 36 MB (giải phóng ~16 MB).	job-service
72	FLEET_SYNC	admin	2026-12-21 14:06:12.613892	INFO	Đã đồng bộ giới hạn RAM Min/Max vào 9 file pom.xml, 8 cấu hình IntelliJ Run và docker-compose.yml! Khởi động lại service để áp dụng trần RAM cứng mới.	all-services
73	ENGINE_STOP	admin	2026-12-21 14:11:41.391128	INFO	Super Admin đã TẮT Job Service Engine — dừng toàn bộ tác vụ nền (0% CPU).	job-service
74	ENGINE_START	admin	2026-12-21 16:22:46.089162	INFO	Super Admin đã BẬT Job Service Engine (RAM trần 624 MB, CPU ≤ 70%).	job-service
75	DB_CLEANUP	auto-retention-cleaner	2026-12-21 16:41:51.679357	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
76	DB_CLEANUP	auto-retention-cleaner	2026-12-27 16:58:47.067025	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
77	DB_CLEANUP	auto-retention-cleaner	2026-12-28 18:07:48.875126	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
78	DB_CLEANUP	auto-retention-cleaner	2026-12-29 18:46:26.920098	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
79	DB_CLEANUP	auto-retention-cleaner	2026-12-30 17:20:20.934138	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
80	DB_CLEANUP	auto-retention-cleaner	2026-12-30 17:43:44.938528	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
81	DB_CLEANUP	auto-retention-cleaner	2026-12-30 18:05:17.020601	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 13 bản ghi job_records và 0 bản ghi audit.	job-service
82	DB_CLEANUP	auto-retention-cleaner	2026-12-31 16:31:57.315334	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
83	DB_CLEANUP	admin	2026-12-31 17:37:28.447376	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
84	DB_CLEANUP	auto-retention-cleaner	2027-01-01 16:41:07.006688	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
85	DB_CLEANUP	auto-retention-cleaner	2027-01-02 11:22:30.880575	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
86	MEMORY_GC	admin	2027-01-02 11:29:08.394214	INFO	Đã kích hoạt giải phóng bộ nhớ JVM: 72 MB → 37 MB (giải phóng ~35 MB).	job-service
87	DB_CLEANUP	auto-retention-cleaner	2027-01-02 11:32:11.417859	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
88	DB_CLEANUP	auto-retention-cleaner	2027-01-02 11:49:43.471805	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
89	DB_CLEANUP	auto-retention-cleaner	2027-01-02 12:04:37.805801	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
90	DB_CLEANUP	auto-retention-cleaner	2027-01-02 12:12:54.109805	INFO	Đã dọn dẹp dữ liệu cũ hơn 30 ngày: xóa 0 bản ghi job_records và 0 bản ghi audit.	job-service
\.


--
-- Data for Name: room_audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.room_audit_logs (id, actor_role, actor_type, actor_username, booking_id, created_at, customer_name, event_type, new_booking_status, new_room_status, previous_booking_status, previous_room_status, property_id, room_id, room_number, summary) FROM stdin;
1	AGENT_ADMIN	STAFF	host_phuquoc	\N	2026-11-24 15:08:59.848726	\N	ROOM_STATUS_CHANGE	\N	CLEANING	\N	AVAILABLE	11	67	201	Thay đổi trạng thái phòng 201: AVAILABLE -> CLEANING
2	AGENT_ADMIN	STAFF	host_phuquoc	\N	2026-11-24 15:08:59.890577	\N	ROOM_STATUS_CHANGE	\N	AVAILABLE	\N	CLEANING	11	67	201	Thay đổi trạng thái phòng 201: CLEANING -> AVAILABLE
3	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	33	2026-11-24 15:09:00.095955	Khách Demo Quá Hạn	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	BOOKED	11	67	201	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.
4	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	34	2026-11-24 16:05:13.137133	Phạm Hoàng Minh (Đặt Sàn OTA)	AUTO_ASSIGN_ONLINE_BOOKING	CONFIRMED	BOOKED	\N	AVAILABLE	11	67	201	[AUTO SÀN OTA] Tự động truy xuất phòng trống #201 & chuyển sang trạng thái CHỜ NHẬN PHÒNG (BOOKED) cho khách đặt trên sàn: Phạm Hoàng Minh (Đặt Sàn OTA) (SĐT: 0918889999 · Check-in 2026-12-05 14:00 -> Check-out 2026-12-07 12:00)
5	AGENT_ADMIN	STAFF	host_phuquoc	34	2026-11-24 16:53:23.430545	Phạm Hoàng Minh (Đặt Sàn OTA)	BOOKING_UPDATE	CHECKED_IN	\N	\N	\N	11	67	201	Cập nhật thông tin đơn đặt phòng #BK-34 (Phòng #201 · Khách: Phạm Hoàng Minh (Đặt Sàn OTA) · Tổng: 3960000đ)
6	AGENT_ADMIN	STAFF	host_phuquoc	34	2026-11-24 16:53:23.54528	Phạm Hoàng Minh (Đặt Sàn OTA)	MANUAL_CHECKIN	CHECKED_IN	OCCUPIED	CHECKED_IN	BOOKED	11	67	201	Cập nhật đơn #34 (Phòng 201): CHECKED_IN -> CHECKED_IN (Phòng -> OCCUPIED)
7	AGENT_ADMIN	STAFF	host_phuquoc	\N	2026-11-24 16:53:23.618842	\N	ROOM_STATUS_CHANGE	\N	OCCUPIED	\N	OCCUPIED	11	67	201	Thay đổi trạng thái phòng 201: OCCUPIED -> OCCUPIED
8	AGENT_ADMIN	STAFF	nhuan465	2	2026-11-30 17:18:15.670013	Michael Jonathan Smith	INVOICE_CHECKOUT	CHECKED_OUT	CLEANING	CHECKED_IN	OCCUPIED	1	31	2005	Xuất hóa đơn thanh toán #INV-32 & chốt trả phòng #2005 (Khách: Michael Jonathan Smith · Tổng thu: 5120000đ)
9	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:18:15.891645	\N	ROOM_STATUS_CHANGE	\N	CLEANING	\N	CLEANING	1	31	2005	Thay đổi trạng thái phòng 2005: CLEANING -> CLEANING
10	AGENT_ADMIN	STAFF	nhuan465	1	2026-11-30 17:18:25.202219	Nguyễn Văn Minh	INVOICE_CHECKOUT	CHECKED_OUT	CLEANING	CHECKED_IN	OCCUPIED	1	25	1007	Xuất hóa đơn thanh toán #INV-33 & chốt trả phòng #1007 (Khách: Nguyễn Văn Minh · Tổng thu: 1357600đ)
11	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:18:25.319921	\N	ROOM_STATUS_CHANGE	\N	CLEANING	\N	CLEANING	1	25	1007	Thay đổi trạng thái phòng 1007: CLEANING -> CLEANING
12	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:18:32.528545	\N	ROOM_STATUS_CHANGE	\N	AVAILABLE	\N	CLEANING	1	25	1007	Thay đổi trạng thái phòng 1007: CLEANING -> AVAILABLE
13	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:18:34.108833	\N	ROOM_STATUS_CHANGE	\N	AVAILABLE	\N	CLEANING	1	31	2005	Thay đổi trạng thái phòng 2005: CLEANING -> AVAILABLE
14	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:26:05.084519	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +120p · Auto Check-out: Bật +60p)
15	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	3	2026-11-30 17:26:09.090643	Trần Thị Bích Ngọc	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	AVAILABLE	1	27	2001	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 120 phút (giờ nhận phòng 14:00, hạn chót 16:00) & trả phòng về trống.
16	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	4	2026-11-30 17:26:09.099862	Lê Hoàng Long	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	AVAILABLE	1	36	3001	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 120 phút (giờ nhận phòng 14:00, hạn chót 16:00) & trả phòng về trống.
17	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:40:15.376959	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +120p · Auto Check-out: Bật +5p)
18	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:40:17.950759	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +120p · Auto Check-out: Bật +0p)
19	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:40:56.122368	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +0p · Auto Check-out: Bật +0p)
20	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:40:57.657427	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +0p)
21	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	35	2026-11-30 17:48:21.187061	Nguyễn Văn Minh	OVERSTAY_WARNING	CHECKED_IN	OCCUPIED	CHECKED_IN	OCCUPIED	1	19	1001	[AUTO-JOB OVERSTAY] Khách lưu trú quá giờ Check-out 348 phút (giờ chuẩn 12:00, gia hạn +15p) — Lễ tân cần liên hệ gia hạn hoặc thu phụ thu.
22	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:52:30.224139	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
23	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:52:32.640705	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +5p)
24	AGENT_ADMIN	STAFF	nhuan465	\N	2026-11-30 17:52:39.226339	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +0p · Auto Check-out: Bật +5p)
25	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	36	2026-11-30 17:52:41.764169	Trần Thị Bích Ngọc	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	BOOKED	1	20	1002	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 0 phút (giờ nhận phòng 15:00, hạn chót 15:00) & trả phòng về trống.
26	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	39	2026-12-05 13:04:26.248923	Nguyễn Văn Minh	OVERSTAY_WARNING	CHECKED_IN	OCCUPIED	CHECKED_IN	OCCUPIED	1	19	1001	[AUTO-JOB OVERSTAY] Khách lưu trú quá giờ Check-out 64 phút (giờ chuẩn 12:00, gia hạn +15p) — Lễ tân cần liên hệ gia hạn hoặc thu phụ thu.
27	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	16	2026-12-05 13:04:26.306784	Nguyễn Minh Anh	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	AVAILABLE	11	68	202	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.
28	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	34	2026-12-13 13:35:01.555367	Phạm Hoàng Minh (Đặt Sàn OTA)	AUTO_CHECKOUT	CHECKED_OUT	CLEANING	CHECKED_IN	OCCUPIED	11	67	201	[AUTO-JOB CHECKOUT] Tự động chốt Check-out quá hạn 8735 phút (giờ trả phòng 12:00) & chuyển phòng sang trạng thái dọn dẹp.
29	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	42	2026-12-13 13:35:01.560908	Phạm Thu Trang	OVERSTAY_WARNING	CHECKED_IN	OCCUPIED	CHECKED_IN	OCCUPIED	1	27	2001	[AUTO-JOB OVERSTAY] Khách lưu trú quá giờ Check-out 10175 phút (giờ chuẩn 12:00, gia hạn +15p) — Lễ tân cần liên hệ gia hạn hoặc thu phụ thu.
30	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	17	2026-12-13 13:35:01.569157	Võ Anh Tuấn	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	AVAILABLE	11	69	203	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 90 phút (giờ nhận phòng 14:00, hạn chót 15:30) & trả phòng về trống.
31	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	40	2026-12-13 13:35:01.572878	Trần Thị Bích Ngọc	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	BOOKED	1	20	1002	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 240 phút (giờ nhận phòng 10:00, hạn chót 14:00) & trả phòng về trống.
32	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	41	2026-12-13 13:35:01.576466	Lê Hoàng Long	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	PENDING	BOOKED	1	24	1006	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 240 phút (giờ nhận phòng 14:00, hạn chót 18:00) & trả phòng về trống.
33	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:39.626635	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
34	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:40.687834	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
35	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:41.303393	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
36	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:41.49905	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
37	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:41.678554	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
38	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:42.275425	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
39	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:43.103607	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
40	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:43.888902	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
41	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:44.918897	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
42	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:45.794444	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
43	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:46.961208	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
44	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:48.01915	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
45	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:48.746931	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
46	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:49.41224	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Tắt đẩy tin nổi bật trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
47	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:07:49.919347	\N	MARKETPLACE_BOOST	BOOSTED	\N	\N	\N	1	\N	\N	Bật đẩy tin nổi bật (BOOST) trên sàn OTA: Cho thuê Superior Queen Balcony siêu đẹp
48	ADMIN	STAFF	admin	\N	2026-12-13 16:16:37.899779	\N	MARKETPLACE_BOOST	COMMISSION_5PCT	\N	\N	\N	1	\N	\N	Bật Đẩy Top theo hoa hồng (+5% mỗi đơn đặt, 0đ trả trước) cho tin OTA: Cho thuê Superior Queen Balcony siêu đẹp
49	ADMIN	STAFF	admin	\N	2026-12-13 16:16:37.99754	\N	MARKETPLACE_BOOST	PREPAID_PKG_15D	\N	\N	\N	1	\N	\N	Kích hoạt Gói Đẩy Top 15 Ngày (349000đ · VIETQR) cho tin OTA: Cho thuê Superior Queen Balcony siêu đẹp
50	ADMIN	STAFF	admin	\N	2026-12-13 16:16:38.087036	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Dừng Đẩy Top OTA cho tin: Cho thuê Superior Queen Balcony siêu đẹp
51	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:22:16.663087	\N	MARKETPLACE_BOOST	PREPAID_PKG_15D	\N	\N	\N	1	\N	\N	Kích hoạt Gói Đẩy Top 15 Ngày (349000đ · HOST_WALLET) cho tin OTA: Cho thuê Presidential Penthouse 360 siêu đẹp
52	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:22:32.099627	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Dừng Đẩy Top OTA cho tin: Cho thuê Presidential Penthouse 360 siêu đẹp
53	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:24:19.64426	\N	MARKETPLACE_BOOST	PREPAID_PKG_7D	\N	\N	\N	1	\N	\N	Kích hoạt Gói Đẩy Top 7 Ngày (199000đ · VIETQR) cho tin OTA: Cho thuê Presidential Penthouse 360 siêu đẹp
54	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:24:27.436076	\N	MARKETPLACE_BOOST	NORMAL	\N	\N	\N	1	\N	\N	Dừng Đẩy Top OTA cho tin: Cho thuê Presidential Penthouse 360 siêu đẹp
55	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:24:29.411719	\N	MARKETPLACE_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật bài đăng & giá bán trên sàn OTA: Cho thuê Presidential Penthouse 360 siêu đẹp (Giá sàn: 3000000.00đ · Giảm 0%)
56	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:24:30.37372	\N	MARKETPLACE_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật bài đăng & giá bán trên sàn OTA: Cho thuê Presidential Penthouse 360 siêu đẹp (Giá sàn: 3000000.00đ · Giảm 0%)
57	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:24:33.657935	\N	MARKETPLACE_TOGGLE	OFFLINE	\N	\N	\N	1	\N	\N	Tạm ẩn bài đăng hạng phòng trên sàn OTA: Cho thuê Deluxe King View Sông Hương siêu đẹp
58	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-13 16:24:34.178786	\N	MARKETPLACE_TOGGLE	ONLINE	\N	\N	\N	1	\N	\N	Bật mở bán (LIVE) hạng phòng trên sàn OTA: Cho thuê Deluxe King View Sông Hương siêu đẹp
59	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 14:08:21.234148	\N	ROOM_STATUS_CHANGE	\N	AVAILABLE	\N	CLEANING	1	25	1007	Thay đổi trạng thái phòng 1007: CLEANING -> AVAILABLE
60	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.42235	Nguyễn Thị Lan	HOUSEKEEPING_CREATE	PENDING	\N	\N	\N	1	\N	TEST-HK-999	Tạo lệnh dọn phòng #TEST-HK-999 (CHECK_OUT_CLEANING · Nhân viên: Nguyễn Thị Lan)
61	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.458927	Trần Văn Bình	HOUSEKEEPING_UPDATE	IN_PROGRESS	\N	PENDING	\N	1	\N	TEST-HK-999	Cập nhật buồng phòng #TEST-HK-999: PENDING -> IN_PROGRESS (Phụ trách: Trần Văn Bình)
62	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.48438	Trần Văn Bình	HOUSEKEEPING_UPDATE	COMPLETED	\N	IN_PROGRESS	\N	1	\N	TEST-HK-999	Cập nhật buồng phòng #TEST-HK-999: IN_PROGRESS -> COMPLETED (Phụ trách: Trần Văn Bình)
63	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.505557	Trần Văn Bình	HOUSEKEEPING_DELETE	DELETED	\N	COMPLETED	\N	1	\N	TEST-HK-999	Xóa lệnh dọn phòng #TEST-HK-999 (#HK-2)
64	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.531278	Anh Hùng	MAINTENANCE_CREATE	PENDING	\N	\N	\N	1	\N	TEST-MT-999	Tạo phiếu bảo trì/sửa chữa cho Phòng #TEST-MT-999 (Máy lạnh kêu to và rò nước · Hạng mục: ĐIỀU HÒA - MÁY LẠNH · Mức độ: EMERGENCY)
65	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.546028	Kỹ thuật Minh	MAINTENANCE_UPDATE	IN_PROGRESS	\N	PENDING	\N	1	\N	TEST-MT-999	Cập nhật phiếu bảo trì Phòng #TEST-MT-999 (Máy lạnh kêu to và rò nước): PENDING -> IN_PROGRESS
66	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.559058	Kỹ thuật Minh	MAINTENANCE_UPDATE	RESOLVED	\N	IN_PROGRESS	\N	1	\N	TEST-MT-999	Cập nhật phiếu bảo trì Phòng #TEST-MT-999 (Máy lạnh kêu to và rò nước): IN_PROGRESS -> RESOLVED
67	ADMIN	STAFF	admin	\N	2026-12-21 14:27:23.573338	Kỹ thuật Minh	MAINTENANCE_DELETE	DELETED	\N	RESOLVED	\N	1	\N	TEST-MT-999	Xóa phiếu bảo trì Phòng #TEST-MT-999 (Máy lạnh kêu to và rò nước)
68	ADMIN	STAFF	admin	\N	2026-12-21 15:12:37.034298	Nguyễn Văn Test	LEASE_CREATE	ACTIVE	\N	\N	\N	1	\N	TEST-L99	Tạo hợp đồng thuê dài hạn [HD-TEST-9999] cho Phòng #TEST-L99 (Khách thuê: Nguyễn Văn Test · Giá: 5500000đ/tháng)
69	ADMIN	STAFF	admin	\N	2026-12-21 15:12:37.068502	Nguyễn Văn Test	LEASE_UPDATE	ACTIVE	\N	ACTIVE	\N	1	\N	TEST-L99	Cập nhật hợp đồng thuê [HD-TEST-9999] Phòng #TEST-L99
70	ADMIN	STAFF	admin	\N	2026-12-21 15:12:37.094491	Nguyễn Văn Test	LEASE_STATUS	TERMINATED	\N	ACTIVE	\N	1	\N	TEST-L99	Cập nhật trạng thái hợp đồng [HD-TEST-9999]: ACTIVE -> TERMINATED
71	ADMIN	STAFF	admin	\N	2026-12-21 15:12:37.113675	Nguyễn Văn Test	LEASE_DELETE	DELETED	\N	TERMINATED	\N	1	\N	TEST-L99	Xóa hợp đồng thuê [HD-TEST-9999] Phòng #TEST-L99
72	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:04:03.697615	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_CREATE	PENDING	CLEANING	\N	\N	1	36	3001	Tạo lệnh dọn phòng #3001 (CHECK_OUT_CLEANING · Nhân viên: Đức (Buồng Phòng) Vũ Minh)
73	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:04:09.746734	KTV. Trần Văn Đức	MAINTENANCE_UPDATE	RESOLVED	\N	PENDING	\N	1	\N	401	Cập nhật phiếu bảo trì Phòng #401 (Bảo trì bồn sục Jacuzzi định kỳ quý 3): PENDING -> RESOLVED
74	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:04:11.351657	KTV. Trần Văn Đức	MAINTENANCE_UPDATE	RESOLVED	\N	IN_PROGRESS	\N	1	\N	203	Cập nhật phiếu bảo trì Phòng #203 (Bảo dưỡng vệ sinh dàn lạnh điều hòa Daikin): IN_PROGRESS -> RESOLVED
75	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:04:39.291693	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	36	3001	Cập nhật buồng phòng #3001: PENDING -> IN_PROGRESS (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
76	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:04:50.858115	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	36	3001	Cập nhật buồng phòng #3001: IN_PROGRESS -> COMPLETED (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
77	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:05:10.964187	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_CREATE	PENDING	CLEANING	\N	\N	1	25	1007	Tạo lệnh dọn phòng #1007 (DEEP_CLEANING · Nhân viên: Đức (Buồng Phòng) Vũ Minh)
78	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:05:20.336229	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	25	1007	Cập nhật buồng phòng #1007: PENDING -> IN_PROGRESS (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
79	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:05:33.87089	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	25	1007	Cập nhật buồng phòng #1007: IN_PROGRESS -> COMPLETED (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
80	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:07:01.364196	Thanh Hằng (Kế Toán) Trần Thị	HOUSEKEEPING_CREATE	PENDING	CLEANING	\N	\N	1	24	1006	Tạo lệnh dọn phòng #1006 (DEEP_CLEANING · Nhân viên: Thanh Hằng (Kế Toán) Trần Thị)
81	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:07:09.639277	Thanh Hằng (Kế Toán) Trần Thị	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	24	1006	Cập nhật buồng phòng #1006: PENDING -> IN_PROGRESS (Phụ trách: Thanh Hằng (Kế Toán) Trần Thị)
82	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:07:10.319474	Thanh Hằng (Kế Toán) Trần Thị	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	24	1006	Cập nhật buồng phòng #1006: IN_PROGRESS -> COMPLETED (Phụ trách: Thanh Hằng (Kế Toán) Trần Thị)
83	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:08:34.935391	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_CREATE	PENDING	CLEANING	\N	\N	1	30	2004	Tạo lệnh dọn phòng #2004 (DEEP_CLEANING · Nhân viên: Đức (Buồng Phòng) Vũ Minh)
84	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:09:59.021807	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	30	2004	Cập nhật buồng phòng #2004: PENDING -> IN_PROGRESS (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
85	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:09:59.670051	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	30	2004	Cập nhật buồng phòng #2004: IN_PROGRESS -> COMPLETED (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
86	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:11:16.289884	Trâm (CSKH & Hỗ Trợ) Phạm Bảo	HOUSEKEEPING_CREATE	PENDING	CLEANING	\N	\N	1	26	1008	Tạo lệnh dọn phòng #1008 (DEEP_CLEANING · Nhân viên: Trâm (CSKH & Hỗ Trợ) Phạm Bảo)
87	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-21 16:11:18.787935	Trâm (CSKH & Hỗ Trợ) Phạm Bảo	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	26	1008	Cập nhật buồng phòng #1008: PENDING -> IN_PROGRESS (Phụ trách: Trâm (CSKH & Hỗ Trợ) Phạm Bảo)
88	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:32.233215	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +120p · Auto Check-out: Tắt)
89	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:36.532078	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +120p · Auto Check-out: Bật +60p)
91	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:46.502881	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +0p)
95	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	25	2026-12-21 16:30:49.297807	Đỗ Thanh Mai	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	AVAILABLE	3	92	202	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 30 phút (giờ nhận phòng 14:00, hạn chót 14:30) & trả phòng về trống.
96	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	26	2026-12-21 16:30:49.3024	Bùi Trung Đức	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	AVAILABLE	3	93	203	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 30 phút (giờ nhận phòng 14:00, hạn chót 14:30) & trả phòng về trống.
126	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 16:50:35.740446	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
131	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 16:51:21.55791	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
132	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	44	2026-12-27 17:20:58.719493	Huân Nguyễn Quốc	AUTO_ASSIGN_ONLINE_BOOKING	CONFIRMED	BOOKED	\N	AVAILABLE	1	25	1007	[AUTO SÀN OTA] Tự động truy xuất phòng trống #1007 & chuyển sang trạng thái CHỜ NHẬN PHÒNG (BOOKED) cho khách đặt trên sàn: Huân Nguyễn Quốc (SĐT: 0978987655 · Check-in 2026-12-28 14:00 -> Check-out 2026-12-29 12:00)
133	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 17:23:05.971781	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
134	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	44	2026-12-28 16:55:15.854869	Huân Nguyễn Quốc	AUTO_CANCEL_NOSHOW	CANCELLED	AVAILABLE	CONFIRMED	BOOKED	1	25	1007	[AUTO-JOB NO-SHOW] Tự hủy do quá hạn Check-in 15 phút (giờ nhận phòng 14:00, hạn chót 14:15) & trả phòng về trống.
135	AGENT_ADMIN	STAFF	nhuan465	39	2027-01-02 12:29:07.762839	Nguyễn Văn Minh	INVOICE_CHECKOUT	CHECKED_OUT	CLEANING	CHECKED_IN	OCCUPIED	1	19	1001	Xuất hóa đơn thanh toán #INV-34 & chốt trả phòng #1001 (Khách: Nguyễn Văn Minh · Tổng thu: 420000đ)
136	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:29:07.839351	\N	ROOM_STATUS_CHANGE	\N	CLEANING	\N	CLEANING	1	19	1001	Thay đổi trạng thái phòng 1001: CLEANING -> CLEANING
137	AGENT_ADMIN	STAFF	nhuan465	42	2027-01-02 12:29:47.694989	Phạm Thu Trang	INVOICE_CHECKOUT	CHECKED_OUT	CLEANING	CHECKED_IN	OCCUPIED	1	27	2001	Xuất hóa đơn thanh toán #INV-35 & chốt trả phòng #2001 (Khách: Phạm Thu Trang · Tổng thu: 640000đ)
138	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:29:47.785012	\N	ROOM_STATUS_CHANGE	\N	CLEANING	\N	CLEANING	1	27	2001	Thay đổi trạng thái phòng 2001: CLEANING -> CLEANING
139	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:30:21.704405	\N	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	27	2001	Cập nhật buồng phòng #2001: PENDING -> IN_PROGRESS
140	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:30:23.133598	\N	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	PENDING	CLEANING	1	19	1001	Cập nhật buồng phòng #1001: PENDING -> IN_PROGRESS
141	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:30:29.082357	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	IN_PROGRESS	CLEANING	1	27	2001	Cập nhật buồng phòng #2001: IN_PROGRESS -> IN_PROGRESS (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
142	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:30:31.155144	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	IN_PROGRESS	CLEANING	IN_PROGRESS	CLEANING	1	19	1001	Cập nhật buồng phòng #1001: IN_PROGRESS -> IN_PROGRESS (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
143	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:30:40.253182	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	27	2001	Cập nhật buồng phòng #2001: IN_PROGRESS -> COMPLETED (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
144	AGENT_ADMIN	STAFF	nhuan465	\N	2027-01-02 12:30:41.04567	Đức (Buồng Phòng) Vũ Minh	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	19	1001	Cập nhật buồng phòng #1001: IN_PROGRESS -> COMPLETED (Phụ trách: Đức (Buồng Phòng) Vũ Minh)
145	AGENT_ADMIN	STAFF	host_danang	52	2027-01-02 12:43:22.867599	E2E Smoke Test Guest	MANUAL_BOOKING_CREATE	CONFIRMED	BOOKED	\N	AVAILABLE	14	111	201	Tạo đơn đặt phòng #52 (Phòng 201, Check-in 2027-01-02 14:00 -> Check-out 2027-01-03 12:00)
146	AGENT_ADMIN	STAFF	host_danang	52	2027-01-02 12:43:22.895954	E2E Smoke Test Guest	BOOKING_DELETE	SOFT_DELETED	AVAILABLE	CANCELLED	BOOKED	14	111	201	Khóa / ẩn đơn đặt phòng #BK-52 (valid_flag=2) & trả Phòng #201 về AVAILABLE
147	AGENT_ADMIN	STAFF	host_danang	\N	2027-01-02 12:43:22.910579	\N	ROOM_UPDATE	\N	AVAILABLE	\N	AVAILABLE	14	111	201	Cập nhật cấu hình Phòng #201 (Tầng 2 · Hạng: Deluxe Panorama)
90	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:41.163991	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +120p · Auto Check-out: Bật +0p)
92	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:47.927175	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +30p · Auto Check-out: Bật +0p)
93	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:58.655151	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +30p · Auto Check-out: Bật +0p)
94	AGENT_ADMIN	STAFF	host_an6564	\N	2026-12-21 16:29:59.556146	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	3	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +30p · Auto Check-out: Bật +0p)
97	ADMIN	STAFF	admin	\N	2026-12-21 16:42:34.614165	\N	HOUSEKEEPING_CREATE	PENDING	\N	\N	\N	1	\N	VF-TEST-1	Tạo lệnh dọn phòng #VF-TEST-1 (DAILY_CLEANING)
98	ADMIN	STAFF	admin	\N	2026-12-21 16:42:34.642084	\N	HOUSEKEEPING_DELETE	DELETED	\N	PENDING	\N	1	\N	VF-TEST-1	Xóa lệnh dọn phòng #VF-TEST-1 (#HK-8)
99	ADMIN	STAFF	admin	\N	2026-12-21 17:41:24.033488	Nguyen Test Sign	LEASE_CREATE	ACTIVE	\N	\N	\N	1	\N	999-TEST	Tạo hợp đồng thuê dài hạn [HD-TEST-849684] cho Phòng #999-TEST (Khách thuê: Nguyen Test Sign · Giá: 5500000đ/tháng)
100	ADMIN	STAFF	admin	\N	2026-12-21 17:41:24.065697	Nguyen Test Sign	LEASE_DELETE	SOFT_DELETED	\N	ACTIVE	\N	1	\N	999-TEST	Khóa / ẩn hợp đồng thuê [HD-TEST-849684] (valid_flag=2) Phòng #999-TEST
101	JOB_SERVICE	SYSTEM_JOB	SYSTEM AUTO-JOB	43	2026-12-26 11:48:20.99002	nhật nguyễn	AUTO_ASSIGN_ONLINE_BOOKING	CONFIRMED	BOOKED	\N	AVAILABLE	7	108	301	[AUTO SÀN OTA] Tự động truy xuất phòng trống #301 & chuyển sang trạng thái CHỜ NHẬN PHÒNG (BOOKED) cho khách đặt trên sàn: nhật nguyễn (SĐT: 0934436572 · Check-in 2026-12-26 14:00 -> Check-out 2026-12-27 12:00)
102	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 17:08:33.66452	Trâm (CSKH & Hỗ Trợ) Phạm Bảo	HOUSEKEEPING_UPDATE	COMPLETED	AVAILABLE	IN_PROGRESS	CLEANING	1	26	1008	Cập nhật buồng phòng #1008: IN_PROGRESS -> COMPLETED (Phụ trách: Trâm (CSKH & Hỗ Trợ) Phạm Bảo)
103	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:06.171626	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (5 tiện ích)
104	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:06.995715	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (4 tiện ích)
105	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:13.9235	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (5 tiện ích)
106	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:14.401737	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (6 tiện ích)
107	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:17.171888	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (7 tiện ích)
108	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:17.638743	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (8 tiện ích)
109	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:20.844736	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (9 tiện ích)
110	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:21.332614	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (10 tiện ích)
111	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:24.231325	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (11 tiện ích)
112	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:24.633978	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (12 tiện ích)
113	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:25.044936	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (13 tiện ích)
114	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:25.668506	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (14 tiện ích)
115	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:26.533718	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (15 tiện ích)
116	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:27.397271	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (16 tiện ích)
117	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:27.81918	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (17 tiện ích)
118	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:28.21174	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (18 tiện ích)
119	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:28.63576	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (19 tiện ích)
120	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:29.047934	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (20 tiện ích)
121	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:30.290451	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (21 tiện ích)
122	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:30.645904	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (22 tiện ích)
123	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:31.021178	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (23 tiện ích)
124	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:31.427965	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (24 tiện ích)
125	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-26 18:43:32.221997	\N	AMENITY_UPDATE	\N	\N	\N	\N	1	\N	\N	Đồng bộ danh sách tiện ích cơ sở (25 tiện ích)
127	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 16:51:00.85334	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
128	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 16:51:19.162495	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
129	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 16:51:19.940324	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
130	AGENT_ADMIN	STAFF	nhuan465	\N	2026-12-27 16:51:21.04277	\N	AUTOMATION_CONFIG_UPDATE	\N	\N	\N	\N	1	\N	\N	Cập nhật cấu hình Auto-Job & Khung giờ chuẩn (Check-in 14:00 / Check-out 12:00 · Auto gán phòng sàn: Bật · Auto hủy No-Show: Bật +15p · Auto Check-out: Bật +15p)
\.


--
-- Data for Name: room_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.room_types (id, property_id, name, base_price, amenities, description, image_url, gallery_images, video_url, area_m2, max_occupants, created_at, vat_inclusive, valid_flag) FROM stdin;
5	1	Royal Suite Jacuzzi	1800000.00	Wifi 5G, Điều hòa, TV 65 inch, Minibar cao cấp, Phòng khách riêng, Bồn sục Jacuzzi, Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Bãi Đỗ Xe, Quạt Trần	Căn Suite Hoàng Gia với phòng khách riêng và bồn sục Jacuzzi thư giãn.	https://images.unsplash.com/photo-1590381105924-c72589b9ef3f?w=800&auto=format&fit=crop			55	3	2026-09-12 12:17:30.883594+07	\N	1
1	1	Standard Double	500000.00	Wifi 5G, Điều hòa, Smart TV, Minibar	Phòng Standard ấm cúng	https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800	\N	\N	24	2	2026-09-12 12:17:30.883594+07	\N	1
6	1	Presidential Penthouse 360	3000000.00	Wifi 5G, Điều hòa, Smart TV 75 inch, Minibar, Phòng họp mini, Jacuzzi, Ban công panorama	Penthouse Tổng Thống VIP với ban công panorama 360 độ ngắm toàn thành phố.	http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #4"}]		75	4	2026-09-12 12:17:30.883594+07	\N	1
10	9	Urban Studio City View	950000.00	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	32	2	2026-11-24 13:43:16.663783+07	t	1
11	9	Executive 1BR Apartment	1550000.00	Wifi 5G, Điều hòa, Phòng khách riêng, Bếp đầy đủ, Ban công, Smart TV, Gym	Căn hộ 1 phòng ngủ rộng rãi, cửa kính chạm trần nhìn toàn cảnh trung tâm.	http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	52	3	2026-11-24 13:43:16.830968+07	t	1
12	9	Skyline Duplex Loft	2900000.00	Wifi 5G, Điều hòa, Thông tầng Duplex, Bồn tắm, Bếp đảo, Ban công panorama	Căn hộ thông tầng sang trọng tầng cao nhất với tầm nhìn 270 độ về Landmark.	http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	88	4	2026-11-24 13:43:16.972536+07	t	1
3	1	Deluxe King View Sông Hương	750000.00	Wifi 5G, Điều hòa, Smart TV 55 inch, Minibar, Bồn tắm nằm, Ban công, Quạt Trần, Bãi Đỗ Xe, Điều Hòa 2 Chiều, Wifi 5G Siêu Tốc	Phòng Deluxe view sông thơ mộng, bồn tắm nằm cao cấp.	http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_3_1cb2da8c.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]		34	2	2026-09-12 12:17:30.883594+07	t	1
4	1	Executive Business Suite	950000.00	Wifi 5G, Điều hòa 2 chiều, TV 55 inch, Minibar, Bàn làm việc, Bồn tắm, Wifi 5G Siêu Tốc, Bãi Đỗ Xe, Quạt Trần	Phòng Executive tầng cao dành cho chuyên gia và doanh nhân.	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]		40	2	2026-09-12 12:17:30.883594+07	\N	1
7	8	Deluxe Ocean View King	1850000.00	Wifi 5G, Điều hòa, Ban công hướng biển, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet	Phòng Deluxe hướng biển Mỹ Khê trực diện, ban công rộng đón bình minh.	http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	38	2	2026-11-24 13:43:15.466726+07	t	1
8	8	Premier Family Suite	3100000.00	Wifi 5G, Điều hòa, 2 Giường King, Phòng khách riêng, Bồn tắm, Ban công, Hồ bơi	Suite gia đình rộng 62m² tách biệt phòng khách và phòng ngủ sang trọng.	http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	62	4	2026-11-24 13:43:15.626091+07	t	1
2	1	Superior Queen Balcony	550000.00	Wifi 5G, Điều hòa, Smart TV, Minibar, Ban công	Phòng Superior ban công đón gió tự nhiên thoáng mát.	http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_4_d98d7b84.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]		28	2	2026-09-12 12:17:30.883594+07	f	1
9	8	Oceanfront Pool Villa	5800000.00	Wifi 5G, Hồ bơi riêng, Bồn tắm Jacuzzi, Bếp riêng, Ban công biển, Đưa đón sân bay	Biệt thự sát biển có hồ bơi nước mặn riêng và khu BBQ sân vườn.	http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #3"}]	\N	120	6	2026-11-24 13:43:15.757422+07	t	1
13	10	Cozy Pine Attic Room	680000.00	Wifi 5G, Máy sưởi, Ban công rừng thông, Smart TV, Trà chiều miễn phí	Phòng áp mái gỗ thông ấm cúng, view thẳng thung lũng sương mù.	http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #3"}]	\N	26	2	2026-11-24 13:43:17.838229+07	t	1
14	10	Garden View Wooden Bungalow	1250000.00	Wifi 5G, Bồn tắm gỗ, Sân vườn riêng, Ban công, Khu BBQ, Smart TV	Bungalow độc lập giữa vườn cẩm tú cầu, có bồn tắm ngâm thảo dược.	http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	42	3	2026-11-24 13:43:17.979956+07	t	1
15	10	Pine Valley Private Villa 3BR	3600000.00	Wifi 5G, 3 Phòng ngủ, Lò sưởi, Bếp riêng, Sân BBQ, View thung lũng, Bãi đỗ ô tô	Biệt thự nguyên căn 3 phòng ngủ dành cho gia đình hoặc nhóm bạn nghỉ dưỡng Đà Lạt.	http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #3"}]	\N	140	6	2026-11-24 13:43:18.142131+07	t	1
16	11	Tropical Garden Bungalow	1650000.00	Wifi 5G, Điều hòa, Sân hiên vườn dừa, Bồn tắm ngoài trời, Ăn sáng Buffet, Bãi biển riêng	Bungalow mái lá nhiệt đới bao quanh bởi vườn dừa xanh mát, cách biển 50m.	http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	44	2	2026-11-24 13:43:19.043419+07	t	1
17	11	Sunset Beachfront Suite	2850000.00	Wifi 5G, Điều hòa, View biển hoàng hôn, Ban công rộng, Bồn tắm, Minibar, Đưa đón sân bay	Suite sát biển đón trọn ánh hoàng hôn Phú Quốc ngay từ ban công riêng.	http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	60	3	2026-11-24 13:43:19.216421+07	t	1
18	11	Grand Island Pool Villa	6200000.00	Wifi 5G, Hồ bơi riêng 35m², 2 Phòng ngủ lớn, Phòng khách, Bếp, Quản gia riêng	Biệt thự hồ bơi cao cấp nhất khu nghỉ dưỡng với dịch vụ quản gia riêng 24/7.	http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #3"}]	\N	135	6	2026-11-24 13:43:19.352494+07	t	1
19	12	Superior Bay Twin	1150000.00	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	32	2	2026-11-24 13:43:20.202156+07	t	1
20	12	Emerald Panorama Suite	2350000.00	Wifi 5G, Điều hòa, Ban công view Vịnh, Bồn tắm, Minibar, Hồ bơi, Sky Bar	Suite tầng cao tầm nhìn toàn cảnh Vịnh Hạ Long và cầu Bãi Cháy về đêm.	http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	56	3	2026-11-24 13:43:20.363931+07	t	1
21	13	Mediterranean Sea Breeze	780000.00	Wifi 5G, Điều hòa, Ban công đón gió biển, Smart TV, Café sáng miễn phí	Phòng phong cách Santorini trắng xanh tươi trẻ, tặng 2 ly café Bistro mỗi sáng.	http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	28	2	2026-11-24 13:43:21.231286+07	t	1
22	13	Coastal Family Loft	1480000.00	Wifi 5G, Điều hòa, 2 Giường lớn, Góc bếp nhỏ, Ban công, Smart TV, Thuê xe máy	Phòng gia đình 2 giường lớn phù hợp nhóm bạn đi biển Nha Trang.	http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #3"}]	\N	48	4	2026-11-24 13:43:21.401993+07	t	1
23	3	Standard City Double	650000.00	Wifi 5G, Điều hòa, Smart TV, Bàn làm việc, Thang máy, Lễ tân 24/7	Phòng tiêu chuẩn gọn gàng sạch sẽ ngay trung tâm Cầu Giấy, phù hợp khách công tác.	http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	26	2	2026-11-24 13:43:22.169554+07	t	1
24	3	Deluxe Balcony King	980000.00	Wifi 5G, Điều hòa, Ban công, Bồn tắm, Minibar, Smart TV, Ăn sáng	Phòng Deluxe có ban công thoáng mát, nội thất gỗ ấm áp sang trọng.	http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	35	2	2026-11-24 13:43:22.322078+07	t	1
25	4	Luxury King Suite	1350000.00	Wifi 5G, Điều hòa, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet, Bãi đỗ ô tô	Phòng Suite cao cấp với thiết kế tân cổ điển thanh lịch.	http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	42	2	2026-11-24 13:43:22.87319+07	t	1
26	4	Executive Corner Suite	2100000.00	Wifi 5G, Điều hòa, 2 Mặt thoáng, Bồn tắm Jacuzzi, Phòng khách, Minibar	Phòng góc 2 mặt kính rộng thoáng với khu tiếp khách riêng.	http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	58	3	2026-11-24 13:43:23.007869+07	t	1
27	7	Old Quarter Classic	1200000.00	Wifi 5G, Điều hòa, View phố cổ, Smart TV, Minibar, Ăn sáng Buffet	Phòng phong cách Đông Dương ngay trung tâm Hoàn Kiếm, đi bộ ra Hồ Gươm.	http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	32	2	2026-11-24 13:43:23.646128+07	t	1
28	7	Grand Opera Suite	2450000.00	Wifi 5G, Điều hòa, Ban công phố Lý Thường Kiệt, Bồn tắm, Sky Bar, Đưa đón sân bay	Suite hạng sang nhìn ra kiến trúc Pháp cổ tuyệt đẹp của quận Hoàn Kiếm.	http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	55	3	2026-11-24 13:43:23.786674+07	t	1
29	14	Deluxe Panorama	1450000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:04.716134+07	t	1
30	14	Premier Executive Suite	2100000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:04.923536+07	t	1
31	14	Grand Signature Villa	3120000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:05.094973+07	t	1
32	15	Deluxe Panorama	750000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:05.435523+07	t	1
33	15	Premier Executive Suite	1090000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:05.620511+07	t	1
34	15	Grand Signature Villa	1610000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:05.81977+07	t	1
35	16	Deluxe Panorama	1350000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:06.157971+07	t	1
36	16	Premier Executive Suite	1960000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:06.329516+07	t	1
37	16	Grand Signature Villa	2900000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:06.5015+07	t	1
38	17	Deluxe Panorama	820000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:06.835281+07	t	1
39	17	Premier Executive Suite	1190000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:07.023915+07	t	1
40	17	Grand Signature Villa	1760000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:07.190843+07	t	1
41	18	Deluxe Panorama	1650000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:07.514659+07	t	1
42	18	Premier Executive Suite	2390000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:07.691304+07	t	1
43	18	Grand Signature Villa	3550000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:07.876784+07	t	1
44	19	Deluxe Panorama	1950000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:08.200709+07	t	1
45	19	Premier Executive Suite	2830000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:08.379476+07	t	1
46	19	Grand Signature Villa	4190000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:08.575688+07	t	1
47	20	Deluxe Panorama	1150000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:08.904743+07	t	1
48	20	Premier Executive Suite	1670000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:09.093252+07	t	1
49	20	Grand Signature Villa	2470000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:09.27497+07	t	1
50	21	Deluxe Panorama	980000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:09.621886+07	t	1
51	21	Premier Executive Suite	1420000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:09.808769+07	t	1
52	21	Grand Signature Villa	2110000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:09.994023+07	t	1
53	22	Deluxe Panorama	780000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:10.332517+07	t	1
54	22	Premier Executive Suite	1130000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:10.522012+07	t	1
55	22	Grand Signature Villa	1680000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:10.708711+07	t	1
56	23	Deluxe Panorama	1050000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:11.051977+07	t	1
57	23	Premier Executive Suite	1520000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:11.238943+07	t	1
58	23	Grand Signature Villa	2260000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:11.40486+07	t	1
59	24	Deluxe Panorama	1550000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:11.7221+07	t	1
60	24	Premier Executive Suite	2250000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:11.886707+07	t	1
61	24	Grand Signature Villa	3330000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:12.074321+07	t	1
62	25	Deluxe Panorama	1420000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:12.412115+07	t	1
63	25	Premier Executive Suite	2060000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:12.605966+07	t	1
64	25	Grand Signature Villa	3050000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:12.787027+07	t	1
65	26	Deluxe Panorama	1120000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:13.157724+07	t	1
66	26	Premier Executive Suite	1620000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:13.350812+07	t	1
67	26	Grand Signature Villa	2410000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:13.560964+07	t	1
68	27	Deluxe Panorama	1280000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:13.960932+07	t	1
69	27	Premier Executive Suite	1860000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:14.165101+07	t	1
70	27	Grand Signature Villa	2750000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:14.386455+07	t	1
71	28	Deluxe Panorama	1720000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:14.717549+07	t	1
72	28	Premier Executive Suite	2490000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:14.90044+07	t	1
73	28	Grand Signature Villa	3700000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:15.08813+07	t	1
74	29	Deluxe Panorama	890000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:15.420696+07	t	1
75	29	Premier Executive Suite	1290000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:15.623444+07	t	1
76	29	Grand Signature Villa	1910000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:15.795869+07	t	1
77	30	Deluxe Panorama	1880000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:16.179101+07	t	1
78	30	Premier Executive Suite	2730000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:16.379919+07	t	1
79	30	Grand Signature Villa	4040000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:16.581826+07	t	1
80	31	Deluxe Panorama	1080000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:16.996935+07	t	1
81	31	Premier Executive Suite	1570000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:17.188999+07	t	1
82	31	Grand Signature Villa	2320000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:17.409091+07	t	1
83	32	Deluxe Panorama	1360000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:17.773645+07	t	1
84	32	Premier Executive Suite	1970000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:17.997591+07	t	1
85	32	Grand Signature Villa	2920000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:18.182403+07	t	1
86	33	Deluxe Panorama	760000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:18.521517+07	t	1
87	33	Premier Executive Suite	1100000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:18.696285+07	t	1
88	33	Grand Signature Villa	1630000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:18.868174+07	t	1
89	34	Deluxe Panorama	1520000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:19.193345+07	t	1
90	34	Premier Executive Suite	2200000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:19.369929+07	t	1
91	34	Grand Signature Villa	3270000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:19.548205+07	t	1
92	35	Deluxe Panorama	960000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:19.868013+07	t	1
93	35	Premier Executive Suite	1390000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:20.03735+07	t	1
94	35	Grand Signature Villa	2060000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:20.206386+07	t	1
95	36	Deluxe Panorama	880000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:20.533763+07	t	1
96	36	Premier Executive Suite	1280000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:20.712152+07	t	1
97	36	Grand Signature Villa	1890000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:20.885598+07	t	1
98	37	Deluxe Panorama	1240000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:21.220895+07	t	1
99	37	Premier Executive Suite	1800000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:21.396854+07	t	1
100	37	Grand Signature Villa	2670000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:21.595534+07	t	1
101	38	Deluxe Panorama	790000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:21.95649+07	t	1
102	38	Premier Executive Suite	1150000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:22.151477+07	t	1
103	38	Grand Signature Villa	1700000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:22.332816+07	t	1
104	39	Deluxe Panorama	920000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Deluxe Panorama rộng 34m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	34	2	2026-12-27 10:13:22.681973+07	t	1
105	39	Premier Executive Suite	1330000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	Premier Executive Suite rộng 52m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	52	3	2026-12-27 10:13:22.859286+07	t	1
106	39	Grand Signature Villa	1980000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	Grand Signature Villa rộng 85m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	85	4	2026-12-27 10:13:23.075503+07	t	1
\.


--
-- Data for Name: rooms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rooms (id, property_id, room_number, floor, room_type, status, base_price, electricity_rate, water_rate, amenities, image_url, gallery_images, video_url, description, area_m2, max_occupants, created_at, room_type_id, valid_flag) FROM stdin;
121	15	202	2	Deluxe Panorama	AVAILABLE	750000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	34	2	2026-12-27 10:13:05.521923+07	32	1
130	16	202	2	Deluxe Panorama	AVAILABLE	1350000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	34	2	2026-12-27 10:13:06.232004+07	35	1
139	17	202	2	Deluxe Panorama	AVAILABLE	820000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	34	2	2026-12-27 10:13:06.906938+07	38	1
25	1	1007	1	Superior Queen Balcony	AVAILABLE	550000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_4_d98d7b84.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-2/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:21:27.69624+07	2	1
24	1	1006	1	Deluxe King View Sông Hương	AVAILABLE	750000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_3_1cb2da8c.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-3/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:21:20.313762+07	3	1
26	1	1008	1	Executive Business Suite	AVAILABLE	950000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:22:09.69382+07	4	1
31	1	2005	1	Royal Suite Jacuzzi	AVAILABLE	1800000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:23:24.096274+07	5	1
36	1	3001	3	Presidential Penthouse 360	AVAILABLE	2200000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-6/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #4"}]	\N	\N	\N	2	2026-09-19 15:24:40.716349+07	6	1
112	14	202	2	Deluxe Panorama	AVAILABLE	1450000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	34	2	2026-12-27 10:13:04.79768+07	29	1
122	15	203	2	Deluxe Panorama	AVAILABLE	750000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	34	2	2026-12-27 10:13:05.549417+07	32	1
38	8	202	2	Deluxe Ocean View King	AVAILABLE	1850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công hướng biển, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe hướng biển Mỹ Khê trực diện, ban công rộng đón bình minh.	38	2	2026-11-24 13:43:15.515618+07	7	1
131	16	203	2	Deluxe Panorama	AVAILABLE	1350000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	34	2	2026-12-27 10:13:06.25585+07	35	1
30	1	2004	1	Executive Business Suite	AVAILABLE	950000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:23:09.169578+07	4	1
37	8	201	2	Deluxe Ocean View King	AVAILABLE	1850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công hướng biển, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe hướng biển Mỹ Khê trực diện, ban công rộng đón bình minh.	38	2	2026-11-24 13:43:15.489744+07	7	1
39	8	203	2	Deluxe Ocean View King	AVAILABLE	1850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công hướng biển, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe hướng biển Mỹ Khê trực diện, ban công rộng đón bình minh.	38	2	2026-11-24 13:43:15.543655+07	7	1
140	17	203	2	Deluxe Panorama	AVAILABLE	820000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	34	2	2026-12-27 10:13:06.932246+07	38	1
113	14	203	2	Deluxe Panorama	AVAILABLE	1450000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	34	2	2026-12-27 10:13:04.826255+07	29	1
123	15	301	3	Premier Executive Suite	AVAILABLE	1090000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	52	3	2026-12-27 10:13:05.678892+07	33	1
132	16	301	3	Premier Executive Suite	AVAILABLE	1960000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	52	3	2026-12-27 10:13:06.375992+07	36	1
141	17	301	3	Premier Executive Suite	AVAILABLE	1190000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	52	3	2026-12-27 10:13:07.067061+07	39	1
148	18	202	2	Deluxe Panorama	AVAILABLE	1650000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	34	2	2026-12-27 10:13:07.587806+07	41	1
154	18	402	4	Grand Signature Villa	AVAILABLE	3550000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	85	4	2026-12-27 10:13:07.95276+07	43	1
160	19	302	3	Premier Executive Suite	AVAILABLE	2830000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	52	3	2026-12-27 10:13:08.452877+07	45	1
114	14	301	3	Premier Executive Suite	AVAILABLE	2100000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	52	3	2026-12-27 10:13:04.971962+07	30	1
124	15	302	3	Premier Executive Suite	AVAILABLE	1090000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	52	3	2026-12-27 10:13:05.705572+07	33	1
133	16	302	3	Premier Executive Suite	AVAILABLE	1960000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	52	3	2026-12-27 10:13:06.400912+07	36	1
142	17	302	3	Premier Executive Suite	AVAILABLE	1190000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	52	3	2026-12-27 10:13:07.088636+07	39	1
149	18	203	2	Deluxe Panorama	AVAILABLE	1650000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	34	2	2026-12-27 10:13:07.621562+07	41	1
155	18	403	4	Grand Signature Villa	AVAILABLE	3550000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	85	4	2026-12-27 10:13:07.980769+07	43	1
161	19	303	3	Premier Executive Suite	AVAILABLE	2830000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	52	3	2026-12-27 10:13:08.479954+07	45	1
115	14	302	3	Premier Executive Suite	AVAILABLE	2100000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	52	3	2026-12-27 10:13:04.995309+07	30	1
125	15	303	3	Premier Executive Suite	AVAILABLE	1090000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	52	3	2026-12-27 10:13:05.735318+07	33	1
134	16	303	3	Premier Executive Suite	AVAILABLE	1960000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	52	3	2026-12-27 10:13:06.426755+07	36	1
143	17	303	3	Premier Executive Suite	AVAILABLE	1190000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	52	3	2026-12-27 10:13:07.112398+07	39	1
150	18	301	3	Premier Executive Suite	AVAILABLE	2390000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	52	3	2026-12-27 10:13:07.749594+07	42	1
156	19	201	2	Deluxe Panorama	AVAILABLE	1950000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	34	2	2026-12-27 10:13:08.249037+07	44	1
20	1	1002	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:20:50.773937+07	1	1
116	14	303	3	Premier Executive Suite	AVAILABLE	2100000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	52	3	2026-12-27 10:13:05.019799+07	30	1
126	15	401	4	Grand Signature Villa	AVAILABLE	1610000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	85	4	2026-12-27 10:13:05.881109+07	34	1
135	16	401	4	Grand Signature Villa	AVAILABLE	2900000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	85	4	2026-12-27 10:13:06.556472+07	37	1
144	17	401	4	Grand Signature Villa	AVAILABLE	1760000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	85	4	2026-12-27 10:13:07.238628+07	40	1
151	18	302	3	Premier Executive Suite	AVAILABLE	2390000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	52	3	2026-12-27 10:13:07.775442+07	42	1
157	19	202	2	Deluxe Panorama	AVAILABLE	1950000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	34	2	2026-12-27 10:13:08.274097+07	44	1
162	19	401	4	Grand Signature Villa	AVAILABLE	4190000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	85	4	2026-12-27 10:13:08.623748+07	46	1
117	14	401	4	Grand Signature Villa	AVAILABLE	3120000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	85	4	2026-12-27 10:13:05.149125+07	31	1
127	15	402	4	Grand Signature Villa	AVAILABLE	1610000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	85	4	2026-12-27 10:13:05.918832+07	34	1
136	16	402	4	Grand Signature Villa	AVAILABLE	2900000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	85	4	2026-12-27 10:13:06.580105+07	37	1
145	17	402	4	Grand Signature Villa	AVAILABLE	1760000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	85	4	2026-12-27 10:13:07.262951+07	40	1
152	18	303	3	Premier Executive Suite	AVAILABLE	2390000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	52	3	2026-12-27 10:13:07.800411+07	42	1
158	19	203	2	Deluxe Panorama	AVAILABLE	1950000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	34	2	2026-12-27 10:13:08.301499+07	44	1
163	19	402	4	Grand Signature Villa	AVAILABLE	4190000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	85	4	2026-12-27 10:13:08.6504+07	46	1
118	14	402	4	Grand Signature Villa	AVAILABLE	3120000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	85	4	2026-12-27 10:13:05.174937+07	31	1
128	15	403	4	Grand Signature Villa	AVAILABLE	1610000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	85	4	2026-12-27 10:13:05.942722+07	34	1
137	16	403	4	Grand Signature Villa	AVAILABLE	2900000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	85	4	2026-12-27 10:13:06.604145+07	37	1
146	17	403	4	Grand Signature Villa	AVAILABLE	1760000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	85	4	2026-12-27 10:13:07.287239+07	40	1
153	18	401	4	Grand Signature Villa	AVAILABLE	3550000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	85	4	2026-12-27 10:13:07.923014+07	43	1
159	19	301	3	Premier Executive Suite	AVAILABLE	2830000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	52	3	2026-12-27 10:13:08.430764+07	45	1
164	19	403	4	Grand Signature Villa	AVAILABLE	4190000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cát Bà Cliffside Residence"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Cát Bà Cliffside Residence (Hải Phòng). Căn hộ nghỉ dưỡng sát vách đá hướng biển, riêng tư cho gia đình và nhóm bạn.	85	4	2026-12-27 10:13:08.674063+07	46	1
119	14	403	4	Grand Signature Villa	AVAILABLE	3120000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	85	4	2026-12-27 10:13:05.199002+07	31	1
129	16	201	2	Deluxe Panorama	AVAILABLE	1350000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tràng An Lotus Retreat & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Tràng An Lotus Retreat & Spa (Ninh Bình). Khu nghỉ dưỡng sinh thái giữa đầm sen và núi đá vôi di sản Tràng An.	34	2	2026-12-27 10:13:06.208187+07	35	1
138	17	201	2	Deluxe Panorama	AVAILABLE	820000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Tam Cốc Valley Eco Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Tam Cốc Valley Eco Lodge (Ninh Bình). Bungalow mái lá hướng cánh đồng lúa vàng và sông Ngô Đồng thơ mộng.	34	2	2026-12-27 10:13:06.882787+07	38	1
147	18	201	2	Deluxe Panorama	AVAILABLE	1650000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Lan Hạ Bay Grand Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Lan Hạ Bay Grand Hotel (Hải Phòng). Khách sạn 5 sao nhìn thẳng ra vịnh Lan Hạ với hồ bơi vô cực tầng thượng.	34	2	2026-12-27 10:13:07.564738+07	41	1
27	1	2001	2	Executive Business Suite	AVAILABLE	950000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:22:34.560664+07	4	1
40	8	204	2	Deluxe Ocean View King	AVAILABLE	1850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công hướng biển, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-7/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe hướng biển Mỹ Khê trực diện, ban công rộng đón bình minh.	38	2	2026-11-24 13:43:15.565038+07	7	1
19	1	1001	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:20:38.121364+07	1	1
41	8	301	3	Premier Family Suite	AVAILABLE	3100000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường King, Phòng khách riêng, Bồn tắm, Ban công, Hồ bơi	http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite gia đình rộng 62m² tách biệt phòng khách và phòng ngủ sang trọng.	62	4	2026-11-24 13:43:15.650937+07	8	1
21	1	1003	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:21:00.654796+07	1	1
22	1	1004	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:21:06.694139+07	1	1
23	1	1005	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:21:13.31247+07	1	1
29	1	2003	2	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:22:58.764366+07	1	1
33	1	2007	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:23:45.645335+07	1	1
28	1	2002	2	Royal Suite Jacuzzi	AVAILABLE	1800000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:22:48.497683+07	5	1
32	1	2006	1	Standard Double	AVAILABLE	500000.00	3500.00	20000.00	\N	\N	\N	\N	\N	\N	2	2026-09-19 15:23:33.935494+07	1	1
34	1	2008	2	Executive Business Suite	AVAILABLE	950000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:24:03.269497+07	4	1
42	8	302	3	Premier Family Suite	AVAILABLE	3100000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường King, Phòng khách riêng, Bồn tắm, Ban công, Hồ bơi	http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite gia đình rộng 62m² tách biệt phòng khách và phòng ngủ sang trọng.	62	4	2026-11-24 13:43:15.677001+07	8	1
43	8	303	3	Premier Family Suite	AVAILABLE	3100000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường King, Phòng khách riêng, Bồn tắm, Ban công, Hồ bơi	http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-8/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite gia đình rộng 62m² tách biệt phòng khách và phòng ngủ sang trọng.	62	4	2026-11-24 13:43:15.703741+07	8	1
44	8	401	4	Oceanfront Pool Villa	AVAILABLE	5800000.00	3500.00	15000.00	Wifi 5G, Hồ bơi riêng, Bồn tắm Jacuzzi, Bếp riêng, Ban công biển, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #3"}]	\N	Biệt thự sát biển có hồ bơi nước mặn riêng và khu BBQ sân vườn.	120	6	2026-11-24 13:43:15.782318+07	9	1
45	8	402	4	Oceanfront Pool Villa	AVAILABLE	5800000.00	3500.00	15000.00	Wifi 5G, Hồ bơi riêng, Bồn tắm Jacuzzi, Bếp riêng, Ban công biển, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-8/room-type-9/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #3"}]	\N	Biệt thự sát biển có hồ bơi nước mặn riêng và khu BBQ sân vườn.	120	6	2026-11-24 13:43:15.80604+07	9	1
46	9	201	2	Urban Studio City View	AVAILABLE	950000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	32	2	2026-11-24 13:43:16.687121+07	10	1
47	9	202	2	Urban Studio City View	AVAILABLE	950000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	32	2	2026-11-24 13:43:16.713321+07	10	1
48	9	203	2	Urban Studio City View	AVAILABLE	950000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	32	2	2026-11-24 13:43:16.737367+07	10	1
49	9	204	2	Urban Studio City View	AVAILABLE	950000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	32	2	2026-11-24 13:43:16.760435+07	10	1
50	9	205	2	Urban Studio City View	AVAILABLE	950000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bếp riêng, Máy giặt, Smart TV, Bàn làm việc, View thành phố	http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-10/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ Studio hiện đại trung tâm Sài Gòn, phù hợp khách công tác và lưu trú dài ngày.	32	2	2026-11-24 13:43:16.784829+07	10	1
51	9	301	3	Executive 1BR Apartment	AVAILABLE	1550000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Phòng khách riêng, Bếp đầy đủ, Ban công, Smart TV, Gym	http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ 1 phòng ngủ rộng rãi, cửa kính chạm trần nhìn toàn cảnh trung tâm.	52	3	2026-11-24 13:43:16.853424+07	11	1
52	9	302	3	Executive 1BR Apartment	AVAILABLE	1550000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Phòng khách riêng, Bếp đầy đủ, Ban công, Smart TV, Gym	http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ 1 phòng ngủ rộng rãi, cửa kính chạm trần nhìn toàn cảnh trung tâm.	52	3	2026-11-24 13:43:16.877811+07	11	1
53	9	303	3	Executive 1BR Apartment	AVAILABLE	1550000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Phòng khách riêng, Bếp đầy đủ, Ban công, Smart TV, Gym	http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ 1 phòng ngủ rộng rãi, cửa kính chạm trần nhìn toàn cảnh trung tâm.	52	3	2026-11-24 13:43:16.904193+07	11	1
54	9	304	3	Executive 1BR Apartment	AVAILABLE	1550000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Phòng khách riêng, Bếp đầy đủ, Ban công, Smart TV, Gym	http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_13_87fd00d2.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-11/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ 1 phòng ngủ rộng rãi, cửa kính chạm trần nhìn toàn cảnh trung tâm.	52	3	2026-11-24 13:43:16.92673+07	11	1
55	9	401	4	Skyline Duplex Loft	AVAILABLE	2900000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Thông tầng Duplex, Bồn tắm, Bếp đảo, Ban công panorama	http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ thông tầng sang trọng tầng cao nhất với tầm nhìn 270 độ về Landmark.	88	4	2026-11-24 13:43:16.995299+07	12	1
56	9	402	4	Skyline Duplex Loft	AVAILABLE	2900000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Thông tầng Duplex, Bồn tắm, Bếp đảo, Ban công panorama	http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_15_e496b420.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-9/room-type-12/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Căn hộ thông tầng sang trọng tầng cao nhất với tầm nhìn 270 độ về Landmark.	88	4	2026-11-24 13:43:17.023354+07	12	1
57	10	201	2	Cozy Pine Attic Room	AVAILABLE	680000.00	3500.00	15000.00	Wifi 5G, Máy sưởi, Ban công rừng thông, Smart TV, Trà chiều miễn phí	http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng áp mái gỗ thông ấm cúng, view thẳng thung lũng sương mù.	26	2	2026-11-24 13:43:17.860882+07	13	1
58	10	202	2	Cozy Pine Attic Room	AVAILABLE	680000.00	3500.00	15000.00	Wifi 5G, Máy sưởi, Ban công rừng thông, Smart TV, Trà chiều miễn phí	http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng áp mái gỗ thông ấm cúng, view thẳng thung lũng sương mù.	26	2	2026-11-24 13:43:17.88537+07	13	1
59	10	203	2	Cozy Pine Attic Room	AVAILABLE	680000.00	3500.00	15000.00	Wifi 5G, Máy sưởi, Ban công rừng thông, Smart TV, Trà chiều miễn phí	http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng áp mái gỗ thông ấm cúng, view thẳng thung lũng sương mù.	26	2	2026-11-24 13:43:17.909348+07	13	1
60	10	204	2	Cozy Pine Attic Room	AVAILABLE	680000.00	3500.00	15000.00	Wifi 5G, Máy sưởi, Ban công rừng thông, Smart TV, Trà chiều miễn phí	http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-13/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng áp mái gỗ thông ấm cúng, view thẳng thung lũng sương mù.	26	2	2026-11-24 13:43:17.934058+07	13	1
61	10	301	3	Garden View Wooden Bungalow	AVAILABLE	1250000.00	3500.00	15000.00	Wifi 5G, Bồn tắm gỗ, Sân vườn riêng, Ban công, Khu BBQ, Smart TV	http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow độc lập giữa vườn cẩm tú cầu, có bồn tắm ngâm thảo dược.	42	3	2026-11-24 13:43:18.005407+07	14	1
62	10	302	3	Garden View Wooden Bungalow	AVAILABLE	1250000.00	3500.00	15000.00	Wifi 5G, Bồn tắm gỗ, Sân vườn riêng, Ban công, Khu BBQ, Smart TV	http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow độc lập giữa vườn cẩm tú cầu, có bồn tắm ngâm thảo dược.	42	3	2026-11-24 13:43:18.031905+07	14	1
63	10	303	3	Garden View Wooden Bungalow	AVAILABLE	1250000.00	3500.00	15000.00	Wifi 5G, Bồn tắm gỗ, Sân vườn riêng, Ban công, Khu BBQ, Smart TV	http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow độc lập giữa vườn cẩm tú cầu, có bồn tắm ngâm thảo dược.	42	3	2026-11-24 13:43:18.057649+07	14	1
64	10	304	3	Garden View Wooden Bungalow	AVAILABLE	1250000.00	3500.00	15000.00	Wifi 5G, Bồn tắm gỗ, Sân vườn riêng, Ban công, Khu BBQ, Smart TV	http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_12_257fa05d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-14/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow độc lập giữa vườn cẩm tú cầu, có bồn tắm ngâm thảo dược.	42	3	2026-11-24 13:43:18.08365+07	14	1
65	10	401	4	Pine Valley Private Villa 3BR	AVAILABLE	3600000.00	3500.00	15000.00	Wifi 5G, 3 Phòng ngủ, Lò sưởi, Bếp riêng, Sân BBQ, View thung lũng, Bãi đỗ ô tô	http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #3"}]	\N	Biệt thự nguyên căn 3 phòng ngủ dành cho gia đình hoặc nhóm bạn nghỉ dưỡng Đà Lạt.	140	6	2026-11-24 13:43:18.165275+07	15	1
66	10	402	4	Pine Valley Private Villa 3BR	AVAILABLE	3600000.00	3500.00	15000.00	Wifi 5G, 3 Phòng ngủ, Lò sưởi, Bếp riêng, Sân BBQ, View thung lũng, Bãi đỗ ô tô	http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_10_e3738e29.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_11_e694eb97.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-10/room-type-15/11242026_18_caa7aa82.jpg", "caption": "Ảnh thực tế #3"}]	\N	Biệt thự nguyên căn 3 phòng ngủ dành cho gia đình hoặc nhóm bạn nghỉ dưỡng Đà Lạt.	140	6	2026-11-24 13:43:18.202941+07	15	1
68	11	202	2	Tropical Garden Bungalow	AVAILABLE	1650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Sân hiên vườn dừa, Bồn tắm ngoài trời, Ăn sáng Buffet, Bãi biển riêng	http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow mái lá nhiệt đới bao quanh bởi vườn dừa xanh mát, cách biển 50m.	44	2	2026-11-24 13:43:19.102261+07	16	1
69	11	203	2	Tropical Garden Bungalow	AVAILABLE	1650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Sân hiên vườn dừa, Bồn tắm ngoài trời, Ăn sáng Buffet, Bãi biển riêng	http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow mái lá nhiệt đới bao quanh bởi vườn dừa xanh mát, cách biển 50m.	44	2	2026-11-24 13:43:19.125609+07	16	1
70	11	204	2	Tropical Garden Bungalow	AVAILABLE	1650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Sân hiên vườn dừa, Bồn tắm ngoài trời, Ăn sáng Buffet, Bãi biển riêng	http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow mái lá nhiệt đới bao quanh bởi vườn dừa xanh mát, cách biển 50m.	44	2	2026-11-24 13:43:19.158172+07	16	1
71	11	301	3	Sunset Beachfront Suite	AVAILABLE	2850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View biển hoàng hôn, Ban công rộng, Bồn tắm, Minibar, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite sát biển đón trọn ánh hoàng hôn Phú Quốc ngay từ ban công riêng.	60	3	2026-11-24 13:43:19.243204+07	17	1
72	11	302	3	Sunset Beachfront Suite	AVAILABLE	2850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View biển hoàng hôn, Ban công rộng, Bồn tắm, Minibar, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite sát biển đón trọn ánh hoàng hôn Phú Quốc ngay từ ban công riêng.	60	3	2026-11-24 13:43:19.272518+07	17	1
73	11	303	3	Sunset Beachfront Suite	AVAILABLE	2850000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View biển hoàng hôn, Ban công rộng, Bồn tắm, Minibar, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_6_bcfec9fc.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-17/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite sát biển đón trọn ánh hoàng hôn Phú Quốc ngay từ ban công riêng.	60	3	2026-11-24 13:43:19.301035+07	17	1
74	11	401	4	Grand Island Pool Villa	AVAILABLE	6200000.00	3500.00	15000.00	Wifi 5G, Hồ bơi riêng 35m², 2 Phòng ngủ lớn, Phòng khách, Bếp, Quản gia riêng	http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #3"}]	\N	Biệt thự hồ bơi cao cấp nhất khu nghỉ dưỡng với dịch vụ quản gia riêng 24/7.	135	6	2026-11-24 13:43:19.3764+07	18	1
75	11	402	4	Grand Island Pool Villa	AVAILABLE	6200000.00	3500.00	15000.00	Wifi 5G, Hồ bơi riêng 35m², 2 Phòng ngủ lớn, Phòng khách, Bếp, Quản gia riêng	http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_8_559c126d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-18/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #3"}]	\N	Biệt thự hồ bơi cao cấp nhất khu nghỉ dưỡng với dịch vụ quản gia riêng 24/7.	135	6	2026-11-24 13:43:19.400317+07	18	1
76	12	201	2	Superior Bay Twin	AVAILABLE	1150000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	32	2	2026-11-24 13:43:20.224971+07	19	1
77	12	202	2	Superior Bay Twin	AVAILABLE	1150000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	32	2	2026-11-24 13:43:20.247423+07	19	1
78	12	203	2	Superior Bay Twin	AVAILABLE	1150000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	32	2	2026-11-24 13:43:20.270809+07	19	1
79	12	204	2	Superior Bay Twin	AVAILABLE	1150000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	32	2	2026-11-24 13:43:20.293183+07	19	1
80	12	205	2	Superior Bay Twin	AVAILABLE	1150000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường đơn, View vịnh, Smart TV, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_3_1cb2da8c.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-19/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Superior thoáng sáng, ngắm trọn khung cảnh Vịnh Hạ Long.	32	2	2026-11-24 13:43:20.315133+07	19	1
81	12	301	3	Emerald Panorama Suite	AVAILABLE	2350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công view Vịnh, Bồn tắm, Minibar, Hồ bơi, Sky Bar	http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite tầng cao tầm nhìn toàn cảnh Vịnh Hạ Long và cầu Bãi Cháy về đêm.	56	3	2026-11-24 13:43:20.386398+07	20	1
82	12	302	3	Emerald Panorama Suite	AVAILABLE	2350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công view Vịnh, Bồn tắm, Minibar, Hồ bơi, Sky Bar	http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite tầng cao tầm nhìn toàn cảnh Vịnh Hạ Long và cầu Bãi Cháy về đêm.	56	3	2026-11-24 13:43:20.408206+07	20	1
83	12	303	3	Emerald Panorama Suite	AVAILABLE	2350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công view Vịnh, Bồn tắm, Minibar, Hồ bơi, Sky Bar	http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_23_3eaac2d6.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-12/room-type-20/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite tầng cao tầm nhìn toàn cảnh Vịnh Hạ Long và cầu Bãi Cháy về đêm.	56	3	2026-11-24 13:43:20.430673+07	20	1
84	13	201	2	Mediterranean Sea Breeze	AVAILABLE	780000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công đón gió biển, Smart TV, Café sáng miễn phí	http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Santorini trắng xanh tươi trẻ, tặng 2 ly café Bistro mỗi sáng.	28	2	2026-11-24 13:43:21.261434+07	21	1
85	13	202	2	Mediterranean Sea Breeze	AVAILABLE	780000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công đón gió biển, Smart TV, Café sáng miễn phí	http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Santorini trắng xanh tươi trẻ, tặng 2 ly café Bistro mỗi sáng.	28	2	2026-11-24 13:43:21.294626+07	21	1
86	13	203	2	Mediterranean Sea Breeze	AVAILABLE	780000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công đón gió biển, Smart TV, Café sáng miễn phí	http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Santorini trắng xanh tươi trẻ, tặng 2 ly café Bistro mỗi sáng.	28	2	2026-11-24 13:43:21.317074+07	21	1
87	13	204	2	Mediterranean Sea Breeze	AVAILABLE	780000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công đón gió biển, Smart TV, Café sáng miễn phí	http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-21/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Santorini trắng xanh tươi trẻ, tặng 2 ly café Bistro mỗi sáng.	28	2	2026-11-24 13:43:21.340237+07	21	1
88	13	301	3	Coastal Family Loft	AVAILABLE	1480000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường lớn, Góc bếp nhỏ, Ban công, Smart TV, Thuê xe máy	http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng gia đình 2 giường lớn phù hợp nhóm bạn đi biển Nha Trang.	48	4	2026-11-24 13:43:21.427952+07	22	1
89	13	302	3	Coastal Family Loft	AVAILABLE	1480000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường lớn, Góc bếp nhỏ, Ban công, Smart TV, Thuê xe máy	http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng gia đình 2 giường lớn phù hợp nhóm bạn đi biển Nha Trang.	48	4	2026-11-24 13:43:21.452772+07	22	1
90	13	303	3	Coastal Family Loft	AVAILABLE	1480000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Giường lớn, Góc bếp nhỏ, Ban công, Smart TV, Thuê xe máy	http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_22_b1f4e16f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_24_ec77a3d7.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-13/room-type-22/11242026_14_82efb0ee.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng gia đình 2 giường lớn phù hợp nhóm bạn đi biển Nha Trang.	48	4	2026-11-24 13:43:21.478047+07	22	1
91	3	201	2	Standard City Double	AVAILABLE	650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Smart TV, Bàn làm việc, Thang máy, Lễ tân 24/7	http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng tiêu chuẩn gọn gàng sạch sẽ ngay trung tâm Cầu Giấy, phù hợp khách công tác.	26	2	2026-11-24 13:43:22.194821+07	23	1
92	3	202	2	Standard City Double	AVAILABLE	650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Smart TV, Bàn làm việc, Thang máy, Lễ tân 24/7	http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng tiêu chuẩn gọn gàng sạch sẽ ngay trung tâm Cầu Giấy, phù hợp khách công tác.	26	2	2026-11-24 13:43:22.222319+07	23	1
93	3	203	2	Standard City Double	AVAILABLE	650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Smart TV, Bàn làm việc, Thang máy, Lễ tân 24/7	http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng tiêu chuẩn gọn gàng sạch sẽ ngay trung tâm Cầu Giấy, phù hợp khách công tác.	26	2	2026-11-24 13:43:22.247015+07	23	1
94	3	204	2	Standard City Double	AVAILABLE	650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Smart TV, Bàn làm việc, Thang máy, Lễ tân 24/7	http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_4_d98d7b84.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-23/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng tiêu chuẩn gọn gàng sạch sẽ ngay trung tâm Cầu Giấy, phù hợp khách công tác.	26	2	2026-11-24 13:43:22.273189+07	23	1
95	3	301	3	Deluxe Balcony King	AVAILABLE	980000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công, Bồn tắm, Minibar, Smart TV, Ăn sáng	http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe có ban công thoáng mát, nội thất gỗ ấm áp sang trọng.	35	2	2026-11-24 13:43:22.34851+07	24	1
96	3	302	3	Deluxe Balcony King	AVAILABLE	980000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công, Bồn tắm, Minibar, Smart TV, Ăn sáng	http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe có ban công thoáng mát, nội thất gỗ ấm áp sang trọng.	35	2	2026-11-24 13:43:22.372636+07	24	1
97	3	303	3	Deluxe Balcony King	AVAILABLE	980000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công, Bồn tắm, Minibar, Smart TV, Ăn sáng	http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-3/room-type-24/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Deluxe có ban công thoáng mát, nội thất gỗ ấm áp sang trọng.	35	2	2026-11-24 13:43:22.396498+07	24	1
98	4	201	2	Luxury King Suite	AVAILABLE	1350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet, Bãi đỗ ô tô	http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Suite cao cấp với thiết kế tân cổ điển thanh lịch.	42	2	2026-11-24 13:43:22.896586+07	25	1
99	4	202	2	Luxury King Suite	AVAILABLE	1350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet, Bãi đỗ ô tô	http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Suite cao cấp với thiết kế tân cổ điển thanh lịch.	42	2	2026-11-24 13:43:22.919452+07	25	1
100	4	203	2	Luxury King Suite	AVAILABLE	1350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet, Bãi đỗ ô tô	http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Suite cao cấp với thiết kế tân cổ điển thanh lịch.	42	2	2026-11-24 13:43:22.941467+07	25	1
101	4	204	2	Luxury King Suite	AVAILABLE	1350000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Bồn tắm, Smart TV, Minibar, Ăn sáng Buffet, Bãi đỗ ô tô	http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-25/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng Suite cao cấp với thiết kế tân cổ điển thanh lịch.	42	2	2026-11-24 13:43:22.963691+07	25	1
102	4	301	3	Executive Corner Suite	AVAILABLE	2100000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Mặt thoáng, Bồn tắm Jacuzzi, Phòng khách, Minibar	http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng góc 2 mặt kính rộng thoáng với khu tiếp khách riêng.	58	3	2026-11-24 13:43:23.03272+07	26	1
103	4	302	3	Executive Corner Suite	AVAILABLE	2100000.00	3500.00	15000.00	Wifi 5G, Điều hòa, 2 Mặt thoáng, Bồn tắm Jacuzzi, Phòng khách, Minibar	http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_2_dd7b0b73.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-4/room-type-26/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng góc 2 mặt kính rộng thoáng với khu tiếp khách riêng.	58	3	2026-11-24 13:43:23.056325+07	26	1
104	7	201	2	Old Quarter Classic	AVAILABLE	1200000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View phố cổ, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Đông Dương ngay trung tâm Hoàn Kiếm, đi bộ ra Hồ Gươm.	32	2	2026-11-24 13:43:23.667782+07	27	1
105	7	202	2	Old Quarter Classic	AVAILABLE	1200000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View phố cổ, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Đông Dương ngay trung tâm Hoàn Kiếm, đi bộ ra Hồ Gươm.	32	2	2026-11-24 13:43:23.691324+07	27	1
106	7	203	2	Old Quarter Classic	AVAILABLE	1200000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View phố cổ, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Đông Dương ngay trung tâm Hoàn Kiếm, đi bộ ra Hồ Gươm.	32	2	2026-11-24 13:43:23.714573+07	27	1
107	7	204	2	Old Quarter Classic	AVAILABLE	1200000.00	3500.00	15000.00	Wifi 5G, Điều hòa, View phố cổ, Smart TV, Minibar, Ăn sáng Buffet	http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_17_8cf4f5b3.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_16_1080f109.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-27/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Phòng phong cách Đông Dương ngay trung tâm Hoàn Kiếm, đi bộ ra Hồ Gươm.	32	2	2026-11-24 13:43:23.736733+07	27	1
109	7	302	3	Grand Opera Suite	AVAILABLE	2450000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công phố Lý Thường Kiệt, Bồn tắm, Sky Bar, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite hạng sang nhìn ra kiến trúc Pháp cổ tuyệt đẹp của quận Hoàn Kiếm.	55	3	2026-11-24 13:43:23.833154+07	28	1
110	7	303	3	Grand Opera Suite	AVAILABLE	2450000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công phố Lý Thường Kiệt, Bồn tắm, Sky Bar, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite hạng sang nhìn ra kiến trúc Pháp cổ tuyệt đẹp của quận Hoàn Kiếm.	55	3	2026-11-24 13:43:23.855659+07	28	1
67	11	201	2	Tropical Garden Bungalow	CLEANING	1650000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Sân hiên vườn dừa, Bồn tắm ngoài trời, Ăn sáng Buffet, Bãi biển riêng	http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_9_a5bab24d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_7_d087748d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-11/room-type-16/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	Bungalow mái lá nhiệt đới bao quanh bởi vườn dừa xanh mát, cách biển 50m.	44	2	2026-11-24 13:43:19.073569+07	16	1
108	7	301	3	Grand Opera Suite	BOOKED	2450000.00	3500.00	15000.00	Wifi 5G, Điều hòa, Ban công phố Lý Thường Kiệt, Bồn tắm, Sky Bar, Đưa đón sân bay	http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_5_05c7841f.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-7/room-type-28/11242026_19_1bcd9573.jpg", "caption": "Ảnh thực tế #3"}]	\N	Suite hạng sang nhìn ra kiến trúc Pháp cổ tuyệt đẹp của quận Hoàn Kiếm.	55	3	2026-11-24 13:43:23.809999+07	28	1
35	1	2009	1	Executive Business Suite	AVAILABLE	950000.00	3500.00	20000.00	\N	http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg	[{"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_1_681aa90d.jpg", "caption": "Ảnh thực tế #1"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_21_2ef7c25a.jpg", "caption": "Ảnh thực tế #2"}, {"url": "http://localhost:8080/api/v1/media/images/property-1/room-type-4/11242026_20_1974e4f6.jpg", "caption": "Ảnh thực tế #3"}]	\N	\N	\N	2	2026-09-19 15:24:21.941941+07	4	1
120	15	201	2	Deluxe Panorama	AVAILABLE	750000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Cát Cát Timber Homestay"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bản Cát Cát Timber Homestay (Lào Cai). Homestay gỗ pơ-mu ấm cúng nằm giữa ruộng bậc thang và suối trong veo.	34	2	2026-12-27 10:13:05.487042+07	32	1
165	20	201	2	Deluxe Panorama	AVAILABLE	1150000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	34	2	2026-12-27 10:13:08.962139+07	47	1
166	20	202	2	Deluxe Panorama	AVAILABLE	1150000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	34	2	2026-12-27 10:13:08.98916+07	47	1
167	20	203	2	Deluxe Panorama	AVAILABLE	1150000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	34	2	2026-12-27 10:13:09.013365+07	47	1
168	20	301	3	Premier Executive Suite	AVAILABLE	1670000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	52	3	2026-12-27 10:13:09.138694+07	48	1
169	20	302	3	Premier Executive Suite	AVAILABLE	1670000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	52	3	2026-12-27 10:13:09.163615+07	48	1
170	20	303	3	Premier Executive Suite	AVAILABLE	1670000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	52	3	2026-12-27 10:13:09.189806+07	48	1
171	20	401	4	Grand Signature Villa	AVAILABLE	2470000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	85	4	2026-12-27 10:13:09.32444+07	49	1
172	20	402	4	Grand Signature Villa	AVAILABLE	2470000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	85	4	2026-12-27 10:13:09.360348+07	49	1
173	20	403	4	Grand Signature Villa	AVAILABLE	2470000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Mộc Châu Tea Hill Boutique Resort"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Mộc Châu Tea Hill Boutique Resort (Sơn La). Resort ẩn mình giữa đồi chè trái tim xanh mướt và khí hậu cao nguyên mát lành.	85	4	2026-12-27 10:13:09.38917+07	49	1
174	21	201	2	Deluxe Panorama	AVAILABLE	980000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	34	2	2026-12-27 10:13:09.669755+07	50	1
175	21	202	2	Deluxe Panorama	AVAILABLE	980000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	34	2	2026-12-27 10:13:09.692613+07	50	1
176	21	203	2	Deluxe Panorama	AVAILABLE	980000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	34	2	2026-12-27 10:13:09.721447+07	50	1
177	21	301	3	Premier Executive Suite	AVAILABLE	1420000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	52	3	2026-12-27 10:13:09.857403+07	51	1
178	21	302	3	Premier Executive Suite	AVAILABLE	1420000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	52	3	2026-12-27 10:13:09.882465+07	51	1
179	21	303	3	Premier Executive Suite	AVAILABLE	1420000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	52	3	2026-12-27 10:13:09.911348+07	51	1
180	21	401	4	Grand Signature Villa	AVAILABLE	2110000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	85	4	2026-12-27 10:13:10.056786+07	52	1
181	21	402	4	Grand Signature Villa	AVAILABLE	2110000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	85	4	2026-12-27 10:13:10.080175+07	52	1
182	21	403	4	Grand Signature Villa	AVAILABLE	2110000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bản Giốc Waterfall Heritage Lodge"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bản Giốc Waterfall Heritage Lodge (Cao Bằng). Khu nghỉ dưỡng đậm bản sắc vùng cao nằm cách thác Bản Giốc chỉ 800m.	85	4	2026-12-27 10:13:10.104876+07	52	1
183	22	201	2	Deluxe Panorama	AVAILABLE	780000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	34	2	2026-12-27 10:13:10.382768+07	53	1
184	22	202	2	Deluxe Panorama	AVAILABLE	780000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	34	2	2026-12-27 10:13:10.41071+07	53	1
185	22	203	2	Deluxe Panorama	AVAILABLE	780000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	34	2	2026-12-27 10:13:10.439055+07	53	1
186	22	301	3	Premier Executive Suite	AVAILABLE	1130000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	52	3	2026-12-27 10:13:10.575882+07	54	1
187	22	302	3	Premier Executive Suite	AVAILABLE	1130000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	52	3	2026-12-27 10:13:10.605638+07	54	1
188	22	303	3	Premier Executive Suite	AVAILABLE	1130000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	52	3	2026-12-27 10:13:10.631601+07	54	1
189	22	401	4	Grand Signature Villa	AVAILABLE	1680000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	85	4	2026-12-27 10:13:10.763501+07	55	1
190	22	402	4	Grand Signature Villa	AVAILABLE	1680000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	85	4	2026-12-27 10:13:10.787169+07	55	1
191	22	403	4	Grand Signature Villa	AVAILABLE	1680000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hà Giang Stone Plateau Retreat"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Hà Giang Stone Plateau Retreat (Tuyên Quang). Nhà trình tường hiện đại ngắm biển mây sớm và hẻm vực hùng vĩ.	85	4	2026-12-27 10:13:10.810383+07	55	1
192	23	201	2	Deluxe Panorama	AVAILABLE	1050000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	34	2	2026-12-27 10:13:11.093007+07	56	1
193	23	202	2	Deluxe Panorama	AVAILABLE	1050000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	34	2	2026-12-27 10:13:11.124907+07	56	1
194	23	203	2	Deluxe Panorama	AVAILABLE	1050000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	34	2	2026-12-27 10:13:11.155969+07	56	1
195	23	301	3	Premier Executive Suite	AVAILABLE	1520000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	52	3	2026-12-27 10:13:11.286903+07	57	1
196	23	302	3	Premier Executive Suite	AVAILABLE	1520000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	52	3	2026-12-27 10:13:11.31102+07	57	1
197	23	303	3	Premier Executive Suite	AVAILABLE	1520000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	52	3	2026-12-27 10:13:11.334242+07	57	1
198	23	401	4	Grand Signature Villa	AVAILABLE	2260000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	85	4	2026-12-27 10:13:11.456109+07	58	1
199	23	402	4	Grand Signature Villa	AVAILABLE	2260000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	85	4	2026-12-27 10:13:11.48141+07	58	1
200	23	403	4	Grand Signature Villa	AVAILABLE	2260000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Kinh Bắc Executive Hotel & Suites"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Kinh Bắc Executive Hotel & Suites (Bắc Ninh). Khách sạn doanh nhân cao cấp trung tâm thủ phủ công nghiệp miền Bắc.	85	4	2026-12-27 10:13:11.506027+07	58	1
201	24	201	2	Deluxe Panorama	AVAILABLE	1550000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	34	2	2026-12-27 10:13:11.768185+07	59	1
202	24	202	2	Deluxe Panorama	AVAILABLE	1550000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	34	2	2026-12-27 10:13:11.793518+07	59	1
203	24	203	2	Deluxe Panorama	AVAILABLE	1550000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	34	2	2026-12-27 10:13:11.816686+07	59	1
204	24	301	3	Premier Executive Suite	AVAILABLE	2250000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	52	3	2026-12-27 10:13:11.939038+07	60	1
205	24	302	3	Premier Executive Suite	AVAILABLE	2250000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	52	3	2026-12-27 10:13:11.964306+07	60	1
206	24	303	3	Premier Executive Suite	AVAILABLE	2250000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	52	3	2026-12-27 10:13:11.991906+07	60	1
207	24	401	4	Grand Signature Villa	AVAILABLE	3330000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	85	4	2026-12-27 10:13:12.124438+07	61	1
208	24	402	4	Grand Signature Villa	AVAILABLE	3330000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	85	4	2026-12-27 10:13:12.149344+07	61	1
209	24	403	4	Grand Signature Villa	AVAILABLE	3330000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Thanh Thủy Mineral Onsen Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Thanh Thủy Mineral Onsen Resort (Phú Thọ). Khu nghỉ dưỡng tắm khoáng nóng Onsen chuẩn Nhật giữa không gian xanh.	85	4	2026-12-27 10:13:12.173569+07	61	1
210	25	201	2	Deluxe Panorama	AVAILABLE	1420000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	34	2	2026-12-27 10:13:12.463256+07	62	1
211	25	202	2	Deluxe Panorama	AVAILABLE	1420000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	34	2	2026-12-27 10:13:12.493446+07	62	1
212	25	203	2	Deluxe Panorama	AVAILABLE	1420000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	34	2	2026-12-27 10:13:12.526111+07	62	1
213	25	301	3	Premier Executive Suite	AVAILABLE	2060000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	52	3	2026-12-27 10:13:12.658918+07	63	1
214	25	302	3	Premier Executive Suite	AVAILABLE	2060000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	52	3	2026-12-27 10:13:12.688364+07	63	1
215	25	303	3	Premier Executive Suite	AVAILABLE	2060000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	52	3	2026-12-27 10:13:12.712253+07	63	1
216	25	401	4	Grand Signature Villa	AVAILABLE	3050000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	85	4	2026-12-27 10:13:12.837153+07	64	1
217	25	402	4	Grand Signature Villa	AVAILABLE	3050000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	85	4	2026-12-27 10:13:12.863823+07	64	1
218	25	403	4	Grand Signature Villa	AVAILABLE	3050000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Pù Luông Terraced Valley Resort"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Pù Luông Terraced Valley Resort (Thanh Hoá). Khu nghỉ dưỡng hồ bơi tràn bờ ngắm toàn cảnh ruộng bậc thang Pù Luông.	85	4	2026-12-27 10:13:12.890588+07	64	1
219	26	201	2	Deluxe Panorama	AVAILABLE	1120000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	34	2	2026-12-27 10:13:13.216058+07	65	1
220	26	202	2	Deluxe Panorama	AVAILABLE	1120000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	34	2	2026-12-27 10:13:13.240845+07	65	1
221	26	203	2	Deluxe Panorama	AVAILABLE	1120000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	34	2	2026-12-27 10:13:13.263074+07	65	1
222	26	301	3	Premier Executive Suite	AVAILABLE	1620000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	52	3	2026-12-27 10:13:13.421703+07	66	1
223	26	302	3	Premier Executive Suite	AVAILABLE	1620000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	52	3	2026-12-27 10:13:13.445877+07	66	1
224	26	303	3	Premier Executive Suite	AVAILABLE	1620000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	52	3	2026-12-27 10:13:13.471833+07	66	1
225	26	401	4	Grand Signature Villa	AVAILABLE	2410000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	85	4	2026-12-27 10:13:13.629551+07	67	1
226	26	402	4	Grand Signature Villa	AVAILABLE	2410000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	85	4	2026-12-27 10:13:13.661016+07	67	1
227	26	403	4	Grand Signature Villa	AVAILABLE	2410000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Cửa Lò Pearl Bay Hotel & Spa"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Cửa Lò Pearl Bay Hotel & Spa (Nghệ An). Khách sạn mặt biển bãi cát mịn, chỉ vài bước chân ra sóng biển Cửa Lò.	85	4	2026-12-27 10:13:13.701691+07	67	1
228	27	201	2	Deluxe Panorama	AVAILABLE	1280000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	34	2	2026-12-27 10:13:14.019395+07	68	1
229	27	202	2	Deluxe Panorama	AVAILABLE	1280000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	34	2	2026-12-27 10:13:14.042172+07	68	1
230	27	203	2	Deluxe Panorama	AVAILABLE	1280000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	34	2	2026-12-27 10:13:14.069462+07	68	1
231	27	301	3	Premier Executive Suite	AVAILABLE	1860000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	52	3	2026-12-27 10:13:14.2353+07	69	1
232	27	302	3	Premier Executive Suite	AVAILABLE	1860000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	52	3	2026-12-27 10:13:14.268024+07	69	1
233	27	303	3	Premier Executive Suite	AVAILABLE	1860000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	52	3	2026-12-27 10:13:14.294849+07	69	1
234	27	401	4	Grand Signature Villa	AVAILABLE	2750000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	85	4	2026-12-27 10:13:14.435767+07	70	1
235	27	402	4	Grand Signature Villa	AVAILABLE	2750000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	85	4	2026-12-27 10:13:14.462107+07	70	1
236	27	403	4	Grand Signature Villa	AVAILABLE	2750000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Phong Nha Jungle Riverside Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Phong Nha Jungle Riverside Resort (Quảng Trị). Resort sinh thái giữa rừng nguyên sinh di sản và cửa ngõ khám phá hang động.	85	4	2026-12-27 10:13:14.488637+07	70	1
237	28	201	2	Deluxe Panorama	AVAILABLE	1720000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	34	2	2026-12-27 10:13:14.770273+07	71	1
238	28	202	2	Deluxe Panorama	AVAILABLE	1720000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	34	2	2026-12-27 10:13:14.796244+07	71	1
239	28	203	2	Deluxe Panorama	AVAILABLE	1720000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	34	2	2026-12-27 10:13:14.821919+07	71	1
240	28	301	3	Premier Executive Suite	AVAILABLE	2490000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	52	3	2026-12-27 10:13:14.956505+07	72	1
241	28	302	3	Premier Executive Suite	AVAILABLE	2490000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	52	3	2026-12-27 10:13:14.983473+07	72	1
242	28	303	3	Premier Executive Suite	AVAILABLE	2490000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	52	3	2026-12-27 10:13:15.007741+07	72	1
243	28	401	4	Grand Signature Villa	AVAILABLE	3700000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	85	4	2026-12-27 10:13:15.147025+07	73	1
244	28	402	4	Grand Signature Villa	AVAILABLE	3700000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	85	4	2026-12-27 10:13:15.173805+07	73	1
245	28	403	4	Grand Signature Villa	AVAILABLE	3700000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Hội An Lantern Riverfront Resort"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Hội An Lantern Riverfront Resort (Đà Nẵng). Khu nghỉ dưỡng mang âm hưởng phố cổ đèn lồng bên dòng sông Thu Bồn yên bình.	85	4	2026-12-27 10:13:15.200205+07	73	1
246	29	201	2	Deluxe Panorama	AVAILABLE	890000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	34	2	2026-12-27 10:13:15.472451+07	74	1
247	29	202	2	Deluxe Panorama	AVAILABLE	890000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	34	2	2026-12-27 10:13:15.502077+07	74	1
248	29	203	2	Deluxe Panorama	AVAILABLE	890000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	34	2	2026-12-27 10:13:15.532339+07	74	1
249	29	301	3	Premier Executive Suite	AVAILABLE	1290000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	52	3	2026-12-27 10:13:15.667944+07	75	1
250	29	302	3	Premier Executive Suite	AVAILABLE	1290000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	52	3	2026-12-27 10:13:15.694483+07	75	1
251	29	303	3	Premier Executive Suite	AVAILABLE	1290000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	52	3	2026-12-27 10:13:15.719714+07	75	1
252	29	401	4	Grand Signature Villa	AVAILABLE	1910000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	85	4	2026-12-27 10:13:15.847285+07	76	1
253	29	402	4	Grand Signature Villa	AVAILABLE	1910000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	85	4	2026-12-27 10:13:15.872636+07	76	1
254	29	403	4	Grand Signature Villa	AVAILABLE	1910000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Măng Đen Pine Mist Villa & Homestay"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Măng Đen Pine Mist Villa & Homestay (Quảng Ngãi). Biệt thự rừng thông quanh năm se lạnh, không gian săn mây và đốt lửa trại.	85	4	2026-12-27 10:13:15.906407+07	76	1
255	30	201	2	Deluxe Panorama	AVAILABLE	1880000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	34	2	2026-12-27 10:13:16.231372+07	77	1
256	30	202	2	Deluxe Panorama	AVAILABLE	1880000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	34	2	2026-12-27 10:13:16.260797+07	77	1
257	30	203	2	Deluxe Panorama	AVAILABLE	1880000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	34	2	2026-12-27 10:13:16.290972+07	77	1
258	30	301	3	Premier Executive Suite	AVAILABLE	2730000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	52	3	2026-12-27 10:13:16.444428+07	78	1
259	30	302	3	Premier Executive Suite	AVAILABLE	2730000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	52	3	2026-12-27 10:13:16.473753+07	78	1
260	30	303	3	Premier Executive Suite	AVAILABLE	2730000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	52	3	2026-12-27 10:13:16.502384+07	78	1
261	30	401	4	Grand Signature Villa	AVAILABLE	4040000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	85	4	2026-12-27 10:13:16.63323+07	79	1
262	30	402	4	Grand Signature Villa	AVAILABLE	4040000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	85	4	2026-12-27 10:13:16.657669+07	79	1
263	30	403	4	Grand Signature Villa	AVAILABLE	4040000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Quy Nhơn Kỳ Co Cliffside Resort"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Quy Nhơn Kỳ Co Cliffside Resort (Gia Lai). Resort 5 sao trên ghềnh đá Eo Gió với bãi biển riêng nước xanh ngọc bích.	85	4	2026-12-27 10:13:16.684631+07	79	1
264	31	201	2	Deluxe Panorama	AVAILABLE	1080000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	34	2	2026-12-27 10:13:17.053413+07	80	1
265	31	202	2	Deluxe Panorama	AVAILABLE	1080000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	34	2	2026-12-27 10:13:17.082954+07	80	1
266	31	203	2	Deluxe Panorama	AVAILABLE	1080000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	34	2	2026-12-27 10:13:17.109751+07	80	1
267	31	301	3	Premier Executive Suite	AVAILABLE	1570000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	52	3	2026-12-27 10:13:17.246316+07	81	1
268	31	302	3	Premier Executive Suite	AVAILABLE	1570000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	52	3	2026-12-27 10:13:17.278851+07	81	1
269	31	303	3	Premier Executive Suite	AVAILABLE	1570000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	52	3	2026-12-27 10:13:17.310224+07	81	1
270	31	401	4	Grand Signature Villa	AVAILABLE	2320000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	85	4	2026-12-27 10:13:17.463281+07	82	1
271	31	402	4	Grand Signature Villa	AVAILABLE	2320000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	85	4	2026-12-27 10:13:17.50037+07	82	1
272	31	403	4	Grand Signature Villa	AVAILABLE	2320000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Eo Gió Coastal Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Eo Gió Coastal Boutique Hotel (Gia Lai). Khách sạn boutique phong cách Địa Trung Hải nhìn thẳng ra biển lớn.	85	4	2026-12-27 10:13:17.526863+07	82	1
273	32	201	2	Deluxe Panorama	AVAILABLE	1360000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	34	2	2026-12-27 10:13:17.858572+07	83	1
274	32	202	2	Deluxe Panorama	AVAILABLE	1360000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	34	2	2026-12-27 10:13:17.888229+07	83	1
275	32	203	2	Deluxe Panorama	AVAILABLE	1360000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	34	2	2026-12-27 10:13:17.916197+07	83	1
276	32	301	3	Premier Executive Suite	AVAILABLE	1970000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	52	3	2026-12-27 10:13:18.048594+07	84	1
277	32	302	3	Premier Executive Suite	AVAILABLE	1970000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	52	3	2026-12-27 10:13:18.078352+07	84	1
278	32	303	3	Premier Executive Suite	AVAILABLE	1970000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	52	3	2026-12-27 10:13:18.102976+07	84	1
279	32	401	4	Grand Signature Villa	AVAILABLE	2920000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	85	4	2026-12-27 10:13:18.238905+07	85	1
280	32	402	4	Grand Signature Villa	AVAILABLE	2920000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	85	4	2026-12-27 10:13:18.263807+07	85	1
281	32	403	4	Grand Signature Villa	AVAILABLE	2920000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Gành Đá Đĩa Oceanfront Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Gành Đá Đĩa Oceanfront Resort (Đắk Lắk). Khu nghỉ dưỡng ven biển xanh nắng vàng, gần kề tháp Nghinh Phong và Gành Đá Đĩa.	85	4	2026-12-27 10:13:18.291658+07	85	1
282	33	201	2	Deluxe Panorama	AVAILABLE	760000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	34	2	2026-12-27 10:13:18.575936+07	86	1
283	33	202	2	Deluxe Panorama	AVAILABLE	760000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	34	2	2026-12-27 10:13:18.601631+07	86	1
284	33	203	2	Deluxe Panorama	AVAILABLE	760000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	34	2	2026-12-27 10:13:18.624796+07	86	1
285	33	301	3	Premier Executive Suite	AVAILABLE	1100000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	52	3	2026-12-27 10:13:18.74275+07	87	1
286	33	302	3	Premier Executive Suite	AVAILABLE	1100000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	52	3	2026-12-27 10:13:18.768259+07	87	1
287	33	303	3	Premier Executive Suite	AVAILABLE	1100000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	52	3	2026-12-27 10:13:18.792956+07	87	1
288	33	401	4	Grand Signature Villa	AVAILABLE	1630000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	85	4	2026-12-27 10:13:18.916006+07	88	1
289	33	402	4	Grand Signature Villa	AVAILABLE	1630000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	85	4	2026-12-27 10:13:18.941528+07	88	1
290	33	403	4	Grand Signature Villa	AVAILABLE	1630000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ban Mê Coffee Garden Lodge"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Ban Mê Coffee Garden Lodge (Đắk Lắk). Homestay giữa vườn cà phê đại ngàn, thưởng thức hương cà phê rang xay mỗi sáng.	85	4	2026-12-27 10:13:18.965906+07	88	1
291	34	201	2	Deluxe Panorama	AVAILABLE	1520000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	34	2	2026-12-27 10:13:19.242825+07	89	1
292	34	202	2	Deluxe Panorama	AVAILABLE	1520000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	34	2	2026-12-27 10:13:19.269032+07	89	1
293	34	203	2	Deluxe Panorama	AVAILABLE	1520000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	34	2	2026-12-27 10:13:19.293217+07	89	1
294	34	301	3	Premier Executive Suite	AVAILABLE	2200000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	52	3	2026-12-27 10:13:19.422804+07	90	1
295	34	302	3	Premier Executive Suite	AVAILABLE	2200000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	52	3	2026-12-27 10:13:19.448547+07	90	1
296	34	303	3	Premier Executive Suite	AVAILABLE	2200000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	52	3	2026-12-27 10:13:19.473226+07	90	1
297	34	401	4	Grand Signature Villa	AVAILABLE	3270000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	85	4	2026-12-27 10:13:19.597675+07	91	1
298	34	402	4	Grand Signature Villa	AVAILABLE	3270000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	85	4	2026-12-27 10:13:19.623169+07	91	1
299	34	403	4	Grand Signature Villa	AVAILABLE	3270000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Bãi Sau Grand Marina Hotel"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Bãi Sau Grand Marina Hotel (Hồ Chí Minh). Khách sạn mặt tiền biển Thùy Vân với hồ bơi vô cực và sky bar ngắm hoàng hôn.	85	4	2026-12-27 10:13:19.648426+07	91	1
300	35	201	2	Deluxe Panorama	AVAILABLE	960000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	34	2	2026-12-27 10:13:19.916179+07	92	1
301	35	202	2	Deluxe Panorama	AVAILABLE	960000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	34	2	2026-12-27 10:13:19.941015+07	92	1
302	35	203	2	Deluxe Panorama	AVAILABLE	960000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	34	2	2026-12-27 10:13:19.963973+07	92	1
303	35	301	3	Premier Executive Suite	AVAILABLE	1390000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	52	3	2026-12-27 10:13:20.086312+07	93	1
304	35	302	3	Premier Executive Suite	AVAILABLE	1390000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	52	3	2026-12-27 10:13:20.111169+07	93	1
305	35	303	3	Premier Executive Suite	AVAILABLE	1390000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	52	3	2026-12-27 10:13:20.137401+07	93	1
306	35	401	4	Grand Signature Villa	AVAILABLE	2060000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	85	4	2026-12-27 10:13:20.254971+07	94	1
307	35	402	4	Grand Signature Villa	AVAILABLE	2060000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	85	4	2026-12-27 10:13:20.279669+07	94	1
308	35	403	4	Grand Signature Villa	AVAILABLE	2060000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Trị An Lakefront Glamping & Villa"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Trị An Lakefront Glamping & Villa (Đồng Nai). Khu nghỉ dưỡng ven hồ cách Sài Gòn 90 phút lái xe, lý tưởng chèo SUP và BBQ.	85	4	2026-12-27 10:13:20.3046+07	94	1
309	36	201	2	Deluxe Panorama	AVAILABLE	880000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	34	2	2026-12-27 10:13:20.5811+07	95	1
310	36	202	2	Deluxe Panorama	AVAILABLE	880000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	34	2	2026-12-27 10:13:20.605918+07	95	1
311	36	203	2	Deluxe Panorama	AVAILABLE	880000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	34	2	2026-12-27 10:13:20.631197+07	95	1
312	36	301	3	Premier Executive Suite	AVAILABLE	1280000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	52	3	2026-12-27 10:13:20.760841+07	96	1
313	36	302	3	Premier Executive Suite	AVAILABLE	1280000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	52	3	2026-12-27 10:13:20.786674+07	96	1
314	36	303	3	Premier Executive Suite	AVAILABLE	1280000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	52	3	2026-12-27 10:13:20.811136+07	96	1
315	36	401	4	Grand Signature Villa	AVAILABLE	1890000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	85	4	2026-12-27 10:13:20.933823+07	97	1
316	36	402	4	Grand Signature Villa	AVAILABLE	1890000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	85	4	2026-12-27 10:13:20.958062+07	97	1
317	36	403	4	Grand Signature Villa	AVAILABLE	1890000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1540518614846-7eded433c457?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Núi Bà Đen Sunrise Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Núi Bà Đen Sunrise Boutique Hotel (Tây Ninh). Khách sạn hiện đại tầm nhìn đỉnh núi Bà Đen, tiện nghi cho du lịch tâm linh.	85	4	2026-12-27 10:13:20.983943+07	97	1
318	37	201	2	Deluxe Panorama	AVAILABLE	1240000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	34	2	2026-12-27 10:13:21.270823+07	98	1
319	37	202	2	Deluxe Panorama	AVAILABLE	1240000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	34	2	2026-12-27 10:13:21.294747+07	98	1
320	37	203	2	Deluxe Panorama	AVAILABLE	1240000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	34	2	2026-12-27 10:13:21.317619+07	98	1
321	37	301	3	Premier Executive Suite	AVAILABLE	1800000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	52	3	2026-12-27 10:13:21.451238+07	99	1
322	37	302	3	Premier Executive Suite	AVAILABLE	1800000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	52	3	2026-12-27 10:13:21.482189+07	99	1
323	37	303	3	Premier Executive Suite	AVAILABLE	1800000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	52	3	2026-12-27 10:13:21.506324+07	99	1
324	37	401	4	Grand Signature Villa	AVAILABLE	2670000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	85	4	2026-12-27 10:13:21.653555+07	100	1
325	37	402	4	Grand Signature Villa	AVAILABLE	2670000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	85	4	2026-12-27 10:13:21.680613+07	100	1
326	37	403	4	Grand Signature Villa	AVAILABLE	2670000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Ninh Kiều Riverside Heritage Hotel"}, {"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Ninh Kiều Riverside Heritage Hotel (Cần Thơ). Khách sạn sang trọng ngay bến Ninh Kiều, có bến tàu riêng đi chợ nổi Cái Răng.	85	4	2026-12-27 10:13:21.70749+07	100	1
327	38	201	2	Deluxe Panorama	AVAILABLE	790000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	34	2	2026-12-27 10:13:22.01166+07	101	1
328	38	202	2	Deluxe Panorama	AVAILABLE	790000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	34	2	2026-12-27 10:13:22.039004+07	101	1
329	38	203	2	Deluxe Panorama	AVAILABLE	790000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	34	2	2026-12-27 10:13:22.063586+07	101	1
330	38	301	3	Premier Executive Suite	AVAILABLE	1150000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	52	3	2026-12-27 10:13:22.199057+07	102	1
331	38	302	3	Premier Executive Suite	AVAILABLE	1150000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	52	3	2026-12-27 10:13:22.22601+07	102	1
332	38	303	3	Premier Executive Suite	AVAILABLE	1150000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	52	3	2026-12-27 10:13:22.257607+07	102	1
333	38	401	4	Grand Signature Villa	AVAILABLE	1700000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	85	4	2026-12-27 10:13:22.386493+07	103	1
334	38	402	4	Grand Signature Villa	AVAILABLE	1700000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	85	4	2026-12-27 10:13:22.416625+07	103	1
335	38	403	4	Grand Signature Villa	AVAILABLE	1700000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Sa Đéc Flower Village Eco Resort"}, {"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Sa Đéc Flower Village Eco Resort (Đồng Tháp). Khu nghỉ dưỡng nhà vườn rực rỡ sắc hoa miền Tây, trải nghiệm ẩm thực đồng quê.	85	4	2026-12-27 10:13:22.441469+07	103	1
336	39	201	2	Deluxe Panorama	AVAILABLE	920000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	34	2	2026-12-27 10:13:22.733353+07	104	1
337	39	202	2	Deluxe Panorama	AVAILABLE	920000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	34	2	2026-12-27 10:13:22.758092+07	104	1
338	39	203	2	Deluxe Panorama	AVAILABLE	920000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	34	2	2026-12-27 10:13:22.782266+07	104	1
339	39	301	3	Premier Executive Suite	AVAILABLE	1330000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	52	3	2026-12-27 10:13:22.914067+07	105	1
340	39	302	3	Premier Executive Suite	AVAILABLE	1330000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	52	3	2026-12-27 10:13:22.940767+07	105	1
341	39	303	3	Premier Executive Suite	AVAILABLE	1330000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Premier Executive Suite – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Premier Executive Suite rộng 52m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	52	3	2026-12-27 10:13:22.966017+07	105	1
342	39	401	4	Grand Signature Villa	AVAILABLE	1980000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	85	4	2026-12-27 10:13:23.122134+07	106	1
343	39	402	4	Grand Signature Villa	AVAILABLE	1980000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	85	4	2026-12-27 10:13:23.154801+07	106	1
344	39	403	4	Grand Signature Villa	AVAILABLE	1980000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Bồn Tắm Sục (Jacuzzi), Hồ Bơi / Bể Bơi Vô Cực, Sân Vườn & Khu BBQ, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Grand Signature Villa – Đất Mũi Mangrove Boutique Hotel"}, {"url": "https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Grand Signature Villa rộng 85m² tại Đất Mũi Mangrove Boutique Hotel (Cà Mau). Khách sạn tiện nghi hàng đầu cực Nam Tổ quốc, kết nối tour rừng ngập mặn U Minh.	85	4	2026-12-27 10:13:23.179343+07	106	1
111	14	201	2	Deluxe Panorama	AVAILABLE	1450000.00	3500.00	25000.00	Wifi 5G Siêu Tốc, Điều Hòa 2 Chiều, Smart TV (Netflix/Youtube), Ban Công / View Đẹp, Tủ Lạnh Minibar, Bữa Sáng Miễn Phí (Buffet)	https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80	[{"url": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80", "caption": "Không gian Deluxe Panorama – Sapa Cloud Horizon Resort"}, {"url": "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1000&q=80", "caption": "Khu vực thư giãn & nội thất cao cấp"}, {"url": "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1000&q=80", "caption": "Tầm nhìn & ánh sáng tự nhiên"}]	\N	Deluxe Panorama rộng 34m² tại Sapa Cloud Horizon Resort (Lào Cai). Khu nghỉ dưỡng trên mây tầm nhìn toàn cảnh dãy Hoàng Liên Sơn và thung lũng Mường Hoa.	34	2	2026-12-27 10:13:04.767883+07	29	1
\.


--
-- Data for Name: scheduled_job_configs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.scheduled_job_configs (id, description, display_name, enabled, interval_seconds, job_type, last_affected_count, last_duration_ms, last_message, last_run_at, last_scanned_count, last_status, updated_at) FROM stdin;
9	Chạy ngầm định kỳ gọi Payment-Service gom các giao dịch đã đối soát lập phiếu quyết toán (PENDING) cho từng Host — không tự giải ngân ra ngân hàng; các lệnh rút ngân hàng / giá trị lớn bắt buộc qua Phê duyệt Cấp cao.	Auto-Job Gom phiếu Quyết toán ngày (Chờ duyệt chi)	t	1800	FINANCE_DAILY_SETTLEMENT_BATCH	0	27	Không có khoản công nợ phí sàn mới cần lập phiếu (tiền rút Ví → Ngân hàng do Host tự thực hiện tức thì).	2027-01-02 12:40:54.791902	1	SUCCESS	2027-01-02 12:40:54.792675
6	Tự động tắt các gói Đẩy Top cố định quá hạn (7/15/30 ngày), cập nhật trạng thái đơn EXPIRED và làm mới bộ đếm pacing xoay vòng SmartRank v3.0.	Quét gói Đẩy Top OTA hết hạn & cân bằng xoay vòng	t	600	OTA_BOOST_SWEEP	0	20	Đã quét 9 tin Đẩy Top: tắt 0 gói hết hạn, cập nhật pacing xoay vòng cho 0 tin.	2027-01-02 12:48:54.923944	9	SUCCESS	2027-01-02 12:48:54.924949
2	Quét định kỳ các đơn CHECKED_IN quá giờ Check-out + gia hạn -> Tự chốt CHECKED_OUT + chuyển phòng CLEANING hoặc bắn cảnh báo Realtime 1 lần duy nhất vào chuông Lễ tân.	Tự động xử lý quá giờ Check-out	t	60	BOOKING_CHECKOUT_EXPIRED	0	49	Đã quét 0 đơn đang lưu trú, xử lý 0 đơn quá giờ Check-out.	2027-01-02 12:51:55.016429	1	SUCCESS	2027-01-02 12:51:55.017648
10	Chạy ngầm gọi Payment-Service quét công nợ phí sàn (đơn tiền mặt offline): tự trừ Ví điện tử Host nếu đủ tiền, gửi cảnh báo 2 ngày nếu thiếu, và tự khóa tài khoản Host nếu quá hạn 2 ngày chưa thanh toán.	Auto-Job Thu công nợ phí sàn cuối tháng & Khóa quá hạn	t	3600	FINANCE_MONTHLY_DEBT_COLLECTION	0	41	Thu công nợ cuối tháng: Tự trừ Ví 0 Host (0đ) · Cảnh báo hạn 2 ngày 0 Host · Khóa quá hạn 0 Host. · Report: reports/FINANCE_MONTHLY_DEBT_COLLECTION/2027/01/02/debt_collection_2027-01-02_115649.csv	2027-01-02 11:56:49.739553	1	SUCCESS	2027-01-02 11:56:49.740567
4	Tự động chuyển trạng thái các mã voucher quá ngày hiệu lực sang EXPIRED.	Quét mã khuyến mãi hết hạn	t	3600	VOUCHER_EXPIRE_SWEEP	0	31	Đã kiểm tra 9 mã khuyến mãi, chuyển 0 mã hết hạn sang EXPIRED.	2027-01-02 11:58:31.071326	9	SUCCESS	2027-01-02 11:58:31.073922
3	Giải phóng phòng tự động cho các đơn PENDING chưa thanh toán tiền cọc sau thời gian giữ chỗ.	Tự hủy đơn online quá hạn thanh toán cọc	t	60	BOOKING_UNPAID_EXPIRE	0	50	Đã quét 0 đơn chưa cọc, tự hủy 0 đơn hết hạn giữ chỗ.	2027-01-02 12:52:55.046795	1	SUCCESS	2027-01-02 12:52:55.048243
11	Chạy ngầm gọi Payment-Service đối soát tự động 3 chiều giữa Sổ cái nội bộ, Cổng thanh toán (VNPay/MoMo/VietQR) và Quyết toán; tự gắn cờ MISMATCH để kế toán rà soát.	Auto-Job Đối soát 3 chiều (Sổ cái ↔ Cổng TT ↔ Ngân hàng)	t	3600	FINANCE_THREE_WAY_RECONCILIATION	1	53	Auto-Job đối soát 3 chiều hoàn tất: MATCHED (Lệch: 0đ)	2027-01-02 12:16:54.31836	1	SUCCESS	2027-01-02 12:16:54.3192
12	Chạy ngầm gọi Payment-Service quét các gói thuê bao trả phí đến hạn: nếu Host bật Auto gia hạn sẽ tự động trừ tiền từ Ví điện tử Host và gia hạn 30 ngày; nếu tắt sẽ chuyển RENEWAL_DUE để Host tự gia hạn.	Auto-Job Gia hạn Gói thuê bao hàng tháng (Tự trừ Ví Host)	t	3600	FINANCE_SUBSCRIPTION_AUTO_RENEW	3	131	Auto-Job quét 2 gói trả phí đến hạn: tự động trừ Ví gia hạn 0 KS (tổng 0đ) · thiếu số dư ví 2 KS · tắt auto-renew chờ tự gia hạn 1 KS.	2027-01-02 12:24:54.579291	2	SUCCESS	2027-01-02 12:24:54.580094
8	Job-Service tự động gọi Payment-Service mỗi 5 phút (kích hoạt từ giờ cấu hình, mặc định 18:00): trả 100% tiền net sau VAT & HH cho đơn khách đã check-in vào Ví Host; tự chốt NO_SHOW cho đơn quá ngày check-in chưa nhận phòng và tự động ăn chia Host % (mặc định 40% vào Ví Host) / Sàn % (mặc định 60% vào sổ cái Sàn).	Tự động chi trả tiền phòng vào Ví Host (18:00 hàng ngày)	t	300	HOST_DAILY_CHECKIN_PAYOUT	0	29	Chưa tới khung giờ chi trả tự động (18:00 hàng ngày).	2027-01-02 12:50:54.960673	1	SUCCESS	2027-01-02 12:50:54.961839
1	Quét định kỳ các đơn PENDING/CONFIRMED quá hạn giờ Check-in + thời gian trễ cho phép của từng Host -> Hủy đơn, trả phòng về trống (AVAILABLE) và ghi lịch sử bất biến.	Tự động hủy đơn Check-in trễ (No-Show)	t	60	BOOKING_NOSHOW_AUTO_CANCEL	0	49	Đã quét 0 đơn chờ nhận phòng, tự hủy 0 đơn No-Show quá hạn.	2027-01-02 12:51:55.016429	1	SUCCESS	2027-01-02 12:51:55.017648
\.


--
-- Data for Name: service_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_items (id, name, category, price, unit, icon, description, agent_id, property_id, property_name, created_at, valid_flag) FROM stdin;
1	Nước Khoáng Lavie 500ml	DRINK	15000.00	chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh minibar	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
2	Bia Heineken Silver	DRINK	35000.00	lon	fa-beer-mug-empty	Bia Heineken cao cấp ướp lạnh	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
3	Coca Cola Zero 330ml	DRINK	20000.00	lon	fa-wine-bottle	Nước ngọt có ga không đường	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
4	Mì Ly Cung Đình Sườn Chua	FOOD	25000.00	ly	fa-bowl-food	Mì ăn liền kèm nước sôi tại phòng	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
5	Snack Khoai Tây OStar	FOOD	20000.00	gói	fa-cookie	Snack khoai tây giòn	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
6	Giặt Ủi Nhanh (Lấy trong ngày)	LAUNDRY	50000.00	kg	fa-shirt	Giặt sấy thơm tho và ủi phẳng	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
7	Thuê Xe Máy Honda Vision	VEHICLE	150000.00	ngày	fa-motorcycle	Xe ga đời mới kèm 2 mũ bảo hiểm	2	1	Khách Sạn Mường Thanh Luxury	2026-09-12 12:19:46.718395+07	1
16	Bia Heineken / Tiger Silver	DRINK	30000.00	Lon	fa-beer-mug-empty	\N	\N	4	\N	2026-09-12 14:44:38.144005+07	1
15	Nước ngọt Coca Cola / Pepsi	DRINK	20000.00	Lon	fa-wine-bottle	\N	\N	4	\N	2026-09-12 14:44:38.143995+07	1
14	Nước khoáng Lavie 500ml	DRINK	15000.00	Chai	fa-bottle-water	\N	\N	4	\N	2026-09-12 14:44:38.144005+07	1
17	Mì ly Handy Hảo Hảo	FOOD	20000.00	Ly	fa-bowl-food	\N	\N	4	\N	2026-09-12 14:44:38.15466+07	1
18	Thuê xe máy Honda Wave Alpha	VEHICLE	120000.00	Ngày	fa-motorcycle	\N	\N	4	\N	2026-09-12 14:44:38.154747+07	1
19	Dịch vụ Giặt Sấy Cao Cấp	LAUNDRY	35000.00	Kg	fa-shirt	\N	\N	4	\N	2026-09-12 14:44:38.154745+07	1
20	Xe SH 150i	VEHICLE	200000.00	Ngày	fa-motorcycle		18	4	Hoan Luxury	2026-09-12 15:44:56.133486+07	1
21	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	22	8	Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:42:34.191073+07	1
22	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	22	8	Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:42:34.218997+07	1
23	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	22	8	Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:42:34.241782+07	1
24	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	22	8	Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:42:34.265427+07	1
25	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	22	8	Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:42:34.297063+07	1
26	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	22	8	Oceania Bay Resort & Spa Đà Nẵng	2026-11-24 13:42:34.319152+07	1
27	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	25	9	Saigon Skyline Serviced Residence	2026-11-24 13:43:16.476706+07	1
28	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	25	9	Saigon Skyline Serviced Residence	2026-11-24 13:43:16.4997+07	1
29	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	25	9	Saigon Skyline Serviced Residence	2026-11-24 13:43:16.525296+07	1
30	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	25	9	Saigon Skyline Serviced Residence	2026-11-24 13:43:16.550424+07	1
31	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	25	9	Saigon Skyline Serviced Residence	2026-11-24 13:43:16.572853+07	1
32	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	25	9	Saigon Skyline Serviced Residence	2026-11-24 13:43:16.59547+07	1
33	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	28	10	Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:17.651198+07	1
34	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	28	10	Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:17.675313+07	1
35	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	28	10	Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:17.697198+07	1
36	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	28	10	Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:17.720809+07	1
37	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	28	10	Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:17.745926+07	1
38	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	28	10	Đà Lạt Pine Valley Villa & Homestay	2026-11-24 13:43:17.767843+07	1
39	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	31	11	Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:18.836948+07	1
40	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	31	11	Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:18.861281+07	1
41	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	31	11	Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:18.884104+07	1
42	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	31	11	Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:18.904885+07	1
43	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	31	11	Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:18.948264+07	1
44	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	31	11	Pearl Island Beach Resort Phú Quốc	2026-11-24 13:43:18.970921+07	1
45	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	34	12	Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.025437+07	1
46	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	34	12	Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.047505+07	1
47	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	34	12	Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.068915+07	1
48	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	34	12	Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.090558+07	1
49	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	34	12	Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.113458+07	1
50	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	34	12	Ha Long Emerald Bay Hotel	2026-11-24 13:43:20.134671+07	1
51	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	37	13	Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.035186+07	1
52	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	37	13	Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.059481+07	1
53	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	37	13	Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.086341+07	1
54	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	37	13	Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.108997+07	1
55	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	37	13	Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.131827+07	1
56	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	37	13	Nha Trang Coastal Homestay & Bistro	2026-11-24 13:43:21.159742+07	1
57	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	17	3	Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:21.942165+07	1
58	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	17	3	Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:21.97149+07	1
59	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	17	3	Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:22.004762+07	1
60	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	17	3	Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:22.031812+07	1
61	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	17	3	Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:22.060989+07	1
62	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	17	3	Khách Sạn Sơn Lam Boutique	2026-11-24 13:43:22.087613+07	1
63	Nước Suối Lavie 500ml	DRINK	20000.00	Chai	fa-bottle-water	Nước khoáng thiên nhiên ướp lạnh	21	7	Hà Thành Grand Hotel	2026-11-24 13:43:23.465683+07	1
64	Bia Tiger Crystal	DRINK	45000.00	Lon	fa-beer-mug-empty	Bia lon 330ml phục vụ tại phòng	21	7	Hà Thành Grand Hotel	2026-11-24 13:43:23.488249+07	1
65	Giặt Ủi Lấy Nhanh 6h	LAUNDRY	90000.00	Kg	fa-shirt	Giặt hấp và ủi phẳng chuyên nghiệp	21	7	Hà Thành Grand Hotel	2026-11-24 13:43:23.510499+07	1
66	Đưa Đón Sân Bay (Xe 4 chỗ)	TRANSPORT	320000.00	Lượt	fa-car	Xe riêng đưa đón tận cửa sảnh	21	7	Hà Thành Grand Hotel	2026-11-24 13:43:23.533269+07	1
67	Thuê Xe Máy Tay Ga	TRANSPORT	150000.00	Ngày	fa-motorcycle	Kèm 2 mũ bảo hiểm & áo mưa	21	7	Hà Thành Grand Hotel	2026-11-24 13:43:23.555223+07	1
68	Bữa Sáng Phục Vụ Tại Phòng	FOOD	180000.00	Suất	fa-utensils	Thực đơn Á-Âu tùy chọn	21	7	Hà Thành Grand Hotel	2026-11-24 13:43:23.577257+07	1
\.


--
-- Data for Name: service_orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_orders (id, room_number, customer_name, item_name, quantity, unit_price, total_price, ordered_at, status, agent_id, property_id, created_at, valid_flag) FROM stdin;
3	1001	Nguyễn Văn Minh	Bia Heineken Silver	2	35000.00	70000.00	05/12/2026 10:15	DELIVERED	2	1	2026-12-05 12:55:51.205599+07	1
4	1001	Nguyễn Văn Minh	Giặt Ủi Nhanh (Lấy trong ngày)	1	50000.00	50000.00	05/12/2026 10:30	DELIVERED	2	1	2026-12-05 12:55:51.205599+07	1
\.


--
-- Data for Name: service_resource_policies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.service_resource_policies (service_key, context_path, display_name, max_db_pool, max_metaspace_mb, max_ram_mb, max_threads, min_ram_mb, min_viable_max_ram_mb, port, run_config_name, sort_order, tier, updated_at, updated_by, weight) FROM stdin;
api-gateway		API Gateway (Router + RBAC)	0	112	576	300	208	160	8080	ApiGatewayApplication	1	GATEWAY	2026-12-13 15:28:18.799307	admin (auto-high)	11
user-management-service	/api/v1	User & RBAC Service	6	128	736	40	256	192	8081	UserManagementServiceApplication	2	CORE	2026-12-13 15:28:18.805773	admin (auto-high)	14
product-management-service	/api/v1	Product & Stay Core Service	10	160	1264	60	448	256	8082	ProductManagementServiceApplication	3	CORE	2026-12-13 15:28:18.814422	admin (auto-high)	24
notification-service	/api/v1	Notification & SSE Service	5	112	528	32	192	144	8083	NotificationApplication	4	SUPPORT	2026-12-13 15:28:18.817127	admin (auto-high)	10
payment-service		Payment & Finance Service	10	128	736	32	256	192	8084	PaymentServiceApplication	5	FINANCE	2026-12-13 15:28:18.819373	admin (auto-high)	14
finder-service	/api/v1	Finder & Log Service	0	96	368	20	128	128	8086	FinderServiceApplication	7	SUPPORT	2026-12-13 15:28:18.826854	admin (auto-high)	7
location-service	/api/v1	Location & Postal Service	4	112	416	24	144	128	8087	LocationServiceApplication	8	SUPPORT	2026-12-13 15:28:18.828739	admin (auto-high)	8
ai-service	/api/v1	AI Concierge & LLM Service	4	112	192	32	48	128	8088	AiServiceApplication	9	AI	2026-12-21 12:26:11.209426	hardware-auto-init	8
job-service	/api/v1	Job & Automation Engine	5	128	624	24	224	160	8085	JobServiceApplication	6	BATCH	2026-12-21 14:04:14.817176	admin	12
\.


--
-- Data for Name: settlements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.settlements (id, settlement_code, host_id, host_name, period_start, period_end, total_gmv, total_commission, total_tax, amount_due, payout_amount, payment_method, settlement_type, status, due_date, paid_at, note, created_at, bank_name, bank_account, bank_owner, reject_reason, hold_reason, wallet_code, requires_senior_approval, submitted_by, submitted_at, senior_approved_by, senior_approved_at, approval_note) FROM stdin;
18	ST-WL-706CAF18	31	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	2026-12-15 17:51:55.638068+07	2026-12-30 17:51:55.638068+07	1300750.00	0.00	0.00	1300750.00	1300750.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.638068+07	2026-12-30 17:51:55.642965+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-15 · P.201 vào Ví SSW-H0031-CBDE76	2026-12-30 17:51:55.638068+07	Ví điện tử SmartStay	SSW-H0031-CBDE76	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	\N	\N	SSW-H0031-CBDE76	f	\N	\N	\N	\N	\N
3	ST-2026-09-03	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	2026-09-11 18:46:52.33597+07	2026-09-26 18:46:52.33597+07	28000000.00	2800000.00	280000.00	1500000.00	1500000.00	VIETQR	HOST_PAYABLE_COMMISSION	SETTLED	2026-09-24 18:46:52.33597+07	2026-09-24 18:46:52.33597+07	Đã đối soát kỳ 1	2026-09-24 18:46:52.33597+07	MB Bank (VietQR)	1029384718	hoanksn (Dalat Pine Forest Villa)	\N	\N	SSW-H0018-C4A4AC	f	\N	\N	\N	\N	\N
24	ST-WL-0E0EC7CE	22	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	2026-12-15 17:51:55.728941+07	2026-12-30 17:51:55.728941+07	388911.00	0.00	0.00	388911.00	388911.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.728941+07	2026-12-30 17:51:55.735924+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-7 · P.202 vào Ví SSW-H0022-F3E300	2026-12-30 17:51:55.728941+07	Ví điện tử SmartStay	SSW-H0022-F3E300	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	\N	\N	SSW-H0022-F3E300	f	\N	\N	\N	\N	\N
28	ST-WL-286BD3D8	37	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	2026-12-15 17:51:55.789128+07	2026-12-30 17:51:55.789128+07	163973.00	0.00	0.00	163973.00	163973.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.789128+07	2026-12-30 17:51:55.793612+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-22 · P.202 vào Ví SSW-H0037-B5C986	2026-12-30 17:51:55.789128+07	Ví điện tử SmartStay	SSW-H0037-B5C986	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	\N	\N	SSW-H0037-B5C986	f	\N	\N	\N	\N	\N
35	ST-WL-F7620DE1	22	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	2026-12-15 17:51:55.881425+07	2026-12-30 17:51:55.881425+07	583367.00	0.00	0.00	583367.00	583367.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.881425+07	2026-12-30 17:51:55.886018+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-8 · P.203 vào Ví SSW-H0022-F3E300	2026-12-30 17:51:55.881425+07	Ví điện tử SmartStay	SSW-H0022-F3E300	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	\N	\N	SSW-H0022-F3E300	f	\N	\N	\N	\N	\N
27	ST-WL-8C4B94DC	34	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	2026-12-15 17:51:55.775035+07	2026-12-30 17:51:55.775035+07	241756.00	0.00	0.00	241756.00	241756.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.775035+07	2026-12-30 17:51:55.779439+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-19 · P.202 vào Ví SSW-H0034-FFF560	2026-12-30 17:51:55.775035+07	Ví điện tử SmartStay	SSW-H0034-FFF560	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	\N	\N	SSW-H0034-FFF560	f	\N	\N	\N	\N	\N
55	ST-MTH-09C00F16	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-12-03 12:32:00.669948+07	2027-01-02 12:32:00.669948+07	820000.00	82000.00	6560.00	88560.00	88560.00	HOST_WALLET_AUTO_DEBIT	HOST_PAYABLE_COMMISSION	SETTLED	2027-01-02 12:32:00.669948+07	2027-01-02 12:32:00.669948+07	Tự động khấu trừ công nợ phí sàn & VAT cuối tháng từ Ví điện tử SSW-H0002-43D57D	2027-01-02 12:32:00.669948+07	Ví điện tử SmartStay	SSW-H0002-43D57D	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
6	ST-2026-09-06	20	Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	2026-09-19 18:46:52.336785+07	2026-09-26 18:46:52.336785+07	2500000.00	250000.00	25000.00	275000.00	275000.00	VIETQR	HOST_PAYABLE_COMMISSION	SETTLED	2026-09-30 18:46:52.336785+07	2027-01-02 09:53:52.344809+07	Kỳ đối soát hiện tại	2026-09-26 15:46:52.336785+07	MB Bank (VietQR)	1029384720	host_nu (Khách Sạn Biển Xanh)	\N	\N	SSW-H0020-5CCA90	f	\N	\N	\N	\N	\N
4	ST-2026-09-04	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	2026-09-11 18:46:52.336353+07	2026-09-26 18:46:52.336353+07	5500000.00	440000.00	44000.00	484000.00	484000.00	VIETQR	HOST_PAYABLE_COMMISSION	SETTLED	2026-09-22 18:46:52.336353+07	2027-01-02 09:53:54.141871+07	Chưa nhận được thanh toán từ Host	2026-09-17 18:46:52.336353+07	MB Bank (VietQR)	102938477	Trần Thị Hoa (Dalat View Villa)	\N	\N	SSW-H0028-9897F6	f	\N	\N	\N	\N	\N
19	ST-WL-8E1E6210	34	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	2026-12-15 17:51:55.652146+07	2026-12-30 17:51:55.652146+07	906583.33	0.00	0.00	906583.33	906583.33	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.652146+07	2026-12-30 17:51:55.657823+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-18 · P.201 vào Ví SSW-H0034-FFF560	2026-12-30 17:51:55.652146+07	Ví điện tử SmartStay	SSW-H0034-FFF560	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	\N	\N	SSW-H0034-FFF560	f	\N	\N	\N	\N	\N
2	ST-2026-09-02	20	Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	2026-08-27 18:46:52.335732+07	2026-09-11 18:46:52.335732+07	45000000.00	4500000.00	450000.00	4950000.00	4950000.00	VIETQR	HOST_PAYABLE_COMMISSION	SETTLED	2026-09-18 18:46:52.335732+07	2026-09-18 18:46:52.335732+07	Host thanh toán đúng hạn	2026-09-11 18:46:52.335732+07	MB Bank (VietQR)	1029384720	host_nu (Khách Sạn Biển Xanh)	\N	\N	SSW-H0020-5CCA90	f	\N	\N	\N	\N	\N
8	ST-PO-2026-02	20	Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	2026-11-29 14:14:47.790345+07	2026-12-13 14:14:47.790345+07	8000000.00	800000.00	80000.00	7120000.00	7120000.00	BANK_TRANSFER	PLATFORM_PAYOUT	SETTLED	2026-12-12 14:14:47.790345+07	2026-12-12 14:14:47.790345+07	Đã tất toán doanh thu Online qua Vietcombank	2026-12-10 14:14:47.790345+07	Techcombank (TCB)	1903682910020	NGUYEN THI NU	\N	\N	SSW-H0020-5CCA90	f	\N	\N	\N	\N	\N
39	ST-WL-B41AB0E0	37	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	2026-12-15 17:51:55.938774+07	2026-12-30 17:51:55.938774+07	245960.00	0.00	0.00	245960.00	245960.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.938774+07	2026-12-30 17:51:55.943291+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-23 · P.203 vào Ví SSW-H0037-B5C986	2026-12-30 17:51:55.938774+07	Ví điện tử SmartStay	SSW-H0037-B5C986	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	\N	\N	SSW-H0037-B5C986	f	\N	\N	\N	\N	\N
34	ST-WL-C60982F6	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-12-15 17:51:55.868275+07	2026-12-30 17:51:55.868275+07	175185.00	0.00	0.00	175185.00	175185.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.868275+07	2026-12-30 17:51:55.873011+07	Auto-Job (18:00) ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-41 · P.1006 vào Ví SSW-H0002-43D57D	2026-12-30 17:51:55.868275+07	Ví điện tử SmartStay	SSW-H0002-43D57D	NGUYEN QUOC HUAN	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
5	ST-2026-09-05	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-09-19 18:46:52.336571+07	2026-09-26 18:46:52.336571+07	5000000.00	500000.00	50000.00	550000.00	550000.00	VIETQR	HOST_PAYABLE_COMMISSION	SETTLED	2026-09-29 18:46:52.336571+07	2027-01-02 09:53:53.133208+07	Đang chờ đối soát cuối kỳ	2026-09-25 18:46:52.336571+07	MB Bank (VietQR)	102938476	Nguyễn Văn A (Ocean Luxury Resort)	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
20	ST-WL-0B00D467	37	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	2026-12-15 17:51:55.665788+07	2026-12-30 17:51:55.665788+07	614900.00	0.00	0.00	614900.00	614900.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.665788+07	2026-12-30 17:51:55.671701+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-21 · P.201 vào Ví SSW-H0037-B5C986	2026-12-30 17:51:55.665788+07	Ví điện tử SmartStay	SSW-H0037-B5C986	Gia Huy Đặng (Nha Trang Coastal Homestay & Bistro)	\N	\N	SSW-H0037-B5C986	f	\N	\N	\N	\N	\N
21	ST-WL-C6485793	17	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	2026-12-15 17:51:55.679641+07	2026-12-30 17:51:55.679641+07	512416.67	0.00	0.00	512416.67	512416.67	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.679641+07	2026-12-30 17:51:55.684437+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-24 · P.201 vào Ví SSW-H0017-D51A40	2026-12-30 17:51:55.679641+07	Ví điện tử SmartStay	SSW-H0017-D51A40	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	\N	\N	SSW-H0017-D51A40	f	\N	\N	\N	\N	\N
22	ST-WL-5B234DE2	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	2026-12-15 17:51:55.693128+07	2026-12-30 17:51:55.693128+07	1064250.00	0.00	0.00	1064250.00	1064250.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.693128+07	2026-12-30 17:51:55.699479+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-27 · P.201 vào Ví SSW-H0018-C4A4AC	2026-12-30 17:51:55.693128+07	Ví điện tử SmartStay	SSW-H0018-C4A4AC	hoanksn (Dalat Pine Forest Villa)	\N	\N	SSW-H0018-C4A4AC	f	\N	\N	\N	\N	\N
23	ST-WL-3B7471DB	21	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	2026-12-15 17:51:55.712131+07	2026-12-30 17:51:55.712131+07	946000.00	0.00	0.00	946000.00	946000.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.712131+07	2026-12-30 17:51:55.718377+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-30 · P.201 vào Ví SSW-H0021-9F8E7A	2026-12-30 17:51:55.712131+07	Ví điện tử SmartStay	SSW-H0021-9F8E7A	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	\N	\N	SSW-H0021-9F8E7A	f	\N	\N	\N	\N	\N
25	ST-WL-4243C7A0	25	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	2026-12-15 17:51:55.745621+07	2026-12-30 17:51:55.745621+07	199711.00	0.00	0.00	199711.00	199711.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.745621+07	2026-12-30 17:51:55.750666+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-10 · P.202 vào Ví SSW-H0025-655BA9	2026-12-30 17:51:55.745621+07	Ví điện tử SmartStay	SSW-H0025-655BA9	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	\N	\N	SSW-H0025-655BA9	f	\N	\N	\N	\N	\N
26	ST-WL-13C303F8	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	2026-12-15 17:51:55.759417+07	2026-12-30 17:51:55.759417+07	142951.00	0.00	0.00	142951.00	142951.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.759417+07	2026-12-30 17:51:55.76423+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-13 · P.202 vào Ví SSW-H0028-9897F6	2026-12-30 17:51:55.759417+07	Ví điện tử SmartStay	SSW-H0028-9897F6	HOANG BAO LE	\N	\N	SSW-H0028-9897F6	f	\N	\N	\N	\N	\N
33	ST-WL-AF2E7B4B	31	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	2026-12-15 17:51:55.855967+07	2026-12-30 17:51:55.855967+07	840888.89	0.00	0.00	840888.89	840888.89	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.855967+07	2026-12-30 17:51:55.860356+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-34 · P.201 vào Ví SSW-H0031-CBDE76	2026-12-30 17:51:55.855967+07	Ví điện tử SmartStay	SSW-H0031-CBDE76	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	\N	\N	SSW-H0031-CBDE76	f	\N	\N	\N	\N	\N
31	ST-WL-89A4E9A9	31	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	2026-12-15 17:51:55.829848+07	2026-12-30 17:51:55.829848+07	346867.00	0.00	0.00	346867.00	346867.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.829848+07	2026-12-30 17:51:55.834701+07	Auto-Job (18:00) ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-16 · P.202 vào Ví SSW-H0031-CBDE76	2026-12-30 17:51:55.829848+07	Ví điện tử SmartStay	SSW-H0031-CBDE76	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	\N	\N	SSW-H0031-CBDE76	f	\N	\N	\N	\N	\N
32	ST-WL-24ADE056	17	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	2026-12-15 17:51:55.843071+07	2026-12-30 17:51:55.843071+07	136644.00	0.00	0.00	136644.00	136644.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.843071+07	2026-12-30 17:51:55.847503+07	Auto-Job (18:00) ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-25 · P.202 vào Ví SSW-H0017-D51A40	2026-12-30 17:51:55.843071+07	Ví điện tử SmartStay	SSW-H0017-D51A40	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	\N	\N	SSW-H0017-D51A40	f	\N	\N	\N	\N	\N
12	ST-MTH-EAEB33EB	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-11-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07	3250000.00	325000.00	0.00	325000.00	325000.00	HOST_WALLET_AUTO_DEBIT	HOST_PAYABLE_COMMISSION	SETTLED	2026-12-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07	Tự động khấu trừ công nợ phí sàn & VAT cuối tháng từ Ví điện tử SSW-H0002-43D57D	2026-12-30 17:51:45.173161+07	Ví điện tử SmartStay	SSW-H0002-43D57D	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
13	ST-MTH-6FEF227B	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	2026-11-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07	5080000.00	508000.00	0.00	508000.00	508000.00	HOST_WALLET_AUTO_DEBIT	HOST_PAYABLE_COMMISSION	SETTLED	2026-12-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07	Tự động khấu trừ công nợ phí sàn & VAT cuối tháng từ Ví điện tử SSW-H0028-9897F6	2026-12-30 17:51:45.173161+07	Ví điện tử SmartStay	SSW-H0028-9897F6	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	\N	\N	SSW-H0028-9897F6	f	\N	\N	\N	\N	\N
36	ST-WL-C3178765	25	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	2026-12-15 17:51:55.901758+07	2026-12-30 17:51:55.901758+07	299567.00	0.00	0.00	299567.00	299567.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.901758+07	2026-12-30 17:51:55.905971+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-11 · P.203 vào Ví SSW-H0025-655BA9	2026-12-30 17:51:55.901758+07	Ví điện tử SmartStay	SSW-H0025-655BA9	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	\N	\N	SSW-H0025-655BA9	f	\N	\N	\N	\N	\N
37	ST-WL-C93264D8	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	2026-12-15 17:51:55.912708+07	2026-12-30 17:51:55.912708+07	214427.00	0.00	0.00	214427.00	214427.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.912708+07	2026-12-30 17:51:55.917102+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-14 · P.203 vào Ví SSW-H0028-9897F6	2026-12-30 17:51:55.912708+07	Ví điện tử SmartStay	SSW-H0028-9897F6	HOANG BAO LE	\N	\N	SSW-H0028-9897F6	f	\N	\N	\N	\N	\N
38	ST-WL-322EDAAD	34	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	2026-12-15 17:51:55.926102+07	2026-12-30 17:51:55.926102+07	362633.00	0.00	0.00	362633.00	362633.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.926102+07	2026-12-30 17:51:55.930662+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-20 · P.203 vào Ví SSW-H0034-FFF560	2026-12-30 17:51:55.926102+07	Ví điện tử SmartStay	SSW-H0034-FFF560	Thu Trang Vũ (Ha Long Emerald Bay Hotel)	\N	\N	SSW-H0034-FFF560	f	\N	\N	\N	\N	\N
29	ST-WL-3DDE2658	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	2026-12-15 17:51:55.803416+07	2026-12-30 17:51:55.803416+07	283800.00	0.00	0.00	283800.00	283800.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.803416+07	2026-12-30 17:51:55.808036+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-28 · P.202 vào Ví SSW-H0018-C4A4AC	2026-12-30 17:51:55.803416+07	Ví điện tử SmartStay	SSW-H0018-C4A4AC	hoanksn (Dalat Pine Forest Villa)	\N	\N	SSW-H0018-C4A4AC	f	\N	\N	\N	\N	\N
30	ST-WL-F0F88CC0	21	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	2026-12-15 17:51:55.816351+07	2026-12-30 17:51:55.816351+07	252267.00	0.00	0.00	252267.00	252267.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.816351+07	2026-12-30 17:51:55.821452+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-31 · P.202 vào Ví SSW-H0021-9F8E7A	2026-12-30 17:51:55.816351+07	Ví điện tử SmartStay	SSW-H0021-9F8E7A	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	\N	\N	SSW-H0021-9F8E7A	f	\N	\N	\N	\N	\N
14	ST-MTH-7C6BBD08	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	2026-11-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07	15800000.00	1580000.00	0.00	1580000.00	1580000.00	HOST_WALLET_AUTO_DEBIT	HOST_PAYABLE_COMMISSION	SETTLED	2026-12-30 17:51:45.173161+07	2026-12-30 17:51:45.173161+07	Tự động khấu trừ công nợ phí sàn & VAT cuối tháng từ Ví điện tử SSW-H0018-C4A4AC	2026-12-30 17:51:45.173161+07	Ví điện tử SmartStay	SSW-H0018-C4A4AC	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	\N	\N	SSW-H0018-C4A4AC	f	\N	\N	\N	\N	\N
15	ST-WL-8218E3FF	22	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	2026-12-15 17:51:55.571368+07	2026-12-30 17:51:55.571368+07	1458416.67	0.00	0.00	1458416.67	1458416.67	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.571368+07	2026-12-30 17:51:55.583425+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-6 · P.201 vào Ví SSW-H0022-F3E300	2026-12-30 17:51:55.571368+07	Ví điện tử SmartStay	SSW-H0022-F3E300	Minh Quân Trần (Oceania Bay Resort & Spa Đà Nẵng)	\N	\N	SSW-H0022-F3E300	f	\N	\N	\N	\N	\N
16	ST-WL-94B15832	25	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	2026-12-15 17:51:55.603327+07	2026-12-30 17:51:55.603327+07	748916.67	0.00	0.00	748916.67	748916.67	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.603327+07	2026-12-30 17:51:55.611537+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-9 · P.201 vào Ví SSW-H0025-655BA9	2026-12-30 17:51:55.603327+07	Ví điện tử SmartStay	SSW-H0025-655BA9	Thảo Vy Nguyễn (Saigon Skyline Serviced Residence)	\N	\N	SSW-H0025-655BA9	f	\N	\N	\N	\N	\N
42	ST-WL-7E411E33	31	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	2026-12-15 17:51:55.983161+07	2026-12-30 17:51:55.983161+07	520300.00	0.00	0.00	520300.00	520300.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.983161+07	2026-12-30 17:51:55.987248+07	Auto-Job (18:00) ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-17 · P.203 vào Ví SSW-H0031-CBDE76	2026-12-30 17:51:55.983161+07	Ví điện tử SmartStay	SSW-H0031-CBDE76	Quốc Khánh Phạm (Pearl Island Beach Resort Phú Quốc)	\N	\N	SSW-H0031-CBDE76	f	\N	\N	\N	\N	\N
43	ST-WL-8DF21213	17	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	2026-12-15 17:51:55.994413+07	2026-12-30 17:51:55.994413+07	204967.00	0.00	0.00	204967.00	204967.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.994413+07	2026-12-30 17:51:55.998896+07	Auto-Job (18:00) ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-26 · P.203 vào Ví SSW-H0017-D51A40	2026-12-30 17:51:55.994413+07	Ví điện tử SmartStay	SSW-H0017-D51A40	AN NGUYEN VAN (Khách Sạn Sơn Lam Boutique)	\N	\N	SSW-H0017-D51A40	f	\N	\N	\N	\N	\N
44	ST-WL-67947549	21	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	2026-12-15 17:51:56.007662+07	2026-12-30 17:51:56.007662+07	249797.00	0.00	0.00	249797.00	249797.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:56.007662+07	2026-12-30 17:51:56.011939+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-43 · P.301 vào Ví SSW-H0021-9F8E7A	2026-12-30 17:51:56.007662+07	Ví điện tử SmartStay	SSW-H0021-9F8E7A	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	\N	\N	SSW-H0021-9F8E7A	f	\N	\N	\N	\N	\N
17	ST-WL-41067CA8	28	Hoàng Bảo Lê (Đà Lạt Pine Valley Villa & Homestay)	2026-12-15 17:51:55.623057+07	2026-12-30 17:51:55.623057+07	536066.67	0.00	0.00	536066.67	536066.67	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.623057+07	2026-12-30 17:51:55.628296+07	Auto-Job (18:00) chi trả 100% tiền phòng sau thuế VAT (8.00%) & hoa hồng (5.00%) — Khách đã nhận phòng đơn BK-12 · P.201 vào Ví SSW-H0028-9897F6	2026-12-30 17:51:55.623057+07	Ví điện tử SmartStay	SSW-H0028-9897F6	HOANG BAO LE	\N	\N	SSW-H0028-9897F6	f	\N	\N	\N	\N	\N
1	ST-2026-09-01	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-08-27 18:46:52.334961+07	2026-09-11 18:46:52.334961+07	60000000.00	6000000.00	600000.00	6000000.00	6000000.00	VIETQR	HOST_PAYABLE_COMMISSION	SETTLED	2026-09-19 18:46:52.334961+07	2026-09-19 18:46:52.334961+07	Host đã chuyển khoản VietQR đầy đủ	2026-09-11 18:46:52.334961+07	MB Bank (VietQR)	102938476	Nguyễn Văn A (Ocean Luxury Resort)	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
40	ST-WL-EE036902	18	HOAN NGUYEN (Hoan Luxury Hotel Hà Nội)	2026-12-15 17:51:55.954027+07	2026-12-30 17:51:55.954027+07	425700.00	0.00	0.00	425700.00	425700.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.954027+07	2026-12-30 17:51:55.962319+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-29 · P.203 vào Ví SSW-H0018-C4A4AC	2026-12-30 17:51:55.954027+07	Ví điện tử SmartStay	SSW-H0018-C4A4AC	hoanksn (Dalat Pine Forest Villa)	\N	\N	SSW-H0018-C4A4AC	f	\N	\N	\N	\N	\N
41	ST-WL-D8263D79	21	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	2026-12-15 17:51:55.970428+07	2026-12-30 17:51:55.970428+07	378400.00	0.00	0.00	378400.00	378400.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:55.970428+07	2026-12-30 17:51:55.974635+07	Auto-Job (18:00) tự chốt NO_SHOW & ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-32 · P.203 vào Ví SSW-H0021-9F8E7A	2026-12-30 17:51:55.970428+07	Ví điện tử SmartStay	SSW-H0021-9F8E7A	KHANH NGUYEN VAN (Hà Thành Grand Hotel)	\N	\N	SSW-H0021-9F8E7A	f	\N	\N	\N	\N	\N
45	ST-WL-A5C5FDBF	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-12-15 17:51:56.01921+07	2026-12-30 17:51:56.01921+07	56192.00	0.00	0.00	56192.00	56192.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2026-12-30 17:51:56.01921+07	2026-12-30 17:51:56.023307+07	Auto-Job (18:00) ăn chia No-Show/Hủy phòng: Host 40% · Sàn 60% (sau VAT 8.00% & HH 5.00%) — Đơn BK-44 · P.1007 vào Ví SSW-H0002-43D57D	2026-12-30 17:51:56.01921+07	Ví điện tử SmartStay	SSW-H0002-43D57D	NGUYEN QUOC HUAN	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
54	ST-WL-44BFFFD0	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	2026-12-16 16:50:11.264765+07	2026-12-31 16:50:11.264765+07	1000000.00	50000.00	5000.00	945000.00	945000.00	HOST_WALLET	PLATFORM_WALLET_PAYOUT	SETTLED	2027-01-03 16:50:11.264765+07	2026-12-31 16:50:19.872215+07	Chúc Mừng Năm Mới 2027	2026-12-31 16:50:11.264765+07	Ví điện tử SmartStay	SSW-H0002-43D57D	NGUYEN QUOC HUAN	\N	\N	SSW-H0002-43D57D	f	\N	\N	\N	\N	\N
\.


--
-- Data for Name: subscription_invoices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_invoices (id, invoice_code, subscription_id, host_id, host_name, plan_code, amount, tax_amount, total_amount, status, billing_period, journal_entry_id, paid_at, created_at) FROM stdin;
1	SUB-INV-2026-001	1	2	Nguyễn Quốc Huân (Khách Sạn Mường Thanh Luxury Huế)	PREMIUM	999000.00	79920.00	1078920.00	PAID	12/2026	\N	2026-12-25 13:09:36.944351+07	2026-12-27 13:09:36.944351+07
2	SUB-INV-2026-002	2	20	Nu Nguyen Van (Nu Boutique Residence Tây Hồ)	STANDARD	499000.00	39920.00	538920.00	PAID	12/2026	\N	2026-12-25 13:09:36.945364+07	2026-12-27 13:09:36.945364+07
\.


--
-- Data for Name: subscription_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_plans (id, plan_code, name, monthly_price, currency, max_rooms, max_staff, features, status, created_at) FROM stdin;
17	FREE	Free	0.00	VND	20	5	Gói miễn phí khởi đầu: quản lý tối đa 20 phòng & 5 nhân sự. Toàn bộ các tính năng vận hành khác sử dụng bình thường.	ACTIVE	2026-12-27 15:42:49.998518+07
1	BASIC	Basic	199000.00	VND	50	10	Mở rộng quản lý tối đa 50 phòng & 10 nhân sự. Toàn bộ các tính năng vận hành khác hoạt động đầy đủ.	ACTIVE	2026-12-27 13:09:36.935909+07
2	STANDARD	Standard	499000.00	VND	150	30	Mở rộng quản lý tối đa 150 phòng & 30 nhân sự. Toàn bộ các tính năng vận hành khác hoạt động đầy đủ.	ACTIVE	2026-12-27 13:09:36.935909+07
3	PREMIUM	Premium	999000.00	VND	400	80	Mở rộng quản lý tối đa 400 phòng & 80 nhân sự. Phù hợp khách sạn quy mô lớn & đa chi nhánh.	ACTIVE	2026-12-27 13:09:36.935909+07
4	ENTERPRISE	Enterprise	2490000.00	VND	2000	300	Mở rộng quản lý tối đa 2,000 phòng & 300 nhân sự. Dành cho chuỗi khách sạn & tập đoàn lưu trú lớn.	ACTIVE	2026-12-27 13:09:36.935909+07
\.


--
-- Data for Name: tax_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tax_rules (id, tax_type, rate_percent, is_inclusive, applicable_service, country, status, created_at, entity_type, withholding_required) FROM stdin;
2	VAT_ROOM	8.00	t	ROOM_SERVICE	VN	ACTIVE	2026-09-26 18:27:32.941684+07	ALL	f
1	VAT	8.00	f	PLATFORM_COMMISSION	VN	ACTIVE	2026-09-26 18:27:32.941103+07	ALL	f
5	VAT	8.00	f	SUBSCRIPTION	VN	ACTIVE	2026-12-31 17:06:26.862423+07	ALL	f
\.


--
-- Name: amenities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.amenities_id_seq', 674, true);


--
-- Name: bookings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.bookings_id_seq', 52, true);


--
-- Name: cms_banners_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cms_banners_id_seq', 6, true);


--
-- Name: commission_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.commission_rules_id_seq', 4, true);


--
-- Name: customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customers_id_seq', 43, true);


--
-- Name: destination_profiles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.destination_profiles_id_seq', 27, true);


--
-- Name: dynamic_price_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dynamic_price_rules_id_seq', 97, true);


--
-- Name: finance_accounts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.finance_accounts_id_seq', 332, true);


--
-- Name: finance_fee_tax_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.finance_fee_tax_configs_id_seq', 12, true);


--
-- Name: finance_journal_entries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.finance_journal_entries_id_seq', 46, true);


--
-- Name: finance_journal_lines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.finance_journal_lines_id_seq', 99, true);


--
-- Name: finance_refunds_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.finance_refunds_id_seq', 1, false);


--
-- Name: financial_ledger_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.financial_ledger_id_seq', 95, true);


--
-- Name: host_account_balances_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.host_account_balances_id_seq', 41, true);


--
-- Name: hotel_subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hotel_subscriptions_id_seq', 38, true);


--
-- Name: housekeeping_tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.housekeeping_tasks_id_seq', 10, true);


--
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.invoices_id_seq', 35, true);


--
-- Name: job_records_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.job_records_id_seq', 1638, true);


--
-- Name: lease_contracts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lease_contracts_id_seq', 5, true);


--
-- Name: ledger_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ledger_transactions_id_seq', 8, true);


--
-- Name: maintenance_tickets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.maintenance_tickets_id_seq', 13, true);


--
-- Name: marketplace_listings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.marketplace_listings_id_seq', 115, true);


--
-- Name: ota_boost_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ota_boost_orders_id_seq', 4, true);


--
-- Name: partner_tax_profiles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.partner_tax_profiles_id_seq', 77, true);


--
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 3, true);


--
-- Name: platform_system_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.platform_system_settings_id_seq', 4, true);


--
-- Name: promotion_vouchers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.promotion_vouchers_id_seq', 24, true);


--
-- Name: properties_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.properties_id_seq', 39, true);


--
-- Name: property_automation_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.property_automation_configs_id_seq', 38, true);


--
-- Name: property_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.property_reviews_id_seq', 57, true);


--
-- Name: reconciliation_records_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.reconciliation_records_id_seq', 10, true);


--
-- Name: resource_audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.resource_audit_logs_id_seq', 90, true);


--
-- Name: room_audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.room_audit_logs_id_seq', 147, true);


--
-- Name: room_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.room_types_id_seq', 106, true);


--
-- Name: rooms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rooms_id_seq', 344, true);


--
-- Name: scheduled_job_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.scheduled_job_configs_id_seq', 12, true);


--
-- Name: service_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.service_items_id_seq', 68, true);


--
-- Name: service_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.service_orders_id_seq', 4, true);


--
-- Name: settlements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.settlements_id_seq', 55, true);


--
-- Name: subscription_invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_invoices_id_seq', 2, true);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_plans_id_seq', 117, true);


--
-- Name: tax_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tax_rules_id_seq', 6, true);


--
-- Name: amenities amenities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amenities
    ADD CONSTRAINT amenities_pkey PRIMARY KEY (id);


--
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (id);


--
-- Name: cms_banners cms_banners_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cms_banners
    ADD CONSTRAINT cms_banners_pkey PRIMARY KEY (id);


--
-- Name: commission_rules commission_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commission_rules
    ADD CONSTRAINT commission_rules_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: destination_profiles destination_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_profiles
    ADD CONSTRAINT destination_profiles_pkey PRIMARY KEY (id);


--
-- Name: dynamic_price_rules dynamic_price_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dynamic_price_rules
    ADD CONSTRAINT dynamic_price_rules_pkey PRIMARY KEY (id);


--
-- Name: finance_accounts finance_accounts_account_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_accounts
    ADD CONSTRAINT finance_accounts_account_code_key UNIQUE (account_code);


--
-- Name: finance_accounts finance_accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_accounts
    ADD CONSTRAINT finance_accounts_pkey PRIMARY KEY (id);


--
-- Name: finance_fee_tax_configs finance_fee_tax_configs_item_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_fee_tax_configs
    ADD CONSTRAINT finance_fee_tax_configs_item_code_key UNIQUE (item_code);


--
-- Name: finance_fee_tax_configs finance_fee_tax_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_fee_tax_configs
    ADD CONSTRAINT finance_fee_tax_configs_pkey PRIMARY KEY (id);


--
-- Name: finance_journal_entries finance_journal_entries_journal_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_journal_entries
    ADD CONSTRAINT finance_journal_entries_journal_code_key UNIQUE (journal_code);


--
-- Name: finance_journal_entries finance_journal_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_journal_entries
    ADD CONSTRAINT finance_journal_entries_pkey PRIMARY KEY (id);


--
-- Name: finance_journal_lines finance_journal_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_journal_lines
    ADD CONSTRAINT finance_journal_lines_pkey PRIMARY KEY (id);


--
-- Name: finance_refunds finance_refunds_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_refunds
    ADD CONSTRAINT finance_refunds_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: finance_refunds finance_refunds_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_refunds
    ADD CONSTRAINT finance_refunds_pkey PRIMARY KEY (id);


--
-- Name: finance_refunds finance_refunds_refund_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_refunds
    ADD CONSTRAINT finance_refunds_refund_code_key UNIQUE (refund_code);


--
-- Name: financial_ledger financial_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.financial_ledger
    ADD CONSTRAINT financial_ledger_pkey PRIMARY KEY (id);


--
-- Name: financial_ledger financial_ledger_transaction_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.financial_ledger
    ADD CONSTRAINT financial_ledger_transaction_id_key UNIQUE (transaction_id);


--
-- Name: host_account_balances host_account_balances_host_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_account_balances
    ADD CONSTRAINT host_account_balances_host_id_key UNIQUE (host_id);


--
-- Name: host_account_balances host_account_balances_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.host_account_balances
    ADD CONSTRAINT host_account_balances_pkey PRIMARY KEY (id);


--
-- Name: hotel_subscriptions hotel_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel_subscriptions
    ADD CONSTRAINT hotel_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: hotel_subscriptions hotel_subscriptions_subscription_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hotel_subscriptions
    ADD CONSTRAINT hotel_subscriptions_subscription_code_key UNIQUE (subscription_code);


--
-- Name: housekeeping_tasks housekeeping_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.housekeeping_tasks
    ADD CONSTRAINT housekeeping_tasks_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: job_locks job_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_locks
    ADD CONSTRAINT job_locks_pkey PRIMARY KEY (lock_name);


--
-- Name: job_records job_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_records
    ADD CONSTRAINT job_records_pkey PRIMARY KEY (id);


--
-- Name: job_service_runtime_config job_service_runtime_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_service_runtime_config
    ADD CONSTRAINT job_service_runtime_config_pkey PRIMARY KEY (id);


--
-- Name: lease_contracts lease_contracts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lease_contracts
    ADD CONSTRAINT lease_contracts_pkey PRIMARY KEY (id);


--
-- Name: ledger_transactions ledger_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ledger_transactions
    ADD CONSTRAINT ledger_transactions_pkey PRIMARY KEY (id);


--
-- Name: maintenance_tickets maintenance_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_tickets
    ADD CONSTRAINT maintenance_tickets_pkey PRIMARY KEY (id);


--
-- Name: marketplace_listings marketplace_listings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.marketplace_listings
    ADD CONSTRAINT marketplace_listings_pkey PRIMARY KEY (id);


--
-- Name: ota_boost_orders ota_boost_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ota_boost_orders
    ADD CONSTRAINT ota_boost_orders_pkey PRIMARY KEY (id);


--
-- Name: partner_tax_profiles partner_tax_profiles_host_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.partner_tax_profiles
    ADD CONSTRAINT partner_tax_profiles_host_id_key UNIQUE (host_id);


--
-- Name: partner_tax_profiles partner_tax_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.partner_tax_profiles
    ADD CONSTRAINT partner_tax_profiles_pkey PRIMARY KEY (id);


--
-- Name: payments payments_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: payments payments_transaction_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_transaction_id_key UNIQUE (transaction_id);


--
-- Name: platform_daily_visitors platform_daily_visitors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.platform_daily_visitors
    ADD CONSTRAINT platform_daily_visitors_pkey PRIMARY KEY (stat_date, visitor_id);


--
-- Name: platform_page_traffic platform_page_traffic_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.platform_page_traffic
    ADD CONSTRAINT platform_page_traffic_pkey PRIMARY KEY (page_key);


--
-- Name: platform_system_settings platform_system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.platform_system_settings
    ADD CONSTRAINT platform_system_settings_pkey PRIMARY KEY (id);


--
-- Name: platform_traffic_daily platform_traffic_daily_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.platform_traffic_daily
    ADD CONSTRAINT platform_traffic_daily_pkey PRIMARY KEY (stat_date);


--
-- Name: promotion_vouchers promotion_vouchers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotion_vouchers
    ADD CONSTRAINT promotion_vouchers_pkey PRIMARY KEY (id);


--
-- Name: properties properties_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.properties
    ADD CONSTRAINT properties_pkey PRIMARY KEY (id);


--
-- Name: property_automation_configs property_automation_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.property_automation_configs
    ADD CONSTRAINT property_automation_configs_pkey PRIMARY KEY (id);


--
-- Name: property_reviews property_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.property_reviews
    ADD CONSTRAINT property_reviews_pkey PRIMARY KEY (id);


--
-- Name: reconciliation_records reconciliation_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reconciliation_records
    ADD CONSTRAINT reconciliation_records_pkey PRIMARY KEY (id);


--
-- Name: reconciliation_records reconciliation_records_reconciliation_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reconciliation_records
    ADD CONSTRAINT reconciliation_records_reconciliation_code_key UNIQUE (reconciliation_code);


--
-- Name: resource_audit_logs resource_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_audit_logs
    ADD CONSTRAINT resource_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: room_audit_logs room_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room_audit_logs
    ADD CONSTRAINT room_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: room_types room_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room_types
    ADD CONSTRAINT room_types_pkey PRIMARY KEY (id);


--
-- Name: rooms rooms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_pkey PRIMARY KEY (id);


--
-- Name: scheduled_job_configs scheduled_job_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scheduled_job_configs
    ADD CONSTRAINT scheduled_job_configs_pkey PRIMARY KEY (id);


--
-- Name: service_items service_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_items
    ADD CONSTRAINT service_items_pkey PRIMARY KEY (id);


--
-- Name: service_orders service_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_orders
    ADD CONSTRAINT service_orders_pkey PRIMARY KEY (id);


--
-- Name: service_resource_policies service_resource_policies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.service_resource_policies
    ADD CONSTRAINT service_resource_policies_pkey PRIMARY KEY (service_key);


--
-- Name: settlements settlements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements
    ADD CONSTRAINT settlements_pkey PRIMARY KEY (id);


--
-- Name: settlements settlements_settlement_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settlements
    ADD CONSTRAINT settlements_settlement_code_key UNIQUE (settlement_code);


--
-- Name: subscription_invoices subscription_invoices_invoice_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_invoices
    ADD CONSTRAINT subscription_invoices_invoice_code_key UNIQUE (invoice_code);


--
-- Name: subscription_invoices subscription_invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_invoices
    ADD CONSTRAINT subscription_invoices_pkey PRIMARY KEY (id);


--
-- Name: subscription_plans subscription_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_plans
    ADD CONSTRAINT subscription_plans_pkey PRIMARY KEY (id);


--
-- Name: subscription_plans subscription_plans_plan_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_plans
    ADD CONSTRAINT subscription_plans_plan_code_key UNIQUE (plan_code);


--
-- Name: tax_rules tax_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tax_rules
    ADD CONSTRAINT tax_rules_pkey PRIMARY KEY (id);


--
-- Name: job_records uk_4bmcldkqqc68qbpec8n1qh6wu; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_records
    ADD CONSTRAINT uk_4bmcldkqqc68qbpec8n1qh6wu UNIQUE (job_code);


--
-- Name: cms_banners uk_5h3mh11mt6my568x6y27nrx36; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cms_banners
    ADD CONSTRAINT uk_5h3mh11mt6my568x6y27nrx36 UNIQUE (code);


--
-- Name: destination_profiles uk_7suu2rxs619ypkfpecsywdlso; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_profiles
    ADD CONSTRAINT uk_7suu2rxs619ypkfpecsywdlso UNIQUE (city_key);


--
-- Name: scheduled_job_configs uk_dnl7e3vsu8c1bm9jkd1aecn5b; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scheduled_job_configs
    ADD CONSTRAINT uk_dnl7e3vsu8c1bm9jkd1aecn5b UNIQUE (job_type);


--
-- Name: ota_boost_orders uk_kwgs3mka55uwbhou362cg66ye; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ota_boost_orders
    ADD CONSTRAINT uk_kwgs3mka55uwbhou362cg66ye UNIQUE (order_code);


--
-- Name: property_automation_configs uk_mjda1a2l4nqsiwbtgtatju9vn; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.property_automation_configs
    ADD CONSTRAINT uk_mjda1a2l4nqsiwbtgtatju9vn UNIQUE (property_id);


--
-- Name: property_automation_configs uq_prop_auto_cfg_property; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.property_automation_configs
    ADD CONSTRAINT uq_prop_auto_cfg_property UNIQUE (property_id);


--
-- Name: idx_bookings_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bookings_customer ON public.bookings USING btree (customer_id);


--
-- Name: idx_bookings_room; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bookings_room ON public.bookings USING btree (room_id);


--
-- Name: idx_cms_banner_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cms_banner_active ON public.cms_banners USING btree (is_active);


--
-- Name: idx_cms_banner_placement; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cms_banner_placement ON public.cms_banners USING btree (placement);


--
-- Name: idx_dynamic_price_rules_prop_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dynamic_price_rules_prop_id ON public.dynamic_price_rules USING btree (property_id);


--
-- Name: idx_dynamic_price_rules_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dynamic_price_rules_property ON public.dynamic_price_rules USING btree (property_id);


--
-- Name: idx_fjl_account; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fjl_account ON public.finance_journal_lines USING btree (account_code);


--
-- Name: idx_fjl_entry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fjl_entry ON public.finance_journal_lines USING btree (journal_entry_id);


--
-- Name: idx_invoices_booking; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_booking ON public.invoices USING btree (booking_id);


--
-- Name: idx_invoices_room; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_invoices_room ON public.invoices USING btree (room_id);


--
-- Name: idx_job_agent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_agent ON public.job_records USING btree (agent_username);


--
-- Name: idx_job_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_code ON public.job_records USING btree (job_code);


--
-- Name: idx_job_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_property ON public.job_records USING btree (property_id);


--
-- Name: idx_job_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_status ON public.job_records USING btree (status);


--
-- Name: idx_ledger_booking; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ledger_booking ON public.financial_ledger USING btree (booking_id);


--
-- Name: idx_ledger_host; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ledger_host ON public.financial_ledger USING btree (host_id);


--
-- Name: idx_ledger_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ledger_type ON public.financial_ledger USING btree (transaction_type);


--
-- Name: idx_marketplace_prop_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_marketplace_prop_id ON public.marketplace_listings USING btree (property_id);


--
-- Name: idx_marketplace_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_marketplace_property ON public.marketplace_listings USING btree (property_id);


--
-- Name: idx_marketplace_room_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_marketplace_room_type ON public.marketplace_listings USING btree (room_type_id);


--
-- Name: idx_marketplace_room_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_marketplace_room_type_id ON public.marketplace_listings USING btree (room_type_id);


--
-- Name: idx_payments_account; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_account ON public.payments USING btree (account_id);


--
-- Name: idx_payments_idempotency; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_idempotency ON public.payments USING btree (idempotency_key);


--
-- Name: idx_payments_transaction; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_transaction ON public.payments USING btree (transaction_id);


--
-- Name: idx_res_audit_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_res_audit_created ON public.resource_audit_logs USING btree (created_at);


--
-- Name: idx_res_audit_target; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_res_audit_target ON public.resource_audit_logs USING btree (target_service);


--
-- Name: idx_review_booking; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_review_booking ON public.property_reviews USING btree (booking_id);


--
-- Name: idx_review_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_review_property ON public.property_reviews USING btree (property_id);


--
-- Name: idx_review_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_review_status ON public.property_reviews USING btree (status);


--
-- Name: idx_room_audit_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_room_audit_created ON public.room_audit_logs USING btree (created_at);


--
-- Name: idx_room_audit_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_room_audit_property ON public.room_audit_logs USING btree (property_id);


--
-- Name: idx_room_audit_room; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_room_audit_room ON public.room_audit_logs USING btree (room_id);


--
-- Name: idx_room_types_prop_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_room_types_prop_id ON public.room_types USING btree (property_id);


--
-- Name: idx_room_types_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_room_types_property ON public.room_types USING btree (property_id);


--
-- Name: idx_rooms_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rooms_property ON public.rooms USING btree (property_id);


--
-- Name: idx_service_orders_room; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_service_orders_room ON public.service_orders USING btree (room_number);


--
-- Name: idx_settings_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_settings_status ON public.platform_system_settings USING btree (status_flag);


--
-- Name: idx_vouchers_prop_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vouchers_prop_id ON public.promotion_vouchers USING btree (property_id);


--
-- Name: idx_vouchers_property; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vouchers_property ON public.promotion_vouchers USING btree (property_id);


--
-- Name: uk_host_balances_wallet_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_host_balances_wallet_code ON public.host_account_balances USING btree (wallet_code);


--
-- Name: amenities amenities_property_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.amenities
    ADD CONSTRAINT amenities_property_id_fkey FOREIGN KEY (property_id) REFERENCES public.properties(id) ON DELETE CASCADE;


--
-- Name: bookings bookings_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: bookings bookings_room_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_room_id_fkey FOREIGN KEY (room_id) REFERENCES public.rooms(id) ON DELETE CASCADE;


--
-- Name: finance_journal_lines finance_journal_lines_journal_entry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_journal_lines
    ADD CONSTRAINT finance_journal_lines_journal_entry_id_fkey FOREIGN KEY (journal_entry_id) REFERENCES public.finance_journal_entries(id);


--
-- Name: finance_refunds finance_refunds_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.finance_refunds
    ADD CONSTRAINT finance_refunds_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id);


--
-- Name: invoices invoices_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: invoices invoices_room_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_room_id_fkey FOREIGN KEY (room_id) REFERENCES public.rooms(id) ON DELETE CASCADE;


--
-- Name: room_types room_types_property_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.room_types
    ADD CONSTRAINT room_types_property_id_fkey FOREIGN KEY (property_id) REFERENCES public.properties(id) ON DELETE CASCADE;


--
-- Name: rooms rooms_property_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_property_id_fkey FOREIGN KEY (property_id) REFERENCES public.properties(id) ON DELETE CASCADE;


--
-- Name: subscription_invoices subscription_invoices_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_invoices
    ADD CONSTRAINT subscription_invoices_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.hotel_subscriptions(id);


--
-- PostgreSQL database dump complete
--

\unrestrict qVtA2NdbZOKuw54BJLIGPqZCTu0DkDZuEuav5my1tL1kHRq4ruTwAYFoochkA2E

