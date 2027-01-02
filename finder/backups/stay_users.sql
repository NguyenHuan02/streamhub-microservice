--
-- PostgreSQL database dump
--

\restrict mHWDCiAy28yvbdQ66wRViWA9dC2oiGLmt4yb9XoZDlLIFKg3ysxFHN5R9hyXj1K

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

ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_parent_agent_id_fkey;
DROP INDEX IF EXISTS public.idx_users_username;
DROP INDEX IF EXISTS public.idx_users_email;
DROP INDEX IF EXISTS public.idx_upgrade_req_status;
DROP INDEX IF EXISTS public.idx_plat_audit_severity;
DROP INDEX IF EXISTS public.idx_plat_audit_created;
DROP INDEX IF EXISTS public.idx_plat_audit_actor;
ALTER TABLE IF EXISTS ONLY public.vip_system_configs DROP CONSTRAINT IF EXISTS vip_system_configs_pkey;
ALTER TABLE IF EXISTS ONLY public.vip_point_transactions DROP CONSTRAINT IF EXISTS vip_point_transactions_pkey;
ALTER TABLE IF EXISTS ONLY public.vip_pass_orders DROP CONSTRAINT IF EXISTS vip_pass_orders_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_username_key;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_email_key;
ALTER TABLE IF EXISTS ONLY public.api_endpoint_permissions DROP CONSTRAINT IF EXISTS uq_endpoint_permission;
ALTER TABLE IF EXISTS ONLY public.agent_role_configs DROP CONSTRAINT IF EXISTS uq_agent_role_master;
ALTER TABLE IF EXISTS ONLY public.api_endpoint_permissions DROP CONSTRAINT IF EXISTS ukhynxbgl8b4pwpsewc4c81g8sw;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS uk_tj2h5vc6dtaykgewbkfj2qdvq;
ALTER TABLE IF EXISTS ONLY public.vip_pass_orders DROP CONSTRAINT IF EXISTS uk_r4wj7r35tl5v02arjxjt3fpcq;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS uk_ovh8xmu9ac27t18m56gri58i1;
ALTER TABLE IF EXISTS ONLY public.agent_role_configs DROP CONSTRAINT IF EXISTS uk4fjtjvqt9byh6p0qvlreq16s3;
ALTER TABLE IF EXISTS ONLY public.platform_role_configs DROP CONSTRAINT IF EXISTS platform_role_configs_role_code_key;
ALTER TABLE IF EXISTS ONLY public.platform_role_configs DROP CONSTRAINT IF EXISTS platform_role_configs_pkey;
ALTER TABLE IF EXISTS ONLY public.platform_audit_logs DROP CONSTRAINT IF EXISTS platform_audit_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.api_endpoint_permissions DROP CONSTRAINT IF EXISTS api_endpoint_permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.agent_upgrade_requests DROP CONSTRAINT IF EXISTS agent_upgrade_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.agent_role_configs DROP CONSTRAINT IF EXISTS agent_role_configs_pkey;
ALTER TABLE IF EXISTS public.vip_point_transactions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.vip_pass_orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.platform_role_configs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.platform_audit_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.api_endpoint_permissions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.agent_upgrade_requests ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.agent_role_configs ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.vip_system_configs;
DROP SEQUENCE IF EXISTS public.vip_point_transactions_id_seq;
DROP TABLE IF EXISTS public.vip_point_transactions;
DROP SEQUENCE IF EXISTS public.vip_pass_orders_id_seq;
DROP TABLE IF EXISTS public.vip_pass_orders;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP SEQUENCE IF EXISTS public.platform_role_configs_id_seq;
DROP TABLE IF EXISTS public.platform_role_configs;
DROP SEQUENCE IF EXISTS public.platform_audit_logs_id_seq;
DROP TABLE IF EXISTS public.platform_audit_logs;
DROP SEQUENCE IF EXISTS public.api_endpoint_permissions_id_seq;
DROP TABLE IF EXISTS public.api_endpoint_permissions;
DROP SEQUENCE IF EXISTS public.agent_upgrade_requests_id_seq;
DROP TABLE IF EXISTS public.agent_upgrade_requests;
DROP SEQUENCE IF EXISTS public.agent_role_configs_id_seq;
DROP TABLE IF EXISTS public.agent_role_configs;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: agent_role_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.agent_role_configs (
    id bigint NOT NULL,
    agent_username character varying(64) NOT NULL,
    role_code character varying(64) NOT NULL,
    role_name character varying(128) NOT NULL,
    description text,
    color character varying(32) DEFAULT '#38bdf8'::character varying,
    icon character varying(64) DEFAULT 'fa-user-gear'::character varying,
    data_scope character varying(64) DEFAULT 'ASSIGNED_PROPERTY'::character varying,
    allowed_modules text NOT NULL,
    allowed_actions text DEFAULT ''::text,
    is_custom boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.agent_role_configs OWNER TO postgres;

--
-- Name: agent_role_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.agent_role_configs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.agent_role_configs_id_seq OWNER TO postgres;

--
-- Name: agent_role_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.agent_role_configs_id_seq OWNED BY public.agent_role_configs.id;


--
-- Name: agent_upgrade_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.agent_upgrade_requests (
    id bigint NOT NULL,
    user_id bigint,
    username character varying(64) NOT NULL,
    full_name character varying(128),
    email character varying(128),
    phone character varying(32),
    channel_name character varying(255),
    property_name character varying(255),
    property_type character varying(32) DEFAULT 'HOTEL'::character varying,
    city character varying(64) DEFAULT 'Việt Nam'::character varying,
    address text,
    reason text,
    status character varying(32) DEFAULT 'PENDING'::character varying,
    admin_note text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    property_id bigint
);


ALTER TABLE public.agent_upgrade_requests OWNER TO postgres;

--
-- Name: agent_upgrade_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.agent_upgrade_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.agent_upgrade_requests_id_seq OWNER TO postgres;

--
-- Name: agent_upgrade_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.agent_upgrade_requests_id_seq OWNED BY public.agent_upgrade_requests.id;


--
-- Name: api_endpoint_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.api_endpoint_permissions (
    id bigint NOT NULL,
    http_method character varying(10) NOT NULL,
    url_pattern character varying(255) NOT NULL,
    required_action character varying(255) NOT NULL,
    service_name character varying(64) DEFAULT 'product-service'::character varying,
    description text,
    is_public boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    required_module character varying(64)
);


ALTER TABLE public.api_endpoint_permissions OWNER TO postgres;

--
-- Name: api_endpoint_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.api_endpoint_permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.api_endpoint_permissions_id_seq OWNER TO postgres;

--
-- Name: api_endpoint_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.api_endpoint_permissions_id_seq OWNED BY public.api_endpoint_permissions.id;


--
-- Name: platform_audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.platform_audit_logs (
    id bigint NOT NULL,
    action_type character varying(64) NOT NULL,
    actor_role character varying(64) NOT NULL,
    actor_username character varying(100) NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    details text NOT NULL,
    ip_address character varying(64),
    severity character varying(20) NOT NULL,
    target_resource character varying(200) NOT NULL
);


ALTER TABLE public.platform_audit_logs OWNER TO postgres;

--
-- Name: platform_audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.platform_audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.platform_audit_logs_id_seq OWNER TO postgres;

--
-- Name: platform_audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.platform_audit_logs_id_seq OWNED BY public.platform_audit_logs.id;


--
-- Name: platform_role_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.platform_role_configs (
    id bigint NOT NULL,
    role_code character varying(64) NOT NULL,
    role_name character varying(128) NOT NULL,
    category character varying(32) DEFAULT 'PLATFORM'::character varying,
    scope character varying(64) DEFAULT 'ALL'::character varying,
    description text,
    color character varying(32) DEFAULT '#fbbf24'::character varying,
    icon character varying(64) DEFAULT 'fa-crown'::character varying,
    permissions text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.platform_role_configs OWNER TO postgres;

--
-- Name: platform_role_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.platform_role_configs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.platform_role_configs_id_seq OWNER TO postgres;

--
-- Name: platform_role_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.platform_role_configs_id_seq OWNED BY public.platform_role_configs.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    username character varying(64) NOT NULL,
    email character varying(128) NOT NULL,
    password character varying(255) NOT NULL,
    first_name character varying(64),
    last_name character varying(64),
    phone_number character varying(32),
    birth_date date,
    role character varying(32) DEFAULT 'USER'::character varying NOT NULL,
    sub_role character varying(64),
    permissions character varying(2048),
    parent_agent_id bigint,
    property_id bigint,
    property_name character varying(255),
    is_active boolean DEFAULT true,
    is_email_verified boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    address text,
    identity_card character varying(255),
    is_online boolean,
    last_login timestamp(6) without time zone,
    vip_completed_trips integer,
    vip_expires_at timestamp(6) without time zone,
    vip_points integer,
    vip_tier character varying(32),
    vip_total_spent numeric(15,2),
    auth_provider character varying(24),
    avatar_url character varying(512),
    google_id character varying(128),
    valid_flag integer DEFAULT 1,
    user_uid character varying(10)
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.users_id_seq OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: vip_pass_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vip_pass_orders (
    id bigint NOT NULL,
    admin_note character varying(512),
    bonus_points integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    duration_months integer NOT NULL,
    full_name character varying(128),
    order_code character varying(32) NOT NULL,
    pass_code character varying(40) NOT NULL,
    pass_name character varying(120) NOT NULL,
    payment_method character varying(32),
    price_vnd bigint NOT NULL,
    reviewed_at timestamp(6) without time zone,
    reviewed_by character varying(64),
    status character varying(32) NOT NULL,
    target_tier character varying(32) NOT NULL,
    transfer_reference character varying(120),
    updated_at timestamp(6) without time zone NOT NULL,
    user_id bigint NOT NULL,
    username character varying(64) NOT NULL
);


ALTER TABLE public.vip_pass_orders OWNER TO postgres;

--
-- Name: vip_pass_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vip_pass_orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.vip_pass_orders_id_seq OWNER TO postgres;

--
-- Name: vip_pass_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vip_pass_orders_id_seq OWNED BY public.vip_pass_orders.id;


--
-- Name: vip_point_transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vip_point_transactions (
    id bigint NOT NULL,
    balance_after integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    description character varying(512),
    points_delta integer NOT NULL,
    reference_code character varying(80),
    tier_after character varying(32),
    tx_type character varying(40) NOT NULL,
    user_id bigint NOT NULL,
    username character varying(64) NOT NULL
);


ALTER TABLE public.vip_point_transactions OWNER TO postgres;

--
-- Name: vip_point_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vip_point_transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.vip_point_transactions_id_seq OWNER TO postgres;

--
-- Name: vip_point_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vip_point_transactions_id_seq OWNED BY public.vip_point_transactions.id;


--
-- Name: vip_system_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vip_system_configs (
    id bigint NOT NULL,
    global_max_discount_percent integer NOT NULL,
    passes_json text,
    tiers_json text,
    updated_at timestamp(6) without time zone,
    updated_by character varying(64)
);


ALTER TABLE public.vip_system_configs OWNER TO postgres;

--
-- Name: agent_role_configs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_role_configs ALTER COLUMN id SET DEFAULT nextval('public.agent_role_configs_id_seq'::regclass);


--
-- Name: agent_upgrade_requests id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_upgrade_requests ALTER COLUMN id SET DEFAULT nextval('public.agent_upgrade_requests_id_seq'::regclass);


--
-- Name: api_endpoint_permissions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_endpoint_permissions ALTER COLUMN id SET DEFAULT nextval('public.api_endpoint_permissions_id_seq'::regclass);


--
-- Name: platform_audit_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.platform_audit_logs ALTER COLUMN id SET DEFAULT nextval('public.platform_audit_logs_id_seq'::regclass);


--
-- Name: platform_role_configs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.platform_role_configs ALTER COLUMN id SET DEFAULT nextval('public.platform_role_configs_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: vip_pass_orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vip_pass_orders ALTER COLUMN id SET DEFAULT nextval('public.vip_pass_orders_id_seq'::regclass);


--
-- Name: vip_point_transactions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vip_point_transactions ALTER COLUMN id SET DEFAULT nextval('public.vip_point_transactions_id_seq'::regclass);


--
-- Data for Name: agent_role_configs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.agent_role_configs (id, agent_username, role_code, role_name, description, color, icon, data_scope, allowed_modules, allowed_actions, is_custom, created_at, updated_at) FROM stdin;
266	supportadmin	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, lịch sử dọn phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,REVIEW_VIEW	f	2026-12-26 13:47:04.115968+07	2026-12-26 13:47:04.115969+07
268	supportadmin	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng, phản hồi đánh giá và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-12-26 13:47:04.117086+07	2026-12-26 13:47:04.117087+07
269	supportadmin	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi Online, rút tiền Payout, hợp đồng cọc thuê dài hạn và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE	f	2026-12-26 13:47:04.117986+07	2026-12-26 13:47:04.117987+07
270	supportadmin	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS,HOST_BOOKINGS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-12-26 13:47:04.118766+07	2026-12-26 13:47:04.118767+07
4	DEFAULT	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
5	DEFAULT	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
11	nhuan465	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán Mường Thanh: theo dõi thu chi sổ quỹ, hoá đơn.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_LEDGER,HOST_LEASES,HOST_PRICING,HOST_BOOKINGS	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-09-12 10:31:43.583017+07	2026-09-12 10:31:43.583017+07
14	admin	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, tạo phiếu buồng phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-09-12 10:54:36.896178+07	2026-09-12 10:54:36.896181+07
12	nhuan465	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Báo cáo doanh thu & khách hàng Mường Thanh.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_ROOMS	ROOM_VIEW	f	2026-09-12 10:31:43.583017+07	2026-09-19 10:15:38.876104+07
6	DEFAULT	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
18	admin	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW	f	2026-09-12 10:54:36.896254+07	2026-09-12 10:54:36.896256+07
272	contentadmin	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, lịch sử dọn phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,REVIEW_VIEW	f	2026-12-26 16:42:19.052146+07	2026-12-26 16:42:19.052147+07
274	contentadmin	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng, phản hồi đánh giá và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-12-26 16:42:19.054574+07	2026-12-26 16:42:19.054575+07
275	contentadmin	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi Online, rút tiền Payout, hợp đồng cọc thuê dài hạn và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE	f	2026-12-26 16:42:19.055252+07	2026-12-26 16:42:19.055252+07
276	contentadmin	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS,HOST_BOOKINGS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-12-26 16:42:19.055683+07	2026-12-26 16:42:19.055684+07
17	admin	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi, xuất hóa đơn dịch vụ, theo dõi tiền cọc thuê và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-09-12 10:54:36.89623+07	2026-09-12 10:54:36.896232+07
265	supportadmin	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền 14 module, ký điện tử, quản lý nhân sự & tự động hóa	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_LOCK,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-12-26 13:47:04.114898+07	2026-12-26 13:47:04.1149+07
24	thanh6876	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW	f	2026-09-12 13:17:54.71216+07	2026-09-12 13:17:54.71216+07
267	supportadmin	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, ký hợp đồng điện tử, buồng phòng, đánh giá và đối soát chi nhánh	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-12-26 13:47:04.116637+07	2026-12-26 13:47:04.116638+07
271	contentadmin	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền 14 module, ký điện tử, quản lý nhân sự & tự động hóa	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_LOCK,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-12-26 16:42:19.050621+07	2026-12-26 16:42:19.050622+07
20	thanh6876	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, tạo phiếu buồng phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-09-12 13:17:54.712109+07	2026-09-12 13:17:54.712109+07
16	admin	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,REVIEW_VIEW,REVIEW_REPLY	f	2026-09-12 10:54:36.896212+07	2026-09-12 10:54:36.896214+07
22	thanh6876	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,REVIEW_VIEW,REVIEW_REPLY	f	2026-09-12 13:17:54.712133+07	2026-09-12 13:17:54.712133+07
23	thanh6876	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi, xuất hóa đơn dịch vụ, theo dõi tiền cọc thuê và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-09-12 13:17:54.712152+07	2026-09-12 13:17:54.712153+07
30	host_an6564	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW	f	2026-09-12 14:17:51.664249+07	2026-09-12 14:17:51.66425+07
273	contentadmin	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, ký hợp đồng điện tử, buồng phòng, đánh giá và đối soát chi nhánh	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-12-26 16:42:19.053431+07	2026-12-26 16:42:19.053432+07
9	nhuan465	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Quản lý vận hành chi nhánh khách sạn Mường Thanh.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 10:31:43.583017+07	2026-09-12 10:31:43.583017+07
21	thanh6876	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, phân công buồng phòng và đối soát tại cơ sở được gán	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 13:17:54.712125+07	2026-09-12 13:17:54.712125+07
36	hoanksn	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW	f	2026-09-12 14:31:27.76918+07	2026-09-12 14:31:27.769181+07
82	host_danang	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:41:36.404502+07	2026-11-24 13:41:36.404502+07
118	host_dalat	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:42:32.537672+07	2026-11-24 13:42:32.537672+07
29	host_an6564	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi, xuất hóa đơn dịch vụ, theo dõi tiền cọc thuê và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-09-12 14:17:51.664248+07	2026-09-12 14:17:51.664248+07
35	hoanksn	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi, xuất hóa đơn dịch vụ, theo dõi tiền cọc thuê và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-09-12 14:31:27.769179+07	2026-09-12 14:31:27.769179+07
81	host_danang	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:41:36.404502+07	2026-11-24 13:41:36.404502+07
117	host_dalat	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:42:32.537672+07	2026-11-24 13:42:32.537672+07
13	admin	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền mọi module và phân quyền nhân sự	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,ROOM_IMPORT_EXCEL,BOOKING_EDIT,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 10:54:36.896144+07	2026-09-12 10:54:36.896158+07
19	thanh6876	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền mọi module và phân quyền nhân sự	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,ROOM_IMPORT_EXCEL,BOOKING_EDIT,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 13:17:54.712093+07	2026-09-12 13:17:54.712095+07
31	hoanksn	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền mọi module và phân quyền nhân sự	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,ROOM_IMPORT_EXCEL,BOOKING_EDIT,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 14:31:27.769173+07	2026-09-12 14:31:27.769174+07
59	khanh2002	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:40:52.611747+07	2026-11-24 13:40:52.611747+07
83	host_danang	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:41:36.404502+07	2026-11-24 13:41:36.404502+07
113	host_saigon	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:32.266036+07	2026-11-24 13:42:32.266036+07
119	host_dalat	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:32.537672+07	2026-11-24 13:42:32.537672+07
58	khanh2002	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:40:52.611747+07	2026-11-24 13:40:52.611747+07
57	khanh2002	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:40:52.611747+07	2026-11-24 13:40:52.611747+07
125	host_phuquoc	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:32.822343+07	2026-11-24 13:42:32.822343+07
131	host_halong	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:33.096066+07	2026-11-24 13:42:33.096066+07
137	host_nhatrang	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:33.382086+07	2026-11-24 13:42:33.382086+07
209	hokkkt	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 14:08:08.670719+07	2026-11-24 14:08:08.670719+07
112	host_saigon	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:42:32.266036+07	2026-11-24 13:42:32.266036+07
111	host_saigon	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:42:32.266036+07	2026-11-24 13:42:32.266036+07
215	host_nu	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 14:08:08.855378+07	2026-11-24 14:08:08.855378+07
259	reportadmin	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền mọi module và phân quyền nhân sự	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-12-26 12:19:21.581085+07	2026-12-26 12:19:21.5811+07
15	admin	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, phân công buồng phòng và đối soát tại cơ sở được gán	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 10:54:36.8962+07	2026-09-12 10:54:36.896202+07
27	host_an6564	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, phân công buồng phòng và đối soát tại cơ sở được gán	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 14:17:51.664246+07	2026-09-12 14:17:51.664246+07
124	host_phuquoc	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:42:32.822343+07	2026-11-24 13:42:32.822343+07
33	hoanksn	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, phân công buồng phòng và đối soát tại cơ sở được gán	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 14:31:27.769177+07	2026-09-12 14:31:27.769177+07
123	host_phuquoc	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:42:32.822343+07	2026-11-24 13:42:32.822343+07
130	host_halong	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:42:33.096066+07	2026-11-24 13:42:33.096066+07
261	reportadmin	PROPERTY_MANAGER	Quản Lý Từng Chi Nhánh	Quản lý toàn diện vận hành, sơ đồ phòng, phân công buồng phòng và đối soát tại cơ sở được gán	#818cf8	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-12-26 12:19:21.582592+07	2026-12-26 12:19:21.582593+07
136	host_nhatrang	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 13:42:33.382086+07	2026-11-24 13:42:33.382086+07
134	host_nhatrang	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:42:33.382086+07	2026-11-24 13:42:33.382086+07
129	host_halong	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:42:33.096066+07	2026-11-24 13:42:33.096066+07
135	host_nhatrang	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 13:42:33.382086+07	2026-11-24 13:42:33.382086+07
208	hokkkt	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 14:08:08.670719+07	2026-11-24 14:08:08.670719+07
214	host_nu	REPORT_STAFF	Report Staff (Nhân Viên Thống Kê & Báo Cáo)	Xem báo cáo thống kê doanh thu, tỷ lệ lấp đầy và khách hàng.	#c084fc	fa-chart-pie	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_CUSTOMERS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-11-24 14:08:08.855378+07	2026-11-24 14:08:08.855378+07
206	hokkkt	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 14:08:08.670719+07	2026-11-24 14:08:08.670719+07
207	hokkkt	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 14:08:08.670719+07	2026-11-24 14:08:08.670719+07
213	host_nu	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở / Thu Ngân)	Kế toán quản lý sổ quỹ thu chi, doanh thu, hóa đơn và hợp đồng tiền cọc.	#34d399	fa-calculator	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-11-24 14:08:08.855378+07	2026-11-24 14:08:08.855378+07
7	nhuan465	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền tối cao quản lý cơ sở Mường Thanh, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-hotel	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,ROOM_IMPORT_EXCEL,BOOKING_EDIT,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 10:31:43.583017+07	2026-09-12 10:31:43.583017+07
264	reportadmin	REPORT_STAFF	Report Staff (Chuyên Viên Số Liệu)	Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng	#a78bfa	fa-chart-line	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS,HOST_BOOKINGS	ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW	f	2026-12-26 12:19:21.584282+07	2026-12-26 12:19:21.584282+07
26	host_an6564	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, tạo phiếu buồng phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-09-12 14:17:51.664244+07	2026-09-12 14:17:51.664245+07
10	nhuan465	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Quản lý bài đăng sàn marketplace của Mường Thanh.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,REVIEW_VIEW,REVIEW_REPLY	f	2026-09-12 10:31:43.583017+07	2026-09-12 10:31:43.583017+07
263	reportadmin	FINANCE_STAFF	Finance Staff (Kế Toán Cơ Sở)	Kiểm soát thu chi, xuất hóa đơn dịch vụ, theo dõi tiền cọc thuê và báo cáo tài chính lãi lỗ	#34d399	fa-file-invoice-dollar	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING	ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,FINANCE_PAYOUT_REQUEST	f	2026-12-26 12:19:21.583753+07	2026-12-26 12:19:21.583754+07
32	hoanksn	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, tạo phiếu buồng phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-09-12 14:31:27.769176+07	2026-09-12 14:31:27.769176+07
121	host_phuquoc	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:42:32.822343+07	2026-11-24 13:42:32.822343+07
28	host_an6564	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,REVIEW_VIEW,REVIEW_REPLY	f	2026-09-12 14:17:51.664247+07	2026-09-12 14:17:51.664247+07
34	hoanksn	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,REVIEW_VIEW,REVIEW_REPLY	f	2026-09-12 14:31:27.769178+07	2026-09-12 14:31:27.769178+07
55	khanh2002	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:40:52.611747+07	2026-11-24 13:40:52.611747+07
79	host_danang	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:41:36.404502+07	2026-11-24 13:41:36.404502+07
56	khanh2002	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:40:52.611747+07	2026-11-24 13:40:52.611747+07
80	host_danang	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:41:36.404502+07	2026-11-24 13:41:36.404502+07
122	host_phuquoc	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:42:32.822343+07	2026-11-24 13:42:32.822343+07
109	host_saigon	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:42:32.266036+07	2026-11-24 13:42:32.266036+07
115	host_dalat	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:42:32.537672+07	2026-11-24 13:42:32.537672+07
110	host_saigon	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:42:32.266036+07	2026-11-24 13:42:32.266036+07
116	host_dalat	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:42:32.537672+07	2026-11-24 13:42:32.537672+07
127	host_halong	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:42:33.096066+07	2026-11-24 13:42:33.096066+07
133	host_nhatrang	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 13:42:33.382086+07	2026-11-24 13:42:33.382086+07
128	host_halong	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 13:42:33.096066+07	2026-11-24 13:42:33.096066+07
205	hokkkt	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 14:08:08.670719+07	2026-11-24 14:08:08.670719+07
211	host_nu	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-11-24 14:08:08.855378+07	2026-11-24 14:08:08.855378+07
212	host_nu	CONTENT_STAFF	Content Staff (Nhân Viên Media & Đăng Sàn)	Phụ trách đăng phòng lên sàn SmartStay OTA, media và tiện ích.	#f87171	fa-camera	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-11-24 14:08:08.855378+07	2026-11-24 14:08:08.855378+07
1	DEFAULT	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở / Tổng Quản Lý)	Toàn quyền quản lý cơ sở, chuỗi phòng, tài chính và phân quyền nhân viên.	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
260	reportadmin	BOOKING_STAFF	Booking Staff (Lễ Tân / Đặt Phòng)	Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, tạo phiếu buồng phòng và CRM khách tạm trú	#38bdf8	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-12-26 12:19:21.58176+07	2026-12-26 12:19:21.581762+07
262	reportadmin	CONTENT_STAFF	Content Staff (Media & Đăng Sàn)	Chuyên viên nội dung hình ảnh, video phòng và đăng bán loại phòng lên sàn SmartStay OTA	#f43f5e	fa-camera-retro	ALL_PROPERTIES	HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS	ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY	f	2026-12-26 12:19:21.583305+07	2026-12-26 12:19:21.583306+07
3	DEFAULT	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
60	khanh2002	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:40:52.611747+07	2026-11-24 13:40:52.611747+07
84	host_danang	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:41:36.404502+07	2026-11-24 13:41:36.404502+07
114	host_saigon	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:32.266036+07	2026-11-24 13:42:32.266036+07
120	host_dalat	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:32.537672+07	2026-11-24 13:42:32.537672+07
126	host_phuquoc	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:32.822343+07	2026-11-24 13:42:32.822343+07
132	host_halong	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:33.096066+07	2026-11-24 13:42:33.096066+07
138	host_nhatrang	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 13:42:33.382086+07	2026-11-24 13:42:33.382086+07
25	host_an6564	AGENT_ADMIN	Agent Admin (Chủ Cơ Sở)	Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền mọi module và phân quyền nhân sự	#fbbf24	fa-crown	ALL_PROPERTIES	HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION	ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,ROOM_IMPORT_EXCEL,BOOKING_EDIT,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,STAFF_LOCK,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-09-12 14:17:51.664242+07	2026-09-12 14:17:51.664243+07
210	hokkkt	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 14:08:08.670719+07	2026-11-24 14:08:08.670719+07
216	host_nu	PROPERTY_MANAGER	Property Manager (Quản Lý Từng Chi Nhánh)	Vận hành toàn bộ cơ sở phòng ốc, điều phối buồng phòng, hợp đồng thuê và sổ quỹ.	#4ade80	fa-building-user	ASSIGNED_PROPERTY	HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION	ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,LEASE_SIGN_ELECTRONIC,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,FINANCE_PAYOUT_REQUEST,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW	f	2026-11-24 14:08:08.855378+07	2026-11-24 14:08:08.855378+07
8	nhuan465	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Lễ tân Mường Thanh: check-in/out, minibar và khách lưu trú.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_REVIEWS	ROOM_VIEW,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-09-12 10:31:43.583017+07	2026-11-24 11:01:31.770388+07
2	DEFAULT	BOOKING_STAFF	Booking Staff (Nhân Viên Lễ Tân / Đặt Phòng)	Trực tiếp tiếp đón khách, check-in/out, quản lý phòng, F&B minibar và khách hàng.	#60a5fa	fa-bell-concierge	ASSIGNED_PROPERTY	HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS	ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,REVIEW_VIEW	f	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
\.


--
-- Data for Name: agent_upgrade_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.agent_upgrade_requests (id, user_id, username, full_name, email, phone, channel_name, property_name, property_type, city, address, reason, status, admin_note, created_at, updated_at, property_id) FROM stdin;
2	17	host_an6564	AN NGUYEN VAN	an@gmail.com	\N	Khach San Sơn Lam	Khach San Sơn Lam	HOTEL	Việt Nam	\N	Đăng ký cơ sở: Khach San Sơn Lam (Ha Noi) - Địa chỉ: 123 Nguyễn Văn Mông - Quy mô: 10 phòng.	APPROVED	Đã duyệt nâng cấp lên Chủ Cơ Sở (Agent Admin).	2026-09-12 14:16:53.995385+07	2026-09-12 14:17:13.135927+07	3
3	18	hoanksn	HOAN NGUYEN	hoan@gmail.com	\N	Hoan Luxury	Hoan Luxury	HOTEL	Việt Nam	\N	Đăng ký cơ sở: Hoan Luxury (Ha Noi) - Địa chỉ: Kim Dong - Quy mô: 10 phòng.	APPROVED	Đã duyệt nâng cấp lên Chủ Cơ Sở (Agent Admin).	2026-09-12 14:30:27.900466+07	2026-09-12 14:30:49.215385+07	4
6	21	khanh2002	KHANH NGUYEN VAN	k@gmail.com	\N	Ha Thanh	Ha Thanh	HOTEL	Việt Nam	\N	Đăng ký cơ sở: Ha Thanh (Hà Nội) - Địa chỉ: 123 Nguyen Chi Cong - Quy mô: 10 phòng.	APPROVED	Đã duyệt nâng cấp lên Chủ Cơ Sở (Agent Admin).	2026-09-12 19:10:47.378167+07	2026-09-26 13:07:49.087876+07	7
5	20	host_nu	Nu Nguyen Van	nu@gmail.com	\N	Nu	Nu	HOTEL	Việt Nam	\N	Đăng ký cơ sở: Nu (Hà Nội) - Địa chỉ: 123 - Quy mô: 10 phòng.	REJECTED	Yêu cầu chưa đủ điều kiện nâng cấp.	2026-09-12 19:04:25.316922+07	2026-09-26 14:35:26.657009+07	6
4	19	hokkkt	Long NGUYEN VAN K	nqhuan502@gmail.com	\N	Khach San 10 J	Khach San 10 J	HOTEL	Việt Nam	\N	Đăng ký cơ sở: Khach San 10 J (Hà Nội) - Địa chỉ: 123 Nguyen Tri Phuong - Quy mô: 10 phòng.	REJECTED	Yêu cầu chưa đủ điều kiện nâng cấp.	2026-09-12 18:25:02.807837+07	2026-09-26 14:37:18.914466+07	5
7	86	nguyenvietnhat557	nhật nguyễn	nguyenvietnhat557@gmail.com	\N	nhật Residence	nhật Residence	HOTEL	Việt Nam	\N	Địa chỉ cơ sở: 17, Xã Bảo Đài, Thành phố Bắc Ninh (26313)\nTôi muốn đăng ký kinh doanh khách sạn / homestay và quản lý vận hành phòng trên nền tảng SmartStay.	REJECTED	Yêu cầu chưa đủ điều kiện nâng cấp.	2026-12-19 15:29:14.447261+07	2026-12-19 15:59:27.838213+07	\N
\.


--
-- Data for Name: api_endpoint_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.api_endpoint_permissions (id, http_method, url_pattern, required_action, service_name, description, is_public, created_at, required_module) FROM stdin;
576	GET	/stay-manager/properties/*/automation-config	PUBLIC	product-service	Xem giờ Check-in/Check-out & chính sách tự động của cơ sở	t	2026-11-24 14:32:24.123585+07	\N
1	GET	/stay-manager/properties	PUBLIC	product-service	Danh sách cơ sở lưu trú công khai	t	2026-11-22 12:13:03.990102+07	\N
50	GET	/stay-manager/marketplace-listings	PUBLIC	product-service	Danh sách phòng đăng bán công khai	t	2026-11-22 15:35:12.227049+07	\N
2	GET	/marketplace-listings	PUBLIC	product-service	Danh sách đăng bán công khai (legacy)	t	2026-11-22 12:13:03.990102+07	\N
51	GET	/stay-manager/amenities	PUBLIC	product-service	Danh sách tiện ích công khai	t	2026-11-22 15:35:12.227049+07	\N
577	PUT	/stay-manager/properties/*/automation-config	BOOKING_EDIT	product-service	Host cập nhật cấu hình Auto-Job Check-in/Check-out	f	2026-11-24 14:32:24.123585+07	HOST_BOOKINGS
578	GET	/stay-manager/properties/*/automation-history	BOOKING_VIEW	product-service	Xem lịch sử đơn được Auto-Job xử lý	f	2026-11-24 14:32:24.123585+07	HOST_BOOKINGS
579	GET	/stay-manager/properties/*/room-audit-logs	ROOM_VIEW	product-service	Xem lịch sử thay đổi phòng bất biến (Read-Only)	f	2026-11-24 14:32:24.123585+07	HOST_ROOMS
580	GET	/jobs/scheduled	BOOKING_VIEW	job-service	Xem trạng thái các luồng Auto-Job chạy ngầm	f	2026-11-24 14:32:24.123585+07	HOST_BOOKINGS
186	GET	/jobs/history	BOOKING_VIEW	job-service	Xem lịch sử chạy các background job	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
583	PUT	/jobs/scheduled/*	PERM_SYSTEM_SETTINGS	job-service	Admin bật/tắt & chỉnh chu kỳ scheduled job	f	2026-11-24 14:32:24.123585+07	ADMIN_SYSTEM
585	GET	/stay-manager/vouchers/public	PUBLIC	product-service	Xem danh sách mã voucher đang hoạt động trên Storefront	t	2026-12-13 13:28:35.069344+07	\N
586	POST	/stay-manager/vouchers/validate	PUBLIC	product-service	Kiểm tra & tính số tiền giảm của mã voucher	t	2026-12-13 13:28:35.07578+07	\N
587	PUT	/stay-manager/vouchers/*/status	PROMO_FULL,PRICING_EDIT,SYSTEM_CONFIG_FULL	product-service	Bật / tạm dừng mã khuyến mãi	f	2026-12-13 13:28:35.077469+07	\N
588	GET	/stay-manager/reports/platform-summary	REPORT_FULL,ANALYTICS_VIEW,SYSTEM_CONFIG_FULL	product-service	Báo cáo tổng hợp GMV, doanh thu & điểm đến toàn sàn	f	2026-12-13 13:28:35.07875+07	\N
589	GET	/stay-manager/reviews/public	PUBLIC	product-service	Xem đánh giá công khai của cơ sở lưu trú	t	2026-12-13 13:28:35.080238+07	\N
590	GET	/stay-manager/reviews/property/*	AUTHENTICATED	product-service	Chủ cơ sở xem toàn bộ đánh giá của khách sạn mình	f	2026-12-13 13:28:35.081988+07	\N
591	GET	/stay-manager/reviews/my	AUTHENTICATED	product-service	Xem các đánh giá bản thân đã gửi	f	2026-12-13 13:28:35.083681+07	\N
592	POST	/stay-manager/reviews	AUTHENTICATED	product-service	Khách hàng gửi đánh giá phòng/chuyến đi	f	2026-12-13 13:28:35.085391+07	\N
593	GET	/stay-manager/reviews/admin	CMS_FULL,REVIEW_FULL,SYSTEM_CONFIG_FULL	product-service	Quản lý & kiểm duyệt toàn bộ đánh giá sàn	f	2026-12-13 13:28:35.087017+07	\N
594	PUT	/stay-manager/reviews/*/status	CMS_FULL,REVIEW_FULL,SYSTEM_CONFIG_FULL	product-service	Duyệt / ẩn / xử lý đánh giá vi phạm	f	2026-12-13 13:28:35.088465+07	\N
595	PUT	/stay-manager/reviews/*/reply	AUTHENTICATED	product-service	Chủ cơ sở / Admin phản hồi đánh giá khách hàng	f	2026-12-13 13:28:35.090024+07	\N
596	DELETE	/stay-manager/reviews/*	CMS_FULL,REVIEW_FULL,SYSTEM_CONFIG_FULL	product-service	Xóa đánh giá vi phạm	f	2026-12-13 13:28:35.091417+07	\N
597	GET	/stay-manager/cms/banners/public	PUBLIC	product-service	Tải banner & thanh thông báo CMS hiển thị Storefront	t	2026-12-13 13:28:35.093132+07	\N
598	POST	/stay-manager/cms/banners/*/click	PUBLIC	product-service	Ghi nhận lượt click banner CMS trên Storefront	t	2026-12-13 13:28:35.095388+07	\N
716	GET	/stay-manager/public/seasonal-spotlight	PUBLIC	product-service	Gợi ý điểm đến theo mùa thực tế SmartSeason v1.0	t	2026-12-27 10:55:19.772919+07	\N
600	POST	/stay-manager/cms/banners	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Tạo banner CMS mới	f	2026-12-13 13:28:35.09863+07	\N
601	PUT	/stay-manager/cms/banners/*	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Cập nhật banner CMS	f	2026-12-13 13:28:35.100376+07	\N
602	PUT	/stay-manager/cms/banners/*/toggle	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Bật / tắt hiển thị banner CMS	f	2026-12-13 13:28:35.102281+07	\N
603	DELETE	/stay-manager/cms/banners/*	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Xóa banner CMS	f	2026-12-13 13:28:35.103815+07	\N
604	GET	/jobs/system/status	JOB_ENGINE_SUPER_ADMIN	job-service	Xem trạng thái & tài nguyên Job Service (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.105278+07	\N
605	GET	/jobs/system/metrics-history	JOB_ENGINE_SUPER_ADMIN	job-service	Xem chuỗi biểu đồ RAM/CPU realtime (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.106653+07	\N
606	GET	/jobs/system/audit-logs	JOB_ENGINE_SUPER_ADMIN	job-service	Xem nhật ký Audit thay đổi tài nguyên (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.107907+07	\N
607	GET	/jobs/system/history	JOB_ENGINE_SUPER_ADMIN	job-service	Xem toàn bộ lịch sử Auto-Job & Excel Batch (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.109706+07	\N
608	DELETE	/jobs/system/history/cleanup	JOB_ENGINE_SUPER_ADMIN	job-service	Dọn dẹp lịch sử job & audit cũ (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.111402+07	\N
609	POST	/jobs/system/start	JOB_ENGINE_SUPER_ADMIN	job-service	Bật Job Service Engine (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.113048+07	\N
610	POST	/jobs/system/stop	JOB_ENGINE_SUPER_ADMIN	job-service	Tắt Job Service Engine (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.114718+07	\N
611	POST	/jobs/system/toggle	JOB_ENGINE_SUPER_ADMIN	job-service	Bật/Tắt Job Service Engine (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.116443+07	\N
422	GET	/stay-manager/availability/search	PUBLIC	product-service	Tìm kiếm khách sạn & loại phòng trống theo ngày	t	2026-11-24 11:29:28.156437+07	\N
423	GET	/stay-manager/availability/check	PUBLIC	product-service	Kiểm tra số phòng trống theo loại phòng & ngày	t	2026-11-24 11:29:28.156437+07	\N
4	GET	/stay-manager/room-types	ROOM_TYPE_VIEW	product-service	Xem danh sách loại phòng	f	2026-11-22 12:13:03.990102+07	HOST_ROOM_TYPES
3	GET	/stay-manager/rooms	ROOM_VIEW	product-service	Xem danh sách phòng	f	2026-11-22 12:13:03.990102+07	HOST_ROOMS
121	PUT	/stay-manager/rooms/*	ROOM_EDIT	product-service	Cập nhật thông tin phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
122	PUT	/stay-manager/rooms/*/status	ROOM_STATUS_CHANGE	product-service	Đổi trạng thái buồng phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
123	PATCH	/stay-manager/rooms/**	ROOM_STATUS_CHANGE	product-service	Đổi trạng thái buồng phòng (PATCH)	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
124	DELETE	/stay-manager/rooms/*	ROOM_DELETE	product-service	Xóa phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
584	GET	/jobs/scheduled/history	BOOKING_VIEW	job-service	Xem lịch sử chạy các luồng Auto-Job	f	2026-11-24 14:39:21.410766+07	HOST_BOOKINGS
12	GET	/stay-manager/staff	STAFF_VIEW	product-service	Xem danh sách nhân viên	f	2026-11-22 12:13:03.990102+07	\N
612	PUT	/jobs/system/config	JOB_ENGINE_SUPER_ADMIN	job-service	Cấu hình giới hạn RAM/CPU/Thread Job Service (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.118331+07	\N
613	POST	/jobs/system/gc	JOB_ENGINE_SUPER_ADMIN	job-service	Giải phóng bộ nhớ JVM của Job Service (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.119965+07	\N
614	GET	/jobs/system/fleet	JOB_ENGINE_SUPER_ADMIN	job-service	Xem phần cứng & tài nguyên RAM Min/Max toàn bộ 8 microservices (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.121273+07	\N
615	PUT	/jobs/system/fleet/*	JOB_ENGINE_SUPER_ADMIN	job-service	Cập nhật Min/Max RAM cho từng microservice (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.122913+07	\N
100	GET	/stay-manager/properties/*	PUBLIC	product-service	Chi tiết cơ sở lưu trú công khai	t	2026-11-24 10:30:03.055332+07	\N
616	POST	/jobs/system/fleet/*/action	JOB_ENGINE_SUPER_ADMIN	job-service	Start/Stop/Restart từng microservice trực tiếp (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.124426+07	\N
617	POST	/jobs/system/fleet/auto-tune	JOB_ENGINE_SUPER_ADMIN	job-service	Tự tính toán phân bổ RAM Min/Max toàn hệ thống theo phần cứng (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.125968+07	\N
618	POST	/jobs/system/fleet/sync-configs	JOB_ENGINE_SUPER_ADMIN	job-service	Đồng bộ VM Options (-Xms/-Xmx) vào Maven, IntelliJ & Docker (Chỉ SUPER_ADMIN)	f	2026-12-13 13:28:35.127952+07	\N
102	GET	/stay-manager/marketplace-listings/*	PUBLIC	product-service	Chi tiết tin đăng bán công khai	t	2026-11-24 10:30:03.055332+07	\N
619	GET	/users/audit-logs	AUDIT_LOG_FULL,SYSTEM_CONFIG_FULL,USER_FULL	user-service	Xem nhật ký Audit bảo mật toàn sàn	f	2026-12-13 13:28:35.183801+07	\N
620	POST	/users/audit-logs	AUTHENTICATED	user-service	Ghi nhận nhật ký Audit bảo mật	f	2026-12-13 13:28:35.185707+07	\N
639	GET	/stay-manager/properties/*/showcase	PUBLIC	product-service	Trang chi tiết khách sạn & tất cả hạng phòng đang đăng bán	t	2026-12-13 16:45:05.23851+07	\N
654	GET	/stay-manager/bookings/vip-monthly-usage	AUTHENTICATED	product-service	Xem số lượt đã dùng ưu đãi VIP trong tháng hiện tại	f	2026-12-19 14:16:42.246027+07	\N
104	GET	/marketplace-listings/*	PUBLIC	product-service	Chi tiết đăng bán công khai (legacy)	t	2026-11-24 10:30:03.055332+07	\N
106	GET	/stay-manager/amenities/*	PUBLIC	product-service	Chi tiết tiện ích công khai	t	2026-11-24 10:30:03.055332+07	\N
107	GET	/media/images/**	PUBLIC	product-service	Xem ảnh công khai	t	2026-11-24 10:30:03.055332+07	\N
108	GET	/media/thumbnails/**	PUBLIC	product-service	Xem ảnh thumbnail công khai	t	2026-11-24 10:30:03.055332+07	\N
109	GET	/media/stream/**	PUBLIC	product-service	Stream video công khai	t	2026-11-24 10:30:03.055332+07	\N
110	GET	/media/videos/**	PUBLIC	product-service	Xem video công khai	t	2026-11-24 10:30:03.055332+07	\N
111	GET	/stay-manager/portal-bundle	AUTHENTICATED	product-service	Tải bundle khởi tạo Portal (lọc theo quyền thực tế)	f	2026-11-24 10:30:03.055332+07	\N
112	POST	/stay-manager/properties	PROPERTY_CREATE,ROOM_CREATE	product-service	Tạo cơ sở lưu trú mới	f	2026-11-24 10:30:03.055332+07	\N
113	PUT	/stay-manager/properties/*	PROPERTY_EDIT,ROOM_EDIT	product-service	Cập nhật thông tin cơ sở lưu trú	f	2026-11-24 10:30:03.055332+07	\N
17	POST	/stay-manager/room-types	ROOM_TYPE_CREATE	product-service	Tạo loại phòng mới	f	2026-11-22 12:13:03.990102+07	HOST_ROOM_TYPES
116	PUT	/stay-manager/room-types/*	ROOM_TYPE_EDIT	product-service	Cập nhật loại phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOM_TYPES
117	DELETE	/stay-manager/room-types/*	ROOM_TYPE_DELETE	product-service	Xóa loại phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOM_TYPES
119	GET	/stay-manager/rooms/*	ROOM_VIEW	product-service	Xem chi tiết phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
18	POST	/stay-manager/rooms	ROOM_CREATE	product-service	Tạo phòng mới	f	2026-11-22 12:13:03.990102+07	HOST_ROOMS
28	POST	/stay-manager/amenities	AMENITY_MANAGE	product-service	Thêm tiện ích cơ sở	f	2026-11-22 12:13:03.990102+07	HOST_ROOMS
126	POST	/stay-manager/amenities/batch	AMENITY_MANAGE	product-service	Lưu danh sách tiện ích hàng loạt	f	2026-11-24 10:30:03.055332+07	\N
127	DELETE	/stay-manager/amenities/*	AMENITY_MANAGE	product-service	Xóa tiện ích cơ sở	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
10	GET	/stay-manager/customers	CUSTOMER_VIEW	product-service	Xem danh sách khách hàng	f	2026-11-22 12:13:03.990102+07	HOST_CUSTOMERS
129	GET	/stay-manager/customers/*	CUSTOMER_VIEW	product-service	Xem chi tiết khách hàng	f	2026-11-24 10:30:03.055332+07	HOST_CUSTOMERS
23	POST	/stay-manager/customers	CUSTOMER_CREATE	product-service	Thêm hồ sơ khách hàng	f	2026-11-22 12:13:03.990102+07	HOST_CUSTOMERS
131	PUT	/stay-manager/customers/*	CUSTOMER_EDIT	product-service	Cập nhật hồ sơ khách hàng	f	2026-11-24 10:30:03.055332+07	HOST_CUSTOMERS
132	PUT	/stay-manager/customers/*/toggle-police	CUSTOMER_POLICE	product-service	Khai báo tạm trú công an	f	2026-11-24 10:30:03.055332+07	HOST_CUSTOMERS
133	DELETE	/stay-manager/customers/*	CUSTOMER_DELETE	product-service	Xóa hồ sơ khách hàng	f	2026-11-24 10:30:03.055332+07	HOST_CUSTOMERS
290	GET	/stay-manager/bookings/my	AUTHENTICATED	product-service	Khách hàng xem đơn đặt phòng của bản thân	f	2026-11-24 11:16:16.714119+07	\N
452	POST	/stay-manager/bookings/by-room-type	AUTHENTICATED	product-service	Khách hàng đặt phòng theo loại phòng & ngày (tự động gán phòng trống)	f	2026-11-24 11:29:28.156437+07	\N
291	PUT	/stay-manager/bookings/*/cancel-my	AUTHENTICATED	product-service	Khách hàng tự hủy đơn đặt phòng của bản thân	f	2026-11-24 11:16:16.714119+07	\N
5	GET	/stay-manager/bookings	BOOKING_VIEW	product-service	Xem danh sách đơn đặt phòng	f	2026-11-22 12:13:03.990102+07	HOST_BOOKINGS
135	GET	/stay-manager/bookings/*	BOOKING_VIEW	product-service	Xem chi tiết đơn đặt phòng	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
19	POST	/stay-manager/bookings	BOOKING_CREATE	product-service	Tạo đơn đặt phòng	f	2026-11-22 12:13:03.990102+07	HOST_BOOKINGS
137	PUT	/stay-manager/bookings/*	BOOKING_EDIT,BOOKING_CREATE	product-service	Cập nhật đơn đặt phòng	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
138	PUT	/stay-manager/bookings/*/status	BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CREATE,BOOKING_CANCEL	product-service	Đổi trạng thái đơn (check-in/out/hủy)	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
139	PUT	/stay-manager/bookings/*/checkin	BOOKING_CHECKIN	product-service	Check-in nhận phòng	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
140	PATCH	/stay-manager/bookings/**	BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CREATE	product-service	Cập nhật trạng thái đơn (PATCH)	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
141	DELETE	/stay-manager/bookings/*	BOOKING_CANCEL	product-service	Hủy / xóa đơn đặt phòng	f	2026-11-24 10:30:03.055332+07	HOST_BOOKINGS
14	GET	/stay-manager/services	SERVICE_VIEW	product-service	Xem catalog dịch vụ minibar	f	2026-11-22 12:13:03.990102+07	HOST_SERVICES
143	GET	/stay-manager/services/*	SERVICE_VIEW	product-service	Xem chi tiết dịch vụ minibar	f	2026-11-24 10:30:03.055332+07	HOST_SERVICES
21	POST	/stay-manager/services	SERVICE_ITEM_CREATE	product-service	Thêm món vào menu dịch vụ	f	2026-11-22 12:13:03.990102+07	HOST_SERVICES
145	PUT	/stay-manager/services/*	SERVICE_ITEM_EDIT	product-service	Sửa thông tin/giá dịch vụ	f	2026-11-24 10:30:03.055332+07	HOST_SERVICES
146	DELETE	/stay-manager/services/*	SERVICE_ITEM_DELETE	product-service	Xóa món khỏi menu dịch vụ	f	2026-11-24 10:30:03.055332+07	HOST_SERVICES
13	GET	/stay-manager/service-orders	SERVICE_VIEW	product-service	Xem lịch sử gọi món dịch vụ	f	2026-11-22 12:13:03.990102+07	HOST_SERVICES
22	POST	/stay-manager/service-orders	SERVICE_ORDER_CREATE	product-service	Tạo đơn gọi dịch vụ tại phòng	f	2026-11-22 12:13:03.990102+07	HOST_SERVICES
149	POST	/stay-manager/service-orders/batch	SERVICE_ORDER_CREATE	product-service	Tạo hàng loạt đơn gọi dịch vụ	f	2026-11-24 10:30:03.055332+07	HOST_SERVICES
150	PUT	/stay-manager/service-orders/*/status	SERVICE_ORDER_CREATE,SERVICE_ITEM_EDIT	product-service	Cập nhật trạng thái order dịch vụ	f	2026-11-24 10:30:03.055332+07	HOST_SERVICES
161	DELETE	/stay-manager/vouchers/*	PRICING_VOUCHER_DELETE	product-service	Xóa mã giảm giá	f	2026-11-24 10:30:03.055332+07	HOST_PRICING
9	GET	/stay-manager/pricing-rules	PRICING_VIEW	product-service	Xem quy tắc giá linh hoạt	f	2026-11-22 12:13:03.990102+07	HOST_PRICING
163	PUT	/stay-manager/pricing-rules/*	PRICING_RULE_UPDATE	product-service	Cập nhật quy tắc giá linh hoạt	f	2026-11-24 10:30:03.055332+07	HOST_PRICING
7	GET	/stay-manager/transactions	FINANCE_VIEW	product-service	Xem sổ quỹ thu/chi	f	2026-11-22 12:13:03.990102+07	HOST_LEDGER
26	POST	/stay-manager/transactions	FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE	product-service	Tạo phiếu thu / phiếu chi	f	2026-11-22 12:13:03.990102+07	HOST_LEDGER
166	DELETE	/stay-manager/transactions/*	FINANCE_DELETE	product-service	Xóa giao dịch sổ quỹ	f	2026-11-24 10:30:03.055332+07	HOST_LEDGER
11	GET	/stay-manager/leases	LEASE_VIEW	product-service	Xem danh sách hợp đồng thuê	f	2026-11-22 12:13:03.990102+07	HOST_LEASES
24	POST	/stay-manager/leases	LEASE_CREATE	product-service	Tạo hợp đồng thuê mới	f	2026-11-22 12:13:03.990102+07	HOST_LEASES
169	DELETE	/stay-manager/leases/*	LEASE_DELETE	product-service	Xóa hợp đồng thuê	f	2026-11-24 10:30:03.055332+07	HOST_LEASES
15	GET	/stay-manager/maintenance-tickets	HOUSEKEEPING_VIEW	product-service	Xem phiếu bảo trì / buồng phòng	f	2026-11-22 12:13:03.990102+07	HOST_HOUSEKEEPING
25	POST	/stay-manager/maintenance-tickets	MAINTENANCE_CREATE	product-service	Tạo phiếu báo hỏng / bảo trì	f	2026-11-22 12:13:03.990102+07	HOST_HOUSEKEEPING
172	PUT	/stay-manager/maintenance-tickets/*/status	MAINTENANCE_RESOLVE,HOUSEKEEPING_DONE	product-service	Cập nhật trạng thái phiếu bảo trì	f	2026-11-24 10:30:03.055332+07	HOST_HOUSEKEEPING
173	PUT	/stay-manager/maintenance-tickets/*	MAINTENANCE_RESOLVE	product-service	Cập nhật phiếu bảo trì	f	2026-11-24 10:30:03.055332+07	HOST_HOUSEKEEPING
174	PATCH	/stay-manager/maintenance-tickets/**	HOUSEKEEPING_DONE	product-service	Hoàn tất dọn phòng (PATCH)	f	2026-11-24 10:30:03.055332+07	HOST_HOUSEKEEPING
16	GET	/stay-manager/invoices	BOOKING_VIEW,FINANCE_VIEW	product-service	Xem danh sách hóa đơn	f	2026-11-22 12:13:03.990102+07	\N
20	POST	/stay-manager/invoices	BOOKING_CHECKOUT,FINANCE_RECEIPT_CREATE	product-service	Xuất hóa đơn / checkout	f	2026-11-22 12:13:03.990102+07	\N
6	GET	/stay-manager/analytics	ANALYTICS_VIEW	product-service	Xem báo cáo thống kê	f	2026-11-22 12:13:03.990102+07	HOST_DASHBOARD_ANALYTICS
178	GET	/stay-manager/analytics/export	ANALYTICS_EXPORT	product-service	Xuất file báo cáo thống kê	f	2026-11-24 10:30:03.055332+07	HOST_DASHBOARD_ANALYTICS
581	POST	/jobs/scheduled/*/run-now	JOB_ENGINE_SUPER_ADMIN	job-service	Kích hoạt quét ngay luồng Auto-Job (Chỉ SUPER_ADMIN)	f	2026-11-24 14:32:24.123585+07	HOST_BOOKINGS
725	POST	/stay-manager/ical/**	ROOM_EDIT,ROOM_FULL,BOOKING_EDIT,BOOKING_FULL	product-service	Nhập lịch ngoài iCal (.ics) kiểm tra trùng lịch overbooking	f	2027-01-02 15:22:51.638423+07	HOST_ROOMS
181	POST	/media/videos/upload	ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL	product-service	Tải video tour phòng lên server	f	2026-11-24 10:30:03.055332+07	\N
182	POST	/media/upload	ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL	product-service	Tải file media lên server	f	2026-11-24 10:30:03.055332+07	\N
183	POST	/jobs/import/rooms	ROOM_IMPORT_EXCEL	job-service	Nhập danh sách phòng từ file Excel	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
184	POST	/jobs/submit	ROOM_IMPORT_EXCEL	job-service	Gửi batch job bất đồng bộ	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
185	GET	/jobs/template/rooms	ROOM_VIEW,ROOM_IMPORT_EXCEL	job-service	Tải file mẫu Excel nhập phòng	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
726	POST	/finance/host/*/security-otp/request	FINANCE_VIEW,FINANCE_PAYMENT_CREATE,SETTLEMENT_FULL	payment-service	Yêu cầu mã OTP 2FA bảo mật cho Ví Host	f	2027-01-02 15:22:51.63935+07	HOST_FINANCE
187	GET	/jobs/*	ROOM_VIEW,ROOM_IMPORT_EXCEL	job-service	Theo dõi tiến độ batch job	f	2026-11-24 10:30:03.055332+07	HOST_ROOMS
189	GET	/payments/*	AUTHENTICATED	payment-service	Tra cứu trạng thái thanh toán	f	2026-11-24 10:30:03.055332+07	\N
190	GET	/finance/platform-settings	AUTHENTICATED	payment-service	Đọc cấu hình hoa hồng / thuế sàn	f	2026-11-24 10:30:03.055332+07	\N
191	POST	/finance/platform-settings	SYSTEM_CONFIG_FULL,COMMISSION_FULL	payment-service	Cập nhật cấu hình hoa hồng & phí sàn	f	2026-11-24 10:30:03.055332+07	\N
192	GET	/finance/platform-settings/history	SYSTEM_CONFIG_FULL,COMMISSION_FULL,PAYMENT_FULL	payment-service	Lịch sử cấu hình phí sàn	f	2026-11-24 10:30:03.055332+07	\N
193	GET	/finance/admin/**	PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,REPORT_FULL	payment-service	Dashboard & công nợ tài chính toàn sàn	f	2026-11-24 10:30:03.055332+07	\N
194	GET	/finance/host/*/dashboard	FINANCE_VIEW,ANALYTICS_VIEW,PAYMENT_FULL	payment-service	Dashboard tài chính của Host	f	2026-11-24 10:30:03.055332+07	\N
195	GET	/finance/host/*/amount-due	FINANCE_VIEW,PAYMENT_FULL	payment-service	Danh sách công nợ hoa hồng của Host	f	2026-11-24 10:30:03.055332+07	\N
196	POST	/finance/host/pay-commission	FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,SETTLEMENT_FULL	payment-service	Host thanh toán quyết toán hoa hồng	f	2026-11-24 10:30:03.055332+07	\N
197	POST	/finance/calculate-commission	AUTHENTICATED	payment-service	Tính toán hoa hồng & thuế	f	2026-11-24 10:30:03.055332+07	\N
198	GET	/finance/commission-rules	COMMISSION_VIEW,COMMISSION_FULL,FINANCE_VIEW	payment-service	Xem quy tắc hoa hồng	f	2026-11-24 10:30:03.055332+07	\N
199	POST	/finance/commission-rules	COMMISSION_FULL	payment-service	Tạo/sửa quy tắc hoa hồng	f	2026-11-24 10:30:03.055332+07	\N
200	DELETE	/finance/commission-rules/*	COMMISSION_FULL	payment-service	Xóa quy tắc hoa hồng	f	2026-11-24 10:30:03.055332+07	\N
201	GET	/finance/tax-rules	COMMISSION_VIEW,COMMISSION_FULL,FINANCE_VIEW	payment-service	Xem quy tắc thuế	f	2026-11-24 10:30:03.055332+07	\N
202	POST	/finance/tax-rules	COMMISSION_FULL,SYSTEM_CONFIG_FULL	payment-service	Tạo/sửa quy tắc thuế	f	2026-11-24 10:30:03.055332+07	\N
203	DELETE	/finance/tax-rules/*	COMMISSION_FULL,SYSTEM_CONFIG_FULL	payment-service	Xóa quy tắc thuế	f	2026-11-24 10:30:03.055332+07	\N
204	GET	/finance/ledger	FINANCE_VIEW,PAYMENT_FULL,SETTLEMENT_FULL	payment-service	Xem sổ cái tài chính	f	2026-11-24 10:30:03.055332+07	\N
205	GET	/finance/settlements	FINANCE_VIEW,SETTLEMENT_FULL,PAYMENT_FULL	payment-service	Xem danh sách đối soát / payout	f	2026-11-24 10:30:03.055332+07	\N
206	PUT	/finance/settlements/*/approve	SETTLEMENT_FULL	payment-service	Duyệt giải ngân payout	f	2026-11-24 10:30:03.055332+07	\N
207	GET	/finance/reconciliations	PAYMENT_FULL,SETTLEMENT_FULL,REPORT_FULL	payment-service	Xem đối soát thanh toán	f	2026-11-24 10:30:03.055332+07	\N
208	GET	/agent-rbac	AUTHENTICATED	user-service	Đọc ma trận phân quyền của cơ sở	f	2026-11-24 10:30:03.055332+07	\N
209	GET	/agent-rbac/check	AUTHENTICATED	user-service	Kiểm tra quyền action từ DB	f	2026-11-24 10:30:03.055332+07	\N
210	POST	/agent-rbac	STAFF_EDIT,SYSTEM_CONFIG_FULL	user-service	Lưu / cập nhật cấu hình vai trò cơ sở	f	2026-11-24 10:30:03.055332+07	HOST_STAFF_MANAGEMENT
211	DELETE	/agent-rbac/*	STAFF_DELETE,SYSTEM_CONFIG_FULL	user-service	Xóa vai trò tùy chỉnh cơ sở	f	2026-11-24 10:30:03.055332+07	HOST_STAFF_MANAGEMENT
212	POST	/agent-rbac/reset	STAFF_EDIT,SYSTEM_CONFIG_FULL	user-service	Khôi phục ma trận phân quyền mặc định	f	2026-11-24 10:30:03.055332+07	HOST_STAFF_MANAGEMENT
213	GET	/platform-rbac	AUTHENTICATED	user-service	Xem danh sách vai trò cấp sàn	f	2026-11-24 10:30:03.055332+07	\N
214	POST	/platform-rbac	SYSTEM_CONFIG_FULL	user-service	Tạo/sửa vai trò cấp sàn	f	2026-11-24 10:30:03.055332+07	\N
215	DELETE	/platform-rbac/*	SYSTEM_CONFIG_FULL	user-service	Xóa vai trò cấp sàn	f	2026-11-24 10:30:03.055332+07	\N
218	GET	/permissions/endpoints	SYSTEM_CONFIG_FULL,STAFF_VIEW	user-service	Xem bảng cấu hình API endpoint permissions	f	2026-11-24 10:30:03.055332+07	\N
219	POST	/permissions/endpoints	SYSTEM_CONFIG_FULL	user-service	Thêm/cập nhật rule API endpoint permission	f	2026-11-24 10:30:03.055332+07	\N
220	PUT	/permissions/endpoints/*	SYSTEM_CONFIG_FULL	user-service	Cập nhật rule API endpoint permission theo ID	f	2026-11-24 10:30:03.055332+07	\N
221	DELETE	/permissions/endpoints/*	SYSTEM_CONFIG_FULL	user-service	Xóa rule API endpoint permission	f	2026-11-24 10:30:03.055332+07	\N
222	POST	/permissions/sync	SYSTEM_CONFIG_FULL	user-service	Đồng bộ nóng cache RBAC trên Gateway	f	2026-11-24 10:30:03.055332+07	\N
223	GET	/users/public/**	PUBLIC	user-service	Hồ sơ công khai người dùng	t	2026-11-24 10:30:03.055332+07	\N
179	POST	/media/images/upload	ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL,LOCATION_FULL,SYSTEM_CONFIG_FULL	product-service	Tải ảnh lên server	f	2026-11-24 10:30:03.055332+07	\N
180	POST	/media/thumbnails/upload	ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL,LOCATION_FULL,SYSTEM_CONFIG_FULL	product-service	Tải thumbnail lên server	f	2026-11-24 10:30:03.055332+07	\N
717	GET	/stay-manager/destinations	PUBLIC	product-service	Danh sách ảnh & slogan các tỉnh/thành trên toàn quốc	t	2026-12-27 11:47:35.766886+07	\N
229	POST	/users/upgrade-requests	PUBLIC	user-service	Gửi yêu cầu nâng cấp thành Chủ Cơ Sở	t	2026-11-24 10:30:03.055332+07	\N
230	GET	/users/upgrade-requests/my-status	AUTHENTICATED	user-service	Xem trạng thái yêu cầu nâng cấp của bản thân	f	2026-11-24 10:30:03.055332+07	\N
231	GET	/users/upgrade-requests	AGENT_VIEW,AGENT_FULL,USER_VIEW,USER_FULL	user-service	Xem danh sách yêu cầu nâng cấp Host	f	2026-11-24 10:30:03.055332+07	\N
232	PUT	/users/upgrade-requests/*/approve	AGENT_FULL	user-service	Phê duyệt yêu cầu nâng cấp Host	f	2026-11-24 10:30:03.055332+07	\N
233	PUT	/users/upgrade-requests/*/reject	AGENT_FULL	user-service	Từ chối yêu cầu nâng cấp Host	f	2026-11-24 10:30:03.055332+07	\N
234	GET	/users/agents/hierarchy	AGENT_VIEW,AGENT_FULL,STAFF_VIEW	user-service	Xem cấu trúc cây đại lý & nhân viên	f	2026-11-24 10:30:03.055332+07	\N
235	GET	/users/agents/*/staff	STAFF_VIEW,AGENT_VIEW,AGENT_FULL	user-service	Xem danh sách nhân viên của cơ sở	f	2026-11-24 10:30:03.055332+07	\N
236	POST	/users/agents/*/staff	STAFF_CREATE,AGENT_FULL	user-service	Tạo tài khoản nhân viên mới cho cơ sở	f	2026-11-24 10:30:03.055332+07	\N
621	POST	/finance/admin/**	PAYMENT_FULL,SETTLEMENT_FULL	payment-service	Xác nhận thu công nợ tài chính	f	2026-12-13 14:15:11.700595+07	\N
622	GET	/finance/host-balances	PAYMENT_FULL,SETTLEMENT_FULL,REPORT_FULL	payment-service	Xem bảng tổng hợp ví & công nợ các Host	f	2026-12-13 14:15:11.700595+07	\N
623	PUT	/finance/host/*/bank-account	FINANCE_VIEW,FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,SETTLEMENT_FULL	payment-service	Cấu hình tài khoản ngân hàng nhận Payout của Host	f	2026-12-13 14:15:11.700595+07	\N
624	POST	/finance/ledger/manual-entry	PAYMENT_FULL,SETTLEMENT_FULL	payment-service	Ghi bút toán điều chỉnh sổ cái	f	2026-12-13 14:15:11.700595+07	\N
625	POST	/finance/settlements	FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,FINANCE_VIEW,SETTLEMENT_FULL	payment-service	Tạo yêu cầu rút tiền Payout / kỳ quyết toán	f	2026-12-13 14:15:11.700595+07	\N
626	PUT	/finance/settlements/*/reject	SETTLEMENT_FULL	payment-service	Từ chối giải ngân payout	f	2026-12-13 14:15:11.700595+07	\N
627	POST	/finance/reconciliations/run	PAYMENT_FULL,SETTLEMENT_FULL	payment-service	Chạy đối soát sổ cái tự động	f	2026-12-13 14:15:11.700595+07	\N
628	PUT	/finance/reconciliations/*/resolve	PAYMENT_FULL,SETTLEMENT_FULL	payment-service	Đánh dấu xử lý chênh lệch đối soát	f	2026-12-13 14:15:11.700595+07	\N
640	POST	/stay-manager/ai-concierge/chat	PUBLIC	ai-service	SmartStay Ask AI — Chat tìm phòng theo mô tả tự nhiên	t	2026-12-19 09:31:36.333013+07	\N
655	GET	/users/vip/admin/config	USER_VIEW,USER_FULL,PROMOTION_VIEW,PROMOTION_FULL,SYSTEM_CONFIG_FULL	user-service	Xem cấu hình hạng & gói VIP	f	2026-12-19 14:34:08.710585+07	\N
151	POST	/stay-manager/marketplace-listings	ROOM_MARKETPLACE_POST	product-service	Đăng phòng lên sàn SmartStay	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
152	PUT	/stay-manager/marketplace-listings/*	MARKETPLACE_EDIT	product-service	Sửa tin đăng bán trên sàn	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
153	PUT	/stay-manager/marketplace-listings/*/toggle-online	MARKETPLACE_EDIT	product-service	Bật/tắt hiển thị tin đăng sàn	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
154	PUT	/stay-manager/marketplace-listings/*/boost	MARKETPLACE_EDIT	product-service	Đẩy top tin đăng sàn	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
155	DELETE	/stay-manager/marketplace-listings/*	MARKETPLACE_DELETE	product-service	Gỡ/xóa tin đăng trên sàn	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
29	POST	/marketplace-listings	ROOM_MARKETPLACE_POST	product-service	Đăng phòng lên sàn (legacy)	f	2026-11-22 12:13:03.990102+07	HOST_MARKETPLACE
157	PUT	/marketplace-listings/*	MARKETPLACE_EDIT	product-service	Sửa tin đăng sàn (legacy)	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
158	DELETE	/marketplace-listings/*	MARKETPLACE_DELETE	product-service	Xóa tin đăng sàn (legacy)	f	2026-11-24 10:30:03.055332+07	HOST_MARKETPLACE
8	GET	/stay-manager/vouchers	PRICING_VIEW	product-service	Xem danh sách mã giảm giá	f	2026-11-22 12:13:03.990102+07	HOST_PRICING
27	POST	/stay-manager/vouchers	PRICING_VOUCHER_CREATE	product-service	Tạo mã giảm giá mới	f	2026-11-22 12:13:03.990102+07	HOST_PRICING
629	PUT	/stay-manager/vouchers/*	PROMO_FULL,PRICING_VOUCHER_CREATE,PRICING_EDIT,SYSTEM_CONFIG_FULL	product-service	Cập nhật chiến dịch khuyến mãi & phạm vi địa lý	f	2026-12-13 14:36:46.214899+07	\N
641	GET	/stay-manager/ai-concierge/status	PUBLIC	ai-service	SmartStay Ask AI — Trạng thái AI Engine công khai	t	2026-12-19 10:07:59.091073+07	\N
642	GET	/stay-manager/ai-concierge/admin/config	SYSTEM_CONFIG_FULL	ai-service	Admin xem cấu hình AI Engine (Ollama / Gemini)	f	2026-12-19 10:07:59.091073+07	\N
643	PUT	/stay-manager/ai-concierge/admin/config	SYSTEM_CONFIG_FULL	ai-service	Admin chuyển đổi & cấu hình AI Engine (Ollama / Gemini)	f	2026-12-19 10:07:59.091073+07	\N
644	POST	/stay-manager/ai-concierge/admin/test	SYSTEM_CONFIG_FULL	ai-service	Admin kiểm tra kết nối AI Engine (Ollama / Gemini)	f	2026-12-19 10:07:59.091073+07	\N
645	POST	/stay-manager/ai-concierge/admin/ollama/start	SYSTEM_CONFIG_FULL	ai-service	Admin bật Ollama Local Server	f	2026-12-19 10:07:59.091073+07	\N
646	POST	/stay-manager/ai-concierge/admin/ollama/stop	SYSTEM_CONFIG_FULL	ai-service	Admin tắt Ollama Local Server giải phóng RAM	f	2026-12-19 10:07:59.091073+07	\N
656	PUT	/users/vip/admin/config	USER_FULL,PROMOTION_FULL,SYSTEM_CONFIG_FULL	user-service	Admin chỉnh sửa cấu hình hạng & gói VIP	f	2026-12-19 14:34:08.742237+07	\N
657	POST	/users/vip/admin/config/reset	USER_FULL,PROMOTION_FULL,SYSTEM_CONFIG_FULL	user-service	Khôi phục cấu hình hạng & gói VIP mặc định	f	2026-12-19 14:34:08.744191+07	\N
666	GET	/support/health	PUBLIC	support-service	Trạng thái dịch vụ CSKH thông minh	t	2026-12-25 13:55:59.664517+07	\N
667	GET	/support/stream	PUBLIC	support-service	Luồng cập nhật CSKH thời gian thực SSE	t	2026-12-25 13:55:59.698687+07	\N
668	POST	/support/tickets	AUTHENTICATED	support-service	Khách hàng / Đối tác tạo phiếu CSKH mới	f	2026-12-25 13:55:59.700791+07	\N
669	GET	/support/tickets/my	AUTHENTICATED	support-service	Xem danh sách phiếu CSKH của tôi	f	2026-12-25 13:55:59.702775+07	\N
670	GET	/support/tickets	AUTHENTICATED	support-service	Admin CSKH xem toàn bộ hàng đợi hỗ trợ	f	2026-12-25 13:55:59.705925+07	\N
671	GET	/support/tickets/*	AUTHENTICATED	support-service	Xem chi tiết hội thoại phiếu CSKH	f	2026-12-25 13:55:59.708443+07	\N
672	POST	/support/tickets/*/messages	AUTHENTICATED	support-service	Gửi tin nhắn trao đổi CSKH	f	2026-12-25 13:55:59.712387+07	\N
673	POST	/support/tickets/*/rate	AUTHENTICATED	support-service	Khách hàng đánh giá mức độ hài lòng CSAT (1-5 sao)	f	2026-12-25 13:55:59.715129+07	\N
674	PUT	/support/tickets/*/assign	AUTHENTICATED	support-service	Admin nhận xử lý / phân công phiếu CSKH	f	2026-12-25 13:55:59.716929+07	\N
675	PUT	/support/tickets/*/status	AUTHENTICATED	support-service	Admin cập nhật trạng thái / mức ưu tiên phiếu CSKH	f	2026-12-25 13:55:59.719152+07	\N
676	POST	/support/tickets/*/ai-suggest	AUTHENTICATED	support-service	Admin dùng trợ lý gợi ý phản hồi CSKH thông minh	f	2026-12-25 13:55:59.722093+07	\N
677	DELETE	/support/tickets/*	AUTHENTICATED	support-service	Admin ẩn / lưu trữ phiếu CSKH (soft-delete)	f	2026-12-25 13:55:59.723755+07	\N
678	GET	/support/analytics	AUTHENTICATED	support-service	Admin xem thống kê SLA & CSAT chăm sóc khách hàng	f	2026-12-25 13:55:59.725669+07	\N
679	GET	/support/macros	AUTHENTICATED	support-service	Danh sách mẫu phản hồi nhanh CSKH	f	2026-12-25 13:55:59.729761+07	\N
680	POST	/support/macros	AUTHENTICATED	support-service	Admin tạo mẫu phản hồi nhanh CSKH	f	2026-12-25 13:55:59.731729+07	\N
681	DELETE	/support/macros/*	AUTHENTICATED	support-service	Admin ẩn mẫu phản hồi nhanh CSKH	f	2026-12-25 13:55:59.733756+07	\N
599	GET	/stay-manager/cms/banners	CMS_VIEW,CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Quản lý danh sách banner CMS toàn sàn	f	2026-12-13 13:28:35.097036+07	\N
686	POST	/stay-manager/cms/banners/impressions	PUBLIC	product-service	Ghi nhận lượt hiển thị banner CMS trên Storefront	t	2026-12-26 13:56:42.431765+07	\N
687	GET	/stay-manager/cms/banners/media/*	PUBLIC	product-service	Tải ảnh banner CMS đã upload	t	2026-12-26 13:56:42.431765+07	\N
688	POST	/stay-manager/cms/banners/upload	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Upload ảnh banner CMS	f	2026-12-26 13:56:42.431765+07	\N
689	POST	/stay-manager/cms/banners/*/duplicate	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Nhân bản banner CMS	f	2026-12-26 13:56:42.431765+07	\N
713	GET	/media/avatars/**	PUBLIC	product-service	Xem ảnh đại diện (Avatar) công khai	t	2026-12-27 09:52:02.341181+07	\N
714	POST	/media/avatars/upload	AUTHENTICATED	product-service	Tải ảnh đại diện (Avatar) tài khoản	f	2026-12-27 09:52:02.341181+07	\N
718	POST	/stay-manager/destinations	LOCATION_FULL,CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Admin thêm địa danh tỉnh/thành mới	f	2026-12-27 11:47:35.766886+07	\N
719	PUT	/stay-manager/destinations/*	LOCATION_FULL,CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Admin cập nhật ảnh đại diện & slogan tỉnh/thành	f	2026-12-27 11:47:35.766886+07	\N
720	DELETE	/stay-manager/destinations/*	LOCATION_FULL,CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Admin xóa cấu hình địa danh	f	2026-12-27 11:47:35.766886+07	\N
216	GET	/permissions/endpoint-map	SYSTEM_CONFIG_FULL	user-service	Tải endpoint-map (nội bộ/gateway)	f	2026-11-24 10:30:03.055332+07	\N
217	GET	/permissions/rbac-snapshot	SYSTEM_CONFIG_FULL	user-service	Tải snapshot RBAC toàn hệ thống	f	2026-11-24 10:30:03.055332+07	\N
630	GET	/users/vip/tiers	PUBLIC	user-service	Danh sách hạng thành viên & đặc quyền VIP	t	2026-12-13 15:17:17.932624+07	\N
631	GET	/users/vip/me	AUTHENTICATED	user-service	Xem hồ sơ VIP & điểm thưởng cá nhân	f	2026-12-13 15:17:17.932624+07	\N
632	POST	/users/vip/sync-bookings	AUTHENTICATED	user-service	Đồng bộ điểm VIP từ lịch sử đặt phòng	f	2026-12-13 15:17:17.932624+07	\N
633	POST	/users/vip/upgrade-pass	AUTHENTICATED	user-service	Kích hoạt gói VIP Fast-Track Pass	f	2026-12-13 15:17:17.932624+07	\N
634	POST	/users/vip/redeem-points	AUTHENTICATED	user-service	Đổi điểm thưởng VIP lấy voucher	f	2026-12-13 15:17:17.932624+07	\N
635	GET	/users/vip/admin/overview	USER_VIEW,USER_FULL,SYSTEM_CONFIG_FULL	user-service	Thống kê hội viên VIP toàn sàn	f	2026-12-13 15:17:17.932624+07	\N
636	PUT	/users/vip/admin/*	USER_FULL,SYSTEM_CONFIG_FULL	user-service	Admin cấp/điều chỉnh hạng VIP & điểm thưởng	f	2026-12-13 15:17:17.932624+07	\N
637	POST	/stay-manager/vouchers/vip-redeem	AUTHENTICATED	product-service	Phát hành voucher VIP cá nhân khi đổi điểm thưởng	f	2026-12-13 15:17:17.932624+07	\N
647	POST	/stay-manager/ai-concierge/admin/gemini/sync-models	SYSTEM_CONFIG_FULL	ai-service	Admin đồng bộ danh sách model trực tiếp từ Google Gemini API	f	2026-12-19 11:49:44.140502+07	\N
658	GET	/stay-manager/housekeeping	HOUSEKEEPING_VIEW	product-service	Xem danh sách nhiệm vụ dọn phòng	f	2026-12-21 14:25:19.945861+07	HOST_HOUSEKEEPING
659	POST	/stay-manager/housekeeping	HOUSEKEEPING_DONE,MAINTENANCE_CREATE	product-service	Tạo lệnh dọn phòng mới	f	2026-12-21 14:25:19.975869+07	HOST_HOUSEKEEPING
660	PUT	/stay-manager/housekeeping/*/status	HOUSEKEEPING_DONE	product-service	Cập nhật trạng thái dọn phòng	f	2026-12-21 14:25:19.978149+07	HOST_HOUSEKEEPING
661	PUT	/stay-manager/housekeeping/*	HOUSEKEEPING_DONE	product-service	Cập nhật chi tiết nhiệm vụ buồng phòng	f	2026-12-21 14:25:19.980453+07	HOST_HOUSEKEEPING
662	DELETE	/stay-manager/housekeeping/*	HOUSEKEEPING_DONE	product-service	Xóa nhiệm vụ dọn phòng	f	2026-12-21 14:25:19.982229+07	HOST_HOUSEKEEPING
663	DELETE	/stay-manager/maintenance-tickets/*	MAINTENANCE_RESOLVE,HOUSEKEEPING_DONE	product-service	Xóa phiếu bảo trì	f	2026-12-21 14:25:19.988227+07	HOST_HOUSEKEEPING
682	POST	/support/tickets/*/refund-decision	AUTHENTICATED	support-service	Admin CSKH xác minh khiếu nại & phê duyệt hoàn tiền trực tuyến	f	2026-12-26 11:19:57.126419+07	\N
683	POST	/support/attachments	AUTHENTICATED	support-service	Tải ảnh minh chứng khiếu nại / biên lai thanh toán online	f	2026-12-26 11:19:57.163639+07	\N
684	GET	/support/attachments/*	PUBLIC	support-service	Xem ảnh minh chứng đính kèm trong hội thoại CSKH	t	2026-12-26 11:19:57.165622+07	\N
690	PUT	/stay-manager/cms/banners/*/order	CMS_FULL,SYSTEM_CONFIG_FULL	product-service	Đổi thứ tự hiển thị banner CMS	f	2026-12-26 13:56:42.431765+07	\N
715	GET	/stay-manager/public/tax-policy	PUBLIC	product-service	Đọc thuế suất VAT cố định do Quản trị sàn cấu hình	t	2026-12-27 09:59:22.884464+07	\N
721	POST	/stay-manager/public/traffic/track	CREATE	product-service	Public page visit analytics tracker	t	2026-12-30 17:16:43.364277+07	PUBLIC
723	PUT	/auth/google/config	SYSTEM_CONFIG_FULL	user-service	Cập nhật Google OAuth Client ID (Chỉ Admin)	f	2027-01-02 13:50:40.648625+07	SETTINGS
188	POST	/payments	AUTHENTICATED	payment-service	Khởi tạo giao dịch thanh toán	f	2026-11-24 10:30:03.055332+07	\N
237	GET	/users/search	USER_VIEW,USER_FULL,STAFF_VIEW	user-service	Tìm kiếm tài khoản người dùng	f	2026-11-24 10:30:03.055332+07	\N
238	GET	/users	USER_VIEW,USER_FULL	user-service	Xem toàn bộ danh sách tài khoản	f	2026-11-24 10:30:03.055332+07	\N
239	GET	/users/username/*	AUTHENTICATED	user-service	Xem thông tin user theo username	f	2026-11-24 10:30:03.055332+07	\N
398	POST	/users/change-password	AUTHENTICATED	user-service	Người dùng tự đổi mật khẩu tài khoản	f	2026-11-24 11:16:16.714119+07	\N
240	GET	/users/*	AUTHENTICATED	user-service	Xem thông tin user theo ID	f	2026-11-24 10:30:03.055332+07	\N
241	PUT	/users/*	AUTHENTICATED	user-service	Cập nhật thông tin tài khoản	f	2026-11-24 10:30:03.055332+07	\N
242	PUT	/users/*/activate	USER_FULL,STAFF_EDIT	user-service	Kích hoạt tài khoản	f	2026-11-24 10:30:03.055332+07	\N
243	PUT	/users/*/deactivate	USER_FULL,STAFF_DELETE	user-service	Khóa tài khoản	f	2026-11-24 10:30:03.055332+07	\N
244	PUT	/users/*/permissions	USER_FULL,STAFF_EDIT	user-service	Cập nhật quyền riêng tài khoản	f	2026-11-24 10:30:03.055332+07	\N
245	DELETE	/users/*	USER_FULL,STAFF_DELETE	user-service	Xóa tài khoản	f	2026-11-24 10:30:03.055332+07	\N
246	GET	/notifications/stream/*	PUBLIC	notification-service	SSE stream thông báo thời gian thực (EventSource)	t	2026-11-24 10:30:03.055332+07	\N
247	GET	/notifications/**	AUTHENTICATED	notification-service	Xem danh sách & đếm thông báo chưa đọc	f	2026-11-24 10:30:03.055332+07	\N
248	PUT	/notifications/**	AUTHENTICATED	notification-service	Đánh dấu đã đọc thông báo	f	2026-11-24 10:30:03.055332+07	\N
249	POST	/notifications	AUTHENTICATED	notification-service	Gửi thông báo	f	2026-11-24 10:30:03.055332+07	\N
250	DELETE	/notifications/*	AUTHENTICATED	notification-service	Xóa thông báo	f	2026-11-24 10:30:03.055332+07	\N
251	GET	/finder/**	SYSTEM_CONFIG_FULL,AUDIT_LOG_FULL	finder-service	Xem file log & cấu hình hệ thống (Finder)	f	2026-11-24 10:30:03.055332+07	\N
252	POST	/finder/**	SYSTEM_CONFIG_FULL	finder-service	Tạo thư mục / ghi log hệ thống (Finder)	f	2026-11-24 10:30:03.055332+07	\N
253	PUT	/finder/**	SYSTEM_CONFIG_FULL	finder-service	Đổi tên file/thư mục (Finder)	f	2026-11-24 10:30:03.055332+07	\N
254	DELETE	/finder/**	SYSTEM_CONFIG_FULL	finder-service	Xóa file/thư mục (Finder)	f	2026-11-24 10:30:03.055332+07	\N
638	GET	/stay-manager/home-feed	PUBLIC	product-service	SmartRank v2.0 Curated Homepage Feed	t	2026-12-13 16:01:49.458213+07	\N
648	POST	/users/vip/pass-orders	AUTHENTICATED	user-service	Tạo đơn mua gói VIP Pass (chờ thanh toán)	f	2026-12-19 13:02:20.768778+07	\N
649	POST	/users/vip/pass-orders/*/confirm-payment	AUTHENTICATED	user-service	Xác nhận đã chuyển khoản đơn mua gói VIP	f	2026-12-19 13:02:20.934886+07	\N
650	POST	/users/vip/pass-orders/*/cancel	AUTHENTICATED	user-service	Hủy đơn mua gói VIP đang chờ	f	2026-12-19 13:02:20.9528+07	\N
651	GET	/users/vip/admin/pass-orders	USER_VIEW,USER_FULL,SYSTEM_CONFIG_FULL	user-service	Xem danh sách đơn mua gói VIP Pass	f	2026-12-19 13:02:20.972675+07	\N
652	POST	/users/vip/admin/pass-orders/*/approve	USER_FULL,SYSTEM_CONFIG_FULL	user-service	Admin phê duyệt đơn mua gói VIP Pass	f	2026-12-19 13:02:20.979605+07	\N
653	POST	/users/vip/admin/pass-orders/*/reject	USER_FULL,SYSTEM_CONFIG_FULL	user-service	Admin từ chối đơn mua gói VIP Pass	f	2026-12-19 13:02:20.9899+07	\N
664	PUT	/stay-manager/leases/*	LEASE_CREATE,LEASE_DELETE	product-service	Cập nhật hợp đồng thuê	f	2026-12-21 15:11:26.886126+07	HOST_LEASES
665	PUT	/stay-manager/leases/*/status	LEASE_CREATE,LEASE_DELETE	product-service	Thanh lý / đổi trạng thái hợp đồng thuê	f	2026-12-21 15:11:26.911544+07	HOST_LEASES
685	POST	/support/tickets/*/typing	AUTHENTICATED	support-service	Phát tín hiệu đang nhập tin nhắn CSKH thời gian thực	f	2026-12-26 11:36:53.928106+07	\N
691	GET	/blog/health	PUBLIC	blog-service	Blog health	t	2026-12-26 16:24:29.432198+07	\N
692	GET	/blog/public/posts	PUBLIC	blog-service	Public blog posts	t	2026-12-26 16:24:29.432198+07	\N
693	GET	/blog/public/posts/*	PUBLIC	blog-service	Public blog post detail	t	2026-12-26 16:24:29.432198+07	\N
694	GET	/blog/config	PUBLIC	blog-service	Blog pricing & category config	t	2026-12-26 16:24:29.432198+07	\N
695	GET	/blog/media/*	PUBLIC	blog-service	Serve uploaded blog image	t	2026-12-26 16:24:29.432198+07	\N
696	POST	/blog/media/upload	AUTHENTICATED	blog-service	Upload blog image	f	2026-12-26 16:24:29.432198+07	\N
697	GET	/blog/admin/posts	BLOG_VIEW,BLOG_FULL,CMS_VIEW,CMS_FULL	blog-service	Admin list blog posts	f	2026-12-26 16:24:29.432198+07	\N
698	GET	/blog/admin/analytics	BLOG_VIEW,BLOG_FULL,CMS_VIEW,CMS_FULL	blog-service	Admin blog analytics	f	2026-12-26 16:24:29.432198+07	\N
699	PUT	/blog/admin/config	BLOG_FULL,CMS_FULL	blog-service	Admin update blog pricing config	f	2026-12-26 16:24:29.432198+07	\N
700	POST	/blog/admin/posts	BLOG_FULL,CMS_FULL	blog-service	Admin create blog post	f	2026-12-26 16:24:29.432198+07	\N
701	PUT	/blog/admin/posts/*	BLOG_FULL,CMS_FULL	blog-service	Admin update blog post	f	2026-12-26 16:24:29.432198+07	\N
702	PUT	/blog/admin/posts/*/approve	BLOG_FULL,CMS_FULL	blog-service	Admin approve agent post	f	2026-12-26 16:24:29.432198+07	\N
703	PUT	/blog/admin/posts/*/reject	BLOG_FULL,CMS_FULL	blog-service	Admin reject agent post	f	2026-12-26 16:24:29.432198+07	\N
704	PUT	/blog/admin/posts/*/toggle-featured	BLOG_FULL,CMS_FULL	blog-service	Admin toggle featured post	f	2026-12-26 16:24:29.432198+07	\N
705	PUT	/blog/admin/posts/*/toggle-visibility	BLOG_FULL,CMS_FULL	blog-service	Admin toggle post visibility	f	2026-12-26 16:24:29.432198+07	\N
706	DELETE	/blog/admin/posts/*	BLOG_FULL,CMS_FULL	blog-service	Admin soft-delete blog post	f	2026-12-26 16:24:29.432198+07	\N
707	GET	/blog/agent/posts/my	AUTHENTICATED	blog-service	Agent list own blog posts	f	2026-12-26 16:24:29.432198+07	\N
708	POST	/blog/agent/posts	AUTHENTICATED	blog-service	Agent create blog draft	f	2026-12-26 16:24:29.432198+07	\N
709	PUT	/blog/agent/posts/*	AUTHENTICATED	blog-service	Agent update own blog draft	f	2026-12-26 16:24:29.432198+07	\N
710	POST	/blog/agent/posts/*/initiate-payment	AUTHENTICATED	blog-service	Agent initiate VietQR payment	f	2026-12-26 16:24:29.432198+07	\N
711	POST	/blog/agent/posts/*/submit-review	AUTHENTICATED	blog-service	Agent confirm payment and submit review	f	2026-12-26 16:24:29.432198+07	\N
712	DELETE	/blog/agent/posts/*	AUTHENTICATED	blog-service	Agent soft-delete own post	f	2026-12-26 16:24:29.432198+07	\N
722	PUT	/finance/settlements/*/senior-approve	SETTLEMENT_FULL	payment-service	Senior CFO / Super Admin final payout approval gate	f	2026-12-30 17:39:26.661544+07	FINANCE
724	GET	/stay-manager/ical/**	PUBLIC	product-service	Xuất lịch phòng chuẩn RFC 5545 iCal (.ics) đồng bộ Booking.com/Airbnb	t	2027-01-02 15:22:51.632665+07	\N
\.


--
-- Data for Name: platform_audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.platform_audit_logs (id, action_type, actor_role, actor_username, created_at, details, ip_address, severity, target_resource) FROM stdin;
1	RBAC_UPDATE	SUPER_ADMIN	admin	2026-12-13 11:28:33.203463	Khởi tạo ma trận phân quyền RBAC đồng bộ thời gian thực trên API Gateway.	127.0.0.1	INFO	api_endpoint_permissions
2	SECURITY_ALERT	SYSTEM	system	2026-12-13 12:58:33.203489	Hệ thống ghi nhận Audit Log bảo mật PostgreSQL đã kích hoạt thành công.	127.0.0.1	INFO	platform_security
3	LOGIN_FAILED	UNKNOWN	admin	2026-12-13 13:34:03.450716	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
4	LOGIN_FAILED	UNKNOWN	admin	2026-12-13 13:34:06.054896	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
5	LOGIN	SUPER_ADMIN	admin	2026-12-13 13:34:47.568172	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
6	LOGIN	SUPER_ADMIN	admin	2026-12-13 13:35:50.993899	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
7	LOGIN_FAILED	UNKNOWN	admin	2026-12-13 14:15:34.371733	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
8	LOGIN_FAILED	UNKNOWN	admin	2026-12-13 14:15:34.481044	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
9	GOOGLE_REGISTER	USER	google.demo.user	2026-12-13 15:36:11.861789	Tạo mới & lưu tài khoản Google (google.demo.user@gmail.com) vào DB thành công.	127.0.0.1	INFO	auth/google
10	GOOGLE_LOGIN	USER	google.demo.user	2026-12-13 15:36:11.947445	Đăng nhập bằng Email Google (google.demo.user@gmail.com) thành công.	127.0.0.1	INFO	auth/google
11	GOOGLE_REGISTER	USER	nguyenvietnhat557	2026-12-13 15:55:11.161128	Tạo mới & lưu tài khoản Google (nguyenvietnhat557@gmail.com) vào DB thành công.	127.0.0.1	INFO	auth/google
12	LOGIN	SUPER_ADMIN	admin	2026-12-13 15:57:19.284105	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
13	LOGIN	AGENT_ADMIN	nhuan465	2026-12-13 16:07:29.44176	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
14	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-13 16:12:44.033125	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
15	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-13 16:14:34.163868	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
16	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-13 16:14:50.660718	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
17	LOGIN_FAILED	UNKNOWN	admin	2026-12-13 16:16:37.587008	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
18	LOGIN	SUPER_ADMIN	admin	2026-12-13 16:16:37.747255	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
19	LOGIN	AGENT_ADMIN	nhuan465	2026-12-13 16:17:21.344431	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
20	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:09:32.088507	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
21	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:09:32.232126	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
22	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:09:32.358533	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
23	LOGIN	SUPER_ADMIN	admin	2026-12-19 10:09:32.504379	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
24	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:17:45.672501	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
25	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:17:45.802818	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
26	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:18:06.227773	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
27	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:18:06.354987	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
28	LOGIN_FAILED	UNKNOWN	admin	2026-12-19 10:18:06.482016	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
29	LOGIN	SUPER_ADMIN	admin	2026-12-19 10:18:30.906898	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
30	LOGIN	SUPER_ADMIN	admin	2026-12-19 11:42:39.505765	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
31	LOGIN	SUPER_ADMIN	admin	2026-12-19 11:44:29.477953	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
32	LOGIN	SUPER_ADMIN	admin	2026-12-19 11:47:35.975183	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
33	LOGIN	SUPER_ADMIN	admin	2026-12-19 11:48:17.115245	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
34	LOGIN	SUPER_ADMIN	admin	2026-12-19 11:50:35.146117	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
35	LOGIN	SUPER_ADMIN	admin	2026-12-19 11:52:07.624735	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
36	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-19 12:00:45.424747	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
37	LOGIN	SUPER_ADMIN	admin	2026-12-19 12:10:57.255554	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
38	LOGIN	SUPER_ADMIN	admin	2026-12-19 12:21:01.09318	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
39	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-19 12:27:27.411008	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
40	LOGIN	SUPER_ADMIN	admin	2026-12-19 14:43:41.519085	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
41	LOGIN	AGENT_ADMIN	nhuan465	2026-12-19 15:25:51.952266	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
42	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-19 15:28:33.919479	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
43	LOGIN	SUPER_ADMIN	admin	2026-12-19 15:29:48.401832	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
44	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-19 15:30:18.626865	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
45	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-19 15:42:06.052098	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
46	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-19 15:57:26.440248	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
47	LOGIN	SUPER_ADMIN	admin	2026-12-19 15:58:06.163777	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
48	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-19 16:22:25.582462	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
49	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-19 16:22:44.427319	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
50	LOGIN_FAILED	UNKNOWN	agent02	2026-12-21 12:29:26.717981	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
51	LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 12:29:32.04688	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
52	LOGIN	SUPER_ADMIN	admin	2026-12-21 14:03:57.846478	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
53	LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 14:07:32.158717	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
54	LOGIN	SUPER_ADMIN	admin	2026-12-21 14:09:56.286231	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
55	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 14:26:49.286805	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
56	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 14:26:49.432418	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
57	LOGIN_FAILED	UNKNOWN	agent	2026-12-21 14:26:49.572156	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
58	LOGIN_FAILED	UNKNOWN	host	2026-12-21 14:26:49.706184	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
59	LOGIN	SUPER_ADMIN	admin	2026-12-21 14:27:23.321605	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
60	LOGIN	SUPER_ADMIN	admin	2026-12-21 14:39:10.194762	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
61	LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 14:50:23.36227	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
62	LOGIN	SUPER_ADMIN	admin	2026-12-21 15:12:36.924179	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
63	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:08:12.50089	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
64	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 16:18:31.070794	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
65	LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 16:19:32.750922	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
66	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 16:20:54.223672	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
67	LOGIN	AGENT_ADMIN	nhuan465	2026-12-21 16:21:10.060448	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
68	LOGIN	AGENT_ADMIN	host_an6564	2026-12-21 16:21:38.416439	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
69	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:21:41.443933	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
70	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:22:41.005787	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
71	LOGIN	AGENT_ADMIN	host_an6564	2026-12-21 16:23:44.579399	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
72	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:25:21.83056	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
73	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:25:41.790718	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
74	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:26:08.786876	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
75	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:26:52.869679	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
76	LOGIN	AGENT_ADMIN	host_an6564	2026-12-21 16:29:11.013679	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
77	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:42:34.358512	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
78	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 16:59:04.558445	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
79	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 16:59:04.678782	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
80	LOGIN	SUPER_ADMIN	admin	2026-12-21 16:59:04.834655	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
81	LOGIN	BOOKING_STAFF	test_staff_847144	2026-12-21 16:59:05.13256	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
82	LOGIN_FAILED	UNKNOWN	test_staff_847144	2026-12-21 16:59:05.176279	Đăng nhập thất bại: Tài khoản đã bị khóa, vui lòng liên hệ chủ sở hữu: k@gmail.com	127.0.0.1	WARNING	auth/login
83	LOGIN	BOOKING_STAFF	test_staff_847144	2026-12-21 16:59:05.296287	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
84	LOGIN_FAILED	UNKNOWN	test_staff_847144	2026-12-21 16:59:05.325405	Đăng nhập thất bại: Tài khoản của bạn đã bị xóa vĩnh viễn.	127.0.0.1	WARNING	auth/login
85	REGISTER	USER	test_user_847144	2026-12-21 16:59:05.448885	Đăng ký tài khoản mới thành công (test_user_847144@smartstay.test).	127.0.0.1	INFO	auth/register
86	LOGIN_FAILED	UNKNOWN	test_user_847144	2026-12-21 16:59:05.467113	Đăng nhập thất bại: Tài khoản của bạn đã bị khóa, vui lòng liên hệ tới Admin.	127.0.0.1	WARNING	auth/login
87	LOGIN_FAILED	UNKNOWN	test_user_847144	2026-12-21 16:59:05.484239	Đăng nhập thất bại: Tài khoản của bạn đã bị xóa vĩnh viễn.	127.0.0.1	WARNING	auth/login
88	REGISTER	USER	test_host_847144	2026-12-21 16:59:05.596111	Đăng ký tài khoản mới thành công (test_host_847144@smartstay.test).	127.0.0.1	INFO	auth/register
89	LOGIN_FAILED	UNKNOWN	test_host_847144	2026-12-21 16:59:05.614207	Đăng nhập thất bại: Tài khoản của bạn đã bị khóa, bạn vui lòng liên hệ tới Admin.	127.0.0.1	WARNING	auth/login
90	LOGIN_FAILED	UNKNOWN	test_host_847144	2026-12-21 16:59:05.633994	Đăng nhập thất bại: Tài khoản của bạn đã bị xóa vĩnh viễn.	127.0.0.1	WARNING	auth/login
91	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 17:15:43.302608	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
92	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 17:15:43.42594	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
93	LOGIN	SUPER_ADMIN	admin	2026-12-21 17:15:43.558418	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
94	LOGIN	BOOKING_STAFF	test_child_848143	2026-12-21 17:15:43.892118	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
95	LOGIN_FAILED	UNKNOWN	test_child_848143	2026-12-21 17:15:46.350402	Đăng nhập thất bại: Tài khoản đã bị khóa do tài khoản chủ sở hữu đang bị khóa, vui lòng liên hệ chủ sở hữu: quan.oceania@smartstay.vn	127.0.0.1	WARNING	auth/login
96	LOGIN	BOOKING_STAFF	test_child_848143	2026-12-21 17:15:49.074614	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
97	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 17:40:55.350854	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
98	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 17:40:55.453088	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
99	LOGIN	SUPER_ADMIN	admin	2026-12-21 17:40:55.558417	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
100	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 17:41:23.817946	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
101	LOGIN_FAILED	UNKNOWN	admin	2026-12-21 17:41:23.918893	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
102	LOGIN	SUPER_ADMIN	admin	2026-12-21 17:41:24.019991	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
103	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:01:41.139719	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
104	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:01:41.257862	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
105	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:01:41.367621	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
106	LOGIN	SUPER_ADMIN	admin	2026-12-25 14:01:41.555085	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
107	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:02:08.237926	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
108	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:02:08.345473	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
109	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:02:08.454111	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
110	LOGIN	SUPER_ADMIN	admin	2026-12-25 14:02:08.565481	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
111	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:02:32.337722	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
112	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:02:32.44213	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
113	LOGIN_FAILED	UNKNOWN	admin	2026-12-25 14:02:32.543776	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
114	LOGIN	SUPER_ADMIN	admin	2026-12-25 14:02:32.651249	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
115	REGISTER	USER	cskh_test_1798182152	2026-12-25 14:02:32.77498	Đăng ký tài khoản mới thành công (cskh_test_1798182152@test.local).	127.0.0.1	INFO	auth/register
116	LOGIN	USER	cskh_test_1798182152	2026-12-25 14:02:32.889553	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
117	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:20:25.869694	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
118	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:20:26.014977	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
119	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:20:26.146358	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
120	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:20:42.982841	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
121	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:20:43.128771	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
122	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:20:43.269451	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
123	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:21:10.116604	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
124	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:21:10.246801	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
125	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 11:21:10.377494	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
126	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:21:10.574799	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
127	REGISTER	USER	dispute_test_1798258871	2026-12-26 11:21:11.81718	Đăng ký tài khoản mới thành công (dispute_test_1798258871@test.local).	127.0.0.1	INFO	auth/register
128	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:28:08.327956	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
129	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:33:20.001652	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
130	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:37:17.798837	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
131	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:37:17.951456	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
132	REGISTER	USER	sse_test_1798259838	2026-12-26 11:37:18.700517	Đăng ký tài khoản mới thành công (sse_test_1798259838@test.local).	127.0.0.1	INFO	auth/register
133	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:42:14.019548	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
134	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 11:42:33.721028	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
135	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-26 11:42:46.860435	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
136	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:49:09.69188	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
137	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 11:50:06.206056	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
138	GOOGLE_LOGIN	USER	nguyenvietnhat557	2026-12-26 11:50:21.629671	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
139	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:51:11.725108	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
140	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:51:30.830092	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
141	LOGIN	SUPER_ADMIN	admin	2026-12-26 11:54:39.218534	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
142	LOGIN	SUPER_ADMIN	admin	2026-12-26 12:00:38.596691	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
143	LOGIN	SUPER_ADMIN	admin	2026-12-26 12:03:16.024364	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
144	LOGIN	SUPER_ADMIN	admin	2026-12-26 12:13:22.652041	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
145	LOGIN	SYSTEM_ADMIN	sysadmin	2026-12-26 12:13:22.756811	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
146	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 12:13:22.859121	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
147	LOGIN	FINANCE_ADMIN	financeadmin	2026-12-26 12:13:22.960366	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
148	LOGIN	SUPER_ADMIN	admin	2026-12-26 12:13:47.428011	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
149	LOGIN	SYSTEM_ADMIN	sysadmin	2026-12-26 12:13:47.531409	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
150	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 12:13:47.633629	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
151	LOGIN	FINANCE_ADMIN	financeadmin	2026-12-26 12:13:47.734192	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
152	LOGIN	BOOKING_ADMIN	bookingadmin	2026-12-26 12:13:47.837393	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
153	LOGIN	REPORT_ADMIN	reportadmin	2026-12-26 12:13:47.943344	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
154	LOGIN	SUPPORT_ADMIN	supportadmin	2026-12-26 12:13:48.052479	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
155	LOGIN	REPORT_ADMIN	reportadmin	2026-12-26 12:19:21.150736	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
156	LOGIN	SUPER_ADMIN	admin	2026-12-26 12:45:13.074951	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
157	LOGIN	SUPER_ADMIN	admin	2026-12-26 12:46:46.516636	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
158	LOGIN	SUPER_ADMIN	admin	2026-12-26 13:28:25.73077	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
159	LOGIN	REPORT_ADMIN	reportadmin	2026-12-26 13:29:15.077682	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
160	LOGIN	SUPER_ADMIN	admin	2026-12-26 13:29:39.414966	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
161	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 13:33:06.570164	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
162	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 13:33:32.200115	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
163	LOGIN	SYSTEM_ADMIN	sysadmin	2026-12-26 13:33:32.337119	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
164	LOGIN	SUPER_ADMIN	admin	2026-12-26 13:46:32.755036	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
165	LOGIN	SUPPORT_ADMIN	supportadmin	2026-12-26 13:47:03.834571	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
166	LOGIN	SUPER_ADMIN	admin	2026-12-26 13:48:12.577187	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
167	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 13:59:56.174484	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
168	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 14:01:56.713617	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
169	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 14:13:19.546091	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
170	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 14:55:51.775637	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
171	LOGIN	SUPER_ADMIN	admin	2026-12-26 15:35:18.053105	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
172	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 16:16:11.230805	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
173	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 16:31:07.057399	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
174	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 16:31:36.09591	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
175	LOGIN_FAILED	UNKNOWN	admin	2026-12-26 16:31:36.229977	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
176	LOGIN_FAILED	UNKNOWN	superadmin	2026-12-26 16:31:36.363632	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
177	LOGIN	SUPER_ADMIN	admin	2026-12-26 16:31:36.504726	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
178	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:39:00.5609	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
179	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:39:00.701546	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
180	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:39:00.834807	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
181	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 16:39:00.975125	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
182	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 16:42:17.766655	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
183	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 16:43:31.334368	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
184	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:47:12.071273	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
185	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:47:12.210303	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
186	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:47:12.340769	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
187	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:47:38.586873	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
188	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:47:38.729801	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
189	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 16:47:38.865687	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
190	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 16:47:38.998554	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
191	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 17:05:18.938266	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
192	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 17:05:19.080554	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
193	LOGIN_FAILED	UNKNOWN	contentadmin	2026-12-26 17:05:19.214362	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
194	LOGIN	CONTENT_ADMIN	contentadmin	2026-12-26 17:05:19.35232	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
195	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 17:51:36.919823	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
196	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 17:52:21.53306	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
197	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 17:56:37.337522	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
198	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 17:59:04.334148	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
199	LOGIN	SUPER_ADMIN	admin	2026-12-26 18:53:11.761601	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
200	LOGIN	AGENT_ADMIN	nhuan465	2026-12-26 18:54:14.774424	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
201	LOGIN	SUPER_ADMIN	admin	2026-12-27 12:20:41.412756	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
202	LOGIN	SUPER_ADMIN	admin	2026-12-27 12:23:08.742285	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
203	LOGIN_FAILED	UNKNOWN	host_nu	2026-12-27 15:27:47.963473	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
204	LOGIN_FAILED	UNKNOWN	host_nu	2026-12-27 15:27:51.953293	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
205	LOGIN	AGENT_ADMIN	nhuan465	2026-12-27 15:28:09.007565	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
206	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:24:22.998161	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
207	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:28:28.133305	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
208	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:28:57.968835	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
209	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:41:20.722393	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
210	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:44:22.662326	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
211	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:45:04.659013	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
212	LOGIN_FAILED	UNKNOWN	admin	2026-12-27 16:48:35.169586	Đăng nhập thất bại: Bad credentials	127.0.0.1	WARNING	auth/login
213	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:48:35.288412	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
214	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:49:01.025616	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
215	LOGIN	AGENT_ADMIN	nhuan465	2026-12-27 16:50:04.349254	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
216	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:58:42.738989	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
217	LOGIN	SUPER_ADMIN	admin	2026-12-27 16:59:26.168798	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
218	GOOGLE_REGISTER	USER	nguyenquochuan34	2026-12-27 17:02:31.905518	Tạo mới & lưu tài khoản Google (nguyenquochuan34@gmail.com) vào DB thành công.	127.0.0.1	INFO	auth/google
219	LOGIN	SUPER_ADMIN	admin	2026-12-28 18:42:08.145329	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
220	LOGIN	AGENT_ADMIN	nhuan465	2026-12-28 18:42:41.166065	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
221	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:11:03.519146	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
222	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:21:15.869199	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
223	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:22:24.251452	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
224	LOGIN	AGENT_ADMIN	nhuan465	2026-12-30 17:23:50.422131	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
225	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:29:51.838318	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
226	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:31:58.4926	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
227	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:34:14.744645	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
228	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:35:28.609984	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
229	LOGIN	SUPER_ADMIN	admin	2026-12-30 17:44:12.588857	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
230	GOOGLE_LOGIN	USER	nguyenquochuan34	2026-12-30 17:45:53.158299	Đăng nhập bằng Email Google (nguyenquochuan34@gmail.com) thành công.	127.0.0.1	INFO	auth/google
231	GOOGLE_LOGIN	USER	nguyenquochuan34	2026-12-30 17:46:56.500276	Đăng nhập bằng Email Google (nguyenquochuan34@gmail.com) thành công.	127.0.0.1	INFO	auth/google
232	GOOGLE_LOGIN	USER	nguyenquochuan34	2026-12-30 17:47:32.360166	Đăng nhập bằng Email Google (nguyenquochuan34@gmail.com) thành công.	127.0.0.1	INFO	auth/google
233	LOGIN	SUPER_ADMIN	admin	2026-12-30 18:06:01.207877	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
234	LOGIN	SUPER_ADMIN	admin	2026-12-30 18:08:30.575011	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
235	LOGIN	SUPER_ADMIN	admin	2026-12-30 18:32:11.421759	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
236	LOGIN	SUPER_ADMIN	admin	2026-12-30 18:32:39.657693	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
237	LOGIN	SUPER_ADMIN	admin	2026-12-30 18:52:27.50318	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
238	LOGIN	SUPER_ADMIN	admin	2026-12-30 18:55:59.580145	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
239	LOGIN	SUPER_ADMIN	admin	2026-12-31 16:33:46.374947	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
240	LOGIN	SUPER_ADMIN	admin	2026-12-31 16:43:00.890428	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
241	LOGIN	SUPER_ADMIN	admin	2026-12-31 16:44:58.336871	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
242	LOGIN	SUPER_ADMIN	admin	2026-12-31 17:01:11.092017	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
243	LOGIN	SUPER_ADMIN	admin	2026-12-31 17:13:17.310464	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
244	LOGIN	SUPER_ADMIN	admin	2026-12-31 17:24:07.922686	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
245	LOGIN	SUPER_ADMIN	admin	2026-12-31 17:27:00.66341	Đăng nhập thành công vào hệ thống SmartStay.	0:0:0:0:0:0:0:1	INFO	auth/login
246	LOGIN	AGENT_ADMIN	nhuan465	2026-12-31 17:38:48.01872	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
247	LOGIN	SUPER_ADMIN	admin	2026-12-31 17:52:15.403759	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
248	LOGIN	SUPER_ADMIN	admin	2027-01-02 09:51:02.839309	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
249	LOGIN	SUPER_ADMIN	admin	2027-01-02 11:22:51.402331	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
250	LOGIN	SUPER_ADMIN	admin	2027-01-02 11:23:17.820442	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
251	LOGIN	SUPER_ADMIN	admin	2027-01-02 11:29:22.964268	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
252	LOGIN	SUPER_ADMIN	admin	2027-01-02 11:32:46.669025	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
253	LOGIN	SUPER_ADMIN	admin	2027-01-02 11:39:56.125285	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
254	LOGIN	SUPER_ADMIN	admin	2027-01-02 11:56:49.531859	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
255	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:05:26.743368	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
256	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:14:16.551596	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
257	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:14:43.924572	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
258	LOGIN	AGENT_ADMIN	nhuan465	2027-01-02 12:15:17.764986	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
259	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:31:42.279974	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
260	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:32:15.509366	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
261	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:39:29.75774	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
262	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:40:11.333775	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
263	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:40:11.47167	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
264	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:40:40.927138	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
265	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:40:41.065006	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
266	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:43:19.517573	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
267	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:43:23.043772	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
268	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:44:22.157165	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
269	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:44:25.52459	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
270	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:45:14.115605	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
271	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:45:47.30509	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
272	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:47:01.79305	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
273	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:47:10.851109	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
274	LOGIN	AGENT_ADMIN	host_danang	2027-01-02 12:48:02.506624	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
275	LOGIN	SUPER_ADMIN	admin	2027-01-02 12:48:41.405403	Đăng nhập thành công vào hệ thống SmartStay.	127.0.0.1	INFO	auth/login
276	PASSWORD_RESET_BLOCKED	SUPER_ADMIN	admin	2027-01-02 13:54:52.518244	Từ chối yêu cầu đặt lại mật khẩu công khai cho tài khoản Quản trị viên.	127.0.0.1	CRITICAL	user:admin
277	GOOGLE_LOGIN	AGENT_ADMIN	nhuan465	2027-01-02 13:56:57.196759	Đăng nhập bằng Email Google (nqhuan2002@gmail.com) thành công.	127.0.0.1	INFO	auth/google
278	GOOGLE_LOGIN	USER	nguyenvietnhat557	2027-01-02 13:57:14.464218	Đăng nhập bằng Email Google (nguyenvietnhat557@gmail.com) thành công.	127.0.0.1	INFO	auth/google
\.


--
-- Data for Name: platform_role_configs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.platform_role_configs (id, role_code, role_name, category, scope, description, color, icon, permissions, created_at, updated_at) FROM stdin;
1	SUPER_ADMIN	Super Admin (Chủ Sàn)	PLATFORM	ALL	Toàn quyền tối cao trên toàn bộ platform.	#fbbf24	fa-crown	*	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
5	BOOKING_ADMIN	Booking Admin (Quản Trị Đặt Phòng Sàn)	PLATFORM	ALL	Điều phối đơn đặt phòng trên toàn sàn, hỗ trợ hoàn hủy và xử lý khiếu nại phòng	#f472b6	fa-calendar-check	USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,ROOM_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,CUSTOMER_VIEW,PAYMENT_VIEW,SUPPORT_VIEW,REPORT_VIEW	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
15	USER	Khách Hàng (Storefront User)	CUSTOMER	PERSONAL	Khách đặt phòng trên sàn SmartStay.	#94a3b8	fa-user	ROOM_VIEW,BOOKING_CREATE,BOOKING_VIEW,CUSTOMER_CREATE	2026-11-24 10:30:03.064392+07	2026-11-24 10:30:03.064392+07
16	PENDING_AGENT	Chủ Cơ Sở Chờ Duyệt	CUSTOMER	PERSONAL	Người dùng đang đăng ký trở thành Chủ Cơ Sở.	#f59e0b	fa-hourglass-half	ROOM_VIEW,BOOKING_CREATE,BOOKING_VIEW,CUSTOMER_CREATE,PROPERTY_CREATE,AMENITY_MANAGE	2026-11-24 10:30:03.064392+07	2026-11-24 10:30:03.064392+07
7	SUPPORT_ADMIN	Support Admin (CSKH & Host)	PLATFORM	ALL	Trực chat CSKH realtime, xác minh khiếu nại phòng, phê duyệt hoàn tiền 100% Online và hỗ trợ tài khoản	#2dd4bf	fa-headset	USER_FULL,AGENT_VIEW,PROPERTY_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_EDIT,CUSTOMER_VIEW,CUSTOMER_EDIT,SUPPORT_FULL,REVIEW_FULL,VIP_LOYALTY_VIEW,REPORT_VIEW	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
3	CONTENT_ADMIN	Content Admin (Quản Trị Nội Dung Sàn)	PLATFORM	ALL	Kiểm duyệt phòng, đánh giá, khuyến mãi VIP/Campaign, banner CMS và quản lý địa danh	#38bdf8	fa-photo-film	USER_VIEW,AGENT_VIEW,PROPERTY_FULL,ROOM_FULL,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_DELETE,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,MARKETPLACE_VIEW,ROOM_MARKETPLACE_POST,MARKETPLACE_EDIT,MARKETPLACE_DELETE,AMENITY_MANAGE,CMS_FULL,REVIEW_FULL,PROMOTION_FULL,VIP_LOYALTY_VIEW,LOCATION_FULL,REPORT_VIEW,BLOG_FULL	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
2	SYSTEM_ADMIN	System Admin (Quản Trị Kỹ Thuật)	PLATFORM	ALL	Quản trị hạ tầng, tài khoản, phân quyền RBAC, AI Engine, Finder Logs và Audit Log	#818cf8	fa-server	USER_FULL,AGENT_FULL,PROPERTY_VIEW,ROOM_VIEW,BOOKING_VIEW,REPORT_VIEW,AUDIT_LOG_FULL,SYSTEM_CONFIG_FULL,AI_ENGINE_FULL,SYSTEM_FINDER_FULL,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,BLOG_VIEW	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
4	FINANCE_ADMIN	Finance Admin (Quản Trị Tài Chính Sàn)	PLATFORM	ALL	Quản lý doanh thu sàn, quyết toán Payout, đối soát hoàn tiền Online, duyệt gói VIP và hoa hồng	#34d399	fa-wallet	USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,FINANCE_VIEW,PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,VIP_LOYALTY_FULL,SUPPORT_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT,BLOG_VIEW	2026-09-12 10:31:43.583017+07	2026-11-24 10:30:03.064392+07
6	REPORT_ADMIN	Report Admin (Chuyên Viên Phân Tích)	PLATFORM	ALL	Xem và xuất báo cáo thống kê toàn sàn, doanh thu và hiệu suất đối tác	#a78bfa	fa-chart-pie	USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,COMMISSION_VIEW,SETTLEMENT_VIEW,VIP_LOYALTY_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT,SUPPORT_FULL,BOOKING_VIEW,BLOG_VIEW	2026-09-12 10:31:43.583017+07	2026-12-26 13:35:36.251964+07
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, username, email, password, first_name, last_name, phone_number, birth_date, role, sub_role, permissions, parent_agent_id, property_id, property_name, is_active, is_email_verified, created_at, updated_at, address, identity_card, is_online, last_login, vip_completed_trips, vip_expires_at, vip_points, vip_tier, vip_total_spent, auth_provider, avatar_url, google_id, valid_flag, user_uid) FROM stdin;
127	nguyenquochuan34	nguyenquochuan34@gmail.com	$2a$10$mMKR1GHxO74kPTfGiYJEUuESLOB5a6auKyGvl5FwOC5tGg5Yy.stG	Huân	Nguyễn Quốc	\N	\N	USER	USER	\N	\N	\N	\N	t	t	2026-12-27 17:02:31.790255+07	2026-12-30 17:47:32.352784+07	\N	\N	t	2026-12-30 17:47:32.347422	0	\N	100	MEMBER	0.00	GOOGLE	https://lh3.googleusercontent.com/a/ACg8ocIBe_C0_cw9tdret463P8BwJAkW1AhVo3EJq67ulpko4v0S_Q=s96-c	106634308483683807986	1	5189626349
22	host_danang	quan.oceania@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Minh Quân	Trần	0905881234	1994-06-15	MODERATOR	AGENT_ADMIN	\N	\N	8	Oceania Bay Resort & Spa Đà Nẵng	t	t	2026-11-24 13:40:52.651547+07	2027-01-02 12:48:02.503885+07	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	048091002341	t	2027-01-02 12:48:02.503004	\N	\N	\N	\N	\N	\N	\N	\N	1	9578475057
3	dkhanh02	dkhanh@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đặng	Khánh (Lễ Tân)	\N	\N	MODERATOR	BOOKING_STAFF	PERM_ROOMS_VIEW,PERM_BOOKINGS,PERM_CUSTOMERS,PERM_SERVICES_VIEW,PERM_MAINTENANCE,ROOM_VIEW	2	1	Khách Sạn Mường Thanh Luxury Huế	t	t	2026-09-12 10:31:38.205258+07	2026-11-30 11:20:26.048461+07	Số 22 Đường Hùng Vương, Tổ dân phố 2, Phường Thuận Hoá, Thành phố Huế (49135)	\N	f	2026-11-30 11:19:48.460324	\N	\N	\N	\N	\N	\N	\N	\N	1	4186340911
21	khanh2002	k@gmail.com	$2a$10$YBadndz2bQAS6D5sz9yw0.TUB4foSpVf454s4DllnOTDwFk1TYN0S	KHANH	NGUYEN VAN	0987676565	1995-01-01	MODERATOR	AGENT_ADMIN	\N	\N	7	Hà Thành Grand Hotel	t	f	2026-09-12 19:10:47.370897+07	2026-09-26 13:07:49.083852+07	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2712770486
1	admin	admin@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Ban Quản Trị	Sàn SmartStay	\N	\N	ADMIN	SUPER_ADMIN	PERM_ALL,PERM_ADMIN_ACCOUNTS,PERM_FINANCE,PERM_STAY_MANAGEMENT,PERM_ROOMS,PERM_BOOKINGS	\N	\N	\N	t	t	2026-09-12 10:31:38.205258+07	2027-01-02 12:48:41.402615+07	Số 01 Phố Độc Lập, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	t	2027-01-02 12:48:41.401939	\N	\N	\N	\N	\N	\N	\N	\N	1	5106662124
11	minhduc_buongphong	duc.housekeeping@stay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Vũ Minh	Đức (Buồng Phòng)	0966554433	\N	MODERATOR	HOUSEKEEPING_STAFF	PERM_ROOMS_VIEW,PERM_MAINTENANCE	2	1	Khách Sạn Mường Thanh Luxury Huế	t	t	2026-09-12 12:09:50.342099+07	2026-09-12 12:09:50.342099+07	Số 102 Đường Đinh Tiên Hoàng, Tổ dân phố 1, Phường Phú Xuân, Thành phố Huế (49133)	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	3698412715
24	danang_letan	letan.danang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quốc Việt	Lê	0905445566	1994-06-15	MODERATOR	BOOKING_STAFF	\N	22	8	Oceania Bay Resort & Spa Đà Nẵng	t	t	2026-11-24 13:42:32.190881+07	2026-12-21 17:15:43.907219+07	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	048097009123	f	2026-11-24 13:43:59.525376	\N	\N	\N	\N	\N	\N	\N	\N	1	4512256249
12	baotram_cskh	tram.support@stay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Phạm Bảo	Trâm (CSKH & Hỗ Trợ)	0944332211	\N	MODERATOR	SUPPORT_STAFF	PERM_CUSTOMERS,PERM_BOOKINGS,PERM_FEEDBACK	2	1	Khách Sạn Mường Thanh Luxury Huế	t	t	2026-09-12 12:09:50.342099+07	2026-09-12 12:09:50.342099+07	Số 75 Đường Mai Thúc Loan, Tổ dân phố 2, Phường Phú Xuân, Thành phố Huế (49133)	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9547812582
13	minh_nguyen	minh.nguyen@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Nguyễn Văn	Minh	0912345678	\N	USER	USER	\N	\N	\N	\N	t	t	2026-09-12 12:09:50.342099+07	2026-09-12 12:09:50.342099+07	Số 68 Phố Tràng Tiền, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	8435846437
18	hoanksn	hoan@gmail.com	$2a$10$ai5ITIioArOOnQ9RRBjbduDReRpVzxFuKRE24Sgw7xrlvl9r5YlLq	HOAN	NGUYEN	0987676876	1995-01-01	MODERATOR	AGENT_ADMIN	\N	\N	4	Hoan Luxury Hotel Hà Nội	t	f	2026-09-12 14:30:27.890168+07	2026-09-12 15:46:56.111946+07	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	\N	f	2026-09-12 14:31:27.649301	\N	\N	\N	\N	\N	\N	\N	\N	1	8584157680
15	michael_smith	michael.smith@travel.us	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Michael	Smith	0933112233	\N	USER	USER	\N	\N	\N	\N	t	t	2026-09-12 12:09:50.342099+07	2026-09-12 12:09:50.342099+07	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1501145812
14	bichngoc_tran	bichngoc.tran@yahoo.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Trần Thị	Bích Ngọc	0987654321	\N	MODERATOR	USER	\N	\N	\N	\N	t	t	2026-09-12 12:09:50.342099+07	2026-09-26 15:05:09.689079+07	Số 115 Đường Nguyễn Huệ, Tổ dân phố 2, Phường Sài Gòn, Thành phố Hồ Chí Minh (71016)	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6141208625
9	thanhhang_ketoan	hang.finance@stay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Trần Thị	Thanh Hằng (Kế Toán)	0933221100	\N	MODERATOR	FINANCE_STAFF	PERM_FINANCE,PERM_LEASES,PERM_REPORTS	2	1	Khách Sạn Mường Thanh Luxury Huế	t	t	2026-09-12 12:09:50.342099+07	2026-09-12 12:09:50.342099+07	Số 14 Đường Hà Nội, Tổ dân phố 1, Phường Thuận Hoá, Thành phố Huế (49135)	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7071852327
19	hokkkt	nqhuan502@gmail.com	$2a$10$c4zcbBCR6FCc7D1BnPbyH.bFAcJ0kyQaCeb9mOXJRgPq15T/PNt3i	Long	NGUYEN VAN K	0987876987	1995-01-01	USER	PENDING_AGENT	\N	\N	5	Khách Sạn 10J Heritage	t	f	2026-09-12 18:25:02.793489+07	2026-09-12 18:25:02.955629+07	Số 123 Đường Nguyễn Tri Phương, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6844592224
17	host_an6564	an@gmail.com	$2a$10$fjVjl3bz2INJOs.sUSLQheI4VojcXhkDm452PPGUQ2b8z0suLNPb.	AN	NGUYEN VAN	0987876789	1995-01-01	MODERATOR	AGENT_ADMIN	\N	\N	3	Khách Sạn Sơn Lam Boutique	t	f	2026-09-12 14:16:53.984912+07	2026-12-21 16:29:11.010668+07	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	\N	t	2026-12-21 16:29:11.008826	\N	\N	\N	\N	\N	\N	\N	\N	1	5177357263
23	danang_manager	manager.danang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thu Hà	Nguyễn	0905112233	1994-06-15	MODERATOR	PROPERTY_MANAGER	\N	22	8	Oceania Bay Resort & Spa Đà Nẵng	t	t	2026-11-24 13:42:32.141495+07	2026-11-24 13:42:32.141495+07	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	048195003412	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	5856100909
20	host_nu	nu@gmail.com	$2a$10$X.UvIl1knTwo6qBfMB85MOx9MreLKVQbP.5guUWRVmmCQEa34bY.m	Nu	Nguyen Van	0987876764	1995-01-01	USER	PENDING_AGENT	\N	\N	6	Nu Boutique Residence Tây Hồ	t	f	2026-09-12 19:04:25.298924+07	2026-09-12 19:04:25.452244+07	Số 45 Phố Quảng An, Tổ dân phố 2, Phường Tây Hồ, Thành phố Hà Nội (11214)	\N	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9892851150
10	hoangnam_letan	nam.reception@stay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Lê Hoàng	Nam (Lễ Tân Đêm)	0914987654	\N	MODERATOR	BOOKING_STAFF	PERM_ROOMS_VIEW,PERM_BOOKINGS,PERM_CUSTOMERS	2	1	Khách Sạn Mường Thanh Luxury Huế	t	t	2026-09-12 12:09:50.342099+07	2026-09-19 15:07:12.278077+07	Số 39 Đường Nguyễn Huệ, Tổ dân phố 3, Phường Thuận Hoá, Thành phố Huế (49135)	\N	f	2026-09-19 15:07:05.239066	\N	\N	\N	\N	\N	\N	\N	\N	1	7700364668
46	khoa_ly	khoa.ly@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đăng Khoa	Lý	0945332256	1994-06-15	USER	USER	\N	\N	\N	\N	t	t	2026-11-24 13:42:33.929136+07	2026-11-24 13:42:33.929136+07	Số 19 Đường Trần Quốc Nghiễn, Tổ dân phố 1, Phường Hạ Long, Thành phố Quảng Ninh (01139)	022093009876	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4616668171
98	bookingadmin	booking@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Nguyễn Gia	Hân	0901000005	\N	ADMIN	BOOKING_ADMIN	USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,ROOM_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,CUSTOMER_VIEW,PAYMENT_VIEW,SUPPORT_VIEW,REPORT_VIEW	\N	\N	\N	t	t	2026-12-26 12:10:10.156022+07	2026-12-26 12:13:47.835827+07	\N	\N	t	2026-12-26 12:13:47.835375	0	\N	0	MEMBER	0.00	LOCAL	\N	\N	1	5106662128
34	host_halong	trang.emeraldbay@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thu Trang	Vũ	0983556677	1994-06-15	MODERATOR	AGENT_ADMIN	\N	\N	12	Ha Long Emerald Bay Hotel	t	t	2026-11-24 13:42:33.073555+07	2026-11-24 13:42:33.073555+07	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	022192005588	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4597655193
28	host_dalat	bao.pinevalley@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hoàng Bảo	Lê	0918334455	1994-06-15	MODERATOR	AGENT_ADMIN	\N	\N	10	Đà Lạt Pine Valley Villa & Homestay	t	t	2026-11-24 13:42:32.511825+07	2026-11-24 13:42:32.511825+07	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068090004411	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2024788219
37	host_nhatrang	huy.coastal@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Gia Huy	Đặng	0905998877	1994-06-15	MODERATOR	AGENT_ADMIN	\N	\N	13	Nha Trang Coastal Homestay & Bistro	t	t	2026-11-24 13:42:33.347076+07	2026-11-24 13:42:33.347076+07	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	056093007744	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9174422178
27	saigon_ketoan	ketoan.saigon@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Ngọc Ánh	Võ	0909667788	1994-06-15	MODERATOR	FINANCE_STAFF	\N	25	9	Saigon Skyline Serviced Residence	t	t	2026-11-24 13:42:32.457901+07	2026-11-24 13:42:32.457901+07	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	079196005531	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7842230011
29	dalat_letan	letan.dalat@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Khánh Linh	Trương	0918556677	1994-06-15	MODERATOR	BOOKING_STAFF	\N	28	10	Đà Lạt Pine Valley Villa & Homestay	t	t	2026-11-24 13:42:32.68775+07	2026-11-24 13:42:32.68775+07	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068198002291	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2183773445
30	dalat_content	media.dalat@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Gia Kiệt	Đỗ	0918778899	1994-06-15	MODERATOR	CONTENT_STAFF	\N	28	10	Đà Lạt Pine Valley Villa & Homestay	t	t	2026-11-24 13:42:32.739506+07	2026-11-24 13:42:32.739506+07	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068096001188	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	8764431035
32	phuquoc_manager	manager.phuquoc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thanh Tâm	Huỳnh	0939112200	1994-06-15	MODERATOR	PROPERTY_MANAGER	\N	31	11	Pearl Island Beach Resort Phú Quốc	t	t	2026-11-24 13:42:32.971204+07	2026-11-24 13:42:32.971204+07	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	091194006677	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7873725339
33	phuquoc_letan	letan.phuquoc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Anh Tuấn	Ngô	0939887766	1994-06-15	MODERATOR	BOOKING_STAFF	\N	31	11	Pearl Island Beach Resort Phú Quốc	t	t	2026-11-24 13:42:33.02309+07	2026-11-24 13:42:33.02309+07	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	091097004422	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1167380487
35	halong_letan	letan.halong@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đức Mạnh	Bùi	0983119922	1994-06-15	MODERATOR	BOOKING_STAFF	\N	34	12	Ha Long Emerald Bay Hotel	t	t	2026-11-24 13:42:33.220536+07	2026-11-24 13:42:33.220536+07	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	022096008811	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2098844352
36	halong_report	report.halong@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hải Yến	Đinh	0983448822	1994-06-15	MODERATOR	REPORT_STAFF	\N	34	12	Ha Long Emerald Bay Hotel	t	t	2026-11-24 13:42:33.273373+07	2026-11-24 13:42:33.273373+07	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	022195007711	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	8290617235
38	nhatrang_letan	letan.nhatrang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Phương Thảo	Mai	0905336699	1994-06-15	MODERATOR	BOOKING_STAFF	\N	37	13	Nha Trang Coastal Homestay & Bistro	t	t	2026-11-24 13:42:33.505038+07	2026-11-24 13:42:33.505038+07	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	056199001122	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7674320334
39	nhatrang_manager	manager.nhatrang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thành Đạt	Dương	0905774411	1994-06-15	MODERATOR	PROPERTY_MANAGER	\N	37	13	Nha Trang Coastal Homestay & Bistro	t	t	2026-11-24 13:42:33.556211+07	2026-11-24 13:42:33.556211+07	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	056094008899	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4027921632
40	hathanh_letan	letan.hathanh@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Minh Anh	Tạ	0912334488	1994-06-15	MODERATOR	BOOKING_STAFF	\N	21	7	Hà Thành Grand Hotel	t	t	2026-11-24 13:42:33.60641+07	2026-11-24 13:42:33.60641+07	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	001197003321	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7859453101
41	linh_pham	linh.pham@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Khánh Linh	Phạm	0912889901	1994-06-15	USER	USER	\N	\N	\N	\N	t	t	2026-11-24 13:42:33.658613+07	2026-11-24 13:42:33.658613+07	Số 12 Phố Phan Đình Phùng, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	001198004512	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1963867993
42	tuan_vo	tuan.vo@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Anh Tuấn	Võ	0908776612	1994-06-15	USER	USER	\N	\N	\N	\N	t	t	2026-11-24 13:42:33.705094+07	2026-11-24 13:42:33.705094+07	Số 45 Đường Pasteur, Tổ dân phố 2, Phường Sài Gòn, Thành phố Hồ Chí Minh (71016)	079095003421	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1071043567
43	ngoc_hoang	ngoc.hoang@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Bảo Ngọc	Hoàng	0935667723	1994-06-15	USER	USER	\N	\N	\N	\N	t	t	2026-11-24 13:42:33.751514+07	2026-11-24 13:42:33.751514+07	Số 88 Đường Bạch Đằng, Tổ dân phố 1, Phường Hải Châu, Thành phố Đà Nẵng (50206)	048196007812	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6210538789
44	duc_bui	duc.bui@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Trung Đức	Bùi	0977554434	1994-06-15	USER	USER	\N	\N	\N	\N	t	t	2026-11-24 13:42:33.803273+07	2026-11-24 13:42:33.803273+07	Số 25 Đường Lê Lợi, Tổ dân phố 1, Phường Thuận Hoá, Thành phố Huế (49135)	046094001298	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2899553623
45	mai_do	mai.do@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thanh Mai	Đỗ	0966443345	1994-06-15	USER	USER	\N	\N	\N	\N	t	t	2026-11-24 13:42:33.864181+07	2026-11-24 13:42:33.864181+07	Số 33 Đường Phan Đình Phùng, Tổ dân phố 2, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068199006543	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9431951216
31	host_phuquoc	khanh.pearlisland@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quốc Khánh	Phạm	0939445566	1994-06-15	MODERATOR	AGENT_ADMIN	\N	\N	11	Pearl Island Beach Resort Phú Quốc	t	t	2026-11-24 13:42:32.792518+07	2026-11-24 16:05:12.931389+07	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	091089003344	t	2026-11-24 16:05:12.929344	\N	\N	\N	\N	\N	\N	\N	\N	1	5129880734
47	sonlam_manager	manager.sonlam@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quang Huy	Nguyễn	0912003101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	17	3	Khách Sạn Sơn Lam Boutique	t	t	2026-11-24 14:08:08.163149+07	2026-11-24 14:08:08.163149+07	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	001093003101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4789961478
25	host_saigon	vy.skyline@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thảo Vy	Nguyễn	0909772345	1994-06-15	MODERATOR	AGENT_ADMIN	\N	\N	9	Saigon Skyline Serviced Residence	t	t	2026-11-24 13:42:32.241503+07	2026-11-24 13:42:32.241503+07	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	079193008812	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1717097345
48	sonlam_letan	letan.sonlam@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hồng Nhung	Trần	0912003102	1996-05-20	MODERATOR	BOOKING_STAFF	\N	17	3	Khách Sạn Sơn Lam Boutique	t	t	2026-11-24 14:08:08.214036+07	2026-11-24 14:08:08.214036+07	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	001197003102	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4712317437
49	sonlam_ketoan	ketoan.sonlam@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Minh Châu	Phạm	0912003103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	17	3	Khách Sạn Sơn Lam Boutique	t	t	2026-11-24 14:08:08.259828+07	2026-11-24 14:08:08.259828+07	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	001195003103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	3097053007
50	sonlam_content	content.sonlam@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tuấn Anh	Lê	0912003104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	17	3	Khách Sạn Sơn Lam Boutique	t	t	2026-11-24 14:08:08.311366+07	2026-11-24 14:08:08.311366+07	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	001098003104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9146888826
51	sonlam_report	report.sonlam@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thùy Dương	Đỗ	0912003105	1996-05-20	MODERATOR	REPORT_STAFF	\N	17	3	Khách Sạn Sơn Lam Boutique	t	t	2026-11-24 14:08:08.356385+07	2026-11-24 14:08:08.356385+07	Số 123 Phố Nguyễn Văn Huyên, Tổ dân phố 2, Phường Cầu Giấy, Thành phố Hà Nội (11314)	001196003105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7820263432
52	hoanlux_manager	manager.hoanlux@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đức Thịnh	Vũ	0912004101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	18	4	Hoan Luxury Hotel Hà Nội	t	t	2026-11-24 14:08:08.427067+07	2026-11-24 14:08:08.427067+07	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	001092004101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2962605857
53	hoanlux_letan	letan.hoanlux@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Lan Phương	Bùi	0912004102	1996-05-20	MODERATOR	BOOKING_STAFF	\N	18	4	Hoan Luxury Hotel Hà Nội	t	t	2026-11-24 14:08:08.475526+07	2026-11-24 14:08:08.475526+07	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	001198004102	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1597176015
54	hoanlux_ketoan	ketoan.hoanlux@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Bích Thủy	Hoàng	0912004103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	18	4	Hoan Luxury Hotel Hà Nội	t	t	2026-11-24 14:08:08.538999+07	2026-11-24 14:08:08.538999+07	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	001194004103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	5808066751
55	hoanlux_content	content.hoanlux@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Gia Minh	Ngô	0912004104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	18	4	Hoan Luxury Hotel Hà Nội	t	t	2026-11-24 14:08:08.592783+07	2026-11-24 14:08:08.592783+07	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	001099004104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6520488492
56	hoanlux_report	report.hoanlux@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Kim Oanh	Đặng	0912004105	1996-05-20	MODERATOR	REPORT_STAFF	\N	18	4	Hoan Luxury Hotel Hà Nội	t	t	2026-11-24 14:08:08.645819+07	2026-11-24 14:08:08.645819+07	Số 88 Phố Kim Đồng, Tổ dân phố 3, Phường Hai Bà Trưng, Thành phố Hà Nội (11626)	001195004105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4617455976
57	10j_manager	manager.10j@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hoàng Sơn	Nguyễn	0912005101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	19	5	Khách Sạn 10J Heritage	t	t	2026-11-24 14:08:08.721217+07	2026-11-24 14:08:08.721217+07	Số 123 Đường Nguyễn Tri Phương, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	001091005101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	3617575999
58	10j_letan	letan.10j@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Ngọc Diệp	Lê	0912005102	1996-05-20	MODERATOR	BOOKING_STAFF	\N	19	5	Khách Sạn 10J Heritage	t	t	2026-11-24 14:08:08.772479+07	2026-11-24 14:08:08.772479+07	Số 123 Đường Nguyễn Tri Phương, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	001197005102	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1482314592
59	10j_ketoan	ketoan.10j@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thanh Thảo	Võ	0912005103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	19	5	Khách Sạn 10J Heritage	t	t	2026-11-24 14:08:08.823046+07	2026-11-24 14:08:08.823046+07	Số 123 Đường Nguyễn Tri Phương, Tổ dân phố 1, Phường Ba Đình, Thành phố Hà Nội (11120)	001195005103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7390266253
60	nu_manager	manager.nu@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Anh Khoa	Trịnh	0912006101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	20	6	Nu Boutique Residence Tây Hồ	t	t	2026-11-24 14:08:08.905377+07	2026-11-24 14:08:08.905377+07	Số 45 Phố Quảng An, Tổ dân phố 2, Phường Tây Hồ, Thành phố Hà Nội (11214)	001093006101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	5076090043
61	nu_letan	letan.nu@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quỳnh Anh	Phạm	0912006102	1996-05-20	MODERATOR	BOOKING_STAFF	\N	20	6	Nu Boutique Residence Tây Hồ	t	t	2026-11-24 14:08:08.952873+07	2026-11-24 14:08:08.952873+07	Số 45 Phố Quảng An, Tổ dân phố 2, Phường Tây Hồ, Thành phố Hà Nội (11214)	001198006102	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6896835842
62	nu_ketoan	ketoan.nu@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Yến Nhi	Đinh	0912006103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	20	6	Nu Boutique Residence Tây Hồ	t	t	2026-11-24 14:08:09.003975+07	2026-11-24 14:08:09.003975+07	Số 45 Phố Quảng An, Tổ dân phố 2, Phường Tây Hồ, Thành phố Hà Nội (11214)	001196006103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7268938108
63	hathanh_manager	manager.hathanh@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Mạnh Hùng	Đào	0912007101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	21	7	Hà Thành Grand Hotel	t	t	2026-11-24 14:08:09.071269+07	2026-11-24 14:08:09.071269+07	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	001090007101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7839372700
65	hathanh_content	content.hathanh@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Bảo Long	Chu	0912007103	1996-05-20	MODERATOR	CONTENT_STAFF	\N	21	7	Hà Thành Grand Hotel	t	t	2026-11-24 14:08:09.164244+07	2026-11-24 14:08:09.164244+07	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	001097007103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9473220841
66	hathanh_report	report.hathanh@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Mai Phương	Hồ	0912007104	1996-05-20	MODERATOR	REPORT_STAFF	\N	21	7	Hà Thành Grand Hotel	t	t	2026-11-24 14:08:09.209717+07	2026-11-24 14:08:09.209717+07	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	001195007104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2196905625
68	danang_content	content.danang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Nhật Minh	Huỳnh	0905008104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	22	8	Oceania Bay Resort & Spa Đà Nẵng	t	t	2026-11-24 14:08:09.323342+07	2026-11-24 14:08:09.323342+07	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	048098008104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7999269875
69	danang_report	report.danang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thảo Nhi	Tô	0905008105	1996-05-20	MODERATOR	REPORT_STAFF	\N	22	8	Oceania Bay Resort & Spa Đà Nẵng	t	t	2026-11-24 14:08:09.367385+07	2026-11-24 14:08:09.367385+07	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	048196008105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4645646749
70	saigon_letan	letan.saigon@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Khánh Duy	Trần	0909009102	1996-05-20	MODERATOR	BOOKING_STAFF	\N	25	9	Saigon Skyline Serviced Residence	t	t	2026-11-24 14:08:09.438168+07	2026-11-24 14:08:09.438168+07	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	079097009102	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7242856897
71	saigon_content	content.saigon@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Mỹ Duyên	Nguyễn	0909009104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	25	9	Saigon Skyline Serviced Residence	t	t	2026-11-24 14:08:09.487065+07	2026-11-24 14:08:09.487065+07	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	079199009104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	1597782493
72	saigon_report	report.saigon@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tấn Phát	Lý	0909009105	1996-05-20	MODERATOR	REPORT_STAFF	\N	25	9	Saigon Skyline Serviced Residence	t	t	2026-11-24 14:08:09.53939+07	2026-11-24 14:08:09.53939+07	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	079095009105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	2772226928
73	dalat_manager	manager.dalat@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quốc Trung	Lâm	0918010101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	28	10	Đà Lạt Pine Valley Villa & Homestay	t	t	2026-11-24 14:08:09.608648+07	2026-11-24 14:08:09.608648+07	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068092010101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7618781827
74	dalat_ketoan	ketoan.dalat@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thanh Trúc	Đoàn	0918010103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	28	10	Đà Lạt Pine Valley Villa & Homestay	t	t	2026-11-24 14:08:09.654853+07	2026-11-24 14:08:09.654853+07	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068195010103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	3968101828
75	dalat_report	report.dalat@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Bảo Châu	Cao	0918010105	1996-05-20	MODERATOR	REPORT_STAFF	\N	28	10	Đà Lạt Pine Valley Villa & Homestay	t	t	2026-11-24 14:08:09.69882+07	2026-11-24 14:08:09.69882+07	Số 18 Đường Trần Hưng Đạo, Tổ dân phố 3, Phường Xuân Hương - Đà Lạt, Tỉnh Lâm Đồng (66122)	068197010105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9579368828
76	phuquoc_ketoan	ketoan.phuquoc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hồng Thắm	Lâm	0939011103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	31	11	Pearl Island Beach Resort Phú Quốc	t	t	2026-11-24 14:08:09.76735+07	2026-11-24 14:08:09.76735+07	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	091195011103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4102372150
77	phuquoc_content	content.phuquoc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Chí Thiện	Vương	0939011104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	31	11	Pearl Island Beach Resort Phú Quốc	t	t	2026-11-24 14:08:09.810781+07	2026-11-24 14:08:09.810781+07	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	091098011104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	8685699816
78	phuquoc_report	report.phuquoc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Ngọc Hân	Diệp	0939011105	1996-05-20	MODERATOR	REPORT_STAFF	\N	31	11	Pearl Island Beach Resort Phú Quốc	t	t	2026-11-24 14:08:09.85909+07	2026-11-24 14:08:09.85909+07	Số 96 Đường Trần Hưng Đạo, Khu phố 7, Đặc khu Phú Quốc, Tỉnh An Giang (92516)	091196011105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	7218371422
79	halong_manager	manager.halong@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tiến Dũng	Vũ	0983012101	1996-05-20	MODERATOR	PROPERTY_MANAGER	\N	34	12	Ha Long Emerald Bay Hotel	t	t	2026-11-24 14:08:09.926048+07	2026-11-24 14:08:09.926048+07	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	022091012101	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	3327218234
80	halong_ketoan	ketoan.halong@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Phương Anh	Lê	0983012103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	34	12	Ha Long Emerald Bay Hotel	t	t	2026-11-24 14:08:09.973944+07	2026-11-24 14:08:09.973944+07	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	022195012103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6443013417
81	halong_content	content.halong@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tuấn Kiệt	Hoàng	0983012104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	34	12	Ha Long Emerald Bay Hotel	t	t	2026-11-24 14:08:10.017508+07	2026-11-24 14:08:10.017508+07	Số 108 Đường Hạ Long, Tổ dân phố 2, Phường Bãi Cháy, Thành phố Quảng Ninh (01119)	022098012104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6717092671
82	nhatrang_ketoan	ketoan.nhatrang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Minh Thư	Phạm	0905013103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	37	13	Nha Trang Coastal Homestay & Bistro	t	t	2026-11-24 14:08:10.087116+07	2026-11-24 14:08:10.087116+07	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	056195013103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	4572871669
83	nhatrang_content	content.nhatrang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quang Vinh	Trần	0905013104	1996-05-20	MODERATOR	CONTENT_STAFF	\N	37	13	Nha Trang Coastal Homestay & Bistro	t	t	2026-11-24 14:08:10.136694+07	2026-11-24 14:08:10.136694+07	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	056098013104	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	3392375171
96	contentadmin	content@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Lê Thảo	Nguyên	0901000003	\N	ADMIN	CONTENT_ADMIN	USER_VIEW,AGENT_VIEW,PROPERTY_FULL,ROOM_FULL,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_DELETE,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,MARKETPLACE_VIEW,ROOM_MARKETPLACE_POST,MARKETPLACE_EDIT,MARKETPLACE_DELETE,AMENITY_MANAGE,CMS_FULL,REVIEW_FULL,PROMOTION_FULL,VIP_LOYALTY_VIEW,LOCATION_FULL,REPORT_VIEW	\N	\N	\N	t	t	2026-12-26 12:10:10.156022+07	2026-12-26 17:05:19.345504+07	\N	\N	t	2026-12-26 17:05:19.344032	0	\N	0	MEMBER	0.00	LOCAL	\N	\N	1	5106662126
64	hathanh_ketoan	ketoan.hathanh@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thu Hương	Lương	0912007102	1996-05-20	MODERATOR	FINANCE_STAFF	\N	21	7	Hà Thành Grand Hotel	t	t	2026-11-24 14:08:09.116274+07	2026-11-24 14:08:09.116274+07	Số 28 Phố Lý Thường Kiệt, Tổ dân phố 1, Phường Hoàn Kiếm, Thành phố Hà Nội (11024)	001194007102	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	9627156637
67	danang_ketoan	ketoan.danang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Kim Ngân	Phan	0905008103	1996-05-20	MODERATOR	FINANCE_STAFF	\N	22	8	Oceania Bay Resort & Spa Đà Nẵng	t	t	2026-11-24 14:08:09.278671+07	2026-11-24 14:08:09.278671+07	Số 268 Đường Võ Nguyên Giáp, Tổ dân phố 2, Phường Sơn Trà, Thành phố Đà Nẵng (50414)	048195008103	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	8964872933
84	nhatrang_report	report.nhatrang@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Khánh Vy	Lê	0905013105	1996-05-20	MODERATOR	REPORT_STAFF	\N	37	13	Nha Trang Coastal Homestay & Bistro	t	t	2026-11-24 14:08:10.180502+07	2026-11-24 14:08:10.180502+07	Số 72 Đường Trần Phú, Tổ dân phố 1, Phường Nha Trang, Tỉnh Khánh Hoà (57133)	056197013105	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6187900461
2	nhuan465	nqhuan2002@gmail.com	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Nguyễn Quốc	Huân (Chủ Cơ Sở)	\N	\N	MODERATOR	AGENT_ADMIN	PERM_ALL,PERM_AGENT_MANAGEMENT,PERM_STAY_MANAGEMENT,PERM_FINANCE,PERM_STAFF_MANAGEMENT,PERM_BOOKINGS,PERM_ROOMS,PERM_SERVICES_MANAGE,PERM_MAINTENANCE,PERM_CUSTOMERS,PERM_LEASES,PERM_MEDIA,PERM_PROMOTIONS,ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL	\N	1	Khách Sạn Mường Thanh Luxury Huế	t	t	2026-09-12 10:31:38.205258+07	2027-01-02 13:57:03.509303+07	Số 56 Đường Lê Lợi, Tổ dân phố 1, Phường Thuận Hoá, Thành phố Huế (49135)	\N	f	2027-01-02 13:56:57.171641	\N	\N	\N	\N	\N	GOOGLE	https://lh3.googleusercontent.com/a/ACg8ocLKbF247T_zJOisGGfDN3f9aDLuXzrO-kzhnUIcfc9_3tuT9w=s96-c	111203751986591187382	1	7102609773
95	sysadmin	sysadmin@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Trần Minh	Khôi	0901000002	\N	ADMIN	SYSTEM_ADMIN	USER_FULL,AGENT_FULL,PROPERTY_VIEW,ROOM_VIEW,BOOKING_VIEW,REPORT_VIEW,AUDIT_LOG_FULL,SYSTEM_CONFIG_FULL,AI_ENGINE_FULL,SYSTEM_FINDER_FULL,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE	\N	\N	\N	t	t	2026-12-26 12:10:10.156022+07	2026-12-26 13:33:32.333116+07	\N	\N	t	2026-12-26 13:33:32.332049	0	\N	0	MEMBER	0.00	LOCAL	\N	\N	1	5106662125
86	nguyenvietnhat557	nguyenvietnhat557@gmail.com	$2a$10$FrVyor0MXKtjDEqQIVYsMOTBL1088aj9mdExV02fDalgFJIrfukjS	nhật	nguyễn	\N	\N	USER	USER	\N	\N	\N	nhật Residence	t	t	2026-12-13 15:55:10.964749+07	2027-01-02 13:57:14.451769+07	\N	\N	t	2027-01-02 13:57:14.445088	0	2027-03-19 12:51:04.408766	400	SILVER	0.00	GOOGLE	https://lh3.googleusercontent.com/a/ACg8ocI4CBOFpV-PHArWC1uwOTAG3s6Ov8qDsVLiwFKSa32lAH9Guw=s96-c	111312951954081614737	1	3333132102
26	saigon_manager	manager.saigon@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hoàng Phúc	Phạm	0909223344	1994-06-15	MODERATOR	PROPERTY_MANAGER	\N	25	9	Saigon Skyline Serviced Residence	t	t	2026-11-24 13:42:32.399149+07	2026-11-24 13:42:32.399149+07	Số 142 Đường Lê Lợi, Tổ dân phố 1, Phường Bến Thành, Thành phố Hồ Chí Minh (71009)	079092007721	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	1	6308237402
97	financeadmin	finance@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Phạm Hoàng	Nam	0901000004	\N	ADMIN	FINANCE_ADMIN	USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,FINANCE_VIEW,PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,VIP_LOYALTY_FULL,SUPPORT_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT	\N	\N	\N	t	t	2026-12-26 12:10:10.156022+07	2026-12-26 12:13:47.732721+07	\N	\N	t	2026-12-26 12:13:47.732244	0	\N	0	MEMBER	0.00	LOCAL	\N	\N	1	5106662127
108	host_caobang_bangioc	host_caobang_bangioc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Kiên	Nông	0912301008	\N	MODERATOR	AGENT_ADMIN	\N	\N	21	Bản Giốc Waterfall Heritage Lodge	t	t	2026-12-27 10:13:09.461104+07	2026-12-27 10:13:09.461104+07	Xã Đàm Thủy, Trùng Khánh, Cao Bằng	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7017330659
99	reportadmin	report@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đỗ Quang	Vinh	0901000006	\N	ADMIN	REPORT_ADMIN	USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,COMMISSION_VIEW,SETTLEMENT_VIEW,VIP_LOYALTY_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT	\N	\N	\N	t	t	2026-12-26 12:10:10.156022+07	2026-12-26 13:29:28.696231+07	\N	\N	f	2026-12-26 13:29:15.074253	0	\N	0	MEMBER	0.00	LOCAL	\N	\N	1	5106662129
100	supportadmin	support@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Vũ Ngọc	Ánh	0901000007	\N	ADMIN	SUPPORT_ADMIN	USER_FULL,AGENT_VIEW,PROPERTY_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_EDIT,CUSTOMER_VIEW,CUSTOMER_EDIT,SUPPORT_FULL,REVIEW_FULL,VIP_LOYALTY_VIEW,REPORT_VIEW	\N	\N	\N	t	t	2026-12-26 12:10:10.156022+07	2026-12-26 13:48:00.232879+07	\N	\N	f	2026-12-26 13:47:03.831042	0	\N	0	MEMBER	0.00	LOCAL	\N	\N	1	5106662130
101	host_sapa_cloud	host_sapa_cloud@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Minh	Hoàng	0912301001	\N	MODERATOR	AGENT_ADMIN	\N	\N	14	Sapa Cloud Horizon Resort	t	t	2026-12-27 10:12:24.811139+07	2026-12-27 10:12:24.811139+07	Đường Mường Hoa, Phường Sa Pa, Lào Cai	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7010936279
102	host_sapa_catcat	host_sapa_catcat@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thảo	Lò Thị	0912301002	\N	MODERATOR	AGENT_ADMIN	\N	\N	15	Bản Cát Cát Timber Homestay	t	t	2026-12-27 10:13:05.27687+07	2026-12-27 10:13:05.27687+07	Thôn Cát Cát, Xã Hoàng Liên, Lào Cai	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7011666012
103	host_ninhbinh_lotus	host_ninhbinh_lotus@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đức	Phạm	0912301003	\N	MODERATOR	AGENT_ADMIN	\N	\N	16	Tràng An Lotus Retreat & Spa	t	t	2026-12-27 10:13:06.015581+07	2026-12-27 10:13:06.015581+07	Xã Ninh Xuân, Hoa Lư, Ninh Bình	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7012997786
104	host_ninhbinh_tamcoc	host_ninhbinh_tamcoc@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Lan	Vũ Thị	0912301004	\N	MODERATOR	AGENT_ADMIN	\N	\N	17	Tam Cốc Valley Eco Lodge	t	t	2026-12-27 10:13:06.679797+07	2026-12-27 10:13:06.679797+07	Bến thuyền Tam Cốc, Ninh Hải, Ninh Bình	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7013294134
105	host_haiphong_lanha	host_haiphong_lanha@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hải	Nguyễn	0912301005	\N	MODERATOR	AGENT_ADMIN	\N	\N	18	Lan Hạ Bay Grand Hotel	t	t	2026-12-27 10:13:07.357978+07	2026-12-27 10:13:07.357978+07	Đường 1/4, Thị trấn Cát Bà, Hải Phòng	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7014694197
106	host_haiphong_villa	host_haiphong_villa@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Cường	Đỗ	0912301006	\N	MODERATOR	AGENT_ADMIN	\N	\N	19	Cát Bà Cliffside Residence	t	t	2026-12-27 10:13:08.059006+07	2026-12-27 10:13:08.059006+07	Bãi Cát Cò 2, Đặc khu Cát Hải, Hải Phòng	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7015602501
107	host_sonla_mocchau	host_sonla_mocchau@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hương	Lê Thu	0912301007	\N	MODERATOR	AGENT_ADMIN	\N	\N	20	Mộc Châu Tea Hill Boutique Resort	t	t	2026-12-27 10:13:08.751532+07	2026-12-27 10:13:08.751532+07	Tiểu khu Chè Đồi, Mộc Châu, Sơn La	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7016968775
109	host_tuyenquang_plateau	host_tuyenquang_plateau@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tú	Bùi	0912301009	\N	MODERATOR	AGENT_ADMIN	\N	\N	22	Hà Giang Stone Plateau Retreat	t	t	2026-12-27 10:13:10.183719+07	2026-12-27 10:13:10.183719+07	Khu vực Cao nguyên đá, Tuyên Quang	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7018964785
110	host_bacninh_quanho	host_bacninh_quanho@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Nam	Trần	0912301010	\N	MODERATOR	AGENT_ADMIN	\N	\N	23	Kinh Bắc Executive Hotel & Suites	t	t	2026-12-27 10:13:10.880492+07	2026-12-27 10:13:10.880492+07	Đường Lý Thái Tổ, TP Bắc Ninh, Bắc Ninh	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7019448841
111	host_phutho_wyndham	host_phutho_wyndham@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Sơn	Đinh	0912301011	\N	MODERATOR	AGENT_ADMIN	\N	\N	24	Thanh Thủy Mineral Onsen Resort	t	t	2026-12-27 10:13:11.581283+07	2026-12-27 10:13:11.581283+07	Khu khoáng nóng Thanh Thủy, Phú Thọ	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7020276123
112	host_thanhhoa_puluong	host_thanhhoa_puluong@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hùng	Lê Văn	0912301012	\N	MODERATOR	AGENT_ADMIN	\N	\N	25	Pù Luông Terraced Valley Resort	t	t	2026-12-27 10:13:12.26158+07	2026-12-27 10:13:12.26158+07	Bản Đôn, Xã Thành Lâm, Thanh Hoá	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7021249160
113	host_nghean_cualo	host_nghean_cualo@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Phương	Nguyễn	0912301013	\N	MODERATOR	AGENT_ADMIN	\N	\N	26	Cửa Lò Pearl Bay Hotel & Spa	t	t	2026-12-27 10:13:12.975029+07	2026-12-27 10:13:12.975029+07	Đường Bình Minh, Biển Cửa Lò, Nghệ An	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7022475619
114	host_quangtri_phongnha	host_quangtri_phongnha@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Trung	Hoàng	0912301014	\N	MODERATOR	AGENT_ADMIN	\N	\N	27	Phong Nha Jungle Riverside Resort	t	t	2026-12-27 10:13:13.78786+07	2026-12-27 10:13:13.78786+07	Bên bờ sông Son, Phong Nha, Quảng Trị	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7023912637
115	host_danang_hoian	host_danang_hoian@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Ngọc	Trương	0912301015	\N	MODERATOR	AGENT_ADMIN	\N	\N	28	Hội An Lantern Riverfront Resort	t	t	2026-12-27 10:13:14.559993+07	2026-12-27 10:13:14.559993+07	Đường Huyền Trân Công Chúa, Hội An, Đà Nẵng	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7024911846
116	host_quangngai_mangden	host_quangngai_mangden@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Khoa	Phan	0912301016	\N	MODERATOR	AGENT_ADMIN	\N	\N	29	Măng Đen Pine Mist Villa & Homestay	t	t	2026-12-27 10:13:15.27439+07	2026-12-27 10:13:15.27439+07	Đường Phạm Văn Đồng, Măng Đen, Quảng Ngãi	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7025675875
117	host_gialai_quynhon	host_gialai_quynhon@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tâm	Võ Minh	0912301017	\N	MODERATOR	AGENT_ADMIN	\N	\N	30	Quy Nhơn Kỳ Co Cliffside Resort	t	t	2026-12-27 10:13:15.998489+07	2026-12-27 10:13:15.998489+07	Bán đảo Phương Mai, Quy Nhơn, Gia Lai	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7026303708
118	host_gialai_eogio	host_gialai_eogio@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Yến	Lâm	0912301018	\N	MODERATOR	AGENT_ADMIN	\N	\N	31	Eo Gió Coastal Boutique Hotel	t	t	2026-12-27 10:13:16.77596+07	2026-12-27 10:13:16.77596+07	Đường Xuân Diệu, Biển Quy Nhơn, Gia Lai	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7027526253
119	host_daklak_phuyen	host_daklak_phuyen@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Đạt	Nguyễn	0912301019	\N	MODERATOR	AGENT_ADMIN	\N	\N	32	Gành Đá Đĩa Oceanfront Resort	t	t	2026-12-27 10:13:17.605542+07	2026-12-27 10:13:17.605542+07	Đường Độc Lập, Tuy Hòa, Đắk Lắk	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7028432685
120	host_daklak_banme	host_daklak_banme@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Hạnh	H'Hen	0912301020	\N	MODERATOR	AGENT_ADMIN	\N	\N	33	Ban Mê Coffee Garden Lodge	t	t	2026-12-27 10:13:18.370063+07	2026-12-27 10:13:18.370063+07	Buôn Cô Thôn, Buôn Ma Thuột, Đắk Lắk	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7029261786
121	host_hcm_vungtau	host_hcm_vungtau@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Long	Trần	0912301021	\N	MODERATOR	AGENT_ADMIN	\N	\N	34	Bãi Sau Grand Marina Hotel	t	t	2026-12-27 10:13:19.042906+07	2026-12-27 10:13:19.042906+07	Đường Thùy Vân, Vũng Tàu, Hồ Chí Minh	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7030648173
122	host_dongnai_trian	host_dongnai_trian@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Quốc	Lý	0912301022	\N	MODERATOR	AGENT_ADMIN	\N	\N	35	Trị An Lakefront Glamping & Villa	t	t	2026-12-27 10:13:19.722527+07	2026-12-27 10:13:19.722527+07	Ven hồ Trị An, Vĩnh Cửu, Đồng Nai	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7031670176
123	host_tayninh_baden	host_tayninh_baden@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Phúc	Huỳnh	0912301023	\N	MODERATOR	AGENT_ADMIN	\N	\N	36	Núi Bà Đen Sunrise Boutique Hotel	t	t	2026-12-27 10:13:20.382531+07	2026-12-27 10:13:20.382531+07	Đường 30/4, TP Tây Ninh, Tây Ninh	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7032785407
124	host_cantho_ninhkieu	host_cantho_ninhkieu@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Thảo	Nguyễn	0912301024	\N	MODERATOR	AGENT_ADMIN	\N	\N	37	Ninh Kiều Riverside Heritage Hotel	t	t	2026-12-27 10:13:21.061129+07	2026-12-27 10:13:21.061129+07	Bến Ninh Kiều, Quận Ninh Kiều, Cần Thơ	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7033887578
125	host_dongthap_sadec	host_dongthap_sadec@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Tài	Lê Minh	0912301025	\N	MODERATOR	AGENT_ADMIN	\N	\N	38	Sa Đéc Flower Village Eco Resort	t	t	2026-12-27 10:13:21.794007+07	2026-12-27 10:13:21.794007+07	Làng hoa Tân Quy Đông, Sa Đéc, Đồng Tháp	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7034917229
126	host_camau_datmui	host_camau_datmui@smartstay.vn	$2a$10$LaZzID.x.QJxt7mDweFzmeqa475otym/vr5/ESvyoFFp7yN4JSiyy	Vũ	Trương	0912301026	\N	MODERATOR	AGENT_ADMIN	\N	\N	39	Đất Mũi Mangrove Boutique Hotel	t	t	2026-12-27 10:13:22.513968+07	2026-12-27 10:13:22.513968+07	Đường Trần Hưng Đạo, TP Cà Mau, Cà Mau	\N	\N	\N	\N	\N	\N	\N	\N	LOCAL	\N	\N	1	7035925716
\.


--
-- Data for Name: vip_pass_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vip_pass_orders (id, admin_note, bonus_points, created_at, duration_months, full_name, order_code, pass_code, pass_name, payment_method, price_vnd, reviewed_at, reviewed_by, status, target_tier, transfer_reference, updated_at, user_id, username) FROM stdin;
1	\N	200	2026-12-19 13:23:00.259894	3	nhật nguyễn	VIPPASS-B015EC	SILVER_3M	Gói VIP Bạc 3 Tháng	VIETQR	299000	\N	\N	CANCELLED	SILVER	\N	2026-12-19 13:23:41.981074	86	nguyenvietnhat557
2	\N	50	2026-12-19 15:16:45.001878	3	Ban Quản Trị Sàn SmartStay	VIPPASS-7AC64A	SILVER_3M	Gói VIP Bạc 3 Tháng	VIETQR	299000	\N	\N	CANCELLED	SILVER	\N	2026-12-19 15:17:20.648833	1	admin
\.


--
-- Data for Name: vip_point_transactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vip_point_transactions (id, balance_after, created_at, description, points_delta, reference_code, tier_after, tx_type, user_id, username) FROM stdin;
4	100	2026-12-27 17:02:31.790255	Quà chào mừng +100 điểm VIP khi đăng ký nhanh bằng Email Google (nguyenquochuan34@gmail.com)	100	GOOGLE-WELCOME	MEMBER	TIER_BONUS	127	nguyenquochuan34
2	100	2026-12-13 15:55:10.964749	Quà chào mừng +100 điểm VIP khi đăng ký nhanh bằng Email Google (nguyenvietnhat557@gmail.com)	100	GOOGLE-WELCOME	MEMBER	TIER_BONUS	86	nguyenvietnhat557
3	400	2026-12-19 12:51:04.415968	Kích hoạt Gói VIP Bạc 3 Tháng (+300 điểm chào mừng, hiệu lực 3 tháng)	300	SILVER_3M	SILVER	VIP_PASS_UPGRADE	86	nguyenvietnhat557
\.


--
-- Data for Name: vip_system_configs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vip_system_configs (id, global_max_discount_percent, passes_json, tiers_json, updated_at, updated_by) FROM stdin;
\.


--
-- Name: agent_role_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.agent_role_configs_id_seq', 276, true);


--
-- Name: agent_upgrade_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.agent_upgrade_requests_id_seq', 7, true);


--
-- Name: api_endpoint_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.api_endpoint_permissions_id_seq', 726, true);


--
-- Name: platform_audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.platform_audit_logs_id_seq', 278, true);


--
-- Name: platform_role_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.platform_role_configs_id_seq', 16, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 127, true);


--
-- Name: vip_pass_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vip_pass_orders_id_seq', 2, true);


--
-- Name: vip_point_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vip_point_transactions_id_seq', 4, true);


--
-- Name: agent_role_configs agent_role_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_role_configs
    ADD CONSTRAINT agent_role_configs_pkey PRIMARY KEY (id);


--
-- Name: agent_upgrade_requests agent_upgrade_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_upgrade_requests
    ADD CONSTRAINT agent_upgrade_requests_pkey PRIMARY KEY (id);


--
-- Name: api_endpoint_permissions api_endpoint_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_endpoint_permissions
    ADD CONSTRAINT api_endpoint_permissions_pkey PRIMARY KEY (id);


--
-- Name: platform_audit_logs platform_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.platform_audit_logs
    ADD CONSTRAINT platform_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: platform_role_configs platform_role_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.platform_role_configs
    ADD CONSTRAINT platform_role_configs_pkey PRIMARY KEY (id);


--
-- Name: platform_role_configs platform_role_configs_role_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.platform_role_configs
    ADD CONSTRAINT platform_role_configs_role_code_key UNIQUE (role_code);


--
-- Name: agent_role_configs uk4fjtjvqt9byh6p0qvlreq16s3; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_role_configs
    ADD CONSTRAINT uk4fjtjvqt9byh6p0qvlreq16s3 UNIQUE (agent_username, role_code);


--
-- Name: users uk_ovh8xmu9ac27t18m56gri58i1; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT uk_ovh8xmu9ac27t18m56gri58i1 UNIQUE (google_id);


--
-- Name: vip_pass_orders uk_r4wj7r35tl5v02arjxjt3fpcq; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vip_pass_orders
    ADD CONSTRAINT uk_r4wj7r35tl5v02arjxjt3fpcq UNIQUE (order_code);


--
-- Name: users uk_tj2h5vc6dtaykgewbkfj2qdvq; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT uk_tj2h5vc6dtaykgewbkfj2qdvq UNIQUE (user_uid);


--
-- Name: api_endpoint_permissions ukhynxbgl8b4pwpsewc4c81g8sw; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_endpoint_permissions
    ADD CONSTRAINT ukhynxbgl8b4pwpsewc4c81g8sw UNIQUE (http_method, url_pattern);


--
-- Name: agent_role_configs uq_agent_role_master; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_role_configs
    ADD CONSTRAINT uq_agent_role_master UNIQUE (agent_username, role_code);


--
-- Name: api_endpoint_permissions uq_endpoint_permission; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_endpoint_permissions
    ADD CONSTRAINT uq_endpoint_permission UNIQUE (http_method, url_pattern);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: vip_pass_orders vip_pass_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vip_pass_orders
    ADD CONSTRAINT vip_pass_orders_pkey PRIMARY KEY (id);


--
-- Name: vip_point_transactions vip_point_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vip_point_transactions
    ADD CONSTRAINT vip_point_transactions_pkey PRIMARY KEY (id);


--
-- Name: vip_system_configs vip_system_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vip_system_configs
    ADD CONSTRAINT vip_system_configs_pkey PRIMARY KEY (id);


--
-- Name: idx_plat_audit_actor; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_plat_audit_actor ON public.platform_audit_logs USING btree (actor_username);


--
-- Name: idx_plat_audit_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_plat_audit_created ON public.platform_audit_logs USING btree (created_at);


--
-- Name: idx_plat_audit_severity; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_plat_audit_severity ON public.platform_audit_logs USING btree (severity);


--
-- Name: idx_upgrade_req_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_upgrade_req_status ON public.agent_upgrade_requests USING btree (status);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_username; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_username ON public.users USING btree (username);


--
-- Name: users users_parent_agent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_parent_agent_id_fkey FOREIGN KEY (parent_agent_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict mHWDCiAy28yvbdQ66wRViWA9dC2oiGLmt4yb9XoZDlLIFKg3ysxFHN5R9hyXj1K

