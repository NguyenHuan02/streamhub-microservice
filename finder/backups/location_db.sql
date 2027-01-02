--
-- PostgreSQL database dump
--

\restrict VUrrwRImVQwyxcxQ2sxZdwwdJKxis1bzGy6dltJYzKschgB96mTgIRZB5MhdEfD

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

ALTER TABLE IF EXISTS ONLY public.wards DROP CONSTRAINT IF EXISTS wards_province_code_fkey;
ALTER TABLE IF EXISTS ONLY public.hamlets DROP CONSTRAINT IF EXISTS hamlets_ward_code_fkey;
ALTER TABLE IF EXISTS ONLY public.hamlets DROP CONSTRAINT IF EXISTS hamlets_province_code_fkey;
DROP INDEX IF EXISTS public.uq_hamlets_ward_fullname;
DROP INDEX IF EXISTS public.idx_wards_search;
DROP INDEX IF EXISTS public.idx_wards_province;
DROP INDEX IF EXISTS public.idx_wards_postcode;
DROP INDEX IF EXISTS public.idx_provinces_search;
DROP INDEX IF EXISTS public.idx_provinces_country;
DROP INDEX IF EXISTS public.idx_hamlets_ward;
DROP INDEX IF EXISTS public.idx_hamlets_search;
DROP INDEX IF EXISTS public.idx_hamlets_province;
DROP INDEX IF EXISTS public.idx_hamlets_postcode;
ALTER TABLE IF EXISTS ONLY public.wards DROP CONSTRAINT IF EXISTS wards_pkey;
ALTER TABLE IF EXISTS ONLY public.provinces DROP CONSTRAINT IF EXISTS provinces_pkey;
ALTER TABLE IF EXISTS ONLY public.location_sync_logs DROP CONSTRAINT IF EXISTS location_sync_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.hamlets DROP CONSTRAINT IF EXISTS hamlets_pkey;
ALTER TABLE IF EXISTS ONLY public.hamlets DROP CONSTRAINT IF EXISTS hamlets_code_key;
ALTER TABLE IF EXISTS public.location_sync_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.hamlets ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.wards;
DROP TABLE IF EXISTS public.provinces;
DROP SEQUENCE IF EXISTS public.location_sync_logs_id_seq;
DROP TABLE IF EXISTS public.location_sync_logs;
DROP SEQUENCE IF EXISTS public.hamlets_id_seq;
DROP TABLE IF EXISTS public.hamlets;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: hamlets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hamlets (
    id bigint NOT NULL,
    country_code character varying(5) DEFAULT 'VN'::character varying NOT NULL,
    code character varying(40),
    ward_code character varying(15) NOT NULL,
    province_code character varying(10) NOT NULL,
    name character varying(180) NOT NULL,
    hamlet_type character varying(50) DEFAULT 'THÔN'::character varying NOT NULL,
    full_name character varying(220) NOT NULL,
    postcode character varying(10),
    search_text character varying(500),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: hamlets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.hamlets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: hamlets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.hamlets_id_seq OWNED BY public.hamlets.id;


--
-- Name: location_sync_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.location_sync_logs (
    id bigint NOT NULL,
    country_code character varying(5) DEFAULT 'VN'::character varying NOT NULL,
    source character varying(255) NOT NULL,
    dataset_version character varying(50),
    latest_decree character varying(120),
    provinces_count integer DEFAULT 0,
    wards_count integer DEFAULT 0,
    hamlets_count integer DEFAULT 0,
    status character varying(30) NOT NULL,
    message text,
    synced_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: location_sync_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.location_sync_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: location_sync_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.location_sync_logs_id_seq OWNED BY public.location_sync_logs.id;


--
-- Name: provinces; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.provinces (
    code character varying(10) NOT NULL,
    country_code character varying(5) DEFAULT 'VN'::character varying NOT NULL,
    name character varying(150) NOT NULL,
    name_en character varying(150),
    full_name character varying(200) NOT NULL,
    full_name_en character varying(200),
    code_name character varying(150),
    administrative_unit character varying(100),
    postcode_prefix character varying(100),
    default_postcode character varying(10),
    search_text character varying(500),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: wards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wards (
    code character varying(15) NOT NULL,
    country_code character varying(5) DEFAULT 'VN'::character varying NOT NULL,
    province_code character varying(10) NOT NULL,
    name character varying(150) NOT NULL,
    name_en character varying(150),
    full_name character varying(200) NOT NULL,
    full_name_en character varying(200),
    code_name character varying(150),
    administrative_unit character varying(100),
    postcode character varying(10),
    search_text character varying(500),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: hamlets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hamlets ALTER COLUMN id SET DEFAULT nextval('public.hamlets_id_seq'::regclass);


--
-- Name: location_sync_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.location_sync_logs ALTER COLUMN id SET DEFAULT nextval('public.location_sync_logs_id_seq'::regclass);


--
-- Data for Name: hamlets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hamlets (id, country_code, code, ward_code, province_code, name, hamlet_type, full_name, postcode, search_text, is_active, created_at, updated_at) FROM stdin;
1	VN	H-00004-001	00004	01	1	TỔ DÂN PHỐ	Tổ dân phố 1	11120	to dan pho 1 phuong ba dinh 11120	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.91654
2	VN	H-00004-002	00004	01	2	TỔ DÂN PHỐ	Tổ dân phố 2	11120	to dan pho 2 phuong ba dinh 11120	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.92835
3	VN	H-00004-003	00004	01	3	TỔ DÂN PHỐ	Tổ dân phố 3	11120	to dan pho 3 phuong ba dinh 11120	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.92905
4	VN	H-00070-001	00070	01	1	TỔ DÂN PHỐ	Tổ dân phố 1	11024	to dan pho 1 phuong hoan kiem 11024	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.929436
5	VN	H-00070-002	00070	01	2	TỔ DÂN PHỐ	Tổ dân phố 2	11024	to dan pho 2 phuong hoan kiem 11024	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.929847
6	VN	H-00070-003	00070	01	3	TỔ DÂN PHỐ	Tổ dân phố 3	11024	to dan pho 3 phuong hoan kiem 11024	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.93031
7	VN	H-19753-001	19753	46	1	TỔ DÂN PHỐ	Tổ dân phố 1	49133	to dan pho 1 phuong phu xuan 49133	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.931721
8	VN	H-19753-002	19753	46	2	TỔ DÂN PHỐ	Tổ dân phố 2	49133	to dan pho 2 phuong phu xuan 49133	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.932215
9	VN	H-19753-003	19753	46	3	TỔ DÂN PHỐ	Tổ dân phố 3	49133	to dan pho 3 phuong phu xuan 49133	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.933421
10	VN	H-19789-001	19789	46	1	TỔ DÂN PHỐ	Tổ dân phố 1	49135	to dan pho 1 phuong thuan hoa 49135	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.934181
11	VN	H-19789-002	19789	46	2	TỔ DÂN PHỐ	Tổ dân phố 2	49135	to dan pho 2 phuong thuan hoa 49135	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.934664
12	VN	H-19789-003	19789	46	3	TỔ DÂN PHỐ	Tổ dân phố 3	49135	to dan pho 3 phuong thuan hoa 49135	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.935133
13	VN	H-19813-001	19813	46	1	TỔ DÂN PHỐ	Tổ dân phố 1	49131	to dan pho 1 phuong thuy xuan 49131	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.935626
14	VN	H-19813-002	19813	46	2	TỔ DÂN PHỐ	Tổ dân phố 2	49131	to dan pho 2 phuong thuy xuan 49131	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.93596
15	VN	H-19813-003	19813	46	3	TỔ DÂN PHỐ	Tổ dân phố 3	49131	to dan pho 3 phuong thuy xuan 49131	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.936291
16	VN	H-19975-001	19975	46	1	TỔ DÂN PHỐ	Tổ dân phố 1	49620	to dan pho 1 phuong huong thuy 49620	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.936999
17	VN	H-19975-002	19975	46	2	TỔ DÂN PHỐ	Tổ dân phố 2	49620	to dan pho 2 phuong huong thuy 49620	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.937312
18	VN	H-19975-003	19975	46	3	TỔ DÂN PHỐ	Tổ dân phố 3	49620	to dan pho 3 phuong huong thuy 49620	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.937599
19	VN	H-20242-001	20242	48	1	TỔ DÂN PHỐ	Tổ dân phố 1	50206	to dan pho 1 phuong hai chau 50206	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.937931
20	VN	H-20242-002	20242	48	2	TỔ DÂN PHỐ	Tổ dân phố 2	50206	to dan pho 2 phuong hai chau 50206	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.938292
21	VN	H-20242-003	20242	48	3	TỔ DÂN PHỐ	Tổ dân phố 3	50206	to dan pho 3 phuong hai chau 50206	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.938621
22	VN	H-20263-001	20263	48	1	TỔ DÂN PHỐ	Tổ dân phố 1	50414	to dan pho 1 phuong son tra 50414	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.938927
23	VN	H-20263-002	20263	48	2	TỔ DÂN PHỐ	Tổ dân phố 2	50414	to dan pho 2 phuong son tra 50414	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.939268
24	VN	H-20263-003	20263	48	3	TỔ DÂN PHỐ	Tổ dân phố 3	50414	to dan pho 3 phuong son tra 50414	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.939597
25	VN	H-26740-001	26740	79	1	TỔ DÂN PHỐ	Tổ dân phố 1	71016	to dan pho 1 phuong sai gon 71016	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.939905
26	VN	H-26740-002	26740	79	2	TỔ DÂN PHỐ	Tổ dân phố 2	71016	to dan pho 2 phuong sai gon 71016	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.94027
27	VN	H-26740-003	26740	79	3	TỔ DÂN PHỐ	Tổ dân phố 3	71016	to dan pho 3 phuong sai gon 71016	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.940735
28	VN	H-26743-001	26743	79	1	TỔ DÂN PHỐ	Tổ dân phố 1	71009	to dan pho 1 phuong ben thanh 71009	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.941319
29	VN	H-26743-002	26743	79	2	TỔ DÂN PHỐ	Tổ dân phố 2	71009	to dan pho 2 phuong ben thanh 71009	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.941877
30	VN	H-26743-003	26743	79	3	TỔ DÂN PHỐ	Tổ dân phố 3	71009	to dan pho 3 phuong ben thanh 71009	t	2026-11-24 12:01:00.913068	2026-11-24 12:01:00.942214
31	VN	H-18496-790D5F	18496	42	14	THÔN	Thôn 14	46006	thon 14 14 xa huong khe ha tinh 46006	t	2026-12-19 15:29:05.575448	2026-12-19 15:29:05.575448
\.


--
-- Data for Name: location_sync_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.location_sync_logs (id, country_code, source, dataset_version, latest_decree, provinces_count, wards_count, hamlets_count, status, message, synced_at) FROM stdin;
1	VN	LOCAL_BUNDLE	v5.2.0	388/NQ-UBTVQH16	34	3321	30	SUCCESS	Đồng bộ thành công 34 Tỉnh/TP và 3321 Xã/Phường/Đặc khu kèm mã bưu chính.	2026-11-24 12:01:00.945527
\.


--
-- Data for Name: provinces; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.provinces (code, country_code, name, name_en, full_name, full_name_en, code_name, administrative_unit, postcode_prefix, default_postcode, search_text, is_active, created_at, updated_at) FROM stdin;
01	VN	Hà Nội	Hanoi	Thành phố Hà Nội	Hanoi City	ha_noi	Thành phố	10, 11, 12, 13, 14	11120	thanh pho ha noi ha noi hanoi ha noi 10 11 12 13 14	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.920087
04	VN	Cao Bằng	Cao Bang	Tỉnh Cao Bằng	Cao Bang Province	cao_bang	Tỉnh	21	21117	tinh cao bang cao bang cao bang cao bang 21	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.927259
08	VN	Tuyên Quang	Tuyen Quang	Tỉnh Tuyên Quang	Tuyen Quang Province	tuyen_quang	Tỉnh	20, 22	20115	tinh tuyen quang tuyen quang tuyen quang tuyen quang 20 22	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.928328
11	VN	Điện Biên	Dien Bien	Tỉnh Điện Biên	Dien Bien Province	dien_bien	Tỉnh	32	32120	tinh dien bien dien bien dien bien dien bien 32	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.928968
12	VN	Lai Châu	Lai Chau	Tỉnh Lai Châu	Lai Chau Province	lai_chau	Tỉnh	30	30109	tinh lai chau lai chau lai chau lai chau 30	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.929752
14	VN	Sơn La	Son La	Tỉnh Sơn La	Son La Province	son_la	Tỉnh	34	34112	tinh son la son la son la son la 34	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.930307
15	VN	Lào Cai	Lao Cai	Tỉnh Lào Cai	Lao Cai Province	lao_cai	Tỉnh	31, 33	31109	tinh lao cai lao cai lao cai lao cai 31 33	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.930755
19	VN	Thái Nguyên	Thai Nguyen	Tỉnh Thái Nguyên	Thai Nguyen Province	thai_nguyen	Tỉnh	23, 24	23107	tinh thai nguyen thai nguyen thai nguyen thai nguyen 23 24	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.931189
20	VN	Lạng Sơn	Lang Son	Tỉnh Lạng Sơn	Lang Son Province	lang_son	Tỉnh	25	25107	tinh lang son lang son lang son lang son 25	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.931615
22	VN	Quảng Ninh	Quang Ninh	Thành phố Quảng Ninh	Quang Ninh City	quang_ninh	Thành phố	01, 02	01114	thanh pho quang ninh quang ninh quang ninh quang ninh 01 02	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.932047
24	VN	Bắc Ninh	Bac Ninh	Thành phố Bắc Ninh	Bac Ninh City	bac_ninh	Thành phố	16, 26	26122	thanh pho bac ninh bac ninh bac ninh bac ninh 16 26	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.933624
25	VN	Phú Thọ	Phu Tho	Tỉnh Phú Thọ	Phu Tho Province	phu_tho	Tỉnh	15, 35, 36	36111	tinh phu tho phu tho phu tho phu tho 15 35 36	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.934079
31	VN	Hải Phòng	Haiphong	Thành phố Hải Phòng	Haiphong City	hai_phong	Thành phố	03, 04, 05	03128	thanh pho hai phong hai phong haiphong hai phong 03 04 05	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.934675
33	VN	Hưng Yên	Hung Yen	Tỉnh Hưng Yên	Hung Yen Province	hung_yen	Tỉnh	06, 17	17123	tinh hung yen hung yen hung yen hung yen 06 17	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.935086
37	VN	Ninh Bình	Ninh Binh	Tỉnh Ninh Bình	Ninh Binh Province	ninh_binh	Tỉnh	07, 08, 18	18128	tinh ninh binh ninh binh ninh binh ninh binh 07 08 18	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.935534
38	VN	Thanh Hoá	Thanh Hoa	Tỉnh Thanh Hoá	Thanh Hoa Province	thanh_hoa	Tỉnh	40, 41, 42	40106	tinh thanh hoa thanh hoa thanh hoa thanh hoa 40 41 42	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.936337
40	VN	Nghệ An	Nghe An	Tỉnh Nghệ An	Nghe An Province	nghe_an	Tỉnh	43, 44	43132	tinh nghe an nghe an nghe an nghe an 43 44	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.936749
42	VN	Hà Tĩnh	Ha Tinh	Tỉnh Hà Tĩnh	Ha Tinh Province	ha_tinh	Tỉnh	45, 46	45122	tinh ha tinh ha tinh ha tinh ha tinh 45 46	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.937147
44	VN	Quảng Trị	Quang Tri	Tỉnh Quảng Trị	Quang Tri Province	quang_tri	Tỉnh	47, 48	47123	tinh quang tri quang tri quang tri quang tri 47 48	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.937536
46	VN	Huế	Hue	Thành phố Huế	Hue City	hue	Thành phố	49	49133	thanh pho hue hue hue hue 49	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.937921
48	VN	Đà Nẵng	Da Nang	Thành phố Đà Nẵng	Da Nang City	da_nang	Thành phố	50, 51, 52	50611	thanh pho da nang da nang da nang da nang 50 51 52	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.938298
51	VN	Quảng Ngãi	Quang Ngai	Tỉnh Quảng Ngãi	Quang Ngai Province	quang_ngai	Tỉnh	53, 54, 60	53129	tinh quang ngai quang ngai quang ngai quang ngai 53 54 60	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.938726
52	VN	Gia Lai	Gia Lai	Tỉnh Gia Lai	Gia Lai Province	gia_lai	Tỉnh	55, 61, 62	55129	tinh gia lai gia lai gia lai gia lai 55 61 62	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.939147
56	VN	Khánh Hoà	Khanh Hoa	Tỉnh Khánh Hoà	Khanh Hoa Province	khanh_hoa	Tỉnh	57, 59	57134	tinh khanh hoa khanh hoa khanh hoa khanh hoa 57 59	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.939684
66	VN	Đắk Lắk	Dak Lak	Tỉnh Đắk Lắk	Dak Lak Province	dak_lak	Tỉnh	56, 63, 64	56122	tinh dak lak dak lak dak lak dak lak 56 63 64	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.940057
68	VN	Lâm Đồng	Lam Dong	Tỉnh Lâm Đồng	Lam Dong Province	lam_dong	Tỉnh	65, 66, 77	77118	tinh lam dong lam dong lam dong lam dong 65 66 77	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.940463
75	VN	Đồng Nai	Dong Nai	Thành phố Đồng Nai	Dong Nai City	dong_nai	Thành phố	67, 76	67114	thanh pho dong nai dong nai dong nai dong nai 67 76	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.94199
79	VN	Hồ Chí Minh	Ho Chi Minh	Thành phố Hồ Chí Minh	Ho Chi Minh City	ho_chi_minh	Thành phố	70, 71, 72, 73, 74, 75, 78	75123	thanh pho ho chi minh ho chi minh ho chi minh ho chi minh 70 71 72 73 74 75 78	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.943379
80	VN	Tây Ninh	Tay Ninh	Tỉnh Tây Ninh	Tay Ninh Province	tay_ninh	Tỉnh	80, 82, 83	80116	tinh tay ninh tay ninh tay ninh tay ninh 80 82 83	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.944105
82	VN	Đồng Tháp	Dong Thap	Tỉnh Đồng Tháp	Dong Thap Province	dong_thap	Tỉnh	81, 84	84113	tinh dong thap dong thap dong thap dong thap 81 84	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.944542
86	VN	Vĩnh Long	Vinh Long	Tỉnh Vĩnh Long	Vinh Long Province	vinh_long	Tỉnh	85, 86, 87	86111	tinh vinh long vinh long vinh long vinh long 85 86 87	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.944903
91	VN	An Giang	An Giang	Tỉnh An Giang	An Giang Province	an_giang	Tỉnh	90, 91, 92	90112	tinh an giang an giang an giang an giang 90 91 92	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.945261
92	VN	Cần Thơ	Can Tho	Thành phố Cần Thơ	Can Tho City	can_tho	Thành phố	94, 95, 96	94107	thanh pho can tho can tho can tho can tho 94 95 96	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.945619
96	VN	Cà Mau	Ca Mau	Tỉnh Cà Mau	Ca Mau Province	ca_mau	Tỉnh	97, 98	97116	tinh ca mau ca mau ca mau ca mau 97 98	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.946035
\.


--
-- Data for Name: wards; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wards (code, country_code, province_code, name, name_en, full_name, full_name_en, code_name, administrative_unit, postcode, search_text, is_active, created_at, updated_at) FROM stdin;
00004	VN	01	Ba Đình	Ba Dinh	Phường Ba Đình	Ba Dinh Ward	ba_dinh	Phường	11120	phuong ba dinh ba dinh ba dinh ha noi 11120	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.997617
00008	VN	01	Ngọc Hà	Ngoc Ha	Phường Ngọc Hà	Ngoc Ha Ward	ngoc_ha	Phường	11119	phuong ngoc ha ngoc ha ngoc ha ha noi 11119	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.998115
00025	VN	01	Giảng Võ	Giang Vo	Phường Giảng Võ	Giang Vo Ward	giang_vo	Phường	11110	phuong giang vo giang vo giang vo ha noi 11110	t	2026-11-24 12:00:59.81611	2026-11-24 12:00:59.998566
00070	VN	01	Hoàn Kiếm	Hoan Kiem	Phường Hoàn Kiếm	Hoan Kiem Ward	hoan_kiem	Phường	11024	phuong hoan kiem hoan kiem hoan kiem ha noi 11024	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.001304
00082	VN	01	Cửa Nam	Cua Nam	Phường Cửa Nam	Cua Nam Ward	cua_nam	Phường	11018	phuong cua nam cua nam cua nam ha noi 11018	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.001946
00091	VN	01	Phú Thượng	Phu Thuong	Phường Phú Thượng	Phu Thuong Ward	phu_thuong	Phường	11210	phuong phu thuong phu thuong phu thuong ha noi 11210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.002409
00097	VN	01	Hồng Hà	Hong Ha	Phường Hồng Hà	Hong Ha Ward	hong_ha	Phường	11025	phuong hong ha hong ha hong ha ha noi 11025	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.005998
00103	VN	01	Tây Hồ	Tay Ho	Phường Tây Hồ	Tay Ho Ward	tay_ho	Phường	11214	phuong tay ho tay ho tay ho ha noi 11214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.006518
00118	VN	01	Bồ Đề	Bo De	Phường Bồ Đề	Bo De Ward	bo_de	Phường	11813	phuong bo de bo de bo de ha noi 11813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.006921
00127	VN	01	Việt Hưng	Viet Hung	Phường Việt Hưng	Viet Hung Ward	viet_hung	Phường	11806	phuong viet hung viet hung viet hung ha noi 11806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.011818
00136	VN	01	Phúc Lợi	Phuc Loi	Phường Phúc Lợi	Phuc Loi Ward	phuc_loi	Phường	11817	phuong phuc loi phuc loi phuc loi ha noi 11817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.012385
00145	VN	01	Long Biên	Long Bien	Phường Long Biên	Long Bien Ward	long_bien	Phường	11814	phuong long bien long bien long bien ha noi 11814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.012835
00160	VN	01	Nghĩa Đô	Nghia Do	Phường Nghĩa Đô	Nghia Do Ward	nghia_do	Phường	11307	phuong nghia do nghia do nghia do ha noi 11307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.013155
00166	VN	01	Cầu Giấy	Cau Giay	Phường Cầu Giấy	Cau Giay Ward	cau_giay	Phường	11314	phuong cau giay cau giay cau giay ha noi 11314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.01349
00175	VN	01	Yên Hoà	Yen Hoa	Phường Yên Hoà	Yen Hoa Ward	yen_hoa	Phường	11312	phuong yen hoa yen hoa yen hoa ha noi 11312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.013842
00190	VN	01	Ô Chợ Dừa	O Cho Dua	Phường Ô Chợ Dừa	O Cho Dua Ward	o_cho_dua	Phường	11511	phuong o cho dua o cho dua o cho dua ha noi 11511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.01454
00199	VN	01	Láng	Lang	Phường Láng	Lang Ward	lang	Phường	11528	phuong lang lang lang ha noi 11528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.015208
00226	VN	01	Văn Miếu - Quốc Tử Giám	Van Mieu - Quoc Tu Giam	Phường Văn Miếu - Quốc Tử Giám	Van Mieu - Quoc Tu Giam Ward	van_mieu_quoc_tu_giam	Phường	11508	phuong van mieu quoc tu giam van mieu quoc tu giam van mieu quoc tu giam ha noi 11508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.015712
00229	VN	01	Kim Liên	Kim Lien	Phường Kim Liên	Kim Lien Ward	kim_lien	Phường	11520	phuong kim lien kim lien kim lien ha noi 11520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.016127
00235	VN	01	Đống Đa	Dong Da	Phường Đống Đa	Dong Da Ward	dong_da	Phường	11527	phuong dong da dong da dong da ha noi 11527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.016464
00256	VN	01	Hai Bà Trưng	Hai Ba Trung	Phường Hai Bà Trưng	Hai Ba Trung Ward	hai_ba_trung	Phường	11626	phuong hai ba trung hai ba trung hai ba trung ha noi 11626	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.016855
00283	VN	01	Vĩnh Tuy	Vinh Tuy	Phường Vĩnh Tuy	Vinh Tuy Ward	vinh_tuy	Phường	11622	phuong vinh tuy vinh tuy vinh tuy ha noi 11622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.017211
00292	VN	01	Bạch Mai	Bach Mai	Phường Bạch Mai	Bach Mai Ward	bach_mai	Phường	11618	phuong bach mai bach mai bach mai ha noi 11618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.017609
00301	VN	01	Vĩnh Hưng	Vinh Hung	Phường Vĩnh Hưng	Vinh Hung Ward	vinh_hung	Phường	11712	phuong vinh hung vinh hung vinh hung ha noi 11712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.017954
00316	VN	01	Định Công	Dinh Cong	Phường Định Công	Dinh Cong Ward	dinh_cong	Phường	11717	phuong dinh cong dinh cong dinh cong ha noi 11717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.018277
00322	VN	01	Tương Mai	Tuong Mai	Phường Tương Mai	Tuong Mai Ward	tuong_mai	Phường	11715	phuong tuong mai tuong mai tuong mai ha noi 11715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.018584
00328	VN	01	Lĩnh Nam	Linh Nam	Phường Lĩnh Nam	Linh Nam Ward	linh_nam	Phường	11709	phuong linh nam linh nam linh nam ha noi 11709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.018901
00331	VN	01	Hoàng Mai	Hoang Mai	Phường Hoàng Mai	Hoang Mai Ward	hoang_mai	Phường	11720	phuong hoang mai hoang mai hoang mai ha noi 11720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.019211
00337	VN	01	Hoàng Liệt	Hoang Liet	Phường Hoàng Liệt	Hoang Liet Ward	hoang_liet	Phường	11719	phuong hoang liet hoang liet hoang liet ha noi 11719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.01954
00340	VN	01	Yên Sở	Yen So	Phường Yên Sở	Yen So Ward	yen_so	Phường	11707	phuong yen so yen so yen so ha noi 11707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.019908
00352	VN	01	Phương Liệt	Phuong Liet	Phường Phương Liệt	Phuong Liet Ward	phuong_liet	Phường	11412	phuong phuong liet phuong liet phuong liet ha noi 11412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.020242
00364	VN	01	Khương Đình	Khuong Dinh	Phường Khương Đình	Khuong Dinh Ward	khuong_dinh	Phường	11410	phuong khuong dinh khuong dinh khuong dinh ha noi 11410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.02061
00367	VN	01	Thanh Xuân	Thanh Xuan	Phường Thanh Xuân	Thanh Xuan Ward	thanh_xuan	Phường	11417	phuong thanh xuan thanh xuan thanh xuan ha noi 11417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.021096
00376	VN	01	Sóc Sơn	Soc Son	Xã Sóc Sơn	Soc Son Commune	soc_son	Xã	12206	xa soc son soc son soc son ha noi 12206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.021493
00382	VN	01	Kim Anh	Kim Anh	Xã Kim Anh	Kim Anh Commune	kim_anh	Xã	12234	xa kim anh kim anh kim anh ha noi 12234	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.021846
00385	VN	01	Trung Giã	Trung Gia	Xã Trung Giã	Trung Gia Commune	trung_gia	Xã	12210	xa trung gia trung gia trung gia ha noi 12210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.022193
00430	VN	01	Đa Phúc	Da Phuc	Xã Đa Phúc	Da Phuc Commune	da_phuc	Xã	12232	xa da phuc da phuc da phuc ha noi 12232	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.022538
00433	VN	01	Nội Bài	Noi Bai	Xã Nội Bài	Noi Bai Commune	noi_bai	Xã	12233	xa noi bai noi bai noi bai ha noi 12233	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.022888
00454	VN	01	Đông Anh	Dong Anh	Xã Đông Anh	Dong Anh Commune	dong_anh	Xã	12306	xa dong anh dong anh dong anh ha noi 12306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.02355
00466	VN	01	Phúc Thịnh	Phuc Thinh	Xã Phúc Thịnh	Phuc Thinh Commune	phuc_thinh	Xã	12331	xa phuc thinh phuc thinh phuc thinh ha noi 12331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.024018
00475	VN	01	Thư Lâm	Thu Lam	Xã Thư Lâm	Thu Lam Commune	thu_lam	Xã	12330	xa thu lam thu lam thu lam ha noi 12330	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.024371
00493	VN	01	Thiên Lộc	Thien Loc	Xã Thiên Lộc	Thien Loc Commune	thien_loc	Xã	12332	xa thien loc thien loc thien loc ha noi 12332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.024712
00508	VN	01	Vĩnh Thanh	Vinh Thanh	Xã Vĩnh Thanh	Vinh Thanh Commune	vinh_thanh	Xã	12333	xa vinh thanh vinh thanh vinh thanh ha noi 12333	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.025038
00541	VN	01	Phù Đổng	Phu Dong	Xã Phù Đổng	Phu Dong Commune	phu_dong	Xã	12413	xa phu dong phu dong phu dong ha noi 12413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.025373
00562	VN	01	Thuận An	Thuan An	Xã Thuận An	Thuan An Commune	thuan_an	Xã	12429	xa thuan an thuan an thuan an ha noi 12429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.025711
00565	VN	01	Gia Lâm	Gia Lam	Xã Gia Lâm	Gia Lam Commune	gia_lam	Xã	12428	xa gia lam gia lam gia lam ha noi 12428	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.026061
00577	VN	01	Bát Tràng	Bat Trang	Xã Bát Tràng	Bat Trang Commune	bat_trang	Xã	12423	xa bat trang bat trang bat trang ha noi 12423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.026391
00592	VN	01	Từ Liêm	Tu Liem	Phường Từ Liêm	Tu Liem Ward	tu_liem	Phường	12016	phuong tu liem tu liem tu liem ha noi 12016	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.026698
00598	VN	01	Thượng Cát	Thuong Cat	Phường Thượng Cát	Thuong Cat Ward	thuong_cat	Phường	11912	phuong thuong cat thuong cat thuong cat ha noi 11912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.02702
00602	VN	01	Đông Ngạc	Dong Ngac	Phường Đông Ngạc	Dong Ngac Ward	dong_ngac	Phường	11909	phuong dong ngac dong ngac dong ngac ha noi 11909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.027412
00611	VN	01	Xuân Đỉnh	Xuan Dinh	Phường Xuân Đỉnh	Xuan Dinh Ward	xuan_dinh	Phường	11908	phuong xuan dinh xuan dinh xuan dinh ha noi 11908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.027866
00613	VN	01	Tây Tựu	Tay Tuu	Phường Tây Tựu	Tay Tuu Ward	tay_tuu	Phường	11914	phuong tay tuu tay tuu tay tuu ha noi 11914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.028236
00619	VN	01	Phú Diễn	Phu Dien	Phường Phú Diễn	Phu Dien Ward	phu_dien	Phường	11916	phuong phu dien phu dien phu dien ha noi 11916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.02864
00622	VN	01	Xuân Phương	Xuan Phuong	Phường Xuân Phương	Xuan Phuong Ward	xuan_phuong	Phường	12008	phuong xuan phuong xuan phuong xuan phuong ha noi 12008	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.029016
00634	VN	01	Tây Mỗ	Tay Mo	Phường Tây Mỗ	Tay Mo Ward	tay_mo	Phường	12009	phuong tay mo tay mo tay mo ha noi 12009	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.029396
00637	VN	01	Đại Mỗ	Dai Mo	Phường Đại Mỗ	Dai Mo Ward	dai_mo	Phường	12010	phuong dai mo dai mo dai mo ha noi 12010	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.029744
00640	VN	01	Thanh Trì	Thanh Tri	Xã Thanh Trì	Thanh Tri Commune	thanh_tri	Xã	12522	xa thanh tri thanh tri thanh tri ha noi 12522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.030107
00643	VN	01	Thanh Liệt	Thanh Liet	Phường Thanh Liệt	Thanh Liet Ward	thanh_liet	Phường	12510	phuong thanh liet thanh liet thanh liet ha noi 12510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.030467
00664	VN	01	Đại Thanh	Dai Thanh	Xã Đại Thanh	Dai Thanh Commune	dai_thanh	Xã	12523	xa dai thanh dai thanh dai thanh ha noi 12523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.030855
00679	VN	01	Ngọc Hồi	Ngoc Hoi	Xã Ngọc Hồi	Ngoc Hoi Commune	ngoc_hoi	Xã	12516	xa ngoc hoi ngoc hoi ngoc hoi ha noi 12516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.031222
00685	VN	01	Nam Phù	Nam Phu	Xã Nam Phù	Nam Phu Commune	nam_phu	Xã	12524	xa nam phu nam phu nam phu ha noi 12524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.03175
04930	VN	01	Yên Xuân	Yen Xuan	Xã Yên Xuân	Yen Xuan Commune	yen_xuan	Xã	13132	xa yen xuan yen xuan yen xuan ha noi 13132	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.032068
08974	VN	01	Quang Minh	Quang Minh	Xã Quang Minh	Quang Minh Commune	quang_minh	Xã	12907	xa quang minh quang minh quang minh ha noi 12907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.034474
08980	VN	01	Yên Lãng	Yen Lang	Xã Yên Lãng	Yen Lang Commune	yen_lang	Xã	12924	xa yen lang yen lang yen lang ha noi 12924	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.034874
08995	VN	01	Tiến Thắng	Tien Thang	Xã Tiến Thắng	Tien Thang Commune	tien_thang	Xã	12912	xa tien thang tien thang tien thang ha noi 12912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.035209
09022	VN	01	Mê Linh	Me Linh	Xã Mê Linh	Me Linh Commune	me_linh	Xã	12923	xa me linh me linh me linh ha noi 12923	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.035569
09552	VN	01	Kiến Hưng	Kien Hung	Phường Kiến Hưng	Kien Hung Ward	kien_hung	Phường	12121	phuong kien hung kien hung kien hung ha noi 12121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.035939
09556	VN	01	Hà Đông	Ha Dong	Phường Hà Đông	Ha Dong Ward	ha_dong	Phường	12123	phuong ha dong ha dong ha dong ha noi 12123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.036266
09562	VN	01	Yên Nghĩa	Yen Nghia	Phường Yên Nghĩa	Yen Nghia Ward	yen_nghia	Phường	12116	phuong yen nghia yen nghia yen nghia ha noi 12116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.03657
09568	VN	01	Phú Lương	Phu Luong	Phường Phú Lương	Phu Luong Ward	phu_luong	Phường	12120	phuong phu luong phu luong phu luong ha noi 12120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.03688
09574	VN	01	Sơn Tây	Son Tay	Phường Sơn Tây	Son Tay Ward	son_tay	Phường	12721	phuong son tay son tay son tay ha noi 12721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.037197
09604	VN	01	Tùng Thiện	Tung Thien	Phường Tùng Thiện	Tung Thien Ward	tung_thien	Phường	12722	phuong tung thien tung thien tung thien ha noi 12722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.037521
09616	VN	01	Đoài Phương	Doai Phuong	Xã Đoài Phương	Doai Phuong Commune	doai_phuong	Xã	12723	xa doai phuong doai phuong doai phuong ha noi 12723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.037826
09619	VN	01	Quảng Oai	Quang Oai	Xã Quảng Oai	Quang Oai Commune	quang_oai	Xã	12637	xa quang oai quang oai quang oai ha noi 12637	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.038133
09634	VN	01	Cổ Đô	Co Do	Xã Cổ Đô	Co Do Commune	co_do	Xã	12614	xa co do co do co do ha noi 12614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.038453
09661	VN	01	Minh Châu	Minh Chau	Xã Minh Châu	Minh Chau Commune	minh_chau	Xã	12608	xa minh chau minh chau minh chau ha noi 12608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.038794
09664	VN	01	Vật Lại	Vat Lai	Xã Vật Lại	Vat Lai Commune	vat_lai	Xã	12620	xa vat lai vat lai vat lai ha noi 12620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.039121
09676	VN	01	Bất Bạt	Bat Bat	Xã Bất Bạt	Bat Bat Commune	bat_bat	Xã	12638	xa bat bat bat bat bat bat ha noi 12638	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.039639
09694	VN	01	Suối Hai	Suoi Hai	Xã Suối Hai	Suoi Hai Commune	suoi_hai	Xã	12639	xa suoi hai suoi hai suoi hai ha noi 12639	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.039967
09700	VN	01	Ba Vì	Ba Vi	Xã Ba Vì	Ba Vi Commune	ba_vi	Xã	12629	xa ba vi ba vi ba vi ha noi 12629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.040295
09706	VN	01	Yên Bài	Yen Bai	Xã Yên Bài	Yen Bai Commune	yen_bai	Xã	12630	xa yen bai yen bai yen bai ha noi 12630	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.045407
09715	VN	01	Phúc Thọ	Phuc Tho	Xã Phúc Thọ	Phuc Tho Commune	phuc_tho	Xã	12806	xa phuc tho phuc tho phuc tho ha noi 12806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.045885
09739	VN	01	Phúc Lộc	Phuc Loc	Xã Phúc Lộc	Phuc Loc Commune	phuc_loc	Xã	12829	xa phuc loc phuc loc phuc loc ha noi 12829	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.0462
09772	VN	01	Hát Môn	Hat Mon	Xã Hát Môn	Hat Mon Commune	hat_mon	Xã	12810	xa hat mon hat mon hat mon ha noi 12810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.046511
09784	VN	01	Đan Phượng	Dan Phuong	Xã Đan Phượng	Dan Phuong Commune	dan_phuong	Xã	13007	xa dan phuong dan phuong dan phuong ha noi 13007	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.046824
09787	VN	01	Liên Minh	Lien Minh	Xã Liên Minh	Lien Minh Commune	lien_minh	Xã	13023	xa lien minh lien minh lien minh ha noi 13023	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.047124
09817	VN	01	Ô Diên	O Dien	Xã Ô Diên	O Dien Commune	o_dien	Xã	13022	xa o dien o dien o dien ha noi 13022	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.047576
09832	VN	01	Hoài Đức	Hoai Duc	Xã Hoài Đức	Hoai Duc Commune	hoai_duc	Xã	13226	xa hoai duc hoai duc hoai duc ha noi 13226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.047962
09856	VN	01	Dương Hoà	Duong Hoa	Xã Dương Hoà	Duong Hoa Commune	duong_hoa	Xã	13227	xa duong hoa duong hoa duong hoa ha noi 13227	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.048484
09871	VN	01	Sơn Đồng	Son Dong	Xã Sơn Đồng	Son Dong Commune	son_dong	Xã	13224	xa son dong son dong son dong ha noi 13224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.048826
09877	VN	01	An Khánh	An Khanh	Xã An Khánh	An Khanh Commune	an_khanh	Xã	13219	xa an khanh an khanh an khanh ha noi 13219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.049221
09886	VN	01	Dương Nội	Duong Noi	Phường Dương Nội	Duong Noi Ward	duong_noi	Phường	12114	phuong duong noi duong noi duong noi ha noi 12114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.049692
09895	VN	01	Quốc Oai	Quoc Oai	Xã Quốc Oai	Quoc Oai Commune	quoc_oai	Xã	13306	xa quoc oai quoc oai quoc oai ha noi 13306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.050015
09910	VN	01	Kiều Phú	Kieu Phu	Xã Kiều Phú	Kieu Phu Commune	kieu_phu	Xã	13327	xa kieu phu kieu phu kieu phu ha noi 13327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.050415
09931	VN	01	Hưng Đạo	Hung Dao	Xã Hưng Đạo	Hung Dao Commune	hung_dao	Xã	13325	xa hung dao hung dao hung dao ha noi 13325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.050775
09952	VN	01	Phú Cát	Phu Cat	Xã Phú Cát	Phu Cat Commune	phu_cat	Xã	13314	xa phu cat phu cat phu cat ha noi 13314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.051084
09955	VN	01	Thạch Thất	Thach That	Xã Thạch Thất	Thach That Commune	thach_that	Xã	13129	xa thach that thach that thach that ha noi 13129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.051392
09982	VN	01	Hạ Bằng	Ha Bang	Xã Hạ Bằng	Ha Bang Commune	ha_bang	Xã	13117	xa ha bang ha bang ha bang ha noi 13117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.051683
09988	VN	01	Hoà Lạc	Hoa Lac	Xã Hoà Lạc	Hoa Lac Commune	hoa_lac	Xã	13131	xa hoa lac hoa lac hoa lac ha noi 13131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.051985
10003	VN	01	Tây Phương	Tay Phuong	Xã Tây Phương	Tay Phuong Commune	tay_phuong	Xã	13130	xa tay phuong tay phuong tay phuong ha noi 13130	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.052271
10015	VN	01	Chương Mỹ	Chuong My	Phường Chương Mỹ	Chuong My Ward	chuong_my	Phường	13438	phuong chuong my chuong my chuong my ha noi 13438	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.052566
10030	VN	01	Phú Nghĩa	Phu Nghia	Xã Phú Nghĩa	Phu Nghia Commune	phu_nghia	Xã	13411	xa phu nghia phu nghia phu nghia ha noi 13411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.052873
10045	VN	01	Xuân Mai	Xuan Mai	Xã Xuân Mai	Xuan Mai Commune	xuan_mai	Xã	13417	xa xuan mai xuan mai xuan mai ha noi 13417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.053199
10072	VN	01	Quảng Bị	Quang Bi	Xã Quảng Bị	Quang Bi Commune	quang_bi	Xã	13432	xa quang bi quang bi quang bi ha noi 13432	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.053488
10081	VN	01	Trần Phú	Tran Phu	Xã Trần Phú	Tran Phu Commune	tran_phu	Xã	13423	xa tran phu tran phu tran phu ha noi 13423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.053787
10096	VN	01	Hoà Phú	Hoa Phu	Xã Hoà Phú	Hoa Phu Commune	hoa_phu	Xã	13427	xa hoa phu hoa phu hoa phu ha noi 13427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.054081
10114	VN	01	Thanh Oai	Thanh Oai	Xã Thanh Oai	Thanh Oai Commune	thanh_oai	Xã	13527	xa thanh oai thanh oai thanh oai ha noi 13527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.054371
10126	VN	01	Bình Minh	Binh Minh	Xã Bình Minh	Binh Minh Commune	binh_minh	Xã	13512	xa binh minh binh minh binh minh ha noi 13512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.054682
10144	VN	01	Tam Hưng	Tam Hung	Xã Tam Hưng	Tam Hung Commune	tam_hung	Xã	13510	xa tam hung tam hung tam hung ha noi 13510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.054984
10180	VN	01	Dân Hoà	Dan Hoa	Xã Dân Hoà	Dan Hoa Commune	dan_hoa	Xã	13521	xa dan hoa dan hoa dan hoa ha noi 13521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.055286
10183	VN	01	Thường Tín	Thuong Tin	Xã Thường Tín	Thuong Tin Commune	thuong_tin	Xã	13606	xa thuong tin thuong tin thuong tin ha noi 13606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.055588
10210	VN	01	Hồng Vân	Hong Van	Xã Hồng Vân	Hong Van Commune	hong_van	Xã	13611	xa hong van hong van hong van ha noi 13611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.055886
10231	VN	01	Thượng Phúc	Thuong Phuc	Xã Thượng Phúc	Thuong Phuc Commune	thuong_phuc	Xã	13635	xa thuong phuc thuong phuc thuong phuc ha noi 13635	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.056196
10237	VN	01	Chương Dương	Chuong Duong	Xã Chương Dương	Chuong Duong Commune	chuong_duong	Xã	13632	xa chuong duong chuong duong chuong duong ha noi 13632	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.0565
10273	VN	01	Phú Xuyên	Phu Xuyen	Xã Phú Xuyên	Phu Xuyen Commune	phu_xuyen	Xã	13906	xa phu xuyen phu xuyen phu xuyen ha noi 13906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.056829
10279	VN	01	Phượng Dực	Phuong Duc	Xã Phượng Dực	Phuong Duc Commune	phuong_duc	Xã	13921	xa phuong duc phuong duc phuong duc ha noi 13921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.057268
10330	VN	01	Chuyên Mỹ	Chuyen My	Xã Chuyên Mỹ	Chuyen My Commune	chuyen_my	Xã	13926	xa chuyen my chuyen my chuyen my ha noi 13926	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.062718
10342	VN	01	Đại Xuyên	Dai Xuyen	Xã Đại Xuyên	Dai Xuyen Commune	dai_xuyen	Xã	13930	xa dai xuyen dai xuyen dai xuyen ha noi 13930	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.063307
10354	VN	01	Vân Đình	Van Dinh	Xã Vân Đình	Van Dinh Commune	van_dinh	Xã	13806	xa van dinh van dinh van dinh ha noi 13806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.063793
10369	VN	01	Ứng Thiên	Ung Thien	Xã Ứng Thiên	Ung Thien Commune	ung_thien	Xã	13835	xa ung thien ung thien ung thien ha noi 13835	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.064162
10402	VN	01	Ứng Hoà	Ung Hoa	Xã Ứng Hoà	Ung Hoa Commune	ung_hoa	Xã	13837	xa ung hoa ung hoa ung hoa ha noi 13837	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.064573
10417	VN	01	Hoà Xá	Hoa Xa	Xã Hoà Xá	Hoa Xa Commune	hoa_xa	Xã	13836	xa hoa xa hoa xa hoa xa ha noi 13836	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.065059
10441	VN	01	Mỹ Đức	My Duc	Xã Mỹ Đức	My Duc Commune	my_duc	Xã	13728	xa my duc my duc my duc ha noi 13728	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.065453
10459	VN	01	Phúc Sơn	Phuc Son	Xã Phúc Sơn	Phuc Son Commune	phuc_son	Xã	13729	xa phuc son phuc son phuc son ha noi 13729	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.06603
10465	VN	01	Hồng Sơn	Hong Son	Xã Hồng Sơn	Hong Son Commune	hong_son	Xã	13718	xa hong son hong son hong son ha noi 13718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.066521
10489	VN	01	Hương Sơn	Huong Son	Xã Hương Sơn	Huong Son Commune	huong_son	Xã	13723	xa huong son huong son huong son ha noi 13723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.066992
01273	VN	04	Thục Phán	Thuc Phan	Phường Thục Phán	Thuc Phan Ward	thuc_phan	Phường	21117	phuong thuc phan thuc phan thuc phan cao bang 21117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.067296
01279	VN	04	Nùng Trí Cao	Nung Tri Cao	Phường Nùng Trí Cao	Nung Tri Cao Ward	nung_tri_cao	Phường	21118	phuong nung tri cao nung tri cao nung tri cao cao bang 21118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.067701
01288	VN	04	Tân Giang	Tan Giang	Phường Tân Giang	Tan Giang Ward	tan_giang	Phường	21112	phuong tan giang tan giang tan giang cao bang 21112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.068073
01290	VN	04	Bảo Lâm	Bao Lam	Xã Bảo Lâm	Bao Lam Commune	bao_lam	Xã	21420	xa bao lam bao lam bao lam cao bang 21420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.068411
01294	VN	04	Lý Bôn	Ly Bon	Xã Lý Bôn	Ly Bon Commune	ly_bon	Xã	21410	xa ly bon ly bon ly bon cao bang 21410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.068762
01297	VN	04	Nam Quang	Nam Quang	Xã Nam Quang	Nam Quang Commune	nam_quang	Xã	21414	xa nam quang nam quang nam quang cao bang 21414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.069088
01304	VN	04	Quảng Lâm	Quang Lam	Xã Quảng Lâm	Quang Lam Commune	quang_lam	Xã	21416	xa quang lam quang lam quang lam cao bang 21416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.069385
01318	VN	04	Yên Thổ	Yen Tho	Xã Yên Thổ	Yen Tho Commune	yen_tho	Xã	21418	xa yen tho yen tho yen tho cao bang 21418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.069669
01321	VN	04	Bảo Lạc	Bao Lac	Xã Bảo Lạc	Bao Lac Commune	bao_lac	Xã	21356	xa bao lac bao lac bao lac cao bang 21356	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.069947
01324	VN	04	Cốc Pàng	Coc Pang	Xã Cốc Pàng	Coc Pang Commune	coc_pang	Xã	21359	xa coc pang coc pang coc pang cao bang 21359	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.070265
01327	VN	04	Cô Ba	Co Ba	Xã Cô Ba	Co Ba Commune	co_ba	Xã	21357	xa co ba co ba co ba cao bang 21357	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.07066
01336	VN	04	Khánh Xuân	Khanh Xuan	Xã Khánh Xuân	Khanh Xuan Commune	khanh_xuan	Xã	21372	xa khanh xuan khanh xuan khanh xuan cao bang 21372	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.07101
01339	VN	04	Xuân Trường	Xuan Truong	Xã Xuân Trường	Xuan Truong Commune	xuan_truong	Xã	21370	xa xuan truong xuan truong xuan truong cao bang 21370	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.071355
01351	VN	04	Hưng Đạo	Hung Dao	Xã Hưng Đạo	Hung Dao Commune	hung_dao	Xã	21363	xa hung dao hung dao hung dao cao bang 21363	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.07164
01354	VN	04	Huy Giáp	Huy Giap	Xã Huy Giáp	Huy Giap Commune	huy_giap	Xã	21368	xa huy giap huy giap huy giap cao bang 21368	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.072008
01360	VN	04	Sơn Lộ	Son Lo	Xã Sơn Lộ	Son Lo Commune	son_lo	Xã	21365	xa son lo son lo son lo cao bang 21365	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.072385
01363	VN	04	Thông Nông	Thong Nong	Xã Thông Nông	Thong Nong Commune	thong_nong	Xã	21225	xa thong nong thong nong thong nong cao bang 21225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.072676
01366	VN	04	Cần Yên	Can Yen	Xã Cần Yên	Can Yen Commune	can_yen	Xã	21229	xa can yen can yen can yen cao bang 21229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.072956
01387	VN	04	Thanh Long	Thanh Long	Xã Thanh Long	Thanh Long Commune	thanh_long	Xã	21233	xa thanh long thanh long thanh long cao bang 21233	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.07323
01392	VN	04	Trường Hà	Truong Ha	Xã Trường Hà	Truong Ha Commune	truong_ha	Xã	21214	xa truong ha truong ha truong ha cao bang 21214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.073535
01393	VN	04	Lũng Nặm	Lung Nam	Xã Lũng Nặm	Lung Nam Commune	lung_nam	Xã	21212	xa lung nam lung nam lung nam cao bang 21212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.073822
01414	VN	04	Tổng Cọt	Tong Cot	Xã Tổng Cọt	Tong Cot Commune	tong_cot	Xã	21224	xa tong cot tong cot tong cot cao bang 21224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.076282
01438	VN	04	Hà Quảng	Ha Quang	Xã Hà Quảng	Ha Quang Commune	ha_quang	Xã	21226	xa ha quang ha quang ha quang cao bang 21226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.076588
01447	VN	04	Trà Lĩnh	Tra Linh	Xã Trà Lĩnh	Tra Linh Commune	tra_linh	Xã	21826	xa tra linh tra linh tra linh cao bang 21826	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.076906
01456	VN	04	Quang Hán	Quang Han	Xã Quang Hán	Quang Han Commune	quang_han	Xã	21830	xa quang han quang han quang han cao bang 21830	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.07724
01465	VN	04	Quang Trung	Quang Trung	Xã Quang Trung	Quang Trung Commune	quang_trung	Xã	21828	xa quang trung quang trung quang trung cao bang 21828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.077859
01477	VN	04	Trùng Khánh	Trung Khanh	Xã Trùng Khánh	Trung Khanh Commune	trung_khanh	Xã	21806	xa trung khanh trung khanh trung khanh cao bang 21806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.078154
01489	VN	04	Đình Phong	Dinh Phong	Xã Đình Phong	Dinh Phong Commune	dinh_phong	Xã	21808	xa dinh phong dinh phong dinh phong cao bang 21808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.078429
01501	VN	04	Đàm Thuỷ	Dam Thuy	Xã Đàm Thuỷ	Dam Thuy Commune	dam_thuy	Xã	21825	xa dam thuy dam thuy dam thuy cao bang 21825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.078773
01525	VN	04	Đoài Dương	Doai Duong	Xã Đoài Dương	Doai Duong Commune	doai_duong	Xã	21818	xa doai duong doai duong doai duong cao bang 21818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.079063
01537	VN	04	Lý Quốc	Ly Quoc	Xã Lý Quốc	Ly Quoc Commune	ly_quoc	Xã	21709	xa ly quoc ly quoc ly quoc cao bang 21709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.07938
01552	VN	04	Quang Long	Quang Long	Xã Quang Long	Quang Long Commune	quang_long	Xã	21707	xa quang long quang long quang long cao bang 21707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.079673
01558	VN	04	Hạ Lang	Ha Lang	Xã Hạ Lang	Ha Lang Commune	ha_lang	Xã	21720	xa ha lang ha lang ha lang cao bang 21720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.079955
01561	VN	04	Vinh Quý	Vinh Quy	Xã Vinh Quý	Vinh Quy Commune	vinh_quy	Xã	21715	xa vinh quy vinh quy vinh quy cao bang 21715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.080245
01576	VN	04	Quảng Uyên	Quang Uyen	Xã Quảng Uyên	Quang Uyen Commune	quang_uyen	Xã	21906	xa quang uyen quang uyen quang uyen cao bang 21906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.080519
01594	VN	04	Độc Lập	Doc Lap	Xã Độc Lập	Doc Lap Commune	doc_lap	Xã	21907	xa doc lap doc lap doc lap cao bang 21907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.080795
01618	VN	04	Hạnh Phúc	Hanh Phuc	Xã Hạnh Phúc	Hanh Phuc Commune	hanh_phuc	Xã	21918	xa hanh phuc hanh phuc hanh phuc cao bang 21918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.081069
01636	VN	04	Bế Văn Đàn	Be Van Dan	Xã Bế Văn Đàn	Be Van Dan Commune	be_van_dan	Xã	21926	xa be van dan be van dan be van dan cao bang 21926	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.08139
01648	VN	04	Phục Hoà	Phuc Hoa	Xã Phục Hoà	Phuc Hoa Commune	phuc_hoa	Xã	21665	xa phuc hoa phuc hoa phuc hoa cao bang 21665	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.081663
01654	VN	04	Hoà An	Hoa An	Xã Hoà An	Hoa An Commune	hoa_an	Xã	21177	xa hoa an hoa an hoa an cao bang 21177	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.081963
01660	VN	04	Nam Tuấn	Nam Tuan	Xã Nam Tuấn	Nam Tuan Commune	nam_tuan	Xã	21157	xa nam tuan nam tuan nam tuan cao bang 21157	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.084146
01699	VN	04	Nguyễn Huệ	Nguyen Hue	Xã Nguyễn Huệ	Nguyen Hue Commune	nguyen_hue	Xã	21172	xa nguyen hue nguyen hue nguyen hue cao bang 21172	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.084824
01708	VN	04	Bạch Đằng	Bach Dang	Xã Bạch Đằng	Bach Dang Commune	bach_dang	Xã	21166	xa bach dang bach dang bach dang cao bang 21166	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.085212
01726	VN	04	Nguyên Bình	Nguyen Binh	Xã Nguyên Bình	Nguyen Binh Commune	nguyen_binh	Xã	21506	xa nguyen binh nguyen binh nguyen binh cao bang 21506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.085575
01729	VN	04	Tĩnh Túc	Tinh Tuc	Xã Tĩnh Túc	Tinh Tuc Commune	tinh_tuc	Xã	21514	xa tinh tuc tinh tuc tinh tuc cao bang 21514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.085897
01738	VN	04	Ca Thành	Ca Thanh	Xã Ca Thành	Ca Thanh Commune	ca_thanh	Xã	21512	xa ca thanh ca thanh ca thanh cao bang 21512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.086916
01747	VN	04	Minh Tâm	Minh Tam	Xã Minh Tâm	Minh Tam Commune	minh_tam	Xã	21524	xa minh tam minh tam minh tam cao bang 21524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.089157
01768	VN	04	Phan Thanh	Phan Thanh	Xã Phan Thanh	Phan Thanh Commune	phan_thanh	Xã	21516	xa phan thanh phan thanh phan thanh cao bang 21516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.089748
01774	VN	04	Tam Kim	Tam Kim	Xã Tam Kim	Tam Kim Commune	tam_kim	Xã	21520	xa tam kim tam kim tam kim cao bang 21520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.092118
01777	VN	04	Thành Công	Thanh Cong	Xã Thành Công	Thanh Cong Commune	thanh_cong	Xã	21517	xa thanh cong thanh cong thanh cong cao bang 21517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.092685
01786	VN	04	Đông Khê	Dong Khe	Xã Đông Khê	Dong Khe Commune	dong_khe	Xã	21606	xa dong khe dong khe dong khe cao bang 21606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.093224
01789	VN	04	Canh Tân	Canh Tan	Xã Canh Tân	Canh Tan Commune	canh_tan	Xã	21614	xa canh tan canh tan canh tan cao bang 21614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.093609
01792	VN	04	Kim Đồng	Kim Dong	Xã Kim Đồng	Kim Dong Commune	kim_dong	Xã	21613	xa kim dong kim dong kim dong cao bang 21613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.093967
01795	VN	04	Minh Khai	Minh Khai	Xã Minh Khai	Minh Khai Commune	minh_khai	Xã	21615	xa minh khai minh khai minh khai cao bang 21615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.094697
01807	VN	04	Thạch An	Thach An	Xã Thạch An	Thach An Commune	thach_an	Xã	21622	xa thach an thach an thach an cao bang 21622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.0954
01822	VN	04	Đức Long	Duc Long	Xã Đức Long	Duc Long Commune	duc_long	Xã	21608	xa duc long duc long duc long cao bang 21608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.095906
00691	VN	08	Hà Giang 2	Ha Giang 2	Phường Hà Giang 2	Ward Ha Giang 2	ha_giang_2	Phường	20115	phuong ha giang 2 ha giang 2 ha giang 2 tuyen quang 20115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.096351
00694	VN	08	Hà Giang 1	Ha Giang 1	Phường Hà Giang 1	Ward Ha Giang 1	ha_giang_1	Phường	20114	phuong ha giang 1 ha giang 1 ha giang 1 tuyen quang 20114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.096979
00700	VN	08	Ngọc Đường	Ngoc Duong	Xã Ngọc Đường	Ngoc Duong Commune	ngoc_duong	Xã	20108	xa ngoc duong ngoc duong ngoc duong tuyen quang 20108	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.097367
00706	VN	08	Phú Linh	Phu Linh	Xã Phú Linh	Phu Linh Commune	phu_linh	Xã	20221	xa phu linh phu linh phu linh tuyen quang 20221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.098142
00715	VN	08	Lũng Cú	Lung Cu	Xã Lũng Cú	Lung Cu Commune	lung_cu	Xã	20508	xa lung cu lung cu lung cu tuyen quang 20508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.098515
00721	VN	08	Đồng Văn	Dong Van	Xã Đồng Văn	Dong Van Commune	dong_van	Xã	20506	xa dong van dong van dong van tuyen quang 20506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.098839
00733	VN	08	Sà Phìn	Sa Phin	Xã Sà Phìn	Sa Phin Commune	sa_phin	Xã	20510	xa sa phin sa phin sa phin tuyen quang 20510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.10219
00745	VN	08	Phố Bảng	Pho Bang	Xã Phố Bảng	Pho Bang Commune	pho_bang	Xã	20512	xa pho bang pho bang pho bang tuyen quang 20512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.110149
00763	VN	08	Lũng Phìn	Lung Phin	Xã Lũng Phìn	Lung Phin Commune	lung_phin	Xã	20518	xa lung phin lung phin lung phin tuyen quang 20518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.110841
00769	VN	08	Mèo Vạc	Meo Vac	Xã Mèo Vạc	Meo Vac Commune	meo_vac	Xã	20406	xa meo vac meo vac meo vac tuyen quang 20406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.111513
00778	VN	08	Sơn Vĩ	Son Vi	Xã Sơn Vĩ	Son Vi Commune	son_vi	Xã	20423	xa son vi son vi son vi tuyen quang 20423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.112093
00787	VN	08	Sủng Máng	Sung Mang	Xã Sủng Máng	Sung Mang Commune	sung_mang	Xã	20413	xa sung mang sung mang sung mang tuyen quang 20413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.11333
00802	VN	08	Khâu Vai	Khau Vai	Xã Khâu Vai	Khau Vai Commune	khau_vai	Xã	20418	xa khau vai khau vai khau vai tuyen quang 20418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.113875
00808	VN	08	Tát Ngà	Tat Nga	Xã Tát Ngà	Tat Nga Commune	tat_nga	Xã	20419	xa tat nga tat nga tat nga tuyen quang 20419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.114156
00817	VN	08	Niêm Sơn	Niem Son	Xã Niêm Sơn	Niem Son Commune	niem_son	Xã	20416	xa niem son niem son niem son tuyen quang 20416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.114423
00820	VN	08	Yên Minh	Yen Minh	Xã Yên Minh	Yen Minh Commune	yen_minh	Xã	20306	xa yen minh yen minh yen minh tuyen quang 20306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.114714
00829	VN	08	Thắng Mố	Thang Mo	Xã Thắng Mố	Thang Mo Commune	thang_mo	Xã	20310	xa thang mo thang mo thang mo tuyen quang 20310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.115066
00832	VN	08	Bạch Đích	Bach Dich	Xã Bạch Đích	Bach Dich Commune	bach_dich	Xã	20312	xa bach dich bach dich bach dich tuyen quang 20312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.115417
00847	VN	08	Mậu Duệ	Mau Due	Xã Mậu Duệ	Mau Due Commune	mau_due	Xã	20323	xa mau due mau due mau due tuyen quang 20323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.115974
00859	VN	08	Ngọc Long	Ngoc Long	Xã Ngọc Long	Ngoc Long Commune	ngoc_long	Xã	20320	xa ngoc long ngoc long ngoc long tuyen quang 20320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.116421
00865	VN	08	Đường Thượng	Duong Thuong	Xã Đường Thượng	Duong Thuong Commune	duong_thuong	Xã	20317	xa duong thuong duong thuong duong thuong tuyen quang 20317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.116885
00871	VN	08	Du Già	Du Gia	Xã Du Già	Du Gia Commune	du_gia	Xã	20318	xa du gia du gia du gia tuyen quang 20318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.117268
00874	VN	08	Quản Bạ	Quan Ba	Xã Quản Bạ	Quan Ba Commune	quan_ba	Xã	20365	xa quan ba quan ba quan ba tuyen quang 20365	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.11757
00883	VN	08	Cán Tỷ	Can Ty	Xã Cán Tỷ	Can Ty Commune	can_ty	Xã	20357	xa can ty can ty can ty tuyen quang 20357	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.117989
00889	VN	08	Nghĩa Thuận	Nghia Thuan	Xã Nghĩa Thuận	Nghia Thuan Commune	nghia_thuan	Xã	20359	xa nghia thuan nghia thuan nghia thuan tuyen quang 20359	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.129577
00892	VN	08	Tùng Vài	Tung Vai	Xã Tùng Vài	Tung Vai Commune	tung_vai	Xã	20361	xa tung vai tung vai tung vai tuyen quang 20361	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.130085
00901	VN	08	Lùng Tám	Lung Tam	Xã Lùng Tám	Lung Tam Commune	lung_tam	Xã	20368	xa lung tam lung tam lung tam tuyen quang 20368	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.130379
00913	VN	08	Vị Xuyên	Vi Xuyen	Xã Vị Xuyên	Vi Xuyen Commune	vi_xuyen	Xã	20206	xa vi xuyen vi xuyen vi xuyen tuyen quang 20206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.130653
00919	VN	08	Minh Tân	Minh Tan	Xã Minh Tân	Minh Tan Commune	minh_tan	Xã	20214	xa minh tan minh tan minh tan tuyen quang 20214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.130921
00922	VN	08	Thuận Hoà	Thuan Hoa	Xã Thuận Hoà	Thuan Hoa Commune	thuan_hoa	Xã	20213	xa thuan hoa thuan hoa thuan hoa tuyen quang 20213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.131184
00925	VN	08	Tùng Bá	Tung Ba	Xã Tùng Bá	Tung Ba Commune	tung_ba	Xã	20212	xa tung ba tung ba tung ba tuyen quang 20212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.131588
00928	VN	08	Thanh Thuỷ	Thanh Thuy	Xã Thanh Thuỷ	Thanh Thuy Commune	thanh_thuy	Xã	20215	xa thanh thuy thanh thuy thanh thuy tuyen quang 20215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.132047
00937	VN	08	Lao Chải	Lao Chai	Xã Lao Chải	Lao Chai Commune	lao_chai	Xã	20218	xa lao chai lao chai lao chai tuyen quang 20218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.13279
00952	VN	08	Cao Bồ	Cao Bo	Xã Cao Bồ	Cao Bo Commune	cao_bo	Xã	20223	xa cao bo cao bo cao bo tuyen quang 20223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.133525
00958	VN	08	Thượng Sơn	Thuong Son	Xã Thượng Sơn	Thuong Son Commune	thuong_son	Xã	20224	xa thuong son thuong son thuong son tuyen quang 20224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.133983
00967	VN	08	Việt Lâm	Viet Lam	Xã Việt Lâm	Viet Lam Commune	viet_lam	Xã	20226	xa viet lam viet lam viet lam tuyen quang 20226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.134369
00970	VN	08	Linh Hồ	Linh Ho	Xã Linh Hồ	Linh Ho Commune	linh_ho	Xã	20209	xa linh ho linh ho linh ho tuyen quang 20209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.134686
00976	VN	08	Bạch Ngọc	Bach Ngoc	Xã Bạch Ngọc	Bach Ngoc Commune	bach_ngoc	Xã	20229	xa bach ngoc bach ngoc bach ngoc tuyen quang 20229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.134968
06895	VN	22	Đầm Hà	Dam Ha	Xã Đầm Hà	Dam Ha Commune	dam_ha	Xã	01815	xa dam ha dam ha dam ha quang ninh 01815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.354613
00982	VN	08	Minh Sơn	Minh Son	Xã Minh Sơn	Minh Son Commune	minh_son	Xã	20909	xa minh son minh son minh son tuyen quang 20909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.135285
00985	VN	08	Giáp Trung	Giap Trung	Xã Giáp Trung	Giap Trung Commune	giap_trung	Xã	20908	xa giap trung giap trung giap trung tuyen quang 20908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.13559
00991	VN	08	Bắc Mê	Bac Me	Xã Bắc Mê	Bac Me Commune	bac_me	Xã	20919	xa bac me bac me bac me tuyen quang 20919	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.135844
00994	VN	08	Minh Ngọc	Minh Ngoc	Xã Minh Ngọc	Minh Ngoc Commune	minh_ngoc	Xã	20911	xa minh ngoc minh ngoc minh ngoc tuyen quang 20911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.136175
01006	VN	08	Yên Cường	Yen Cuong	Xã Yên Cường	Yen Cuong Commune	yen_cuong	Xã	20915	xa yen cuong yen cuong yen cuong tuyen quang 20915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.136514
01012	VN	08	Đường Hồng	Duong Hong	Xã Đường Hồng	Duong Hong Commune	duong_hong	Xã	20916	xa duong hong duong hong duong hong tuyen quang 20916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.136857
01021	VN	08	Hoàng Su Phì	Hoang Su Phi	Xã Hoàng Su Phì	Hoang Su Phi Commune	hoang_su_phi	Xã	20631	xa hoang su phi hoang su phi hoang su phi tuyen quang 20631	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.137218
01024	VN	08	Bản Máy	Ban May	Xã Bản Máy	Ban May Commune	ban_may	Xã	20613	xa ban may ban may ban may tuyen quang 20613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.137555
01033	VN	08	Thàng Tín	Thang Tin	Xã Thàng Tín	Thang Tin Commune	thang_tin	Xã	20612	xa thang tin thang tin thang tin tuyen quang 20612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.137906
01051	VN	08	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	20607	xa tan tien tan tien tan tien tuyen quang 20607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.138352
01057	VN	08	Pờ Ly Ngài	Po Ly Ngai	Xã Pờ Ly Ngài	Po Ly Ngai Commune	po_ly_ngai	Xã	20618	xa po ly ngai po ly ngai po ly ngai tuyen quang 20618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.138716
01075	VN	08	Nậm Dịch	Nam Dich	Xã Nậm Dịch	Nam Dich Commune	nam_dich	Xã	20627	xa nam dich nam dich nam dich tuyen quang 20627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.139063
01084	VN	08	Hồ Thầu	Ho Thau	Xã Hồ Thầu	Ho Thau Commune	ho_thau	Xã	20621	xa ho thau ho thau ho thau tuyen quang 20621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.139407
01090	VN	08	Thông Nguyên	Thong Nguyen	Xã Thông Nguyên	Thong Nguyen Commune	thong_nguyen	Xã	20623	xa thong nguyen thong nguyen thong nguyen tuyen quang 20623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.139667
01096	VN	08	Pà Vầy Sủ	Pa Vay Su	Xã Pà Vầy Sủ	Pa Vay Su Commune	pa_vay_su	Xã	20712	xa pa vay su pa vay su pa vay su tuyen quang 20712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.139975
01108	VN	08	Xín Mần	Xin Man	Xã Xín Mần	Xin Man Commune	xin_man	Xã	20710	xa xin man xin man xin man tuyen quang 20710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.140315
01117	VN	08	Trung Thịnh	Trung Thinh	Xã Trung Thịnh	Trung Thinh Commune	trung_thinh	Xã	20724	xa trung thinh trung thinh trung thinh tuyen quang 20724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.140597
01141	VN	08	Nấm Dẩn	Nam Dan	Xã Nấm Dẩn	Nam Dan Commune	nam_dan	Xã	20715	xa nam dan nam dan nam dan tuyen quang 20715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.141201
01144	VN	08	Quảng Nguyên	Quang Nguyen	Xã Quảng Nguyên	Quang Nguyen Commune	quang_nguyen	Xã	20718	xa quang nguyen quang nguyen quang nguyen tuyen quang 20718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.141601
01147	VN	08	Khuôn Lùng	Khuon Lung	Xã Khuôn Lùng	Khuon Lung Commune	khuon_lung	Xã	20717	xa khuon lung khuon lung khuon lung tuyen quang 20717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.142016
01153	VN	08	Bắc Quang	Bac Quang	Xã Bắc Quang	Bac Quang Commune	bac_quang	Xã	20829	xa bac quang bac quang bac quang tuyen quang 20829	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.142362
01156	VN	08	Vĩnh Tuy	Vinh Tuy	Xã Vĩnh Tuy	Vinh Tuy Commune	vinh_tuy	Xã	20819	xa vinh tuy vinh tuy vinh tuy tuyen quang 20819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.142616
01165	VN	08	Đồng Tâm	Dong Tam	Xã Đồng Tâm	Dong Tam Commune	dong_tam	Xã	20808	xa dong tam dong tam dong tam tuyen quang 20808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.142851
01171	VN	08	Tân Quang	Tan Quang	Xã Tân Quang	Tan Quang Commune	tan_quang	Xã	20812	xa tan quang tan quang tan quang tuyen quang 20812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.143182
01180	VN	08	Bằng Hành	Bang Hanh	Xã Bằng Hành	Bang Hanh Commune	bang_hanh	Xã	20828	xa bang hanh bang hanh bang hanh tuyen quang 20828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.143451
01192	VN	08	Liên Hiệp	Lien Hiep	Xã Liên Hiệp	Lien Hiep Commune	lien_hiep	Xã	20824	xa lien hiep lien hiep lien hiep tuyen quang 20824	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.143714
01201	VN	08	Hùng An	Hung An	Xã Hùng An	Hung An Commune	hung_an	Xã	20820	xa hung an hung an hung an tuyen quang 20820	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.143968
01216	VN	08	Đồng Yên	Dong Yen	Xã Đồng Yên	Dong Yen Commune	dong_yen	Xã	20816	xa dong yen dong yen dong yen tuyen quang 20816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.144203
01225	VN	08	Tiên Nguyên	Tien Nguyen	Xã Tiên Nguyên	Tien Nguyen Commune	tien_nguyen	Xã	20760	xa tien nguyen tien nguyen tien nguyen tuyen quang 20760	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.144429
01234	VN	08	Yên Thành	Yen Thanh	Xã Yên Thành	Yen Thanh Commune	yen_thanh	Xã	20762	xa yen thanh yen thanh yen thanh tuyen quang 20762	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.144656
01237	VN	08	Quang Bình	Quang Binh	Xã Quang Bình	Quang Binh Commune	quang_binh	Xã	20771	xa quang binh quang binh quang binh tuyen quang 20771	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.144883
01243	VN	08	Tân Trịnh	Tan Trinh	Xã Tân Trịnh	Tan Trinh Commune	tan_trinh	Xã	20758	xa tan trinh tan trinh tan trinh tuyen quang 20758	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.145092
01246	VN	08	Bằng Lang	Bang Lang	Xã Bằng Lang	Bang Lang Commune	bang_lang	Xã	20764	xa bang lang bang lang bang lang tuyen quang 20764	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.145459
01255	VN	08	Xuân Giang	Xuan Giang	Xã Xuân Giang	Xuan Giang Commune	xuan_giang	Xã	20766	xa xuan giang xuan giang xuan giang tuyen quang 20766	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.145735
01261	VN	08	Tiên Yên	Tien Yen	Xã Tiên Yên	Tien Yen Commune	tien_yen	Xã	20767	xa tien yen tien yen tien yen tuyen quang 20767	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.146109
02212	VN	08	Nông Tiến	Nong Tien	Phường Nông Tiến	Nong Tien Ward	nong_tien	Phường	22107	phuong nong tien nong tien nong tien tuyen quang 22107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.146377
02215	VN	08	Minh Xuân	Minh Xuan	Phường Minh Xuân	Minh Xuan Ward	minh_xuan	Phường	22110	phuong minh xuan minh xuan minh xuan tuyen quang 22110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.146637
02221	VN	08	Nà Hang	Na Hang	Xã Nà Hang	Na Hang Commune	na_hang	Xã	22418	xa na hang na hang na hang tuyen quang 22418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.146916
02239	VN	08	Thượng Nông	Thuong Nong	Xã Thượng Nông	Thuong Nong Commune	thuong_nong	Xã	22411	xa thuong nong thuong nong thuong nong tuyen quang 22411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.14737
02245	VN	08	Côn Lôn	Con Lon	Xã Côn Lôn	Con Lon Commune	con_lon	Xã	22414	xa con lon con lon con lon tuyen quang 22414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.147674
02248	VN	08	Yên Hoa	Yen Hoa	Xã Yên Hoa	Yen Hoa Commune	yen_hoa	Xã	22410	xa yen hoa yen hoa yen hoa tuyen quang 22410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.148037
02260	VN	08	Hồng Thái	Hong Thai	Xã Hồng Thái	Hong Thai Commune	hong_thai	Xã	22409	xa hong thai hong thai hong thai tuyen quang 22409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.148404
02266	VN	08	Lâm Bình	Lam Binh	Xã Lâm Bình	Lam Binh Commune	lam_binh	Xã	22514	xa lam binh lam binh lam binh tuyen quang 22514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.148861
02269	VN	08	Thượng Lâm	Thuong Lam	Xã Thượng Lâm	Thuong Lam Commune	thuong_lam	Xã	22507	xa thuong lam thuong lam thuong lam tuyen quang 22507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.149213
02287	VN	08	Chiêm Hoá	Chiem Hoa	Xã Chiêm Hoá	Chiem Hoa Commune	chiem_hoa	Xã	22332	xa chiem hoa chiem hoa chiem hoa tuyen quang 22332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.149758
02296	VN	08	Bình An	Binh An	Xã Bình An	Binh An Commune	binh_an	Xã	22511	xa binh an binh an binh an tuyen quang 22511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.150162
02302	VN	08	Minh Quang	Minh Quang	Xã Minh Quang	Minh Quang Commune	minh_quang	Xã	22515	xa minh quang minh quang minh quang tuyen quang 22515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.150446
02305	VN	08	Trung Hà	Trung Ha	Xã Trung Hà	Trung Ha Commune	trung_ha	Xã	22314	xa trung ha trung ha trung ha tuyen quang 22314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.150697
02308	VN	08	Tân Mỹ	Tan My	Xã Tân Mỹ	Tan My Commune	tan_my	Xã	22316	xa tan my tan my tan my tuyen quang 22316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.150941
02317	VN	08	Yên Lập	Yen Lap	Xã Yên Lập	Yen Lap Commune	yen_lap	Xã	22310	xa yen lap yen lap yen lap tuyen quang 22310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.151182
02320	VN	08	Tân An	Tan An	Xã Tân An	Tan An Commune	tan_an	Xã	22317	xa tan an tan an tan an tuyen quang 22317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.151438
02332	VN	08	Kiên Đài	Kien Dai	Xã Kiên Đài	Kien Dai Commune	kien_dai	Xã	22331	xa kien dai kien dai kien dai tuyen quang 22331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.151706
02350	VN	08	Kim Bình	Kim Binh	Xã Kim Bình	Kim Binh Commune	kim_binh	Xã	22328	xa kim binh kim binh kim binh tuyen quang 22328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.151949
02353	VN	08	Hoà An	Hoa An	Xã Hoà An	Hoa An Commune	hoa_an	Xã	22323	xa hoa an hoa an hoa an tuyen quang 22323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.152221
02359	VN	08	Tri Phú	Tri Phu	Xã Tri Phú	Tri Phu Commune	tri_phu	Xã	22329	xa tri phu tri phu tri phu tuyen quang 22329	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.152471
02365	VN	08	Yên Nguyên	Yen Nguyen	Xã Yên Nguyên	Yen Nguyen Commune	yen_nguyen	Xã	22322	xa yen nguyen yen nguyen yen nguyen tuyen quang 22322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.162654
02374	VN	08	Hàm Yên	Ham Yen	Xã Hàm Yên	Ham Yen Commune	ham_yen	Xã	22624	xa ham yen ham yen ham yen tuyen quang 22624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.163383
02380	VN	08	Bạch Xa	Bach Xa	Xã Bạch Xa	Bach Xa Commune	bach_xa	Xã	22613	xa bach xa bach xa bach xa tuyen quang 22613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.163852
02392	VN	08	Phù Lưu	Phu Luu	Xã Phù Lưu	Phu Luu Commune	phu_luu	Xã	22609	xa phu luu phu luu phu luu tuyen quang 22609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.16418
02398	VN	08	Yên Phú	Yen Phu	Xã Yên Phú	Yen Phu Commune	yen_phu	Xã	22615	xa yen phu yen phu yen phu tuyen quang 22615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.16477
02404	VN	08	Bình Xa	Binh Xa	Xã Bình Xa	Binh Xa Commune	binh_xa	Xã	22623	xa binh xa binh xa binh xa tuyen quang 22623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.165128
02407	VN	08	Thái Sơn	Thai Son	Xã Thái Sơn	Thai Son Commune	thai_son	Xã	22622	xa thai son thai son thai son tuyen quang 22622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.165365
02419	VN	08	Thái Hoà	Thai Hoa	Xã Thái Hoà	Thai Hoa Commune	thai_hoa	Xã	22621	xa thai hoa thai hoa thai hoa tuyen quang 22621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.165757
02425	VN	08	Hùng Đức	Hung Duc	Xã Hùng Đức	Hung Duc Commune	hung_duc	Xã	22619	xa hung duc hung duc hung duc tuyen quang 22619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.166226
02434	VN	08	Lực Hành	Luc Hanh	Xã Lực Hành	Luc Hanh Commune	luc_hanh	Xã	22213	xa luc hanh luc hanh luc hanh tuyen quang 22213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.166791
02437	VN	08	Kiến Thiết	Kien Thiet	Xã Kiến Thiết	Kien Thiet Commune	kien_thiet	Xã	22209	xa kien thiet kien thiet kien thiet tuyen quang 22209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.167303
02449	VN	08	Xuân Vân	Xuan Van	Xã Xuân Vân	Xuan Van Commune	xuan_van	Xã	22211	xa xuan van xuan van xuan van tuyen quang 22211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.167621
02455	VN	08	Hùng Lợi	Hung Loi	Xã Hùng Lợi	Hung Loi Commune	hung_loi	Xã	22235	xa hung loi hung loi hung loi tuyen quang 22235	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.167906
02458	VN	08	Trung Sơn	Trung Son	Xã Trung Sơn	Trung Son Commune	trung_son	Xã	22234	xa trung son trung son trung son tuyen quang 22234	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.168153
02470	VN	08	Tân Long	Tan Long	Xã Tân Long	Tan Long Commune	tan_long	Xã	22207	xa tan long tan long tan long tuyen quang 22207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.168393
02473	VN	08	Yên Sơn	Yen Son	Xã Yên Sơn	Yen Son Commune	yen_son	Xã	22206	xa yen son yen son yen son tuyen quang 22206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.168737
02494	VN	08	Thái Bình	Thai Binh	Xã Thái Bình	Thai Binh Commune	thai_binh	Xã	22229	xa thai binh thai binh thai binh tuyen quang 22229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.169118
02509	VN	08	Mỹ Lâm	My Lam	Phường Mỹ Lâm	My Lam Ward	my_lam	Phường	22119	phuong my lam my lam my lam tuyen quang 22119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.169416
02512	VN	08	An Tường	An Tuong	Phường An Tường	An Tuong Ward	an_tuong	Phường	22106	phuong an tuong an tuong an tuong tuyen quang 22106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.169713
02524	VN	08	Bình Thuận	Binh Thuan	Phường Bình Thuận	Binh Thuan Ward	binh_thuan	Phường	22120	phuong binh thuan binh thuan binh thuan tuyen quang 22120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.170104
02530	VN	08	Nhữ Khê	Nhu Khe	Xã Nhữ Khê	Nhu Khe Commune	nhu_khe	Xã	22222	xa nhu khe nhu khe nhu khe tuyen quang 22222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.170489
02536	VN	08	Sơn Dương	Son Duong	Xã Sơn Dương	Son Duong Commune	son_duong	Xã	22706	xa son duong son duong son duong tuyen quang 22706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.170847
02545	VN	08	Tân Trào	Tan Trao	Xã Tân Trào	Tan Trao Commune	tan_trao	Xã	22709	xa tan trao tan trao tan trao tuyen quang 22709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.171175
02548	VN	08	Bình Ca	Binh Ca	Xã Bình Ca	Binh Ca Commune	binh_ca	Xã	22739	xa binh ca binh ca binh ca tuyen quang 22739	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.171502
02554	VN	08	Minh Thanh	Minh Thanh	Xã Minh Thanh	Minh Thanh Commune	minh_thanh	Xã	22711	xa minh thanh minh thanh minh thanh tuyen quang 22711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.171819
02572	VN	08	Đông Thọ	Dong Tho	Xã Đông Thọ	Dong Tho Commune	dong_tho	Xã	22717	xa dong tho dong tho dong tho tuyen quang 22717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.172157
02578	VN	08	Tân Thanh	Tan Thanh	Xã Tân Thanh	Tan Thanh Commune	tan_thanh	Xã	22729	xa tan thanh tan thanh tan thanh tuyen quang 22729	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.172484
02608	VN	08	Hồng Sơn	Hong Son	Xã Hồng Sơn	Hong Son Commune	hong_son	Xã	22719	xa hong son hong son hong son tuyen quang 22719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.17272
02611	VN	08	Phú Lương	Phu Luong	Xã Phú Lương	Phu Luong Commune	phu_luong	Xã	22731	xa phu luong phu luong phu luong tuyen quang 22731	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.172956
02620	VN	08	Sơn Thuỷ	Son Thuy	Xã Sơn Thuỷ	Son Thuy Commune	son_thuy	Xã	22740	xa son thuy son thuy son thuy tuyen quang 22740	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.173171
02623	VN	08	Trường Sinh	Truong Sinh	Xã Trường Sinh	Truong Sinh Commune	truong_sinh	Xã	22721	xa truong sinh truong sinh truong sinh tuyen quang 22721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.173444
03127	VN	11	Điện Biên Phủ	Dien Bien Phu	Phường Điện Biên Phủ	Dien Bien Phu Ward	dien_bien_phu	Phường	32120	phuong dien bien phu dien bien phu dien bien phu dien bien 32120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.173729
03151	VN	11	Mường Lay	Muong Lay	Phường Mường Lay	Muong Lay Ward	muong_lay	Phường	32709	phuong muong lay muong lay muong lay dien bien 32709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.174053
03158	VN	11	Sín Thầu	Sin Thau	Xã Sín Thầu	Sin Thau Commune	sin_thau	Xã	32911	xa sin thau sin thau sin thau dien bien 32911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.174675
03160	VN	11	Mường Nhé	Muong Nhe	Xã Mường Nhé	Muong Nhe Commune	muong_nhe	Xã	32906	xa muong nhe muong nhe muong nhe dien bien 32906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.175396
03162	VN	11	Nậm Kè	Nam Ke	Xã Nậm Kè	Nam Ke Commune	nam_ke	Xã	32912	xa nam ke nam ke nam ke dien bien 32912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.175836
03163	VN	11	Mường Toong	Muong Toong	Xã Mường Toong	Muong Toong Commune	muong_toong	Xã	32916	xa muong toong muong toong muong toong dien bien 32916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.17611
03164	VN	11	Quảng Lâm	Quang Lam	Xã Quảng Lâm	Quang Lam Commune	quang_lam	Xã	32913	xa quang lam quang lam quang lam dien bien 32913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.176327
03166	VN	11	Mường Chà	Muong Cha	Xã Mường Chà	Muong Cha Commune	muong_cha	Xã	32821	xa muong cha muong cha muong cha dien bien 32821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.177042
03169	VN	11	Nà Hỳ	Na Hy	Xã Nà Hỳ	Na Hy Commune	na_hy	Xã	32806	xa na hy na hy na hy dien bien 32806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.177776
03172	VN	11	Na Sang	Na Sang	Xã Na Sang	Na Sang Commune	na_sang	Xã	32766	xa na sang na sang na sang dien bien 32766	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.178824
03175	VN	11	Chà Tở	Cha To	Xã Chà Tở	Cha To Commune	cha_to	Xã	32810	xa cha to cha to cha to dien bien 32810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.179291
03176	VN	11	Nà Bủng	Na Bung	Xã Nà Bủng	Na Bung Commune	na_bung	Xã	32819	xa na bung na bung na bung dien bien 32819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.179806
03181	VN	11	Mường Tùng	Muong Tung	Xã Mường Tùng	Muong Tung Commune	muong_tung	Xã	32763	xa muong tung muong tung muong tung dien bien 32763	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.180245
03193	VN	11	Pa Ham	Pa Ham	Xã Pa Ham	Pa Ham Commune	pa_ham	Xã	32759	xa pa ham pa ham pa ham dien bien 32759	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.180507
03194	VN	11	Nậm Nèn	Nam Nen	Xã Nậm Nèn	Nam Nen Commune	nam_nen	Xã	32758	xa nam nen nam nen nam nen dien bien 32758	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.1808
03199	VN	11	Si Pa Phìn	Si Pa Phin	Xã Si Pa Phìn	Si Pa Phin Commune	si_pa_phin	Xã	32807	xa si pa phin si pa phin si pa phin dien bien 32807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.1812
03202	VN	11	Mường Pồn	Muong Pon	Xã Mường Pồn	Muong Pon Commune	muong_pon	Xã	32214	xa muong pon muong pon muong pon dien bien 32214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.181494
03203	VN	11	Na Son	Na Son	Xã Na Son	Na Son Commune	na_son	Xã	32310	xa na son na son na son dien bien 32310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.181747
03208	VN	11	Xa Dung	Xa Dung	Xã Xa Dung	Xa Dung Commune	xa_dung	Xã	32309	xa xa dung xa dung xa dung dien bien 32309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.18199
03214	VN	11	Mường Luân	Muong Luan	Xã Mường Luân	Muong Luan Commune	muong_luan	Xã	32319	xa muong luan muong luan muong luan dien bien 32319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.182326
03217	VN	11	Tủa Chùa	Tua Chua	Xã Tủa Chùa	Tua Chua Commune	tua_chua	Xã	32606	xa tua chua tua chua tua chua dien bien 32606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.182664
03220	VN	11	Tủa Thàng	Tua Thang	Xã Tủa Thàng	Tua Thang Commune	tua_thang	Xã	32610	xa tua thang tua thang tua thang dien bien 32610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.182975
03226	VN	11	Sín Chải	Sin Chai	Xã Sín Chải	Sin Chai Commune	sin_chai	Xã	32612	xa sin chai sin chai sin chai dien bien 32612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.183309
03241	VN	11	Sính Phình	Sinh Phinh	Xã Sính Phình	Sinh Phinh Commune	sinh_phinh	Xã	32617	xa sinh phinh sinh phinh sinh phinh dien bien 32617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.183614
03244	VN	11	Sáng Nhè	Sang Nhe	Xã Sáng Nhè	Sang Nhe Commune	sang_nhe	Xã	32618	xa sang nhe sang nhe sang nhe dien bien 32618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.183922
03253	VN	11	Tuần Giáo	Tuan Giao	Xã Tuần Giáo	Tuan Giao Commune	tuan_giao	Xã	32506	xa tuan giao tuan giao tuan giao dien bien 32506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.184199
03256	VN	11	Mường Ảng	Muong Ang	Xã Mường Ảng	Muong Ang Commune	muong_ang	Xã	32406	xa muong ang muong ang muong ang dien bien 32406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.184644
03260	VN	11	Pú Nhung	Pu Nhung	Xã Pú Nhung	Pu Nhung Commune	pu_nhung	Xã	32513	xa pu nhung pu nhung pu nhung dien bien 32513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.185045
03268	VN	11	Mường Mùn	Muong Mun	Xã Mường Mùn	Muong Mun Commune	muong_mun	Xã	32516	xa muong mun muong mun muong mun dien bien 32516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.185367
03283	VN	11	Chiềng Sinh	Chieng Sinh	Xã Chiềng Sinh	Chieng Sinh Commune	chieng_sinh	Xã	32521	xa chieng sinh chieng sinh chieng sinh dien bien 32521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.185645
03295	VN	11	Quài Tở	Quai To	Xã Quài Tở	Quai To Commune	quai_to	Xã	32524	xa quai to quai to quai to dien bien 32524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.18591
03301	VN	11	Búng Lao	Bung Lao	Xã Búng Lao	Bung Lao Commune	bung_lao	Xã	32415	xa bung lao bung lao bung lao dien bien 32415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.190656
03313	VN	11	Mường Lạn	Muong Lan	Xã Mường Lạn	Muong Lan Commune	muong_lan	Xã	32413	xa muong lan muong lan muong lan dien bien 32413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.19108
03316	VN	11	Nà Tấu	Na Tau	Xã Nà Tấu	Na Tau Commune	na_tau	Xã	32118	xa na tau na tau na tau dien bien 32118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.192305
03325	VN	11	Mường Phăng	Muong Phang	Xã Mường Phăng	Muong Phang Commune	muong_phang	Xã	32116	xa muong phang muong phang muong phang dien bien 32116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.192756
03328	VN	11	Thanh Nưa	Thanh Nua	Xã Thanh Nưa	Thanh Nua Commune	thanh_nua	Xã	32216	xa thanh nua thanh nua thanh nua dien bien 32216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.193112
03334	VN	11	Mường Thanh	Muong Thanh	Phường Mường Thanh	Muong Thanh Ward	muong_thanh	Phường	32119	phuong muong thanh muong thanh muong thanh dien bien 32119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.193499
03349	VN	11	Thanh Yên	Thanh Yen	Xã Thanh Yên	Thanh Yen Commune	thanh_yen	Xã	32220	xa thanh yen thanh yen thanh yen dien bien 32220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.193755
03352	VN	11	Thanh An	Thanh An	Xã Thanh An	Thanh An Commune	thanh_an	Xã	32208	xa thanh an thanh an thanh an dien bien 32208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.193993
03356	VN	11	Sam Mứn	Sam Mun	Xã Sam Mứn	Sam Mun Commune	sam_mun	Xã	32231	xa sam mun sam mun sam mun dien bien 32231	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.19444
03358	VN	11	Núa Ngam	Nua Ngam	Xã Núa Ngam	Nua Ngam Commune	nua_ngam	Xã	32226	xa nua ngam nua ngam nua ngam dien bien 32226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.194701
03368	VN	11	Mường Nhà	Muong Nha	Xã Mường Nhà	Muong Nha Commune	muong_nha	Xã	32228	xa muong nha muong nha muong nha dien bien 32228	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.194959
03370	VN	11	Pu Nhi	Pu Nhi	Xã Pu Nhi	Pu Nhi Commune	pu_nhi	Xã	32311	xa pu nhi pu nhi pu nhi dien bien 32311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.195206
03382	VN	11	Phình Giàng	Phinh Giang	Xã Phình Giàng	Phinh Giang Commune	phinh_giang	Xã	32314	xa phinh giang phinh giang phinh giang dien bien 32314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.195481
03385	VN	11	Tìa Dình	Tia Dinh	Xã Tìa Dình	Tia Dinh Commune	tia_dinh	Xã	32316	xa tia dinh tia dinh tia dinh dien bien 32316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.195796
10945	VN	31	Kẻ Sặt	Ke Sat	Xã Kẻ Sặt	Ke Sat Commune	ke_sat	Xã	03706	xa ke sat ke sat ke sat hai phong 03706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.42536
03388	VN	12	Đoàn Kết	Doan Ket	Phường Đoàn Kết	Doan Ket Ward	doan_ket	Phường	30109	phuong doan ket doan ket doan ket lai chau 30109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.196032
03390	VN	12	Bình Lư	Binh Lu	Xã Bình Lư	Binh Lu Commune	binh_lu	Xã	30207	xa binh lu binh lu binh lu lai chau 30207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.196252
03394	VN	12	Sin Suối Hồ	Sin Suoi Ho	Xã Sin Suối Hồ	Sin Suoi Ho Commune	sin_suoi_ho	Xã	30323	xa sin suoi ho sin suoi ho sin suoi ho lai chau 30323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.196505
03405	VN	12	Tả Lèng	Ta Leng	Xã Tả Lèng	Ta Leng Commune	ta_leng	Xã	30211	xa ta leng ta leng ta leng lai chau 30211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.196774
03408	VN	12	Tân Phong	Tan Phong	Phường Tân Phong	Tan Phong Ward	tan_phong	Phường	30110	phuong tan phong tan phong tan phong lai chau 30110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.197062
03424	VN	12	Bản Bo	Ban Bo	Xã Bản Bo	Ban Bo Commune	ban_bo	Xã	30219	xa ban bo ban bo ban bo lai chau 30219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.197306
03430	VN	12	Khun Há	Khun Ha	Xã Khun Há	Khun Ha Commune	khun_ha	Xã	30217	xa khun ha khun ha khun ha lai chau 30217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.197556
03433	VN	12	Bum Tở	Bum To	Xã Bum Tở	Bum To Commune	bum_to	Xã	30416	xa bum to bum to bum to lai chau 30416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.19786
03434	VN	12	Nậm Hàng	Nam Hang	Xã Nậm Hàng	Nam Hang Commune	nam_hang	Xã	30507	xa nam hang nam hang nam hang lai chau 30507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.198166
03439	VN	12	Thu Lũm	Thu Lum	Xã Thu Lũm	Thu Lum Commune	thu_lum	Xã	30411	xa thu lum thu lum thu lum lai chau 30411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.198586
03442	VN	12	Pa Ủ	Pa U	Xã Pa Ủ	Pa U Commune	pa_u	Xã	30409	xa pa u pa u pa u lai chau 30409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.198875
03445	VN	12	Mường Tè	Muong Te	Xã Mường Tè	Muong Te Commune	muong_te	Xã	30414	xa muong te muong te muong te lai chau 30414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.199381
03451	VN	12	Mù Cả	Mu Ca	Xã Mù Cả	Mu Ca Commune	mu_ca	Xã	30413	xa mu ca mu ca mu ca lai chau 30413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.199694
03460	VN	12	Hua Bum	Hua Bum	Xã Hua Bum	Hua Bum Commune	hua_bum	Xã	30512	xa hua bum hua bum hua bum lai chau 30512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.200017
03463	VN	12	Tà Tổng	Ta Tong	Xã Tà Tổng	Ta Tong Commune	ta_tong	Xã	30417	xa ta tong ta tong ta tong lai chau 30417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.200784
03466	VN	12	Bum Nưa	Bum Nua	Xã Bum Nưa	Bum Nua Commune	bum_nua	Xã	30407	xa bum nua bum nua bum nua lai chau 30407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.201034
03472	VN	12	Mường Mô	Muong Mo	Xã Mường Mô	Muong Mo Commune	muong_mo	Xã	30513	xa muong mo muong mo muong mo lai chau 30513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.201256
03478	VN	12	Sìn Hồ	Sin Ho	Xã Sìn Hồ	Sin Ho Commune	sin_ho	Xã	30606	xa sin ho sin ho sin ho lai chau 30606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.201475
03487	VN	12	Lê Lợi	Le Loi	Xã Lê Lợi	Le Loi Commune	le_loi	Xã	30516	xa le loi le loi le loi lai chau 30516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.201696
03503	VN	12	Pa Tần	Pa Tan	Xã Pa Tần	Pa Tan Commune	pa_tan	Xã	30610	xa pa tan pa tan pa tan lai chau 30610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.201919
03508	VN	12	Hồng Thu	Hong Thu	Xã Hồng Thu	Hong Thu Commune	hong_thu	Xã	30611	xa hong thu hong thu hong thu lai chau 30611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.202209
03517	VN	12	Nậm Tăm	Nam Tam	Xã Nậm Tăm	Nam Tam Commune	nam_tam	Xã	30626	xa nam tam nam tam nam tam lai chau 30626	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.202436
03529	VN	12	Tủa Sín Chải	Tua Sin Chai	Xã Tủa Sín Chải	Tua Sin Chai Commune	tua_sin_chai	Xã	30617	xa tua sin chai tua sin chai tua sin chai lai chau 30617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.202676
03532	VN	12	Pu Sam Cáp	Pu Sam Cap	Xã Pu Sam Cáp	Pu Sam Cap Commune	pu_sam_cap	Xã	30624	xa pu sam cap pu sam cap pu sam cap lai chau 30624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.216546
03538	VN	12	Nậm Mạ	Nam Ma	Xã Nậm Mạ	Nam Ma Commune	nam_ma	Xã	30618	xa nam ma nam ma nam ma lai chau 30618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.217124
03544	VN	12	Nậm Cuổi	Nam Cuoi	Xã Nậm Cuổi	Nam Cuoi Commune	nam_cuoi	Xã	30622	xa nam cuoi nam cuoi nam cuoi lai chau 30622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.217459
03549	VN	12	Phong Thổ	Phong Tho	Xã Phong Thổ	Phong Tho Commune	phong_tho	Xã	30306	xa phong tho phong tho phong tho lai chau 30306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.217705
03562	VN	12	Sì Lở Lầu	Si Lo Lau	Xã Sì Lở Lầu	Si Lo Lau Commune	si_lo_lau	Xã	30313	xa si lo lau si lo lau si lo lau lai chau 30313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.217973
03571	VN	12	Dào San	Dao San	Xã Dào San	Dao San Commune	dao_san	Xã	30309	xa dao san dao san dao san lai chau 30309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.218253
03583	VN	12	Khổng Lào	Khong Lao	Xã Khổng Lào	Khong Lao Commune	khong_lao	Xã	30307	xa khong lao khong lao khong lao lai chau 30307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.218492
03595	VN	12	Than Uyên	Than Uyen	Xã Than Uyên	Than Uyen Commune	than_uyen	Xã	30806	xa than uyen than uyen than uyen lai chau 30806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.218717
03598	VN	12	Tân Uyên	Tan Uyen	Xã Tân Uyên	Tan Uyen Commune	tan_uyen	Xã	30706	xa tan uyen tan uyen tan uyen lai chau 30706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.218974
03601	VN	12	Mường Khoa	Muong Khoa	Xã Mường Khoa	Muong Khoa Commune	muong_khoa	Xã	30708	xa muong khoa muong khoa muong khoa lai chau 30708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.219244
03613	VN	12	Nậm Sỏ	Nam So	Xã Nậm Sỏ	Nam So Commune	nam_so	Xã	30711	xa nam so nam so nam so lai chau 30711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.219951
03616	VN	12	Pắc Ta	Pac Ta	Xã Pắc Ta	Pac Ta Commune	pac_ta	Xã	30713	xa pac ta pac ta pac ta lai chau 30713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.220291
03618	VN	12	Mường Than	Muong Than	Xã Mường Than	Muong Than Commune	muong_than	Xã	30818	xa muong than muong than muong than lai chau 30818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.220586
03637	VN	12	Mường Kim	Muong Kim	Xã Mường Kim	Muong Kim Commune	muong_kim	Xã	30816	xa muong kim muong kim muong kim lai chau 30816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.220884
03640	VN	12	Khoen On	Khoen On	Xã Khoen On	Khoen On Commune	khoen_on	Xã	30814	xa khoen on khoen on khoen on lai chau 30814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.221194
03646	VN	14	Tô Hiệu	To Hieu	Phường Tô Hiệu	To Hieu Ward	to_hieu	Phường	34112	phuong to hieu to hieu to hieu son la 34112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.221476
03664	VN	14	Chiềng An	Chieng An	Phường Chiềng An	Chieng An Ward	chieng_an	Phường	34107	phuong chieng an chieng an chieng an son la 34107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.221728
03670	VN	14	Chiềng Cơi	Chieng Coi	Phường Chiềng Cơi	Chieng Coi Ward	chieng_coi	Phường	34111	phuong chieng coi chieng coi chieng coi son la 34111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.221964
03679	VN	14	Chiềng Sinh	Chieng Sinh	Phường Chiềng Sinh	Chieng Sinh Ward	chieng_sinh	Phường	34116	phuong chieng sinh chieng sinh chieng sinh son la 34116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.222384
03688	VN	14	Mường Chiên	Muong Chien	Xã Mường Chiên	Muong Chien Commune	muong_chien	Xã	34256	xa muong chien muong chien muong chien son la 34256	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.222606
03694	VN	14	Mường Giôn	Muong Gion	Xã Mường Giôn	Muong Gion Commune	muong_gion	Xã	34266	xa muong gion muong gion muong gion son la 34266	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.222832
03703	VN	14	Quỳnh Nhai	Quynh Nhai	Xã Quỳnh Nhai	Quynh Nhai Commune	quynh_nhai	Xã	34267	xa quynh nhai quynh nhai quynh nhai son la 34267	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.223084
03712	VN	14	Mường Sại	Muong Sai	Xã Mường Sại	Muong Sai Commune	muong_sai	Xã	34264	xa muong sai muong sai muong sai son la 34264	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.223351
03721	VN	14	Thuận Châu	Thuan Chau	Xã Thuận Châu	Thuan Chau Commune	thuan_chau	Xã	34306	xa thuan chau thuan chau thuan chau son la 34306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.223577
03724	VN	14	Bình Thuận	Binh Thuan	Xã Bình Thuận	Binh Thuan Commune	binh_thuan	Xã	34335	xa binh thuan binh thuan binh thuan son la 34335	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.223875
03727	VN	14	Mường É	Muong E	Xã Mường É	Muong E Commune	muong_e	Xã	34318	xa muong e muong e muong e son la 34318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.224072
03754	VN	14	Chiềng La	Chieng La	Xã Chiềng La	Chieng La Commune	chieng_la	Xã	34307	xa chieng la chieng la chieng la son la 34307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.224272
03757	VN	14	Mường Khiêng	Muong Khieng	Xã Mường Khiêng	Muong Khieng Commune	muong_khieng	Xã	34311	xa muong khieng muong khieng muong khieng son la 34311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.224468
03760	VN	14	Mường Bám	Muong Bam	Xã Mường Bám	Muong Bam Commune	muong_bam	Xã	34324	xa muong bam muong bam muong bam son la 34324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.224664
03763	VN	14	Long Hẹ	Long He	Xã Long Hẹ	Long He Commune	long_he	Xã	34322	xa long he long he long he son la 34322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.224859
03781	VN	14	Co Mạ	Co Ma	Xã Co Mạ	Co Ma Commune	co_ma	Xã	34325	xa co ma co ma co ma son la 34325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.225054
03784	VN	14	Nậm Lầu	Nam Lau	Xã Nậm Lầu	Nam Lau Commune	nam_lau	Xã	34332	xa nam lau nam lau nam lau son la 34332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.225246
03799	VN	14	Muổi Nọi	Muoi Noi	Xã Muổi Nọi	Muoi Noi Commune	muoi_noi	Xã	34334	xa muoi noi muoi noi muoi noi son la 34334	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.22545
03808	VN	14	Mường La	Muong La	Xã Mường La	Muong La Commune	muong_la	Xã	34222	xa muong la muong la muong la son la 34222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.225645
03814	VN	14	Chiềng Lao	Chieng Lao	Xã Chiềng Lao	Chieng Lao Commune	chieng_lao	Xã	34210	xa chieng lao chieng lao chieng lao son la 34210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.225841
03820	VN	14	Ngọc Chiến	Ngoc Chien	Xã Ngọc Chiến	Ngoc Chien Commune	ngoc_chien	Xã	34208	xa ngoc chien ngoc chien ngoc chien son la 34208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.226036
03847	VN	14	Mường Bú	Muong Bu	Xã Mường Bú	Muong Bu Commune	muong_bu	Xã	34216	xa muong bu muong bu muong bu son la 34216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.226232
03850	VN	14	Chiềng Hoa	Chieng Hoa	Xã Chiềng Hoa	Chieng Hoa Commune	chieng_hoa	Xã	34218	xa chieng hoa chieng hoa chieng hoa son la 34218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.226424
03856	VN	14	Bắc Yên	Bac Yen	Xã Bắc Yên	Bac Yen Commune	bac_yen	Xã	34606	xa bac yen bac yen bac yen son la 34606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.226615
03862	VN	14	Xím Vàng	Xim Vang	Xã Xím Vàng	Xim Vang Commune	xim_vang	Xã	34609	xa xim vang xim vang xim vang son la 34609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.226818
03868	VN	14	Tà Xùa	Ta Xua	Xã Tà Xùa	Ta Xua Commune	ta_xua	Xã	34607	xa ta xua ta xua ta xua son la 34607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.227083
03871	VN	14	Pắc Ngà	Pac Nga	Xã Pắc Ngà	Pac Nga Commune	pac_nga	Xã	34611	xa pac nga pac nga pac nga son la 34611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.227302
03880	VN	14	Tạ Khoa	Ta Khoa	Xã Tạ Khoa	Ta Khoa Commune	ta_khoa	Xã	34616	xa ta khoa ta khoa ta khoa son la 34616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.227524
03892	VN	14	Chiềng Sại	Chieng Sai	Xã Chiềng Sại	Chieng Sai Commune	chieng_sai	Xã	34618	xa chieng sai chieng sai chieng sai son la 34618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.2278
03901	VN	14	Suối Tọ	Suoi To	Xã Suối Tọ	Suoi To Commune	suoi_to	Xã	34910	xa suoi to suoi to suoi to son la 34910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.228277
03907	VN	14	Mường Cơi	Muong Coi	Xã Mường Cơi	Muong Coi Commune	muong_coi	Xã	34908	xa muong coi muong coi muong coi son la 34908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.228562
03910	VN	14	Phù Yên	Phu Yen	Xã Phù Yên	Phu Yen Commune	phu_yen	Xã	34933	xa phu yen phu yen phu yen son la 34933	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.228849
03922	VN	14	Gia Phù	Gia Phu	Xã Gia Phù	Gia Phu Commune	gia_phu	Xã	34916	xa gia phu gia phu gia phu son la 34916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.229061
03943	VN	14	Mường Bang	Muong Bang	Xã Mường Bang	Muong Bang Commune	muong_bang	Xã	34932	xa muong bang muong bang muong bang son la 34932	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.229253
03958	VN	14	Tường Hạ	Tuong Ha	Xã Tường Hạ	Tuong Ha Commune	tuong_ha	Xã	34923	xa tuong ha tuong ha tuong ha son la 34923	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.229445
03961	VN	14	Kim Bon	Kim Bon	Xã Kim Bon	Kim Bon Commune	kim_bon	Xã	34921	xa kim bon kim bon kim bon son la 34921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.22964
03970	VN	14	Tân Phong	Tan Phong	Xã Tân Phong	Tan Phong Commune	tan_phong	Xã	34930	xa tan phong tan phong tan phong son la 34930	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.229849
03979	VN	14	Mộc Sơn	Moc Son	Phường Mộc Sơn	Moc Son Ward	moc_son	Phường	34721	phuong moc son moc son moc son son la 34721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.230041
03980	VN	14	Mộc Châu	Moc Chau	Phường Mộc Châu	Moc Chau Ward	moc_chau	Phường	34725	phuong moc chau moc chau moc chau son la 34725	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.23023
03982	VN	14	Thảo Nguyên	Thao Nguyen	Phường Thảo Nguyên	Thao Nguyen Ward	thao_nguyen	Phường	34722	phuong thao nguyen thao nguyen thao nguyen son la 34722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.23042
03985	VN	14	Chiềng Sơn	Chieng Son	Xã Chiềng Sơn	Chieng Son Commune	chieng_son	Xã	34718	xa chieng son chieng son chieng son son la 34718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.230611
03997	VN	14	Tân Yên	Tan Yen	Xã Tân Yên	Tan Yen Commune	tan_yen	Xã	34711	xa tan yen tan yen tan yen son la 34711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.230801
04000	VN	14	Đoàn Kết	Doan Ket	Xã Đoàn Kết	Doan Ket Commune	doan_ket	Xã	34709	xa doan ket doan ket doan ket son la 34709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.230993
04006	VN	14	Song Khủa	Song Khua	Xã Song Khủa	Song Khua Commune	song_khua	Xã	34812	xa song khua song khua song khua son la 34812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.231196
04018	VN	14	Tô Múa	To Mua	Xã Tô Múa	To Mua Commune	to_mua	Xã	34815	xa to mua to mua to mua son la 34815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.231388
04033	VN	14	Vân Sơn	Van Son	Phường Vân Sơn	Van Son Ward	van_son	Phường	34724	phuong van son van son van son son la 34724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.231582
04045	VN	14	Lóng Sập	Long Sap	Xã Lóng Sập	Long Sap Commune	long_sap	Xã	34717	xa long sap long sap long sap son la 34717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.231908
04048	VN	14	Vân Hồ	Van Ho	Xã Vân Hồ	Van Ho Commune	van_ho	Xã	34806	xa van ho van ho van ho son la 34806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.232135
04057	VN	14	Xuân Nha	Xuan Nha	Xã Xuân Nha	Xuan Nha Commune	xuan_nha	Xã	34818	xa xuan nha xuan nha xuan nha son la 34818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.23243
04075	VN	14	Yên Châu	Yen Chau	Xã Yên Châu	Yen Chau Commune	yen_chau	Xã	34656	xa yen chau yen chau yen chau son la 34656	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.232767
04078	VN	14	Chiềng Hặc	Chieng Hac	Xã Chiềng Hặc	Chieng Hac Commune	chieng_hac	Xã	34666	xa chieng hac chieng hac chieng hac son la 34666	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.233426
04087	VN	14	Yên Sơn	Yen Son	Xã Yên Sơn	Yen Son Commune	yen_son	Xã	34662	xa yen son yen son yen son son la 34662	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.233826
04096	VN	14	Lóng Phiêng	Long Phieng	Xã Lóng Phiêng	Long Phieng Commune	long_phieng	Xã	34667	xa long phieng long phieng long phieng son la 34667	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.234129
04099	VN	14	Phiêng Khoài	Phieng Khoai	Xã Phiêng Khoài	Phieng Khoai Commune	phieng_khoai	Xã	34664	xa phieng khoai phieng khoai phieng khoai son la 34664	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.234707
04105	VN	14	Mai Sơn	Mai Son	Xã Mai Sơn	Mai Son Commune	mai_son	Xã	34528	xa mai son mai son mai son son la 34528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.234936
04108	VN	14	Chiềng Sung	Chieng Sung	Xã Chiềng Sung	Chieng Sung Commune	chieng_sung	Xã	34510	xa chieng sung chieng sung chieng sung son la 34510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.235159
04117	VN	14	Mường Chanh	Muong Chanh	Xã Mường Chanh	Muong Chanh Commune	muong_chanh	Xã	34516	xa muong chanh muong chanh muong chanh son la 34516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.235378
04123	VN	14	Chiềng Mung	Chieng Mung	Xã Chiềng Mung	Chieng Mung Commune	chieng_mung	Xã	34513	xa chieng mung chieng mung chieng mung son la 34513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.235688
04132	VN	14	Chiềng Mai	Chieng Mai	Xã Chiềng Mai	Chieng Mai Commune	chieng_mai	Xã	34520	xa chieng mai chieng mai chieng mai son la 34520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.237705
04136	VN	14	Tà Hộc	Ta Hoc	Xã Tà Hộc	Ta Hoc Commune	ta_hoc	Xã	34508	xa ta hoc ta hoc ta hoc son la 34508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.238497
04144	VN	14	Phiêng Cằm	Phieng Cam	Xã Phiêng Cằm	Phieng Cam Commune	phieng_cam	Xã	34518	xa phieng cam phieng cam phieng cam son la 34518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.238742
04159	VN	14	Phiêng Pằn	Phieng Pan	Xã Phiêng Pằn	Phieng Pan Commune	phieng_pan	Xã	34524	xa phieng pan phieng pan phieng pan son la 34524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.238982
04168	VN	14	Sông Mã	Song Ma	Xã Sông Mã	Song Ma Commune	song_ma	Xã	34406	xa song ma song ma song ma son la 34406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.239207
04171	VN	14	Bó Sinh	Bo Sinh	Xã Bó Sinh	Bo Sinh Commune	bo_sinh	Xã	34412	xa bo sinh bo sinh bo sinh son la 34412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.239493
04183	VN	14	Mường Lầm	Muong Lam	Xã Mường Lầm	Muong Lam Commune	muong_lam	Xã	34411	xa muong lam muong lam muong lam son la 34411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.239867
04186	VN	14	Nậm Ty	Nam Ty	Xã Nậm Ty	Nam Ty Commune	nam_ty	Xã	34409	xa nam ty nam ty nam ty son la 34409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24016
04195	VN	14	Chiềng Sơ	Chieng So	Xã Chiềng Sơ	Chieng So Commune	chieng_so	Xã	34417	xa chieng so chieng so chieng so son la 34417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24045
04204	VN	14	Chiềng Khoong	Chieng Khoong	Xã Chiềng Khoong	Chieng Khoong Commune	chieng_khoong	Xã	34407	xa chieng khoong chieng khoong chieng khoong son la 34407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.240777
04210	VN	14	Huổi Một	Huoi Mot	Xã Huổi Một	Huoi Mot Commune	huoi_mot	Xã	34419	xa huoi mot huoi mot huoi mot son la 34419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.241196
04219	VN	14	Mường Hung	Muong Hung	Xã Mường Hung	Muong Hung Commune	muong_hung	Xã	34421	xa muong hung muong hung muong hung son la 34421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.241527
04222	VN	14	Chiềng Khương	Chieng Khuong	Xã Chiềng Khương	Chieng Khuong Commune	chieng_khuong	Xã	34422	xa chieng khuong chieng khuong chieng khuong son la 34422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.241911
04228	VN	14	Púng Bánh	Pung Banh	Xã Púng Bánh	Pung Banh Commune	pung_banh	Xã	34458	xa pung banh pung banh pung banh son la 34458	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.242253
04231	VN	14	Sốp Cộp	Sop Cop	Xã Sốp Cộp	Sop Cop Commune	sop_cop	Xã	34456	xa sop cop sop cop sop cop son la 34456	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.242507
04240	VN	14	Mường Lèo	Muong Leo	Xã Mường Lèo	Muong Leo Commune	muong_leo	Xã	34460	xa muong leo muong leo muong leo son la 34460	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24271
04246	VN	14	Mường Lạn	Muong Lan	Xã Mường Lạn	Muong Lan Commune	muong_lan	Xã	34463	xa muong lan muong lan muong lan son la 34463	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.242912
02647	VN	15	Lào Cai	Lao Cai	Phường Lào Cai	Lao Cai Ward	lao_cai	Phường	31109	phuong lao cai lao cai lao cai lao cai 31109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.243146
02671	VN	15	Cam Đường	Cam Duong	Phường Cam Đường	Cam Duong Ward	cam_duong	Phường	31116	phuong cam duong cam duong cam duong lao cai 31116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.243381
02680	VN	15	Hợp Thành	Hop Thanh	Xã Hợp Thành	Hop Thanh Commune	hop_thanh	Xã	31115	xa hop thanh hop thanh hop thanh lao cai 31115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.243584
02683	VN	15	Bát Xát	Bat Xat	Xã Bát Xát	Bat Xat Commune	bat_xat	Xã	31606	xa bat xat bat xat bat xat lao cai 31606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24379
02686	VN	15	A Mú Sung	A Mu Sung	Xã A Mú Sung	A Mu Sung Commune	a_mu_sung	Xã	31612	xa a mu sung a mu sung a mu sung lao cai 31612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.243993
02695	VN	15	Trịnh Tường	Trinh Tuong	Xã Trịnh Tường	Trinh Tuong Commune	trinh_tuong	Xã	31610	xa trinh tuong trinh tuong trinh tuong lao cai 31610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.244244
02701	VN	15	Y Tý	Y Ty	Xã Y Tý	Y Ty Commune	y_ty	Xã	31615	xa y ty y ty y ty lao cai 31615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.244442
02707	VN	15	Dền Sáng	Den Sang	Xã Dền Sáng	Den Sang Commune	den_sang	Xã	31616	xa den sang den sang den sang lao cai 31616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.244656
02725	VN	15	Bản Xèo	Ban Xeo	Xã Bản Xèo	Ban Xeo Commune	ban_xeo	Xã	31622	xa ban xeo ban xeo ban xeo lao cai 31622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.244928
02728	VN	15	Mường Hum	Muong Hum	Xã Mường Hum	Muong Hum Commune	muong_hum	Xã	31619	xa muong hum muong hum muong hum lao cai 31619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.245158
02746	VN	15	Cốc San	Coc San	Xã Cốc San	Coc San Commune	coc_san	Xã	31123	xa coc san coc san coc san lao cai 31123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.245363
02752	VN	15	Pha Long	Pha Long	Xã Pha Long	Pha Long Commune	pha_long	Xã	31509	xa pha long pha long pha long lao cai 31509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.245632
02761	VN	15	Mường Khương	Muong Khuong	Xã Mường Khương	Muong Khuong Commune	muong_khuong	Xã	31506	xa muong khuong muong khuong muong khuong lao cai 31506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.245845
02782	VN	15	Cao Sơn	Cao Son	Xã Cao Sơn	Cao Son Commune	cao_son	Xã	31517	xa cao son cao son cao son lao cai 31517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.246089
02788	VN	15	Bản Lầu	Ban Lau	Xã Bản Lầu	Ban Lau Commune	ban_lau	Xã	31513	xa ban lau ban lau ban lau lao cai 31513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.246316
02809	VN	15	Si Ma Cai	Si Ma Cai	Xã Si Ma Cai	Si Ma Cai Commune	si_ma_cai	Xã	31406	xa si ma cai si ma cai si ma cai lao cai 31406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.246525
02824	VN	15	Sín Chéng	Sin Cheng	Xã Sín Chéng	Sin Cheng Commune	sin_cheng	Xã	31410	xa sin cheng sin cheng sin cheng lao cai 31410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.246739
02839	VN	15	Bắc Hà	Bac Ha	Xã Bắc Hà	Bac Ha Commune	bac_ha	Xã	31306	xa bac ha bac ha bac ha lao cai 31306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.246946
02842	VN	15	Tả Củ Tỷ	Ta Cu Ty	Xã Tả Củ Tỷ	Ta Cu Ty Commune	ta_cu_ty	Xã	31309	xa ta cu ty ta cu ty ta cu ty lao cai 31309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24715
02848	VN	15	Lùng Phình	Lung Phinh	Xã Lùng Phình	Lung Phinh Commune	lung_phinh	Xã	31312	xa lung phinh lung phinh lung phinh lao cai 31312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.247358
02869	VN	15	Bản Liền	Ban Lien	Xã Bản Liền	Ban Lien Commune	ban_lien	Xã	31326	xa ban lien ban lien ban lien lao cai 31326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.247573
02890	VN	15	Bảo Nhai	Bao Nhai	Xã Bảo Nhai	Bao Nhai Commune	bao_nhai	Xã	31321	xa bao nhai bao nhai bao nhai lao cai 31321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.247791
02896	VN	15	Cốc Lầu	Coc Lau	Xã Cốc Lầu	Coc Lau Commune	coc_lau	Xã	31322	xa coc lau coc lau coc lau lao cai 31322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.248022
02902	VN	15	Phong Hải	Phong Hai	Xã Phong Hải	Phong Hai Commune	phong_hai	Xã	31222	xa phong hai phong hai phong hai lao cai 31222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.248269
02905	VN	15	Bảo Thắng	Bao Thang	Xã Bảo Thắng	Bao Thang Commune	bao_thang	Xã	31221	xa bao thang bao thang bao thang lao cai 31221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24852
02908	VN	15	Tằng Loỏng	Tang Loong	Xã Tằng Loỏng	Tang Loong Commune	tang_loong	Xã	31216	xa tang loong tang loong tang loong lao cai 31216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.24874
02923	VN	15	Gia Phú	Gia Phu	Xã Gia Phú	Gia Phu Commune	gia_phu	Xã	31213	xa gia phu gia phu gia phu lao cai 31213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.252462
02926	VN	15	Xuân Quang	Xuan Quang	Xã Xuân Quang	Xuan Quang Commune	xuan_quang	Xã	31207	xa xuan quang xuan quang xuan quang lao cai 31207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.252745
02947	VN	15	Bảo Yên	Bao Yen	Xã Bảo Yên	Bao Yen Commune	bao_yen	Xã	31924	xa bao yen bao yen bao yen lao cai 31924	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.252975
02953	VN	15	Nghĩa Đô	Nghia Do	Xã Nghĩa Đô	Nghia Do Commune	nghia_do	Xã	31910	xa nghia do nghia do nghia do lao cai 31910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.253195
02962	VN	15	Xuân Hoà	Xuan Hoa	Xã Xuân Hoà	Xuan Hoa Commune	xuan_hoa	Xã	31908	xa xuan hoa xuan hoa xuan hoa lao cai 31908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.253421
02968	VN	15	Thượng Hà	Thuong Ha	Xã Thượng Hà	Thuong Ha Commune	thuong_ha	Xã	31913	xa thuong ha thuong ha thuong ha lao cai 31913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.253661
02989	VN	15	Bảo Hà	Bao Ha	Xã Bảo Hà	Bao Ha Commune	bao_ha	Xã	31918	xa bao ha bao ha bao ha lao cai 31918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.25389
02998	VN	15	Phúc Khánh	Phuc Khanh	Xã Phúc Khánh	Phuc Khanh Commune	phuc_khanh	Xã	31921	xa phuc khanh phuc khanh phuc khanh lao cai 31921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.254128
03004	VN	15	Ngũ Chỉ Sơn	Ngu Chi Son	Xã Ngũ Chỉ Sơn	Ngu Chi Son Commune	ngu_chi_son	Xã	31710	xa ngu chi son ngu chi son ngu chi son lao cai 31710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.254347
03006	VN	15	Sa Pa	Sa Pa	Phường Sa Pa	Sa Pa Ward	sa_pa	Phường	31706	phuong sa pa sa pa sa pa lao cai 31706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.254575
03013	VN	15	Tả Phìn	Ta Phin	Xã Tả Phìn	Ta Phin Commune	ta_phin	Xã	31709	xa ta phin ta phin ta phin lao cai 31709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.254799
03037	VN	15	Tả Van	Ta Van	Xã Tả Van	Ta Van Commune	ta_van	Xã	31714	xa ta van ta van ta van lao cai 31714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.255026
03043	VN	15	Mường Bo	Muong Bo	Xã Mường Bo	Muong Bo Commune	muong_bo	Xã	31718	xa muong bo muong bo muong bo lao cai 31718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.255246
03046	VN	15	Bản Hồ	Ban Ho	Xã Bản Hồ	Ban Ho Commune	ban_ho	Xã	31715	xa ban ho ban ho ban ho lao cai 31715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.255548
03061	VN	15	Võ Lao	Vo Lao	Xã Võ Lao	Vo Lao Commune	vo_lao	Xã	31810	xa vo lao vo lao vo lao lao cai 31810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.255785
03076	VN	15	Nậm Chày	Nam Chay	Xã Nậm Chày	Nam Chay Commune	nam_chay	Xã	31815	xa nam chay nam chay nam chay lao cai 31815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.256011
03082	VN	15	Văn Bàn	Van Ban	Xã Văn Bàn	Van Ban Commune	van_ban	Xã	31829	xa van ban van ban van ban lao cai 31829	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.256369
03085	VN	15	Nậm Xé	Nam Xe	Xã Nậm Xé	Nam Xe Commune	nam_xe	Xã	31816	xa nam xe nam xe nam xe lao cai 31816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.260842
03091	VN	15	Chiềng Ken	Chieng Ken	Xã Chiềng Ken	Chieng Ken Commune	chieng_ken	Xã	31827	xa chieng ken chieng ken chieng ken lao cai 31827	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.261082
03103	VN	15	Khánh Yên	Khanh Yen	Xã Khánh Yên	Khanh Yen Commune	khanh_yen	Xã	31830	xa khanh yen khanh yen khanh yen lao cai 31830	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.261297
03106	VN	15	Dương Quỳ	Duong Quy	Xã Dương Quỳ	Duong Quy Commune	duong_quy	Xã	31820	xa duong quy duong quy duong quy lao cai 31820	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.261514
03121	VN	15	Minh Lương	Minh Luong	Xã Minh Lương	Minh Luong Commune	minh_luong	Xã	31817	xa minh luong minh luong minh luong lao cai 31817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.261741
04252	VN	15	Yên Bái	Yen Bai	Phường Yên Bái	Yen Bai Ward	yen_bai	Phường	33123	phuong yen bai yen bai yen bai lao cai 33123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.261975
04273	VN	15	Nam Cường	Nam Cuong	Phường Nam Cường	Nam Cuong Ward	nam_cuong	Phường	33110	phuong nam cuong nam cuong nam cuong lao cai 33110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.262197
04279	VN	15	Văn Phú	Van Phu	Phường Văn Phú	Van Phu Ward	van_phu	Phường	33118	phuong van phu van phu van phu lao cai 33118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.26243
04288	VN	15	Nghĩa Lộ	Nghia Lo	Phường Nghĩa Lộ	Nghia Lo Ward	nghia_lo	Phường	33713	phuong nghia lo nghia lo nghia lo lao cai 33713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.262629
04303	VN	15	Lục Yên	Luc Yen	Xã Lục Yên	Luc Yen Commune	luc_yen	Xã	33330	xa luc yen luc yen luc yen lao cai 33330	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.262851
04309	VN	15	Lâm Thượng	Lam Thuong	Xã Lâm Thượng	Lam Thuong Commune	lam_thuong	Xã	33312	xa lam thuong lam thuong lam thuong lao cai 33312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.263048
04336	VN	15	Tân Lĩnh	Tan Linh	Xã Tân Lĩnh	Tan Linh Commune	tan_linh	Xã	33316	xa tan linh tan linh tan linh lao cai 33316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.263258
04342	VN	15	Khánh Hoà	Khanh Hoa	Xã Khánh Hoà	Khanh Hoa Commune	khanh_hoa	Xã	33319	xa khanh hoa khanh hoa khanh hoa lao cai 33319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.263469
04345	VN	15	Mường Lai	Muong Lai	Xã Mường Lai	Muong Lai Commune	muong_lai	Xã	33308	xa muong lai muong lai muong lai lao cai 33308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.263699
04363	VN	15	Phúc Lợi	Phuc Loi	Xã Phúc Lợi	Phuc Loi Commune	phuc_loi	Xã	33323	xa phuc loi phuc loi phuc loi lao cai 33323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.26391
04375	VN	15	Mậu A	Mau A	Xã Mậu A	Mau A Commune	mau_a	Xã	33406	xa mau a mau a mau a lao cai 33406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.26416
04381	VN	15	Lâm Giang	Lam Giang	Xã Lâm Giang	Lam Giang Commune	lam_giang	Xã	33411	xa lam giang lam giang lam giang lao cai 33411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.264391
04387	VN	15	Châu Quế	Chau Que	Xã Châu Quế	Chau Que Commune	chau_que	Xã	33433	xa chau que chau que chau que lao cai 33433	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.2646
04399	VN	15	Đông Cuông	Dong Cuong	Xã Đông Cuông	Dong Cuong Commune	dong_cuong	Xã	33416	xa dong cuong dong cuong dong cuong lao cai 33416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.264807
04402	VN	15	Phong Dụ Hạ	Phong Du Ha	Xã Phong Dụ Hạ	Phong Du Ha Commune	phong_du_ha	Xã	33417	xa phong du ha phong du ha phong du ha lao cai 33417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.265019
04423	VN	15	Phong Dụ Thượng	Phong Du Thuong	Xã Phong Dụ Thượng	Phong Du Thuong Commune	phong_du_thuong	Xã	33418	xa phong du thuong phong du thuong phong du thuong lao cai 33418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.265238
04429	VN	15	Tân Hợp	Tan Hop	Xã Tân Hợp	Tan Hop Commune	tan_hop	Xã	33420	xa tan hop tan hop tan hop lao cai 33420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.265457
04441	VN	15	Xuân Ái	Xuan Ai	Xã Xuân Ái	Xuan Ai Commune	xuan_ai	Xã	33428	xa xuan ai xuan ai xuan ai lao cai 33428	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.270195
04450	VN	15	Mỏ Vàng	Mo Vang	Xã Mỏ Vàng	Mo Vang Commune	mo_vang	Xã	33425	xa mo vang mo vang mo vang lao cai 33425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.270427
04456	VN	15	Mù Cang Chải	Mu Cang Chai	Xã Mù Cang Chải	Mu Cang Chai Commune	mu_cang_chai	Xã	33506	xa mu cang chai mu cang chai mu cang chai lao cai 33506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.270769
04462	VN	15	Nậm Có	Nam Co	Xã Nậm Có	Nam Co Commune	nam_co	Xã	33519	xa nam co nam co nam co lao cai 33519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.271062
04465	VN	15	Khao Mang	Khao Mang	Xã Khao Mang	Khao Mang Commune	khao_mang	Xã	33508	xa khao mang khao mang khao mang lao cai 33508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.271269
04474	VN	15	Lao Chải	Lao Chai	Xã Lao Chải	Lao Chai Commune	lao_chai	Xã	33510	xa lao chai lao chai lao chai lao cai 33510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.271638
04489	VN	15	Chế Tạo	Che Tao	Xã Chế Tạo	Che Tao Commune	che_tao	Xã	33512	xa che tao che tao che tao lao cai 33512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.271857
04492	VN	15	Púng Luông	Pung Luong	Xã Púng Luông	Pung Luong Commune	pung_luong	Xã	33514	xa pung luong pung luong pung luong lao cai 33514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.27206
04498	VN	15	Trấn Yên	Tran Yen	Xã Trấn Yên	Tran Yen Commune	tran_yen	Xã	33928	xa tran yen tran yen tran yen lao cai 33928	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.272313
04531	VN	15	Quy Mông	Quy Mong	Xã Quy Mông	Quy Mong Commune	quy_mong	Xã	33913	xa quy mong quy mong quy mong lao cai 33913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.272572
04537	VN	15	Lương Thịnh	Luong Thinh	Xã Lương Thịnh	Luong Thinh Commune	luong_thinh	Xã	33923	xa luong thinh luong thinh luong thinh lao cai 33923	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.272768
04543	VN	15	Âu Lâu	Au Lau	Phường Âu Lâu	Au Lau Ward	au_lau	Phường	33112	phuong au lau au lau au lau lao cai 33112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.273013
04564	VN	15	Việt Hồng	Viet Hong	Xã Việt Hồng	Viet Hong Commune	viet_hong	Xã	33918	xa viet hong viet hong viet hong lao cai 33918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.273246
04576	VN	15	Hưng Khánh	Hung Khanh	Xã Hưng Khánh	Hung Khanh Commune	hung_khanh	Xã	33916	xa hung khanh hung khanh hung khanh lao cai 33916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.273725
04585	VN	15	Hạnh Phúc	Hanh Phuc	Xã Hạnh Phúc	Hanh Phuc Commune	hanh_phuc	Xã	33618	xa hanh phuc hanh phuc hanh phuc lao cai 33618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.274211
04603	VN	15	Tà Xi Láng	Ta Xi Lang	Xã Tà Xi Láng	Ta Xi Lang Commune	ta_xi_lang	Xã	33615	xa ta xi lang ta xi lang ta xi lang lao cai 33615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.274758
04606	VN	15	Trạm Tấu	Tram Tau	Xã Trạm Tấu	Tram Tau Commune	tram_tau	Xã	33609	xa tram tau tram tau tram tau lao cai 33609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.275084
04609	VN	15	Phình Hồ	Phinh Ho	Xã Phình Hồ	Phinh Ho Commune	phinh_ho	Xã	33616	xa phinh ho phinh ho phinh ho lao cai 33616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.275345
04630	VN	15	Tú Lệ	Tu Le	Xã Tú Lệ	Tu Le Commune	tu_le	Xã	33814	xa tu le tu le tu le lao cai 33814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.275667
04636	VN	15	Gia Hội	Gia Hoi	Xã Gia Hội	Gia Hoi Commune	gia_hoi	Xã	33812	xa gia hoi gia hoi gia hoi lao cai 33812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.276705
04651	VN	15	Sơn Lương	Son Luong	Xã Sơn Lương	Son Luong Commune	son_luong	Xã	33816	xa son luong son luong son luong lao cai 33816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.276929
04660	VN	15	Liên Sơn	Lien Son	Xã Liên Sơn	Lien Son Commune	lien_son	Xã	33837	xa lien son lien son lien son lao cai 33837	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.277153
04663	VN	15	Trung Tâm	Trung Tam	Phường Trung Tâm	Trung Tam Ward	trung_tam	Phường	33706	phuong trung tam trung tam trung tam lao cai 33706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.277365
04672	VN	15	Văn Chấn	Van Chan	Xã Văn Chấn	Van Chan Commune	van_chan	Xã	33838	xa van chan van chan van chan lao cai 33838	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.277673
04681	VN	15	Cầu Thia	Cau Thia	Phường Cầu Thia	Cau Thia Ward	cau_thia	Phường	33712	phuong cau thia cau thia cau thia lao cai 33712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.277887
04693	VN	15	Cát Thịnh	Cat Thinh	Xã Cát Thịnh	Cat Thinh Commune	cat_thinh	Xã	33828	xa cat thinh cat thinh cat thinh lao cai 33828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.278105
04699	VN	15	Chấn Thịnh	Chan Thinh	Xã Chấn Thịnh	Chan Thinh Commune	chan_thinh	Xã	33833	xa chan thinh chan thinh chan thinh lao cai 33833	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.278305
04705	VN	15	Thượng Bằng La	Thuong Bang La	Xã Thượng Bằng La	Thuong Bang La Commune	thuong_bang_la	Xã	33829	xa thuong bang la thuong bang la thuong bang la lao cai 33829	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.278511
04711	VN	15	Nghĩa Tâm	Nghia Tam	Xã Nghĩa Tâm	Nghia Tam Commune	nghia_tam	Xã	33831	xa nghia tam nghia tam nghia tam lao cai 33831	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.278709
04714	VN	15	Yên Bình	Yen Binh	Xã Yên Bình	Yen Binh Commune	yen_binh	Xã	33206	xa yen binh yen binh yen binh lao cai 33206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.278911
04717	VN	15	Thác Bà	Thac Ba	Xã Thác Bà	Thac Ba Commune	thac_ba	Xã	33231	xa thac ba thac ba thac ba lao cai 33231	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.279105
04726	VN	15	Cảm Nhân	Cam Nhan	Xã Cảm Nhân	Cam Nhan Commune	cam_nhan	Xã	33215	xa cam nhan cam nhan cam nhan lao cai 33215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.279312
04744	VN	15	Yên Thành	Yen Thanh	Xã Yên Thành	Yen Thanh Commune	yen_thanh	Xã	33212	xa yen thanh yen thanh yen thanh lao cai 33212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.279512
04750	VN	15	Bảo Ái	Bao Ai	Xã Bảo Ái	Bao Ai Commune	bao_ai	Xã	33221	xa bao ai bao ai bao ai lao cai 33221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.27971
01840	VN	19	Đức Xuân	Duc Xuan	Phường Đức Xuân	Duc Xuan Ward	duc_xuan	Phường	23107	phuong duc xuan duc xuan duc xuan thai nguyen 23107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.279908
01843	VN	19	Bắc Kạn	Bac Kan	Phường Bắc Kạn	Bac Kan Ward	bac_kan	Phường	23114	phuong bac kan bac kan bac kan thai nguyen 23114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.2801
01849	VN	19	Phong Quang	Phong Quang	Xã Phong Quang	Phong Quang Commune	phong_quang	Xã	23225	xa phong quang phong quang phong quang thai nguyen 23225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.280297
01864	VN	19	Bằng Thành	Bang Thanh	Xã Bằng Thành	Bang Thanh Commune	bang_thanh	Xã	23407	xa bang thanh bang thanh bang thanh thai nguyen 23407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.280494
01879	VN	19	Cao Minh	Cao Minh	Xã Cao Minh	Cao Minh Commune	cao_minh	Xã	23416	xa cao minh cao minh cao minh thai nguyen 23416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.280693
01882	VN	19	Nghiên Loan	Nghien Loan	Xã Nghiên Loan	Nghien Loan Commune	nghien_loan	Xã	23413	xa nghien loan nghien loan nghien loan thai nguyen 23413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.280888
01894	VN	19	Phúc Lộc	Phuc Loc	Xã Phúc Lộc	Phuc Loc Commune	phuc_loc	Xã	23508	xa phuc loc phuc loc phuc loc thai nguyen 23508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.281085
01906	VN	19	Ba Bể	Ba Be	Xã Ba Bể	Ba Be Commune	ba_be	Xã	23522	xa ba be ba be ba be thai nguyen 23522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.281294
01912	VN	19	Chợ Rã	Cho Ra	Xã Chợ Rã	Cho Ra Commune	cho_ra	Xã	23506	xa cho ra cho ra cho ra thai nguyen 23506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.281494
01921	VN	19	Thượng Minh	Thuong Minh	Xã Thượng Minh	Thuong Minh Commune	thuong_minh	Xã	23523	xa thuong minh thuong minh thuong minh thai nguyen 23523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.281689
01933	VN	19	Đồng Phúc	Dong Phuc	Xã Đồng Phúc	Dong Phuc Commune	dong_phuc	Xã	23521	xa dong phuc dong phuc dong phuc thai nguyen 23521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.281887
01936	VN	19	Nà Phặc	Na Phac	Xã Nà Phặc	Na Phac Commune	na_phac	Xã	23312	xa na phac na phac na phac thai nguyen 23312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.282372
01942	VN	19	Bằng Vân	Bang Van	Xã Bằng Vân	Bang Van Commune	bang_van	Xã	23308	xa bang van bang van bang van thai nguyen 23308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.282723
01954	VN	19	Ngân Sơn	Ngan Son	Xã Ngân Sơn	Ngan Son Commune	ngan_son	Xã	23317	xa ngan son ngan son ngan son thai nguyen 23317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.283027
01957	VN	19	Thượng Quan	Thuong Quan	Xã Thượng Quan	Thuong Quan Commune	thuong_quan	Xã	23316	xa thuong quan thuong quan thuong quan thai nguyen 23316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.285395
01960	VN	19	Hiệp Lực	Hiep Luc	Xã Hiệp Lực	Hiep Luc Commune	hiep_luc	Xã	23313	xa hiep luc hiep luc hiep luc thai nguyen 23313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.285781
01969	VN	19	Phủ Thông	Phu Thong	Xã Phủ Thông	Phu Thong Commune	phu_thong	Xã	23206	xa phu thong phu thong phu thong thai nguyen 23206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.292154
01981	VN	19	Vĩnh Thông	Vinh Thong	Xã Vĩnh Thông	Vinh Thong Commune	vinh_thong	Xã	23223	xa vinh thong vinh thong vinh thong thai nguyen 23223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.29299
02008	VN	19	Cẩm Giàng	Cam Giang	Xã Cẩm Giàng	Cam Giang Commune	cam_giang	Xã	23217	xa cam giang cam giang cam giang thai nguyen 23217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.293338
02014	VN	19	Bạch Thông	Bach Thong	Xã Bạch Thông	Bach Thong Commune	bach_thong	Xã	23224	xa bach thong bach thong bach thong thai nguyen 23224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.293662
02020	VN	19	Chợ Đồn	Cho Don	Xã Chợ Đồn	Cho Don Commune	cho_don	Xã	23628	xa cho don cho don cho don thai nguyen 23628	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.293892
02026	VN	19	Nam Cường	Nam Cuong	Xã Nam Cường	Nam Cuong Commune	nam_cuong	Xã	23612	xa nam cuong nam cuong nam cuong thai nguyen 23612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.294419
02038	VN	19	Quảng Bạch	Quang Bach	Xã Quảng Bạch	Quang Bach Commune	quang_bach	Xã	23615	xa quang bach quang bach quang bach thai nguyen 23615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.294799
02044	VN	19	Yên Thịnh	Yen Thinh	Xã Yên Thịnh	Yen Thinh Commune	yen_thinh	Xã	23618	xa yen thinh yen thinh yen thinh thai nguyen 23618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.295033
02071	VN	19	Nghĩa Tá	Nghia Ta	Xã Nghĩa Tá	Nghia Ta Commune	nghia_ta	Xã	23620	xa nghia ta nghia ta nghia ta thai nguyen 23620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.295236
02083	VN	19	Yên Phong	Yen Phong	Xã Yên Phong	Yen Phong Commune	yen_phong	Xã	23622	xa yen phong yen phong yen phong thai nguyen 23622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.295444
02086	VN	19	Chợ Mới	Cho Moi	Xã Chợ Mới	Cho Moi Commune	cho_moi	Xã	23723	xa cho moi cho moi cho moi thai nguyen 23723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.295644
02101	VN	19	Thanh Mai	Thanh Mai	Xã Thanh Mai	Thanh Mai Commune	thanh_mai	Xã	23714	xa thanh mai thanh mai thanh mai thai nguyen 23714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.295846
02104	VN	19	Tân Kỳ	Tan Ky	Xã Tân Kỳ	Tan Ky Commune	tan_ky	Xã	23722	xa tan ky tan ky tan ky thai nguyen 23722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.296048
02107	VN	19	Thanh Thịnh	Thanh Thinh	Xã Thanh Thịnh	Thanh Thinh Commune	thanh_thinh	Xã	23716	xa thanh thinh thanh thinh thanh thinh thai nguyen 23716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.296243
02116	VN	19	Yên Bình	Yen Binh	Xã Yên Bình	Yen Binh Commune	yen_binh	Xã	23724	xa yen binh yen binh yen binh thai nguyen 23724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.296455
02143	VN	19	Văn Lang	Van Lang	Xã Văn Lang	Van Lang Commune	van_lang	Xã	23811	xa van lang van lang van lang thai nguyen 23811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.296672
02152	VN	19	Cường Lợi	Cuong Loi	Xã Cường Lợi	Cuong Loi Commune	cuong_loi	Xã	23808	xa cuong loi cuong loi cuong loi thai nguyen 23808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.29688
02155	VN	19	Na Rì	Na Ri	Xã Na Rì	Na Ri Commune	na_ri	Xã	23828	xa na ri na ri na ri thai nguyen 23828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.297079
02176	VN	19	Trần Phú	Tran Phu	Xã Trần Phú	Tran Phu Commune	tran_phu	Xã	23821	xa tran phu tran phu tran phu thai nguyen 23821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.297292
02185	VN	19	Côn Minh	Con Minh	Xã Côn Minh	Con Minh Commune	con_minh	Xã	23815	xa con minh con minh con minh thai nguyen 23815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.297492
02191	VN	19	Xuân Dương	Xuan Duong	Xã Xuân Dương	Xuan Duong Commune	xuan_duong	Xã	23819	xa xuan duong xuan duong xuan duong thai nguyen 23819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.297691
05443	VN	19	Phan Đình Phùng	Phan Dinh Phung	Phường Phan Đình Phùng	Phan Dinh Phung Ward	phan_dinh_phung	Phường	24124	phuong phan dinh phung phan dinh phung phan dinh phung thai nguyen 24124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.297977
05455	VN	19	Quyết Thắng	Quyet Thang	Phường Quyết Thắng	Quyet Thang Ward	quyet_thang	Phường	24119	phuong quyet thang quyet thang quyet thang thai nguyen 24119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.298204
05467	VN	19	Gia Sàng	Gia Sang	Phường Gia Sàng	Gia Sang Ward	gia_sang	Phường	24127	phuong gia sang gia sang gia sang thai nguyen 24127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.298413
05482	VN	19	Quan Triều	Quan Trieu	Phường Quan Triều	Quan Trieu Ward	quan_trieu	Phường	24114	phuong quan trieu quan trieu quan trieu thai nguyen 24114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.298661
05488	VN	19	Đại Phúc	Dai Phuc	Xã Đại Phúc	Dai Phuc Commune	dai_phuc	Xã	24138	xa dai phuc dai phuc dai phuc thai nguyen 24138	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.301388
05500	VN	19	Tích Lương	Tich Luong	Phường Tích Lương	Tich Luong Ward	tich_luong	Phường	24131	phuong tich luong tich luong tich luong thai nguyen 24131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.302039
05503	VN	19	Tân Cương	Tan Cuong	Xã Tân Cương	Tan Cuong Commune	tan_cuong	Xã	24129	xa tan cuong tan cuong tan cuong thai nguyen 24129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.302382
05518	VN	19	Sông Công	Song Cong	Phường Sông Công	Song Cong Ward	song_cong	Phường	24817	phuong song cong song cong song cong thai nguyen 24817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.302637
05528	VN	19	Bách Quang	Bach Quang	Phường Bách Quang	Bach Quang Ward	bach_quang	Phường	24806	phuong bach quang bach quang bach quang thai nguyen 24806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.3118
05533	VN	19	Bá Xuyên	Ba Xuyen	Phường Bá Xuyên	Ba Xuyen Ward	ba_xuyen	Phường	24807	phuong ba xuyen ba xuyen ba xuyen thai nguyen 24807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.312546
05542	VN	19	Lam Vỹ	Lam Vy	Xã Lam Vỹ	Lam Vy Commune	lam_vy	Xã	24509	xa lam vy lam vy lam vy thai nguyen 24509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.312813
05551	VN	19	Kim Phượng	Kim Phuong	Xã Kim Phượng	Kim Phuong Commune	kim_phuong	Xã	24512	xa kim phuong kim phuong kim phuong thai nguyen 24512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.313056
05563	VN	19	Phượng Tiến	Phuong Tien	Xã Phượng Tiến	Phuong Tien Commune	phuong_tien	Xã	24529	xa phuong tien phuong tien phuong tien thai nguyen 24529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.31329
05569	VN	19	Định Hoá	Dinh Hoa	Xã Định Hoá	Dinh Hoa Commune	dinh_hoa	Xã	24530	xa dinh hoa dinh hoa dinh hoa thai nguyen 24530	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.313489
05581	VN	19	Trung Hội	Trung Hoi	Xã Trung Hội	Trung Hoi Commune	trung_hoi	Xã	24528	xa trung hoi trung hoi trung hoi thai nguyen 24528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.313701
05587	VN	19	Bình Yên	Binh Yen	Xã Bình Yên	Binh Yen Commune	binh_yen	Xã	24524	xa binh yen binh yen binh yen thai nguyen 24524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.313932
05602	VN	19	Phú Đình	Phu Dinh	Xã Phú Đình	Phu Dinh Commune	phu_dinh	Xã	24521	xa phu dinh phu dinh phu dinh thai nguyen 24521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.314198
05605	VN	19	Bình Thành	Binh Thanh	Xã Bình Thành	Binh Thanh Commune	binh_thanh	Xã	24522	xa binh thanh binh thanh binh thanh thai nguyen 24522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.314416
05611	VN	19	Phú Lương	Phu Luong	Xã Phú Lương	Phu Luong Commune	phu_luong	Xã	24421	xa phu luong phu luong phu luong thai nguyen 24421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.314663
05620	VN	19	Yên Trạch	Yen Trach	Xã Yên Trạch	Yen Trach Commune	yen_trach	Xã	24410	xa yen trach yen trach yen trach thai nguyen 24410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.314917
05632	VN	19	Hợp Thành	Hop Thanh	Xã Hợp Thành	Hop Thanh Commune	hop_thanh	Xã	24413	xa hop thanh hop thanh hop thanh thai nguyen 24413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.315215
05641	VN	19	Vô Tranh	Vo Tranh	Xã Vô Tranh	Vo Tranh Commune	vo_tranh	Xã	24418	xa vo tranh vo tranh vo tranh thai nguyen 24418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.315524
05662	VN	19	Trại Cau	Trai Cau	Xã Trại Cau	Trai Cau Commune	trai_cau	Xã	24216	xa trai cau trai cau trai cau thai nguyen 24216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.315746
05665	VN	19	Văn Lăng	Van Lang	Xã Văn Lăng	Van Lang Commune	van_lang	Xã	24211	xa van lang van lang van lang thai nguyen 24211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.315971
05674	VN	19	Quang Sơn	Quang Son	Xã Quang Sơn	Quang Son Commune	quang_son	Xã	24209	xa quang son quang son quang son thai nguyen 24209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.316242
05680	VN	19	Văn Hán	Van Han	Xã Văn Hán	Van Han Commune	van_han	Xã	24220	xa van han van han van han thai nguyen 24220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.316431
05692	VN	19	Đồng Hỷ	Dong Hy	Xã Đồng Hỷ	Dong Hy Commune	dong_hy	Xã	24221	xa dong hy dong hy dong hy thai nguyen 24221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.316627
05707	VN	19	Nam Hoà	Nam Hoa	Xã Nam Hoà	Nam Hoa Commune	nam_hoa	Xã	24215	xa nam hoa nam hoa nam hoa thai nguyen 24215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.31682
05710	VN	19	Linh Sơn	Linh Son	Phường Linh Sơn	Linh Son Ward	linh_son	Phường	24107	phuong linh son linh son linh son thai nguyen 24107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.317006
05716	VN	19	Võ Nhai	Vo Nhai	Xã Võ Nhai	Vo Nhai Commune	vo_nhai	Xã	24321	xa vo nhai vo nhai vo nhai thai nguyen 24321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.317191
05719	VN	19	Sảng Mộc	Sang Moc	Xã Sảng Mộc	Sang Moc Commune	sang_moc	Xã	24309	xa sang moc sang moc sang moc thai nguyen 24309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.317376
05722	VN	19	Nghinh Tường	Nghinh Tuong	Xã Nghinh Tường	Nghinh Tuong Commune	nghinh_tuong	Xã	24308	xa nghinh tuong nghinh tuong nghinh tuong thai nguyen 24308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.317559
05725	VN	19	Thần Sa	Than Sa	Xã Thần Sa	Than Sa Commune	than_sa	Xã	24322	xa than sa than sa than sa thai nguyen 24322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.317739
05740	VN	19	La Hiên	La Hien	Xã La Hiên	La Hien Commune	la_hien	Xã	24314	xa la hien la hien la hien thai nguyen 24314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.317919
05746	VN	19	Tràng Xá	Trang Xa	Xã Tràng Xá	Trang Xa Commune	trang_xa	Xã	24317	xa trang xa trang xa trang xa thai nguyen 24317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.318109
05755	VN	19	Dân Tiến	Dan Tien	Xã Dân Tiến	Dan Tien Commune	dan_tien	Xã	24318	xa dan tien dan tien dan tien thai nguyen 24318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.318292
05773	VN	19	Phú Xuyên	Phu Xuyen	Xã Phú Xuyên	Phu Xuyen Commune	phu_xuyen	Xã	24615	xa phu xuyen phu xuyen phu xuyen thai nguyen 24615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.318474
05776	VN	19	Đức Lương	Duc Luong	Xã Đức Lương	Duc Luong Commune	duc_luong	Xã	24609	xa duc luong duc luong duc luong thai nguyen 24609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.318667
05788	VN	19	Phú Lạc	Phu Lac	Xã Phú Lạc	Phu Lac Commune	phu_lac	Xã	24608	xa phu lac phu lac phu lac thai nguyen 24608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.318846
05800	VN	19	Phú Thịnh	Phu Thinh	Xã Phú Thịnh	Phu Thinh Commune	phu_thinh	Xã	24616	xa phu thinh phu thinh phu thinh thai nguyen 24616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.31903
05809	VN	19	An Khánh	An Khanh	Xã An Khánh	An Khanh Commune	an_khanh	Xã	24635	xa an khanh an khanh an khanh thai nguyen 24635	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.319214
05818	VN	19	La Bằng	La Bang	Xã La Bằng	La Bang Commune	la_bang	Xã	24618	xa la bang la bang la bang thai nguyen 24618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.319429
05830	VN	19	Đại Từ	Dai Tu	Xã Đại Từ	Dai Tu Commune	dai_tu	Xã	24636	xa dai tu dai tu dai tu thai nguyen 24636	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.319611
05845	VN	19	Vạn Phú	Van Phu	Xã Vạn Phú	Van Phu Commune	van_phu	Xã	24624	xa van phu van phu van phu thai nguyen 24624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.319792
05851	VN	19	Quân Chu	Quan Chu	Xã Quân Chu	Quan Chu Commune	quan_chu	Xã	24627	xa quan chu quan chu quan chu thai nguyen 24627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.319972
05857	VN	19	Phúc Thuận	Phuc Thuan	Phường Phúc Thuận	Phuc Thuan Ward	phuc_thuan	Phường	24715	phuong phuc thuan phuc thuan phuc thuan thai nguyen 24715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.320151
05860	VN	19	Phổ Yên	Pho Yen	Phường Phổ Yên	Pho Yen Ward	pho_yen	Phường	24724	phuong pho yen pho yen pho yen thai nguyen 24724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.320333
05881	VN	19	Thành Công	Thanh Cong	Xã Thành Công	Thanh Cong Commune	thanh_cong	Xã	24712	xa thanh cong thanh cong thanh cong thai nguyen 24712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.320511
05890	VN	19	Vạn Xuân	Van Xuan	Phường Vạn Xuân	Van Xuan Ward	van_xuan	Phường	24725	phuong van xuan van xuan van xuan thai nguyen 24725	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.320704
05899	VN	19	Trung Thành	Trung Thanh	Phường Trung Thành	Trung Thanh Ward	trung_thanh	Phường	24717	phuong trung thanh trung thanh trung thanh thai nguyen 24717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.320893
05908	VN	19	Phú Bình	Phu Binh	Xã Phú Bình	Phu Binh Commune	phu_binh	Xã	24926	xa phu binh phu binh phu binh thai nguyen 24926	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.321078
05917	VN	19	Tân Khánh	Tan Khanh	Xã Tân Khánh	Tan Khanh Commune	tan_khanh	Xã	24910	xa tan khanh tan khanh tan khanh thai nguyen 24910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.321258
05923	VN	19	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	24908	xa tan thanh tan thanh tan thanh thai nguyen 24908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.321439
05941	VN	19	Điềm Thuỵ	Diem Thuy	Xã Điềm Thuỵ	Diem Thuy Commune	diem_thuy	Xã	24916	xa diem thuy diem thuy diem thuy thai nguyen 24916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.321623
05953	VN	19	Kha Sơn	Kha Son	Xã Kha Sơn	Kha Son Commune	kha_son	Xã	24921	xa kha son kha son kha son thai nguyen 24921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.321811
05977	VN	20	Đông Kinh	Dong Kinh	Phường Đông Kinh	Dong Kinh Ward	dong_kinh	Phường	25107	phuong dong kinh dong kinh dong kinh lang son 25107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.322028
05983	VN	20	Lương Văn Tri	Luong Van Tri	Phường Lương Văn Tri	Luong Van Tri Ward	luong_van_tri	Phường	25114	phuong luong van tri luong van tri luong van tri lang son 25114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.322279
05986	VN	20	Tam Thanh	Tam Thanh	Phường Tam Thanh	Tam Thanh Ward	tam_thanh	Phường	25110	phuong tam thanh tam thanh tam thanh lang son 25110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.322572
06001	VN	20	Đoàn Kết	Doan Ket	Xã Đoàn Kết	Doan Ket Commune	doan_ket	Xã	25314	xa doan ket doan ket doan ket lang son 25314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.322786
06004	VN	20	Quốc Khánh	Quoc Khanh	Xã Quốc Khánh	Quoc Khanh Commune	quoc_khanh	Xã	25309	xa quoc khanh quoc khanh quoc khanh lang son 25309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.323017
06019	VN	20	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	25317	xa tan tien tan tien tan tien lang son 25317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.323218
06037	VN	20	Kháng Chiến	Khang Chien	Xã Kháng Chiến	Khang Chien Commune	khang_chien	Xã	25323	xa khang chien khang chien khang chien lang son 25323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.323449
06040	VN	20	Thất Khê	That Khe	Xã Thất Khê	That Khe Commune	that_khe	Xã	25306	xa that khe that khe that khe lang son 25306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.323676
06046	VN	20	Tràng Định	Trang Dinh	Xã Tràng Định	Trang Dinh Commune	trang_dinh	Xã	25329	xa trang dinh trang dinh trang dinh lang son 25329	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.324292
06058	VN	20	Quốc Việt	Quoc Viet	Xã Quốc Việt	Quoc Viet Commune	quoc_viet	Xã	25325	xa quoc viet quoc viet quoc viet lang son 25325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.324619
06073	VN	20	Hoa Thám	Hoa Tham	Xã Hoa Thám	Hoa Tham Commune	hoa_tham	Xã	25410	xa hoa tham hoa tham hoa tham lang son 25410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.324928
06076	VN	20	Quý Hoà	Quy Hoa	Xã Quý Hoà	Quy Hoa Commune	quy_hoa	Xã	25413	xa quy hoa quy hoa quy hoa lang son 25413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.325236
06079	VN	20	Hồng Phong	Hong Phong	Xã Hồng Phong	Hong Phong Commune	hong_phong	Xã	25409	xa hong phong hong phong hong phong lang son 25409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.325445
06085	VN	20	Thiện Hoà	Thien Hoa	Xã Thiện Hoà	Thien Hoa Commune	thien_hoa	Xã	25417	xa thien hoa thien hoa thien hoa lang son 25417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.325641
06091	VN	20	Thiện Thuật	Thien Thuat	Xã Thiện Thuật	Thien Thuat Commune	thien_thuat	Xã	25416	xa thien thuat thien thuat thien thuat lang son 25416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.325836
06103	VN	20	Thiện Long	Thien Long	Xã Thiện Long	Thien Long Commune	thien_long	Xã	25418	xa thien long thien long thien long lang son 25418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.326027
06112	VN	20	Bình Gia	Binh Gia	Xã Bình Gia	Binh Gia Commune	binh_gia	Xã	25406	xa binh gia binh gia binh gia lang son 25406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.326219
06115	VN	20	Tân Văn	Tan Van	Xã Tân Văn	Tan Van Commune	tan_van	Xã	25423	xa tan van tan van tan van lang son 25423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.326438
06124	VN	20	Na Sầm	Na Sam	Xã Na Sầm	Na Sam Commune	na_sam	Xã	25206	xa na sam na sam na sam lang son 25206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.326659
06148	VN	20	Thuỵ Hùng	Thuy Hung	Xã Thuỵ Hùng	Thuy Hung Commune	thuy_hung	Xã	25209	xa thuy hung thuy hung thuy hung lang son 25209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.326878
06151	VN	20	Hội Hoan	Hoi Hoan	Xã Hội Hoan	Hoi Hoan Commune	hoi_hoan	Xã	25214	xa hoi hoan hoi hoan hoi hoan lang son 25214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.32716
06154	VN	20	Văn Lãng	Van Lang	Xã Văn Lãng	Van Lang Commune	van_lang	Xã	25226	xa van lang van lang van lang lang son 25226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.327399
06172	VN	20	Hoàng Văn Thụ	Hoang Van Thu	Xã Hoàng Văn Thụ	Hoang Van Thu Commune	hoang_van_thu	Xã	25223	xa hoang van thu hoang van thu hoang van thu lang son 25223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.327827
06184	VN	20	Đồng Đăng	Dong Dang	Xã Đồng Đăng	Dong Dang Commune	dong_dang	Xã	25164	xa dong dang dong dang dong dang lang son 25164	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.328067
06187	VN	20	Kỳ Lừa	Ky Lua	Phường Kỳ Lừa	Ky Lua Ward	ky_lua	Phường	25115	phuong ky lua ky lua ky lua lang son 25115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.328289
06196	VN	20	Ba Sơn	Ba Son	Xã Ba Sơn	Ba Son Commune	ba_son	Xã	25181	xa ba son ba son ba son lang son 25181	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.32852
06211	VN	20	Cao Lộc	Cao Loc	Xã Cao Lộc	Cao Loc Commune	cao_loc	Xã	25179	xa cao loc cao loc cao loc lang son 25179	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.328744
06220	VN	20	Công Sơn	Cong Son	Xã Công Sơn	Cong Son Commune	cong_son	Xã	25176	xa cong son cong son cong son lang son 25176	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.328964
06253	VN	20	Văn Quan	Van Quan	Xã Văn Quan	Van Quan Commune	van_quan	Xã	25506	xa van quan van quan van quan lang son 25506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.329436
06280	VN	20	Điềm He	Diem He	Xã Điềm He	Diem He Commune	diem_he	Xã	25508	xa diem he diem he diem he lang son 25508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.329661
06286	VN	20	Khánh Khê	Khanh Khe	Xã Khánh Khê	Khanh Khe Commune	khanh_khe	Xã	25526	xa khanh khe khanh khe khanh khe lang son 25526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.329883
06298	VN	20	Yên Phúc	Yen Phuc	Xã Yên Phúc	Yen Phuc Commune	yen_phuc	Xã	25518	xa yen phuc yen phuc yen phuc lang son 25518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.330128
06313	VN	20	Tri Lễ	Tri Le	Xã Tri Lễ	Tri Le Commune	tri_le	Xã	25516	xa tri le tri le tri le lang son 25516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.330349
06316	VN	20	Tân Đoàn	Tan Doan	Xã Tân Đoàn	Tan Doan Commune	tan_doan	Xã	25523	xa tan doan tan doan tan doan lang son 25523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.330574
06325	VN	20	Bắc Sơn	Bac Son	xã Bắc Sơn	Bac Son Commune	bac_son	Xã	25456	xa bac son bac son bac son lang son 25456	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.330797
06337	VN	20	Tân Tri	Tan Tri	Xã Tân Tri	Tan Tri Commune	tan_tri	Xã	25463	xa tan tri tan tri tan tri lang son 25463	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.331015
06349	VN	20	Hưng Vũ	Hung Vu	Xã Hưng Vũ	Hung Vu Commune	hung_vu	Xã	25474	xa hung vu hung vu hung vu lang son 25474	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.331234
06364	VN	20	Vũ Lễ	Vu Le	Xã Vũ Lễ	Vu Le Commune	vu_le	Xã	25465	xa vu le vu le vu le lang son 25465	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.331458
06367	VN	20	Vũ Lăng	Vu Lang	Xã Vũ Lăng	Vu Lang Commune	vu_lang	Xã	25470	xa vu lang vu lang vu lang lang son 25470	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.331683
06376	VN	20	Nhất Hoà	Nhat Hoa	Xã Nhất Hoà	Nhat Hoa Commune	nhat_hoa	Xã	25468	xa nhat hoa nhat hoa nhat hoa lang son 25468	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.331902
06385	VN	20	Hữu Lũng	Huu Lung	Xã Hữu Lũng	Huu Lung Commune	huu_lung	Xã	25606	xa huu lung huu lung huu lung lang son 25606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.332121
06391	VN	20	Yên Bình	Yen Binh	Xã Yên Bình	Yen Binh Commune	yen_binh	Xã	25613	xa yen binh yen binh yen binh lang son 25613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.335885
06400	VN	20	Hữu Liên	Huu Lien	Xã Hữu Liên	Huu Lien Commune	huu_lien	Xã	25610	xa huu lien huu lien huu lien lang son 25610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.33614
06415	VN	20	Vân Nham	Van Nham	Xã Vân Nham	Van Nham Commune	van_nham	Xã	25619	xa van nham van nham van nham lang son 25619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.336433
06427	VN	20	Cai Kinh	Cai Kinh	Xã Cai Kinh	Cai Kinh Commune	cai_kinh	Xã	25608	xa cai kinh cai kinh cai kinh lang son 25608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.336896
06436	VN	20	Thiện Tân	Thien Tan	Xã Thiện Tân	Thien Tan Commune	thien_tan	Xã	25615	xa thien tan thien tan thien tan lang son 25615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.337106
06445	VN	20	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	25629	xa tan thanh tan thanh tan thanh lang son 25629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.337319
06457	VN	20	Tuấn Sơn	Tuan Son	Xã Tuấn Sơn	Tuan Son Commune	tuan_son	Xã	25632	xa tuan son tuan son tuan son lang son 25632	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.337545
06463	VN	20	Chi Lăng	Chi Lang	Xã Chi Lăng	Chi Lang Commune	chi_lang	Xã	25715	xa chi lang chi lang chi lang lang son 25715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.337771
06475	VN	20	Bằng Mạc	Bang Mac	Xã Bằng Mạc	Bang Mac Commune	bang_mac	Xã	25711	xa bang mac bang mac bang mac lang son 25711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.338017
06481	VN	20	Chiến Thắng	Chien Thang	Xã Chiến Thắng	Chien Thang Commune	chien_thang	Xã	25725	xa chien thang chien thang chien thang lang son 25725	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.338246
06496	VN	20	Nhân Lý	Nhan Ly	Xã Nhân Lý	Nhan Ly Commune	nhan_ly	Xã	25719	xa nhan ly nhan ly nhan ly lang son 25719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.338467
06505	VN	20	Vạn Linh	Van Linh	Xã Vạn Linh	Van Linh Commune	van_linh	Xã	25712	xa van linh van linh van linh lang son 25712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.338684
06517	VN	20	Quan Sơn	Quan Son	Xã Quan Sơn	Quan Son Commune	quan_son	Xã	25718	xa quan son quan son quan son lang son 25718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.338902
06526	VN	20	Na Dương	Na Duong	Xã Na Dương	Na Duong Commune	na_duong	Xã	25827	xa na duong na duong na duong lang son 25827	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.339211
06529	VN	20	Lộc Bình	Loc Binh	Xã Lộc Bình	Loc Binh Commune	loc_binh	Xã	25806	xa loc binh loc binh loc binh lang son 25806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.339567
06541	VN	20	Mẫu Sơn	Mau Son	Xã Mẫu Sơn	Mau Son Commune	mau_son	Xã	25809	xa mau son mau son mau son lang son 25809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.339777
06565	VN	20	Khuất Xá	Khuat Xa	Xã Khuất Xá	Khuat Xa Commune	khuat_xa	Xã	25831	xa khuat xa khuat xa khuat xa lang son 25831	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.345782
06577	VN	20	Thống Nhất	Thong Nhat	Xã Thống Nhất	Thong Nhat Commune	thong_nhat	Xã	25815	xa thong nhat thong nhat thong nhat lang son 25815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.346199
06601	VN	20	Lợi Bác	Loi Bac	Xã Lợi Bác	Loi Bac Commune	loi_bac	Xã	25828	xa loi bac loi bac loi bac lang son 25828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.346434
06607	VN	20	Xuân Dương	Xuan Duong	Xã Xuân Dương	Xuan Duong Commune	xuan_duong	Xã	25821	xa xuan duong xuan duong xuan duong lang son 25821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.346675
06613	VN	20	Đình Lập	Dinh Lap	Xã Đình Lập	Dinh Lap Commune	dinh_lap	Xã	25910	xa dinh lap dinh lap dinh lap lang son 25910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.34688
06616	VN	20	Thái Bình	Thai Binh	Xã Thái Bình	Thai Binh Commune	thai_binh	Xã	25911	xa thai binh thai binh thai binh lang son 25911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.347073
06625	VN	20	Kiên Mộc	Kien Moc	Xã Kiên Mộc	Kien Moc Commune	kien_moc	Xã	25907	xa kien moc kien moc kien moc lang son 25907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.347318
06637	VN	20	Châu Sơn	Chau Son	Xã Châu Sơn	Chau Son Commune	chau_son	Xã	25917	xa chau son chau son chau son lang son 25917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.347515
06652	VN	22	Hà Tu	Ha Tu	Phường Hà Tu	Ha Tu Ward	ha_tu	Phường	01114	phuong ha tu ha tu ha tu quang ninh 01114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.347707
06658	VN	22	Cao Xanh	Cao Xanh	Phường Cao Xanh	Cao Xanh Ward	cao_xanh	Phường	01117	phuong cao xanh cao xanh cao xanh quang ninh 01117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.34791
06661	VN	22	Việt Hưng	Viet Hung	Phường Việt Hưng	Viet Hung Ward	viet_hung	Phường	01123	phuong viet hung viet hung viet hung quang ninh 01123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.348232
06673	VN	22	Bãi Cháy	Bai Chay	Phường Bãi Cháy	Bai Chay Ward	bai_chay	Phường	01119	phuong bai chay bai chay bai chay quang ninh 01119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.348586
06676	VN	22	Hà Lầm	Ha Lam	Phường Hà Lầm	Ha Lam Ward	ha_lam	Phường	01111	phuong ha lam ha lam ha lam quang ninh 01111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.348921
06685	VN	22	Hồng Gai	Hong Gai	Phường Hồng Gai	Hong Gai Ward	hong_gai	Phường	01106	phuong hong gai hong gai hong gai quang ninh 01106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.34921
06688	VN	22	Hạ Long	Ha Long	Phường Hạ Long	Ha Long Ward	ha_long	Phường	01139	phuong ha long ha long ha long quang ninh 01139	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.349426
06706	VN	22	Tuần Châu	Tuan Chau	Phường Tuần Châu	Tuan Chau Ward	tuan_chau	Phường	01125	phuong tuan chau tuan chau tuan chau quang ninh 01125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.34964
06709	VN	22	Móng Cái 2	Mong Cai 2	Phường Móng Cái 2	Ward Mong Cai 2	mong_cai_2	Phường	01525	phuong mong cai 2 mong cai 2 mong cai 2 quang ninh 01525	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.349854
06712	VN	22	Móng Cái 1	Mong Cai 1	Phường Móng Cái 1	Ward Mong Cai 1	mong_cai_1	Phường	01524	phuong mong cai 1 mong cai 1 mong cai 1 quang ninh 01524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.350053
06724	VN	22	Hải Sơn	Hai Son	Xã Hải Sơn	Hai Son Commune	hai_son	Xã	01513	xa hai son hai son hai son quang ninh 01513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.350278
06733	VN	22	Hải Ninh	Hai Ninh	Xã Hải Ninh	Hai Ninh Commune	hai_ninh	Xã	01523	xa hai ninh hai ninh hai ninh quang ninh 01523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.350551
06736	VN	22	Móng Cái 3	Mong Cai 3	Phường Móng Cái 3	Ward Mong Cai 3	mong_cai_3	Phường	01526	phuong mong cai 3 mong cai 3 mong cai 3 quang ninh 01526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.350766
06757	VN	22	Vĩnh Thực	Vinh Thuc	Xã Vĩnh Thực	Vinh Thuc Commune	vinh_thuc	Xã	01519	xa vinh thuc vinh thuc vinh thuc quang ninh 01519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.351041
06760	VN	22	Mông Dương	Mong Duong	Phường Mông Dương	Mong Duong Ward	mong_duong	Phường	01217	phuong mong duong mong duong mong duong quang ninh 01217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.351297
06778	VN	22	Quang Hanh	Quang Hanh	Phường Quang Hanh	Quang Hanh Ward	quang_hanh	Phường	01219	phuong quang hanh quang hanh quang hanh quang ninh 01219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.351557
06781	VN	22	Cửa Ông	Cua Ong	Phường Cửa Ông	Cua Ong Ward	cua_ong	Phường	01214	phuong cua ong cua ong cua ong quang ninh 01214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.351791
06793	VN	22	Cẩm Phả	Cam Pha	Phường Cẩm Phả	Cam Pha Ward	cam_pha	Phường	01222	phuong cam pha cam pha cam pha quang ninh 01222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.351997
06799	VN	22	Hải Hoà	Hai Hoa	Xã Hải Hoà	Hai Hoa Commune	hai_hoa	Xã	01215	xa hai hoa hai hoa hai hoa quang ninh 01215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.352192
06811	VN	22	Uông Bí	Uong Bi	Phường Uông Bí	Uong Bi Ward	uong_bi	Phường	02318	phuong uong bi uong bi uong bi quang ninh 02318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.352392
06820	VN	22	Vàng Danh	Vang Danh	Phường Vàng Danh	Vang Danh Ward	vang_danh	Phường	02309	phuong vang danh vang danh vang danh quang ninh 02309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.352583
06832	VN	22	Yên Tử	Yen Tu	Phường Yên Tử	Yen Tu Ward	yen_tu	Phường	02317	phuong yen tu yen tu yen tu quang ninh 02317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.35289
06838	VN	22	Bình Liêu	Binh Lieu	Xã Bình Liêu	Binh Lieu Commune	binh_lieu	Xã	01706	xa binh lieu binh lieu binh lieu quang ninh 01706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.353095
06841	VN	22	Hoành Mô	Hoanh Mo	Xã Hoành Mô	Hoanh Mo Commune	hoanh_mo	Xã	01709	xa hoanh mo hoanh mo hoanh mo quang ninh 01709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.353286
06856	VN	22	Lục Hồn	Luc Hon	Xã Lục Hồn	Luc Hon Commune	luc_hon	Xã	01711	xa luc hon luc hon luc hon quang ninh 01711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.353499
06862	VN	22	Tiên Yên	Tien Yen	Xã Tiên Yên	Tien Yen Commune	tien_yen	Xã	01906	xa tien yen tien yen tien yen quang ninh 01906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.353699
06874	VN	22	Điền Xá	Dien Xa	Xã Điền Xá	Dien Xa Commune	dien_xa	Xã	01914	xa dien xa dien xa dien xa quang ninh 01914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.3539
06877	VN	22	Đông Ngũ	Dong Ngu	Xã Đông Ngũ	Dong Ngu Commune	dong_ngu	Xã	01909	xa dong ngu dong ngu dong ngu quang ninh 01909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.354194
06886	VN	22	Hải Lạng	Hai Lang	Xã Hải Lạng	Hai Lang Commune	hai_lang	Xã	01916	xa hai lang hai lang hai lang quang ninh 01916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.354406
06913	VN	22	Quảng Tân	Quang Tan	Xã Quảng Tân	Quang Tan Commune	quang_tan	Xã	01807	xa quang tan quang tan quang tan quang ninh 01807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.354816
06922	VN	22	Quảng Hà	Quang Ha	Xã Quảng Hà	Quang Ha Commune	quang_ha	Xã	01606	xa quang ha quang ha quang ha quang ninh 01606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.355022
06931	VN	22	Quảng Đức	Quang Duc	Xã Quảng Đức	Quang Duc Commune	quang_duc	Xã	01610	xa quang duc quang duc quang duc quang ninh 01610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.355231
06946	VN	22	Đường Hoa	Duong Hoa	Xã Đường Hoa	Duong Hoa Commune	duong_hoa	Xã	01612	xa duong hoa duong hoa duong hoa quang ninh 01612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.355434
06967	VN	22	Cái Chiên	Cai Chien	Xã Cái Chiên	Cai Chien Commune	cai_chien	Xã	01621	xa cai chien cai chien cai chien quang ninh 01621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.355637
06970	VN	22	Ba Chẽ	Ba Che	Xã Ba Chẽ	Ba Che Commune	ba_che	Xã	02006	xa ba che ba che ba che quang ninh 02006	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.355847
06979	VN	22	Kỳ Thượng	Ky Thuong	Xã Kỳ Thượng	Ky Thuong Commune	ky_thuong	Xã	01133	xa ky thuong ky thuong ky thuong quang ninh 01133	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.356186
06985	VN	22	Lương Minh	Luong Minh	Xã Lương Minh	Luong Minh Commune	luong_minh	Xã	02010	xa luong minh luong minh luong minh quang ninh 02010	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.35644
06994	VN	22	Vân Đồn	Van Don	Đặc khu Vân Đồn	Van Don Special administrative region	van_don	Đặc khu	01318	dac khu van don van don van don quang ninh 01318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.35667
07030	VN	22	Hoành Bồ	Hoanh Bo	Phường Hoành Bồ	Hoanh Bo Ward	hoanh_bo	Phường	01126	phuong hoanh bo hoanh bo hoanh bo quang ninh 01126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.361638
07054	VN	22	Quảng La	Quang La	Xã Quảng La	Quang La Commune	quang_la	Xã	01137	xa quang la quang la quang la quang ninh 01137	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.361886
07060	VN	22	Thống Nhất	Thong Nhat	Xã Thống Nhất	Thong Nhat Commune	thong_nhat	Xã	01130	xa thong nhat thong nhat thong nhat quang ninh 01130	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.362122
07069	VN	22	Mạo Khê	Mao Khe	Phường Mạo Khê	Mao Khe Ward	mao_khe	Phường	02411	phuong mao khe mao khe mao khe quang ninh 02411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.362322
07081	VN	22	Bình Khê	Binh Khe	Phường Bình Khê	Binh Khe Ward	binh_khe	Phường	02418	phuong binh khe binh khe binh khe quang ninh 02418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.362536
07090	VN	22	An Sinh	An Sinh	Phường An Sinh	An Sinh Ward	an_sinh	Phường	02419	phuong an sinh an sinh an sinh quang ninh 02419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.362723
07093	VN	22	Đông Triều	Dong Trieu	Phường Đông Triều	Dong Trieu Ward	dong_trieu	Phường	02427	phuong dong trieu dong trieu dong trieu quang ninh 02427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.362905
07114	VN	22	Hoàng Quế	Hoang Que	Phường Hoàng Quế	Hoang Que Ward	hoang_que	Phường	02414	phuong hoang que hoang que hoang que quang ninh 02414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.363083
07132	VN	22	Quảng Yên	Quang Yen	Phường Quảng Yên	Quang Yen Ward	quang_yen	Phường	02206	phuong quang yen quang yen quang yen quang ninh 02206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.363273
07135	VN	22	Đông Mai	Dong Mai	Phường Đông Mai	Dong Mai Ward	dong_mai	Phường	02212	phuong dong mai dong mai dong mai quang ninh 02212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.363456
07147	VN	22	Hiệp Hoà	Hiep Hoa	Phường Hiệp Hoà	Hiep Hoa Ward	hiep_hoa	Phường	02215	phuong hiep hoa hiep hoa hiep hoa quang ninh 02215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.363694
07168	VN	22	Hà An	Ha An	Phường Hà An	Ha An Ward	ha_an	Phường	02207	phuong ha an ha an ha an quang ninh 02207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.363879
07180	VN	22	Liên Hoà	Lien Hoa	Phường Liên Hoà	Lien Hoa Ward	lien_hoa	Phường	02222	phuong lien hoa lien hoa lien hoa quang ninh 02222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.364072
07183	VN	22	Phong Cốc	Phong Coc	Phường Phong Cốc	Phong Coc Ward	phong_coc	Phường	02219	phuong phong coc phong coc phong coc quang ninh 02219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.364281
07192	VN	22	Cô Tô	Co To	Đặc khu Cô Tô	Co To Special administrative region	co_to	Đặc khu	01409	dac khu co to co to co to quang ninh 01409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.364463
07210	VN	24	Bắc Giang	Bac Giang	Phường Bắc Giang	Bac Giang Ward	bac_giang	Phường	26122	phuong bac giang bac giang bac giang bac ninh 26122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.364735
07228	VN	24	Đa Mai	Da Mai	Phường Đa Mai	Da Mai Ward	da_mai	Phường	26113	phuong da mai da mai da mai bac ninh 26113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.365061
07246	VN	24	Xuân Lương	Xuan Luong	Xã Xuân Lương	Xuan Luong Commune	xuan_luong	Xã	26713	xa xuan luong xuan luong xuan luong bac ninh 26713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.365332
07264	VN	24	Tam Tiến	Tam Tien	Xã Tam Tiến	Tam Tien Commune	tam_tien	Xã	26714	xa tam tien tam tien tam tien bac ninh 26714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.365817
07282	VN	24	Đồng Kỳ	Dong Ky	Xã Đồng Kỳ	Dong Ky Commune	dong_ky	Xã	26724	xa dong ky dong ky dong ky bac ninh 26724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.366171
07288	VN	24	Yên Thế	Yen The	Xã Yên Thế	Yen The Commune	yen_the	Xã	26727	xa yen the yen the yen the bac ninh 26727	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.366417
07294	VN	24	Bố Hạ	Bo Ha	Phường Bố Hạ	Bo Ha Ward	bo_ha	Phường	26723	phuong bo ha bo ha bo ha bac ninh 26723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.366664
07306	VN	24	Nhã Nam	Nha Nam	Xã Nhã Nam	Nha Nam Commune	nha_nam	Xã	26811	xa nha nam nha nam nha nam bac ninh 26811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.366865
07330	VN	24	Phúc Hoà	Phuc Hoa	Xã Phúc Hoà	Phuc Hoa Commune	phuc_hoa	Xã	26809	xa phuc hoa phuc hoa phuc hoa bac ninh 26809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.367048
07333	VN	24	Quang Trung	Quang Trung	Xã Quang Trung	Quang Trung Commune	quang_trung	Xã	26813	xa quang trung quang trung quang trung bac ninh 26813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.367236
07339	VN	24	Tân Yên	Tan Yen	Xã Tân Yên	Tan Yen Commune	tan_yen	Xã	26830	xa tan yen tan yen tan yen bac ninh 26830	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.367441
07351	VN	24	Ngọc Thiện	Ngoc Thien	Xã Ngọc Thiện	Ngoc Thien Commune	ngoc_thien	Xã	26825	xa ngoc thien ngoc thien ngoc thien bac ninh 26825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.367633
07375	VN	24	Lạng Giang	Lang Giang	Phường Lạng Giang	Lang Giang Ward	lang_giang	Phường	26629	phuong lang giang lang giang lang giang bac ninh 26629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.367817
07381	VN	24	Tiên Lục	Tien Luc	Xã Tiên Lục	Tien Luc Commune	tien_luc	Xã	26618	xa tien luc tien luc tien luc bac ninh 26618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.368009
07399	VN	24	Kép	Kep	Phường Kép	Kep Ward	kep	Phường	26610	phuong kep kep kep bac ninh 26610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.368207
07420	VN	24	Mỹ Thái	My Thai	Xã Mỹ Thái	My Thai Commune	my_thai	Xã	26622	xa my thai my thai my thai bac ninh 26622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.368659
07432	VN	24	Tân Dĩnh	Tan Dinh	Xã Tân Dĩnh	Tan Dinh Commune	tan_dinh	Xã	26626	xa tan dinh tan dinh tan dinh bac ninh 26626	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.368892
07444	VN	24	Lục Nam	Luc Nam	Phường Lục Nam	Luc Nam Ward	luc_nam	Phường	26333	phuong luc nam luc nam luc nam bac ninh 26333	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.369085
07450	VN	24	Đông Phú	Dong Phu	Xã Đông Phú	Dong Phu Commune	dong_phu	Xã	26310	xa dong phu dong phu dong phu bac ninh 26310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.369268
07462	VN	24	Bảo Đài	Bao Dai	Xã Bảo Đài	Bao Dai Commune	bao_dai	Xã	26313	xa bao dai bao dai bao dai bac ninh 26313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.369457
07486	VN	24	Nghĩa Phương	Nghia Phuong	Xã Nghĩa Phương	Nghia Phuong Commune	nghia_phuong	Xã	26327	xa nghia phuong nghia phuong nghia phuong bac ninh 26327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.369662
07489	VN	24	Trường Sơn	Truong Son	Xã Trường Sơn	Truong Son Commune	truong_son	Xã	26330	xa truong son truong son truong son bac ninh 26330	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.369852
07492	VN	24	Lục Sơn	Luc Son	Xã Lục Sơn	Luc Son Commune	luc_son	Xã	26332	xa luc son luc son luc son bac ninh 26332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.370064
07498	VN	24	Bắc Lũng	Bac Lung	Xã Bắc Lũng	Bac Lung Commune	bac_lung	Xã	26322	xa bac lung bac lung bac lung bac ninh 26322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.370258
07519	VN	24	Cẩm Lý	Cam Ly	Xã Cẩm Lý	Cam Ly Commune	cam_ly	Xã	26321	xa cam ly cam ly cam ly bac ninh 26321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.370448
07525	VN	24	Chũ	Chu	Phường Chũ	Chu Ward	chu	Phường	26506	phuong chu chu chu bac ninh 26506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.370645
07531	VN	24	Tân Sơn	Tan Son	Xã Tân Sơn	Tan Son Commune	tan_son	Xã	26517	xa tan son tan son tan son bac ninh 26517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.370873
07534	VN	24	Sa Lý	Sa Ly	Xã Sa Lý	Sa Ly Commune	sa_ly	Xã	26514	xa sa ly sa ly sa ly bac ninh 26514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.371063
07537	VN	24	Biên Sơn	Bien Son	Xã Biên Sơn	Bien Son Commune	bien_son	Xã	26521	xa bien son bien son bien son bac ninh 26521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.371258
07543	VN	24	Sơn Hải	Son Hai	Xã Sơn Hải	Son Hai Commune	son_hai	Xã	26519	xa son hai son hai son hai bac ninh 26519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.371447
07552	VN	24	Kiên Lao	Kien Lao	Xã Kiên Lao	Kien Lao Commune	kien_lao	Xã	26526	xa kien lao kien lao kien lao bac ninh 26526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.371645
07573	VN	24	Biển Động	Bien Dong	Xã Biển Động	Bien Dong Commune	bien_dong	Xã	26512	xa bien dong bien dong bien dong bac ninh 26512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.371835
07582	VN	24	Lục Ngạn	Luc Ngan	Xã Lục Ngạn	Luc Ngan Commune	luc_ngan	Xã	26536	xa luc ngan luc ngan luc ngan bac ninh 26536	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.372028
07594	VN	24	Đèo Gia	Deo Gia	Xã Đèo Gia	Deo Gia Commune	deo_gia	Xã	26534	xa deo gia deo gia deo gia bac ninh 26534	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.372211
07603	VN	24	Nam Dương	Nam Duong	Xã Nam Dương	Nam Duong Commune	nam_duong	Xã	26529	xa nam duong nam duong nam duong bac ninh 26529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.372456
07612	VN	24	Phượng Sơn	Phuong Son	Phường Phượng Sơn	Phuong Son Ward	phuong_son	Phường	26531	phuong phuong son phuong son phuong son bac ninh 26531	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.372677
07615	VN	24	Sơn Động	Son Dong	Xã Sơn Động	Son Dong Commune	son_dong	Xã	26429	xa son dong son dong son dong bac ninh 26429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.37289
07616	VN	24	Tây Yên Tử	Tay Yen Tu	Xã Tây Yên Tử	Tay Yen Tu Commune	tay_yen_tu	Xã	26427	xa tay yen tu tay yen tu tay yen tu bac ninh 26427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.373117
07621	VN	24	Vân Sơn	Van Son	Xã Vân Sơn	Van Son Commune	van_son	Xã	26410	xa van son van son van son bac ninh 26410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.373402
07627	VN	24	Đại Sơn	Dai Son	Xã Đại Sơn	Dai Son Commune	dai_son	Xã	26414	xa dai son dai son dai son bac ninh 26414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.373633
07642	VN	24	Yên Định	Yen Dinh	Xã Yên Định	Yen Dinh Commune	yen_dinh	Xã	26418	xa yen dinh yen dinh yen dinh bac ninh 26418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.373929
07654	VN	24	An Lạc	An Lac	Xã An Lạc	An Lac Commune	an_lac	Xã	26421	xa an lac an lac an lac bac ninh 26421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.378117
07663	VN	24	Tuấn Đạo	Tuan Dao	Xã Tuấn Đạo	Tuan Dao Commune	tuan_dao	Xã	26425	xa tuan dao tuan dao tuan dao bac ninh 26425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.378506
07672	VN	24	Dương Hưu	Duong Huu	Xã Dương Hưu	Duong Huu Commune	duong_huu	Xã	26422	xa duong huu duong huu duong huu bac ninh 26422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.378704
07681	VN	24	Yên Dũng	Yen Dung	Phường Yên Dũng	Yen Dung Ward	yen_dung	Phường	26227	phuong yen dung yen dung yen dung bac ninh 26227	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.3789
07682	VN	24	Tân An	Tan An	Phường Tân An	Tan An Ward	tan_an	Phường	26215	phuong tan an tan an tan an bac ninh 26215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.37909
07696	VN	24	Tiền Phong	Tien Phong	Phường Tiền Phong	Tien Phong Ward	tien_phong	Phường	26219	phuong tien phong tien phong tien phong bac ninh 26219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.379277
07699	VN	24	Tân Tiến	Tan Tien	Phường Tân Tiến	Tan Tien Ward	tan_tien	Phường	26117	phuong tan tien tan tien tan tien bac ninh 26117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.379462
07735	VN	24	Đồng Việt	Dong Viet	Xã Đồng Việt	Dong Viet Commune	dong_viet	Xã	26226	xa dong viet dong viet dong viet bac ninh 26226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.379654
07738	VN	24	Cảnh Thuỵ	Canh Thuy	Phường Cảnh Thuỵ	Canh Thuy Ward	canh_thuy	Phường	26207	phuong canh thuy canh thuy canh thuy bac ninh 26207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.379839
07774	VN	24	Tự Lạn	Tu Lan	Phường Tự Lạn	Tu Lan Ward	tu_lan	Phường	26162	phuong tu lan tu lan tu lan bac ninh 26162	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.38003
07777	VN	24	Việt Yên	Viet Yen	Phường Việt Yên	Viet Yen Ward	viet_yen	Phường	26175	phuong viet yen viet yen viet yen bac ninh 26175	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.380219
07795	VN	24	Nếnh	Nenh	Phường Nếnh	Nenh Ward	nenh	Phường	26169	phuong nenh nenh nenh bac ninh 26169	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.380404
07798	VN	24	Vân Hà	Van Ha	Phường Vân Hà	Van Ha Ward	van_ha	Phường	26166	phuong van ha van ha van ha bac ninh 26166	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.380592
07822	VN	24	Hoàng Vân	Hoang Van	Xã Hoàng Vân	Hoang Van Commune	hoang_van	Xã	26912	xa hoang van hoang van hoang van bac ninh 26912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.380781
07840	VN	24	Hiệp Hoà	Hiep Hoa	Phường Hiệp Hoà	Hiep Hoa Ward	hiep_hoa	Phường	26932	phuong hiep hoa hiep hoa hiep hoa bac ninh 26932	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.380968
07864	VN	24	Hợp Thịnh	Hop Thinh	Xã Hợp Thịnh	Hop Thinh Commune	hop_thinh	Xã	26920	xa hop thinh hop thinh hop thinh bac ninh 26920	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.381151
07870	VN	24	Xuân Cẩm	Xuan Cam	Xã Xuân Cẩm	Xuan Cam Commune	xuan_cam	Xã	26924	xa xuan cam xuan cam xuan cam bac ninh 26924	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.381369
09169	VN	24	Vũ Ninh	Vu Ninh	Phường Vũ Ninh	Vu Ninh Ward	vu_ninh	Phường	16111	phuong vu ninh vu ninh vu ninh bac ninh 16111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.381617
09187	VN	24	Kinh Bắc	Kinh Bac	Phường Kinh Bắc	Kinh Bac Ward	kinh_bac	Phường	16114	phuong kinh bac kinh bac kinh bac bac ninh 16114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.381798
09190	VN	24	Võ Cường	Vo Cuong	Phường Võ Cường	Vo Cuong Ward	vo_cuong	Phường	16118	phuong vo cuong vo cuong vo cuong bac ninh 16118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.381976
09193	VN	24	Yên Phong	Yen Phong	Phường Yên Phong	Yen Phong Ward	yen_phong	Phường	16220	phuong yen phong yen phong yen phong bac ninh 16220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.382155
09202	VN	24	Tam Giang	Tam Giang	Xã Tam Giang	Tam Giang Commune	tam_giang	Xã	16215	xa tam giang tam giang tam giang bac ninh 16215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.382566
09205	VN	24	Yên Trung	Yen Trung	Xã Yên Trung	Yen Trung Commune	yen_trung	Xã	16213	xa yen trung yen trung yen trung bac ninh 16213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.382806
09208	VN	24	Tam Đa	Tam Da	Xã Tam Đa	Tam Da Commune	tam_da	Xã	16211	xa tam da tam da tam da bac ninh 16211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.38302
09238	VN	24	Văn Môn	Van Mon	Xã Văn Môn	Van Mon Commune	van_mon	Xã	16218	xa van mon van mon van mon bac ninh 16218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.383194
09247	VN	24	Quế Võ	Que Vo	Phường Quế Võ	Que Vo Ward	que_vo	Phường	16827	phuong que vo que vo que vo bac ninh 16827	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.383387
09253	VN	24	Nhân Hoà	Nhan Hoa	Phường Nhân Hoà	Nhan Hoa Ward	nhan_hoa	Phường	16811	phuong nhan hoa nhan hoa nhan hoa bac ninh 16811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.383567
09265	VN	24	Phương Liễu	Phuong Lieu	Phường Phương Liễu	Phuong Lieu Ward	phuong_lieu	Phường	16814	phuong phuong lieu phuong lieu phuong lieu bac ninh 16814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.383746
09286	VN	24	Nam Sơn	Nam Son	Phường Nam Sơn	Nam Son Ward	nam_son	Phường	16121	phuong nam son nam son nam son bac ninh 16121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.383923
09292	VN	24	Phù Lãng	Phu Lang	Phường Phù Lãng	Phu Lang Ward	phu_lang	Phường	16826	phuong phu lang phu lang phu lang bac ninh 16826	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.384099
09295	VN	24	Bồng Lai	Bong Lai	Phường Bồng Lai	Bong Lai Ward	bong_lai	Phường	16820	phuong bong lai bong lai bong lai bac ninh 16820	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.384278
09301	VN	24	Đào Viên	Dao Vien	Phường Đào Viên	Dao Vien Ward	dao_vien	Phường	16822	phuong dao vien dao vien dao vien bac ninh 16822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.384456
09313	VN	24	Chi Lăng	Chi Lang	Phường Chi Lăng	Chi Lang Ward	chi_lang	Phường	16819	phuong chi lang chi lang chi lang bac ninh 16819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.38463
09319	VN	24	Tiên Du	Tien Du	Phường Tiên Du	Tien Du Ward	tien_du	Phường	16420	phuong tien du tien du tien du bac ninh 16420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.384806
09325	VN	24	Hạp Lĩnh	Hap Linh	Phường Hạp Lĩnh	Hap Linh Ward	hap_linh	Phường	16120	phuong hap linh hap linh hap linh bac ninh 16120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.384984
09334	VN	24	Liên Bão	Lien Bao	Xã Liên Bão	Lien Bao Commune	lien_bao	Xã	16419	xa lien bao lien bao lien bao bac ninh 16419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.385161
09340	VN	24	Đại Đồng	Dai Dong	Xã Đại Đồng	Dai Dong Commune	dai_dong	Xã	16410	xa dai dong dai dong dai dong bac ninh 16410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.385335
09343	VN	24	Tân Chi	Tan Chi	Xã Tân Chi	Tan Chi Commune	tan_chi	Xã	16416	xa tan chi tan chi tan chi bac ninh 16416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.385511
09349	VN	24	Phật Tích	Phat Tich	Xã Phật Tích	Phat Tich Commune	phat_tich	Xã	16413	xa phat tich phat tich phat tich bac ninh 16413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.385701
09367	VN	24	Từ Sơn	Tu Son	Phường Từ Sơn	Tu Son Ward	tu_son	Phường	16318	phuong tu son tu son tu son bac ninh 16318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.385876
09370	VN	24	Tam Sơn	Tam Son	Phường Tam Sơn	Tam Son Ward	tam_son	Phường	16309	phuong tam son tam son tam son bac ninh 16309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.386066
09379	VN	24	Phù Khê	Phu Khe	Phường Phù Khê	Phu Khe Ward	phu_khe	Phường	16312	phuong phu khe phu khe phu khe bac ninh 16312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.386245
09385	VN	24	Đồng Nguyên	Dong Nguyen	Phường Đồng Nguyên	Dong Nguyen Ward	dong_nguyen	Phường	16307	phuong dong nguyen dong nguyen dong nguyen bac ninh 16307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.386457
09400	VN	24	Thuận Thành	Thuan Thanh	Phường Thuận Thành	Thuan Thanh Ward	thuan_thanh	Phường	16524	phuong thuan thanh thuan thanh thuan thanh bac ninh 16524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.386683
09409	VN	24	Mão Điền	Mao Dien	Phường Mão Điền	Mao Dien Ward	mao_dien	Phường	16522	phuong mao dien mao dien mao dien bac ninh 16522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.386985
09427	VN	24	Trí Quả	Tri Qua	Phường Trí Quả	Tri Qua Ward	tri_qua	Phường	16510	phuong tri qua tri qua tri qua bac ninh 16510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.387197
09430	VN	24	Trạm Lộ	Tram Lo	Phường Trạm Lộ	Tram Lo Ward	tram_lo	Phường	16520	phuong tram lo tram lo tram lo bac ninh 16520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.387401
09433	VN	24	Song Liễu	Song Lieu	Phường Song Liễu	Song Lieu Ward	song_lieu	Phường	16514	phuong song lieu song lieu song lieu bac ninh 16514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.387584
09445	VN	24	Ninh Xá	Ninh Xa	Phường Ninh Xá	Ninh Xa Ward	ninh_xa	Phường	16518	phuong ninh xa ninh xa ninh xa bac ninh 16518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.387758
09454	VN	24	Gia Bình	Gia Binh	Phường Gia Bình	Gia Binh Ward	gia_binh	Phường	16706	phuong gia binh gia binh gia binh bac ninh 16706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.388034
09466	VN	24	Cao Đức	Cao Duc	Xã Cao Đức	Cao Duc Commune	cao_duc	Xã	16710	xa cao duc cao duc cao duc bac ninh 16710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.38822
09469	VN	24	Đại Lai	Dai Lai	Xã Đại Lai	Dai Lai Commune	dai_lai	Xã	16713	xa dai lai dai lai dai lai bac ninh 16713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.388431
09475	VN	24	Nhân Thắng	Nhan Thang	Phường Nhân Thắng	Nhan Thang Ward	nhan_thang	Phường	16708	phuong nhan thang nhan thang nhan thang bac ninh 16708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.388594
09487	VN	24	Đông Cứu	Dong Cuu	Xã Đông Cứu	Dong Cuu Commune	dong_cuu	Xã	16717	xa dong cuu dong cuu dong cuu bac ninh 16717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.388938
09496	VN	24	Lương Tài	Luong Tai	Phường Lương Tài	Luong Tai Ward	luong_tai	Phường	16620	phuong luong tai luong tai luong tai bac ninh 16620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.389121
09499	VN	24	Trung Kênh	Trung Kenh	Xã Trung Kênh	Trung Kenh Commune	trung_kenh	Xã	16611	xa trung kenh trung kenh trung kenh bac ninh 16611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.389319
09523	VN	24	Trung Chính	Trung Chinh	Xã Trung Chính	Trung Chinh Commune	trung_chinh	Xã	16607	xa trung chinh trung chinh trung chinh bac ninh 16607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.38952
09529	VN	24	Lâm Thao	Lam Thao	Xã Lâm Thao	Lam Thao Commune	lam_thao	Xã	16618	xa lam thao lam thao lam thao bac ninh 16618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.389706
04792	VN	25	Tân Hoà	Tan Hoa	Phường Tân Hoà	Tan Hoa Ward	tan_hoa	Phường	36111	phuong tan hoa tan hoa tan hoa phu tho 36111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.389886
04795	VN	25	Hoà Bình	Hoa Binh	Phường Hoà Bình	Hoa Binh Ward	hoa_binh	Phường	36122	phuong hoa binh hoa binh hoa binh phu tho 36122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.390115
04828	VN	25	Thống Nhất	Thong Nhat	Phường Thống Nhất	Thong Nhat Ward	thong_nhat	Phường	36118	phuong thong nhat thong nhat thong nhat phu tho 36118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.390308
04831	VN	25	Đà Bắc	Da Bac	Xã Đà Bắc	Da Bac Commune	da_bac	Xã	36306	xa da bac da bac da bac phu tho 36306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.3905
04846	VN	25	Đức Nhàn	Duc Nhan	Xã Đức Nhàn	Duc Nhan Commune	duc_nhan	Xã	36326	xa duc nhan duc nhan duc nhan phu tho 36326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.390984
04849	VN	25	Tân Pheo	Tan Pheo	Xã Tân Pheo	Tan Pheo Commune	tan_pheo	Xã	36310	xa tan pheo tan pheo tan pheo phu tho 36310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.391292
04873	VN	25	Quy Đức	Quy Duc	Xã Quy Đức	Quy Duc Commune	quy_duc	Xã	36327	xa quy duc quy duc quy duc phu tho 36327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.391701
04876	VN	25	Cao Sơn	Cao Son	Xã Cao Sơn	Cao Son Commune	cao_son	Xã	36322	xa cao son cao son cao son phu tho 36322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.391962
04891	VN	25	Tiền Phong	Tien Phong	Xã Tiền Phong	Tien Phong Commune	tien_phong	Xã	36321	xa tien phong tien phong tien phong phu tho 36321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.392156
04894	VN	25	Kỳ Sơn	Ky Son	Phường Kỳ Sơn	Ky Son Ward	ky_son	Phường	36121	phuong ky son ky son ky son phu tho 36121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.392351
04897	VN	25	Thịnh Minh	Thinh Minh	Xã Thịnh Minh	Thinh Minh Commune	thinh_minh	Xã	36127	xa thinh minh thinh minh thinh minh phu tho 36127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.392541
04924	VN	25	Lương Sơn	Luong Son	Xã Lương Sơn	Luong Son Commune	luong_son	Xã	36256	xa luong son luong son luong son phu tho 36256	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.392723
04960	VN	25	Liên Sơn	Lien Son	Xã Liên Sơn	Lien Son Commune	lien_son	Xã	36275	xa lien son lien son lien son phu tho 36275	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.392899
04978	VN	25	Kim Bôi	Kim Boi	Xã Kim Bôi	Kim Boi Commune	kim_boi	Xã	36925	xa kim boi kim boi kim boi phu tho 36925	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.393088
04990	VN	25	Nật Sơn	Nat Son	Xã Nật Sơn	Nat Son Commune	nat_son	Xã	36937	xa nat son nat son nat son phu tho 36937	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.393292
05014	VN	25	Mường Động	Muong Dong	Xã Mường Động	Muong Dong Commune	muong_dong	Xã	36934	xa muong dong muong dong muong dong phu tho 36934	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.393473
05047	VN	25	Cao Dương	Cao Duong	Xã Cao Dương	Cao Duong Commune	cao_duong	Xã	36272	xa cao duong cao duong cao duong phu tho 36272	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.393644
05068	VN	25	Hợp Kim	Hop Kim	Xã Hợp Kim	Hop Kim Commune	hop_kim	Xã	36936	xa hop kim hop kim hop kim phu tho 36936	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.3938
05086	VN	25	Dũng Tiến	Dung Tien	Xã Dũng Tiến	Dung Tien Commune	dung_tien	Xã	36935	xa dung tien dung tien dung tien phu tho 36935	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.394028
05089	VN	25	Cao Phong	Cao Phong	Xã Cao Phong	Cao Phong Commune	cao_phong	Xã	36506	xa cao phong cao phong cao phong phu tho 36506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.394307
05092	VN	25	Thung Nai	Thung Nai	Xã Thung Nai	Thung Nai Commune	thung_nai	Xã	36511	xa thung nai thung nai thung nai phu tho 36511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.394476
05116	VN	25	Mường Thàng	Muong Thang	Xã Mường Thàng	Muong Thang Commune	muong_thang	Xã	36519	xa muong thang muong thang muong thang phu tho 36519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.394623
05128	VN	25	Tân Lạc	Tan Lac	Xã Tân Lạc	Tan Lac Commune	tan_lac	Xã	36580	xa tan lac tan lac tan lac phu tho 36580	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.394783
05134	VN	25	Mường Hoa	Muong Hoa	Xã Mường Hoa	Muong Hoa Commune	muong_hoa	Xã	36583	xa muong hoa muong hoa muong hoa phu tho 36583	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.394926
05152	VN	25	Vân Sơn	Van Son	Xã Vân Sơn	Van Son Commune	van_son	Xã	36568	xa van son van son van son phu tho 36568	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.395077
05158	VN	25	Mường Bi	Muong Bi	Xã Mường Bi	Muong Bi Commune	muong_bi	Xã	36581	xa muong bi muong bi muong bi phu tho 36581	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.395238
05191	VN	25	Toàn Thắng	Toan Thang	Xã Toàn Thắng	Toan Thang Commune	toan_thang	Xã	36582	xa toan thang toan thang toan thang phu tho 36582	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.39539
05200	VN	25	Mai Châu	Mai Chau	Xã Mai Châu	Mai Chau Commune	mai_chau	Xã	36406	xa mai chau mai chau mai chau phu tho 36406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.395529
05206	VN	25	Tân Mai	Tan Mai	Xã Tân Mai	Tan Mai Commune	tan_mai	Xã	36429	xa tan mai tan mai tan mai phu tho 36429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.395671
05212	VN	25	Pà Cò	Pa Co	Xã Pà Cò	Pa Co Commune	pa_co	Xã	36414	xa pa co pa co pa co phu tho 36414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.39581
05245	VN	25	Bao La	Bao La	Xã Bao La	Bao La Commune	bao_la	Xã	36418	xa bao la bao la bao la phu tho 36418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.395949
05251	VN	25	Mai Hạ	Mai Ha	Xã Mai Hạ	Mai Ha Commune	mai_ha	Xã	36423	xa mai ha mai ha mai ha phu tho 36423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396089
05266	VN	25	Lạc Sơn	Lac Son	Xã Lạc Sơn	Lac Son Commune	lac_son	Xã	36635	xa lac son lac son lac son phu tho 36635	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396228
05287	VN	25	Mường Vang	Muong Vang	Xã Mường Vang	Muong Vang Commune	muong_vang	Xã	36636	xa muong vang muong vang muong vang phu tho 36636	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396368
05290	VN	25	Nhân Nghĩa	Nhan Nghia	Xã Nhân Nghĩa	Nhan Nghia Commune	nhan_nghia	Xã	36615	xa nhan nghia nhan nghia nhan nghia phu tho 36615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396508
05293	VN	25	Thượng Cốc	Thuong Coc	Xã Thượng Cốc	Thuong Coc Commune	thuong_coc	Xã	36618	xa thuong coc thuong coc thuong coc phu tho 36618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396645
05305	VN	25	Yên Phú	Yen Phu	Xã Yên Phú	Yen Phu Commune	yen_phu	Xã	36607	xa yen phu yen phu yen phu phu tho 36607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396786
05323	VN	25	Quyết Thắng	Quyet Thang	Xã Quyết Thắng	Quyet Thang Commune	quyet_thang	Xã	36619	xa quyet thang quyet thang quyet thang phu tho 36619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.396927
05329	VN	25	Ngọc Sơn	Ngoc Son	Xã Ngọc Sơn	Ngoc Son Commune	ngoc_son	Xã	36624	xa ngoc son ngoc son ngoc son phu tho 36624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.397067
05347	VN	25	Đại Đồng	Dai Dong	Xã Đại Đồng	Dai Dong Commune	dai_dong	Xã	36637	xa dai dong dai dong dai dong phu tho 36637	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.397205
05353	VN	25	Yên Thuỷ	Yen Thuy	Xã Yên Thuỷ	Yen Thuy Commune	yen_thuy	Xã	36719	xa yen thuy yen thuy yen thuy phu tho 36719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.397347
05362	VN	25	Lạc Lương	Lac Luong	Xã Lạc Lương	Lac Luong Commune	lac_luong	Xã	36711	xa lac luong lac luong lac luong phu tho 36711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.397522
05386	VN	25	Yên Trị	Yen Tri	Xã Yên Trị	Yen Tri Commune	yen_tri	Xã	36716	xa yen tri yen tri yen tri phu tho 36716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.397698
05392	VN	25	Lạc Thuỷ	Lac Thuy	Xã Lạc Thuỷ	Lac Thuy Commune	lac_thuy	Xã	36821	xa lac thuy lac thuy lac thuy phu tho 36821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.397877
05395	VN	25	An Nghĩa	An Nghia	Xã An Nghĩa	An Nghia Commune	an_nghia	Xã	36822	xa an nghia an nghia an nghia phu tho 36822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.398091
05425	VN	25	An Bình	An Binh	Xã An Bình	An Binh Commune	an_binh	Xã	36818	xa an binh an binh an binh phu tho 36818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.398277
07894	VN	25	Nông Trang	Nong Trang	Phường Nông Trang	Nong Trang Ward	nong_trang	Phường	35120	phuong nong trang nong trang nong trang phu tho 35120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.398485
07900	VN	25	Việt Trì	Viet Tri	Phường Việt Trì	Viet Tri Ward	viet_tri	Phường	35129	phuong viet tri viet tri viet tri phu tho 35129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.398662
07909	VN	25	Thanh Miếu	Thanh Mieu	Phường Thanh Miếu	Thanh Mieu Ward	thanh_mieu	Phường	35107	phuong thanh mieu thanh mieu thanh mieu phu tho 35107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.398831
07918	VN	25	Vân Phú	Van Phu	Phường Vân Phú	Van Phu Ward	van_phu	Phường	35118	phuong van phu van phu van phu phu tho 35118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.399226
07942	VN	25	Phú Thọ	Phu Tho	Phường Phú Thọ	Phu Tho Ward	phu_tho	Phường	35916	phuong phu tho phu tho phu tho phu tho 35916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.399478
07948	VN	25	Âu Cơ	Au Co	Phường Âu Cơ	Au Co Ward	au_co	Phường	35906	phuong au co au co au co phu tho 35906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.399843
07954	VN	25	Phong Châu	Phong Chau	Phường Phong Châu	Phong Chau Ward	phong_chau	Phường	35907	phuong phong chau phong chau phong chau phu tho 35907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.400238
07969	VN	25	Đoan Hùng	Doan Hung	Xã Đoan Hùng	Doan Hung Commune	doan_hung	Xã	35306	xa doan hung doan hung doan hung phu tho 35306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.40047
07996	VN	25	Bằng Luân	Bang Luan	Xã Bằng Luân	Bang Luan Commune	bang_luan	Xã	35313	xa bang luan bang luan bang luan phu tho 35313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.400682
07999	VN	25	Chí Đám	Chi Dam	Xã Chí Đám	Chi Dam Commune	chi_dam	Xã	35308	xa chi dam chi dam chi dam phu tho 35308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.401007
08023	VN	25	Tây Cốc	Tay Coc	Xã Tây Cốc	Tay Coc Commune	tay_coc	Xã	35319	xa tay coc tay coc tay coc phu tho 35319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.401232
08038	VN	25	Chân Mộng	Chan Mong	Xã Chân Mộng	Chan Mong Commune	chan_mong	Xã	35331	xa chan mong chan mong chan mong phu tho 35331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.401424
08053	VN	25	Hạ Hoà	Ha Hoa	Xã Hạ Hoà	Ha Hoa Commune	ha_hoa	Xã	35406	xa ha hoa ha hoa ha hoa phu tho 35406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.401608
08071	VN	25	Đan Thượng	Dan Thuong	Xã Đan Thượng	Dan Thuong Commune	dan_thuong	Xã	35414	xa dan thuong dan thuong dan thuong phu tho 35414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.401792
08110	VN	25	Hiền Lương	Hien Luong	Xã Hiền Lương	Hien Luong Commune	hien_luong	Xã	35420	xa hien luong hien luong hien luong phu tho 35420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.401975
08113	VN	25	Yên Kỳ	Yen Ky	Xã Yên Kỳ	Yen Ky Commune	yen_ky	Xã	35436	xa yen ky yen ky yen ky phu tho 35436	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.402153
08134	VN	25	Văn Lang	Van Lang	Xã Văn Lang	Van Lang Commune	van_lang	Xã	35426	xa van lang van lang van lang phu tho 35426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.402341
08143	VN	25	Vĩnh Chân	Vinh Chan	Xã Vĩnh Chân	Vinh Chan Commune	vinh_chan	Xã	35429	xa vinh chan vinh chan vinh chan phu tho 35429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.402537
08152	VN	25	Thanh Ba	Thanh Ba	Xã Thanh Ba	Thanh Ba Commune	thanh_ba	Xã	35706	xa thanh ba thanh ba thanh ba phu tho 35706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.402742
08173	VN	25	Quảng Yên	Quang Yen	Xã Quảng Yên	Quang Yen Commune	quang_yen	Xã	35707	xa quang yen quang yen quang yen phu tho 35707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.4029
08203	VN	25	Hoàng Cương	Hoang Cuong	Xã Hoàng Cương	Hoang Cuong Commune	hoang_cuong	Xã	35720	xa hoang cuong hoang cuong hoang cuong phu tho 35720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.403128
08209	VN	25	Đông Thành	Dong Thanh	Xã Đông Thành	Dong Thanh Commune	dong_thanh	Xã	35727	xa dong thanh dong thanh dong thanh phu tho 35727	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.403293
08218	VN	25	Chí Tiên	Chi Tien	Xã Chí Tiên	Chi Tien Commune	chi_tien	Xã	35721	xa chi tien chi tien chi tien phu tho 35721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.403451
08227	VN	25	Liên Minh	Lien Minh	Xã Liên Minh	Lien Minh Commune	lien_minh	Xã	35733	xa lien minh lien minh lien minh phu tho 35733	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.403607
08230	VN	25	Phù Ninh	Phu Ninh	Xã Phù Ninh	Phu Ninh Commune	phu_ninh	Xã	35220	xa phu ninh phu ninh phu ninh phu tho 35220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.403764
08236	VN	25	Phú Mỹ	Phu My	Xã Phú Mỹ	Phu My Commune	phu_my	Xã	35214	xa phu my phu my phu my phu tho 35214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.403935
08245	VN	25	Trạm Thản	Tram Than	Xã Trạm Thản	Tram Than Commune	tram_than	Xã	35216	xa tram than tram than tram than phu tho 35216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.404107
08254	VN	25	Dân Chủ	Dan Chu	Xã Dân Chủ	Dan Chu Commune	dan_chu	Xã	35225	xa dan chu dan chu dan chu phu tho 35225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.404287
08275	VN	25	Bình Phú	Binh Phu	Xã Bình Phú	Binh Phu Commune	binh_phu	Xã	35222	xa binh phu binh phu binh phu phu tho 35222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.404475
08290	VN	25	Yên Lập	Yen Lap	Xã Yên Lập	Yen Lap Commune	yen_lap	Xã	35506	xa yen lap yen lap yen lap phu tho 35506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.404701
08296	VN	25	Sơn Lương	Son Luong	Xã Sơn Lương	Son Luong Commune	son_luong	Xã	35523	xa son luong son luong son luong phu tho 35523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.404922
08305	VN	25	Xuân Viên	Xuan Vien	Xã Xuân Viên	Xuan Vien Commune	xuan_vien	Xã	35509	xa xuan vien xuan vien xuan vien phu tho 35509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.405116
08311	VN	25	Trung Sơn	Trung Son	Xã Trung Sơn	Trung Son Commune	trung_son	Xã	35514	xa trung son trung son trung son phu tho 35514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.405301
08323	VN	25	Thượng Long	Thuong Long	Xã Thượng Long	Thuong Long Commune	thuong_long	Xã	35516	xa thuong long thuong long thuong long phu tho 35516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.405512
08338	VN	25	Minh Hoà	Minh Hoa	Xã Minh Hoà	Minh Hoa Commune	minh_hoa	Xã	35521	xa minh hoa minh hoa minh hoa phu tho 35521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.405724
08341	VN	25	Cẩm Khê	Cam Khe	Xã Cẩm Khê	Cam Khe Commune	cam_khe	Xã	35606	xa cam khe cam khe cam khe phu tho 35606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.405888
08344	VN	25	Tiên Lương	Tien Luong	Xã Tiên Lương	Tien Luong Commune	tien_luong	Xã	35614	xa tien luong tien luong tien luong phu tho 35614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.406086
08377	VN	25	Vân Bán	Van Ban	Xã Vân Bán	Van Ban Commune	van_ban	Xã	35618	xa van ban van ban van ban phu tho 35618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.406256
08398	VN	25	Phú Khê	Phu Khe	Xã Phú Khê	Phu Khe Commune	phu_khe	Xã	35623	xa phu khe phu khe phu khe phu tho 35623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.406415
08416	VN	25	Hùng Việt	Hung Viet	Xã Hùng Việt	Hung Viet Commune	hung_viet	Xã	35632	xa hung viet hung viet hung viet phu tho 35632	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.406574
08431	VN	25	Đồng Lương	Dong Luong	Xã Đồng Lương	Dong Luong Commune	dong_luong	Xã	35630	xa dong luong dong luong dong luong phu tho 35630	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.406733
08434	VN	25	Tam Nông	Tam Nong	Xã Tam Nông	Tam Nong Commune	tam_nong	Xã	35976	xa tam nong tam nong tam nong phu tho 35976	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.406891
08443	VN	25	Hiền Quan	Hien Quan	Xã Hiền Quan	Hien Quan Commune	hien_quan	Xã	35962	xa hien quan hien quan hien quan phu tho 35962	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.407047
08467	VN	25	Vạn Xuân	Van Xuan	Xã Vạn Xuân	Van Xuan Commune	van_xuan	Xã	35958	xa van xuan van xuan van xuan phu tho 35958	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.407256
08479	VN	25	Thọ Văn	Tho Van	Xã Thọ Văn	Tho Van Commune	tho_van	Xã	35971	xa tho van tho van tho van phu tho 35971	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.407633
08494	VN	25	Lâm Thao	Lam Thao	Xã Lâm Thao	Lam Thao Commune	lam_thao	Xã	35256	xa lam thao lam thao lam thao phu tho 35256	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.407881
08500	VN	25	Xuân Lũng	Xuan Lung	Xã Xuân Lũng	Xuan Lung Commune	xuan_lung	Xã	35260	xa xuan lung xuan lung xuan lung phu tho 35260	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.408132
08515	VN	25	Hy Cương	Hy Cuong	Xã Hy Cương	Hy Cuong Commune	hy_cuong	Xã	35114	xa hy cuong hy cuong hy cuong phu tho 35114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.408432
08521	VN	25	Phùng Nguyên	Phung Nguyen	Xã Phùng Nguyên	Phung Nguyen Commune	phung_nguyen	Xã	35262	xa phung nguyen phung nguyen phung nguyen phu tho 35262	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.408651
08527	VN	25	Bản Nguyên	Ban Nguyen	Xã Bản Nguyên	Ban Nguyen Commune	ban_nguyen	Xã	35266	xa ban nguyen ban nguyen ban nguyen phu tho 35266	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.408844
08542	VN	25	Thanh Sơn	Thanh Son	Xã Thanh Sơn	Thanh Son Commune	thanh_son	Xã	35806	xa thanh son thanh son thanh son phu tho 35806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.409015
08545	VN	25	Thu Cúc	Thu Cuc	Xã Thu Cúc	Thu Cuc Commune	thu_cuc	Xã	35559	xa thu cuc thu cuc thu cuc phu tho 35559	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.409174
08560	VN	25	Lai Đồng	Lai Dong	Xã Lai Đồng	Lai Dong Commune	lai_dong	Xã	35561	xa lai dong lai dong lai dong phu tho 35561	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.40932
08566	VN	25	Tân Sơn	Tan Son	Xã Tân Sơn	Tan Son Commune	tan_son	Xã	35573	xa tan son tan son tan son phu tho 35573	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.40944
08584	VN	25	Võ Miếu	Vo Mieu	Xã Võ Miếu	Vo Mieu Commune	vo_mieu	Xã	35810	xa vo mieu vo mieu vo mieu phu tho 35810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.409613
08590	VN	25	Xuân Đài	Xuan Dai	Xã Xuân Đài	Xuan Dai Commune	xuan_dai	Xã	35564	xa xuan dai xuan dai xuan dai phu tho 35564	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.409727
08593	VN	25	Minh Đài	Minh Dai	Xã Minh Đài	Minh Dai Commune	minh_dai	Xã	35571	xa minh dai minh dai minh dai phu tho 35571	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.409841
08611	VN	25	Văn Miếu	Van Mieu	Xã Văn Miếu	Van Mieu Commune	van_mieu	Xã	35812	xa van mieu van mieu van mieu phu tho 35812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.409973
08614	VN	25	Cự Đồng	Cu Dong	Xã Cự Đồng	Cu Dong Commune	cu_dong	Xã	35825	xa cu dong cu dong cu dong phu tho 35825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.410233
08620	VN	25	Long Cốc	Long Coc	Xã Long Cốc	Long Coc Commune	long_coc	Xã	35569	xa long coc long coc long coc phu tho 35569	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.410397
08632	VN	25	Hương Cần	Huong Can	Xã Hương Cần	Huong Can Commune	huong_can	Xã	35823	xa huong can huong can huong can phu tho 35823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.41054
08635	VN	25	Khả Cửu	Kha Cuu	Xã Khả Cửu	Kha Cuu Commune	kha_cuu	Xã	35814	xa kha cuu kha cuu kha cuu phu tho 35814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.410662
08656	VN	25	Yên Sơn	Yen Son	Xã Yên Sơn	Yen Son Commune	yen_son	Xã	35819	xa yen son yen son yen son phu tho 35819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.410805
08662	VN	25	Đào Xá	Dao Xa	Xã Đào Xá	Dao Xa Commune	dao_xa	Xã	35860	xa dao xa dao xa dao xa phu tho 35860	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.410958
08674	VN	25	Thanh Thuỷ	Thanh Thuy	Xã Thanh Thuỷ	Thanh Thuy Commune	thanh_thuy	Xã	35856	xa thanh thuy thanh thuy thanh thuy phu tho 35856	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.411093
08686	VN	25	Tu Vũ	Tu Vu	Xã Tu Vũ	Tu Vu Commune	tu_vu	Xã	35867	xa tu vu tu vu tu vu phu tho 35867	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.411222
08707	VN	25	Vĩnh Yên	Vinh Yen	Phường Vĩnh Yên	Vinh Yen Ward	vinh_yen	Phường	15116	phuong vinh yen vinh yen vinh yen phu tho 15116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.411334
08716	VN	25	Vĩnh Phúc	Vinh Phuc	Phường Vĩnh Phúc	Vinh Phuc Ward	vinh_phuc	Phường	15115	phuong vinh phuc vinh phuc vinh phuc phu tho 15115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.41146
08740	VN	25	Phúc Yên	Phuc Yen	Phường Phúc Yên	Phuc Yen Ward	phuc_yen	Phường	15916	phuong phuc yen phuc yen phuc yen phu tho 15916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.411688
08746	VN	25	Xuân Hoà	Xuan Hoa	Phường Xuân Hoà	Xuan Hoa Ward	xuan_hoa	Phường	15910	phuong xuan hoa xuan hoa xuan hoa phu tho 15910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.411831
08761	VN	25	Lập Thạch	Lap Thach	Xã Lập Thạch	Lap Thach Commune	lap_thach	Xã	15406	xa lap thach lap thach lap thach phu tho 15406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.411977
08770	VN	25	Hợp Lý	Hop Ly	Xã Hợp Lý	Hop Ly Commune	hop_ly	Xã	15414	xa hop ly hop ly hop ly phu tho 15414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412118
08773	VN	25	Yên Lãng	Yen Lang	Xã Yên Lãng	Yen Lang Commune	yen_lang	Xã	15524	xa yen lang yen lang yen lang phu tho 15524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412269
08782	VN	25	Hải Lựu	Hai Luu	Xã Hải Lựu	Hai Luu Commune	hai_luu	Xã	15512	xa hai luu hai luu hai luu phu tho 15512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412435
08788	VN	25	Thái Hoà	Thai Hoa	Xã Thái Hoà	Thai Hoa Commune	thai_hoa	Xã	15412	xa thai hoa thai hoa thai hoa phu tho 15412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412545
08812	VN	25	Liên Hoà	Lien Hoa	Xã Liên Hoà	Lien Hoa Commune	lien_hoa	Xã	15409	xa lien hoa lien hoa lien hoa phu tho 15409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412656
08824	VN	25	Tam Sơn	Tam Son	Xã Tam Sơn	Tam Son Commune	tam_son	Xã	15506	xa tam son tam son tam son phu tho 15506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412781
08842	VN	25	Tiên Lữ	Tien Lu	Xã Tiên Lữ	Tien Lu Commune	tien_lu	Xã	15424	xa tien lu tien lu tien lu phu tho 15424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.412903
08848	VN	25	Sông Lô	Song Lo	Xã Sông Lô	Song Lo Commune	song_lo	Xã	15523	xa song lo song lo song lo phu tho 15523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413058
08866	VN	25	Sơn Đông	Son Dong	Xã Sơn Đông	Son Dong Commune	son_dong	Xã	15421	xa son dong son dong son dong phu tho 15421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413221
08869	VN	25	Tam Dương	Tam Duong	Xã Tam Dương	Tam Duong Commune	tam_duong	Xã	15219	xa tam duong tam duong tam duong phu tho 15219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413353
08872	VN	25	Tam Dương Bắc	Tam Duong Bac	Xã Tam Dương Bắc	Tam Duong Bac Commune	tam_duong_bac	Xã	15221	xa tam duong bac tam duong bac tam duong bac phu tho 15221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413473
08896	VN	25	Hoàng An	Hoang An	Xã Hoàng An	Hoang An Commune	hoang_an	Xã	15220	xa hoang an hoang an hoang an phu tho 15220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413598
08905	VN	25	Hội Thịnh	Hoi Thinh	Xã Hội Thịnh	Hoi Thinh Commune	hoi_thinh	Xã	15214	xa hoi thinh hoi thinh hoi thinh phu tho 15214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413728
08911	VN	25	Tam Đảo	Tam Dao	Xã Tam Đảo	Tam Dao Commune	tam_dao	Xã	15313	xa tam dao tam dao tam dao phu tho 15313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413848
08914	VN	25	Đạo Trù	Dao Tru	Xã Đạo Trù	Dao Tru Commune	dao_tru	Xã	15309	xa dao tru dao tru dao tru phu tho 15309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.413964
08923	VN	25	Đại Đình	Dai Dinh	Xã Đại Đình	Dai Dinh Commune	dai_dinh	Xã	15308	xa dai dinh dai dinh dai dinh phu tho 15308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414085
08935	VN	25	Bình Nguyên	Binh Nguyen	Xã Bình Nguyên	Binh Nguyen Commune	binh_nguyen	Xã	15820	xa binh nguyen binh nguyen binh nguyen phu tho 15820	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414212
08944	VN	25	Bình Tuyền	Binh Tuyen	Xã Bình Tuyền	Binh Tuyen Commune	binh_tuyen	Xã	15822	xa binh tuyen binh tuyen binh tuyen phu tho 15822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414347
08950	VN	25	Bình Xuyên	Binh Xuyen	Xã Bình Xuyên	Binh Xuyen Commune	binh_xuyen	Xã	15819	xa binh xuyen binh xuyen binh xuyen phu tho 15819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414471
08971	VN	25	Xuân Lãng	Xuan Lang	Xã Xuân Lãng	Xuan Lang Commune	xuan_lang	Xã	15821	xa xuan lang xuan lang xuan lang phu tho 15821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414606
09025	VN	25	Yên Lạc	Yen Lac	Xã Yên Lạc	Yen Lac Commune	yen_lac	Xã	15706	xa yen lac yen lac yen lac phu tho 15706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.41473
09040	VN	25	Tề Lỗ	Te Lo	Xã Tề Lỗ	Te Lo Commune	te_lo	Xã	15711	xa te lo te lo te lo phu tho 15711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414844
09043	VN	25	Tam Hồng	Tam Hong	Xã Tam Hồng	Tam Hong Commune	tam_hong	Xã	15712	xa tam hong tam hong tam hong phu tho 15712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.414957
09052	VN	25	Nguyệt Đức	Nguyet Duc	Xã Nguyệt Đức	Nguyet Duc Commune	nguyet_duc	Xã	15722	xa nguyet duc nguyet duc nguyet duc phu tho 15722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.41507
09064	VN	25	Liên Châu	Lien Chau	Xã Liên Châu	Lien Chau Commune	lien_chau	Xã	15715	xa lien chau lien chau lien chau phu tho 15715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.415191
09076	VN	25	Vĩnh Tường	Vinh Tuong	Xã Vĩnh Tường	Vinh Tuong Commune	vinh_tuong	Xã	15606	xa vinh tuong vinh tuong vinh tuong phu tho 15606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.415358
09079	VN	25	Vĩnh An	Vinh An	Xã Vĩnh An	Vinh An Commune	vinh_an	Xã	15636	xa vinh an vinh an vinh an phu tho 15636	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.415598
09100	VN	25	Vĩnh Hưng	Vinh Hung	Xã Vĩnh Hưng	Vinh Hung Commune	vinh_hung	Xã	15635	xa vinh hung vinh hung vinh hung phu tho 15635	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.416073
09106	VN	25	Vĩnh Thành	Vinh Thanh	Xã Vĩnh Thành	Vinh Thanh Commune	vinh_thanh	Xã	15637	xa vinh thanh vinh thanh vinh thanh phu tho 15637	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.416332
09112	VN	25	Thổ Tang	Tho Tang	Xã Thổ Tang	Tho Tang Commune	tho_tang	Xã	15612	xa tho tang tho tang tho tang phu tho 15612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.416598
09154	VN	25	Vĩnh Phú	Vinh Phu	Xã Vĩnh Phú	Vinh Phu Commune	vinh_phu	Xã	15631	xa vinh phu vinh phu vinh phu phu tho 15631	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.416762
10507	VN	31	Thành Đông	Thanh Dong	Phường Thành Đông	Thanh Dong Ward	thanh_dong	Phường	03128	phuong thanh dong thanh dong thanh dong hai phong 03128	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.416952
10525	VN	31	Hải Dương	Hai Duong	Phường Hải Dương	Hai Duong Ward	hai_duong	Phường	03127	phuong hai duong hai duong hai duong hai phong 03127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.417094
10532	VN	31	Lê Thanh Nghị	Le Thanh Nghi	Phường Lê Thanh Nghị	Le Thanh Nghi Ward	le_thanh_nghi	Phường	03112	phuong le thanh nghi le thanh nghi le thanh nghi hai phong 03112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.417387
10537	VN	31	Tân Hưng	Tan Hung	Phường Tân Hưng	Tan Hung Ward	tan_hung	Phường	03120	phuong tan hung tan hung tan hung hai phong 03120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.417578
10543	VN	31	Việt Hoà	Viet Hoa	Phường Việt Hoà	Viet Hoa Ward	viet_hoa	Phường	03125	phuong viet hoa viet hoa viet hoa hai phong 03125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.41775
10546	VN	31	Chí Linh	Chi Linh	Phường Chí Linh	Chi Linh Ward	chi_linh	Phường	03527	phuong chi linh chi linh chi linh hai phong 03527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.417914
10549	VN	31	Chu Văn An	Chu Van An	Phường Chu Văn An	Chu Van An Ward	chu_van_an	Phường	03526	phuong chu van an chu van an chu van an hai phong 03526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.418115
10552	VN	31	Nguyễn Trãi	Nguyen Trai	Phường Nguyễn Trãi	Nguyen Trai Ward	nguyen_trai	Phường	03529	phuong nguyen trai nguyen trai nguyen trai hai phong 03529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.418339
10570	VN	31	Trần Hưng Đạo	Tran Hung Dao	Phường Trần Hưng Đạo	Tran Hung Dao Ward	tran_hung_dao	Phường	03528	phuong tran hung dao tran hung dao tran hung dao hai phong 03528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.418516
10573	VN	31	Trần Nhân Tông	Tran Nhan Tong	Phường Trần Nhân Tông	Tran Nhan Tong Ward	tran_nhan_tong	Phường	03530	phuong tran nhan tong tran nhan tong tran nhan tong hai phong 03530	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.418678
10603	VN	31	Lê Đại Hành	Le Dai Hanh	Phường Lê Đại Hành	Le Dai Hanh Ward	le_dai_hanh	Phường	03531	phuong le dai hanh le dai hanh le dai hanh hai phong 03531	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.418846
10606	VN	31	Nam Sách	Nam Sach	Xã Nam Sách	Nam Sach Commune	nam_sach	Xã	03556	xa nam sach nam sach nam sach hai phong 03556	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.419026
10615	VN	31	Hợp Tiến	Hop Tien	Xã Hợp Tiến	Hop Tien Commune	hop_tien	Xã	03564	xa hop tien hop tien hop tien hai phong 03564	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.419191
10633	VN	31	Trần Phú	Tran Phu	Xã Trần Phú	Tran Phu Commune	tran_phu	Xã	03566	xa tran phu tran phu tran phu hai phong 03566	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.419367
10642	VN	31	Thái Tân	Thai Tan	Xã Thái Tân	Thai Tan Commune	thai_tan	Xã	03570	xa thai tan thai tan thai tan hai phong 03570	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.41953
10645	VN	31	An Phú	An Phu	Xã An Phú	An Phu Commune	an_phu	Xã	03557	xa an phu an phu an phu hai phong 03557	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.419701
10660	VN	31	Ái Quốc	Ai Quoc	Phường Ái Quốc	Ai Quoc Ward	ai_quoc	Phường	03122	phuong ai quoc ai quoc ai quoc hai phong 03122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.419863
10675	VN	31	Kinh Môn	Kinh Mon	Phường Kinh Môn	Kinh Mon Ward	kinh_mon	Phường	03431	phuong kinh mon kinh mon kinh mon hai phong 03431	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.420151
10678	VN	31	Bắc An Phụ	Bac An Phu	Phường Bắc An Phụ	Bac An Phu Ward	bac_an_phu	Phường	03434	phuong bac an phu bac an phu bac an phu hai phong 03434	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.420312
10705	VN	31	Nam An Phụ	Nam An Phu	Xã Nam An Phụ	Nam An Phu Commune	nam_an_phu	Xã	03437	xa nam an phu nam an phu nam an phu hai phong 03437	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.420506
10714	VN	31	Nhị Chiểu	Nhi Chieu	Phường Nhị Chiểu	Nhi Chieu Ward	nhi_chieu	Phường	03436	phuong nhi chieu nhi chieu nhi chieu hai phong 03436	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.420715
10726	VN	31	Phạm Sư Mạnh	Pham Su Manh	Phường Phạm Sư Mạnh	Pham Su Manh Ward	pham_su_manh	Phường	03435	phuong pham su manh pham su manh pham su manh hai phong 03435	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.420944
10729	VN	31	Trần Liễu	Tran Lieu	Phường Trần Liễu	Tran Lieu Ward	tran_lieu	Phường	03433	phuong tran lieu tran lieu tran lieu hai phong 03433	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.421126
10744	VN	31	Nguyễn Đại Năng	Nguyen Dai Nang	Phường Nguyễn Đại Năng	Nguyen Dai Nang Ward	nguyen_dai_nang	Phường	03432	phuong nguyen dai nang nguyen dai nang nguyen dai nang hai phong 03432	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.421298
10750	VN	31	Phú Thái	Phu Thai	Xã Phú Thái	Phu Thai Commune	phu_thai	Xã	03306	xa phu thai phu thai phu thai hai phong 03306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.421459
10756	VN	31	Lai Khê	Lai Khe	Xã Lai Khê	Lai Khe Commune	lai_khe	Xã	03312	xa lai khe lai khe lai khe hai phong 03312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.421623
10792	VN	31	An Thành	An Thanh	Xã An Thành	An Thanh Commune	an_thanh	Xã	03327	xa an thanh an thanh an thanh hai phong 03327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.421801
10804	VN	31	Kim Thành	Kim Thanh	Xã Kim Thành	Kim Thanh Commune	kim_thanh	Xã	03328	xa kim thanh kim thanh kim thanh hai phong 03328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.421962
10813	VN	31	Thanh Hà	Thanh Ha	Xã Thanh Hà	Thanh Ha Commune	thanh_ha	Xã	03206	xa thanh ha thanh ha thanh ha hai phong 03206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.422125
10816	VN	31	Hà Bắc	Ha Bac	Xã Hà Bắc	Ha Bac Commune	ha_bac	Xã	03232	xa ha bac ha bac ha bac hai phong 03232	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.422305
10837	VN	31	Nam Đồng	Nam Dong	Phường Nam Đồng	Nam Dong Ward	nam_dong	Phường	03121	phuong nam dong nam dong nam dong hai phong 03121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.422558
10843	VN	31	Hà Nam	Ha Nam	Xã Hà Nam	Ha Nam Commune	ha_nam	Xã	03233	xa ha nam ha nam ha nam hai phong 03233	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.422735
10846	VN	31	Hà Tây	Ha Tay	Xã Hà Tây	Ha Tay Commune	ha_tay	Xã	03231	xa ha tay ha tay ha tay hai phong 03231	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.422895
10882	VN	31	Hà Đông	Ha Dong	Xã Hà Đông	Ha Dong Commune	ha_dong	Xã	03234	xa ha dong ha dong ha dong hai phong 03234	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.423099
10888	VN	31	Cẩm Giang	Cam Giang	Xã Cẩm Giang	Cam Giang Commune	cam_giang	Xã	03606	xa cam giang cam giang cam giang hai phong 03606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.423384
10891	VN	31	Tứ Minh	Tu Minh	Phường Tứ Minh	Tu Minh Ward	tu_minh	Phường	03126	phuong tu minh tu minh tu minh hai phong 03126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.423865
10903	VN	31	Cẩm Giàng	Cam Giang	Xã Cẩm Giàng	Cam Giang Commune	cam_giang	Xã	03626	xa cam giang cam giang cam giang hai phong 03626	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.424333
10909	VN	31	Tuệ Tĩnh	Tue Tinh	Xã Tuệ Tĩnh	Tue Tinh Commune	tue_tinh	Xã	03627	xa tue tinh tue tinh tue tinh hai phong 03627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.424735
10930	VN	31	Mao Điền	Mao Dien	Xã Mao Điền	Mao Dien Commune	mao_dien	Xã	03625	xa mao dien mao dien mao dien hai phong 03625	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.425039
10966	VN	31	Bình Giang	Binh Giang	Xã Bình Giang	Binh Giang Commune	binh_giang	Xã	03724	xa binh giang binh giang binh giang hai phong 03724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.42566
10972	VN	31	Đường An	Duong An	Xã Đường An	Duong An Commune	duong_an	Xã	03725	xa duong an duong an duong an hai phong 03725	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.425896
10993	VN	31	Thượng Hồng	Thuong Hong	Xã Thượng Hồng	Thuong Hong Commune	thuong_hong	Xã	03726	xa thuong hong thuong hong thuong hong hai phong 03726	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.42612
10999	VN	31	Gia Lộc	Gia Loc	Xã Gia Lộc	Gia Loc Commune	gia_loc	Xã	03656	xa gia loc gia loc gia loc hai phong 03656	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.426339
11002	VN	31	Thạch Khôi	Thach Khoi	Phường Thạch Khôi	Thach Khoi Ward	thach_khoi	Phường	03119	phuong thach khoi thach khoi thach khoi hai phong 03119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.426499
11020	VN	31	Yết Kiêu	Yet Kieu	Xã Yết Kiêu	Yet Kieu Commune	yet_kieu	Xã	03665	xa yet kieu yet kieu yet kieu hai phong 03665	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.426653
11050	VN	31	Gia Phúc	Gia Phuc	Xã Gia Phúc	Gia Phuc Commune	gia_phuc	Xã	03657	xa gia phuc gia phuc gia phuc hai phong 03657	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.426807
11065	VN	31	Trường Tân	Truong Tan	Xã Trường Tân	Truong Tan Commune	truong_tan	Xã	03679	xa truong tan truong tan truong tan hai phong 03679	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.426956
11074	VN	31	Tứ Kỳ	Tu Ky	Xã Tứ Kỳ	Tu Ky Commune	tu_ky	Xã	03906	xa tu ky tu ky tu ky hai phong 03906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.427113
11086	VN	31	Đại Sơn	Dai Son	Xã Đại Sơn	Dai Son Commune	dai_son	Xã	03912	xa dai son dai son dai son hai phong 03912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.427266
11113	VN	31	Tân Kỳ	Tan Ky	Xã Tân Kỳ	Tan Ky Commune	tan_ky	Xã	03916	xa tan ky tan ky tan ky hai phong 03916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.427444
11131	VN	31	Chí Minh	Chi Minh	Xã Chí Minh	Chi Minh Commune	chi_minh	Xã	03907	xa chi minh chi minh chi minh hai phong 03907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.427632
11140	VN	31	Lạc Phượng	Lac Phuong	Xã Lạc Phượng	Lac Phuong Commune	lac_phuong	Xã	03924	xa lac phuong lac phuong lac phuong hai phong 03924	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.427783
11146	VN	31	Nguyên Giáp	Nguyen Giap	Xã Nguyên Giáp	Nguyen Giap Commune	nguyen_giap	Xã	03928	xa nguyen giap nguyen giap nguyen giap hai phong 03928	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.427937
11164	VN	31	Vĩnh Lại	Vinh Lai	Xã Vĩnh Lại	Vinh Lai Commune	vinh_lai	Xã	03834	xa vinh lai vinh lai vinh lai hai phong 03834	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428085
11167	VN	31	Tân An	Tan An	Xã Tân An	Tan An Commune	tan_an	Xã	03836	xa tan an tan an tan an hai phong 03836	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428232
11203	VN	31	Ninh Giang	Ninh Giang	Xã Ninh Giang	Ninh Giang Commune	ninh_giang	Xã	03806	xa ninh giang ninh giang ninh giang hai phong 03806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428399
11218	VN	31	Hồng Châu	Hong Chau	Xã Hồng Châu	Hong Chau Commune	hong_chau	Xã	03837	xa hong chau hong chau hong chau hai phong 03837	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428547
11224	VN	31	Khúc Thừa Dụ	Khuc Thua Du	Xã Khúc Thừa Dụ	Khuc Thua Du Commune	khuc_thua_du	Xã	03835	xa khuc thua du khuc thua du khuc thua du hai phong 03835	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428694
11239	VN	31	Thanh Miện	Thanh Mien	Xã Thanh Miện	Thanh Mien Commune	thanh_mien	Xã	03756	xa thanh mien thanh mien thanh mien hai phong 03756	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428841
11242	VN	31	Nguyễn Lương Bằng	Nguyen Luong Bang	Xã Nguyễn Lương Bằng	Nguyen Luong Bang Commune	nguyen_luong_bang	Xã	03777	xa nguyen luong bang nguyen luong bang nguyen luong bang hai phong 03777	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.428994
11254	VN	31	Bắc Thanh Miện	Bac Thanh Mien	Xã Bắc Thanh Miện	Bac Thanh Mien Commune	bac_thanh_mien	Xã	03775	xa bac thanh mien bac thanh mien bac thanh mien hai phong 03775	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.429152
11257	VN	31	Hải Hưng	Hai Hung	Xã Hải Hưng	Hai Hung Commune	hai_hung	Xã	03776	xa hai hung hai hung hai hung hai phong 03776	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.429298
11284	VN	31	Nam Thanh Miện	Nam Thanh Mien	Xã Nam Thanh Miện	Nam Thanh Mien Commune	nam_thanh_mien	Xã	03778	xa nam thanh mien nam thanh mien nam thanh mien hai phong 03778	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.42945
11311	VN	31	Hồng Bàng	Hong Bang	Phường Hồng Bàng	Hong Bang Ward	hong_bang	Phường	04117	phuong hong bang hong bang hong bang hai phong 04117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.4296
11329	VN	31	Ngô Quyền	Ngo Quyen	Phường Ngô Quyền	Ngo Quyen Ward	ngo_quyen	Phường	04219	phuong ngo quyen ngo quyen ngo quyen hai phong 04219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.429843
11359	VN	31	Gia Viên	Gia Vien	Phường Gia Viên	Gia Vien Ward	gia_vien	Phường	04213	phuong gia vien gia vien gia vien hai phong 04213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.429991
11383	VN	31	Lê Chân	Le Chan	Phường Lê Chân	Le Chan Ward	le_chan	Phường	04721	phuong le chan le chan le chan hai phong 04721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.430135
11407	VN	31	An Biên	An Bien	Phường An Biên	An Bien Ward	an_bien	Phường	04707	phuong an bien an bien an bien hai phong 04707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.43028
11411	VN	31	Đông Hải	Dong Hai	Phường Đông Hải	Dong Hai Ward	dong_hai	Phường	04815	phuong dong hai dong hai dong hai hai phong 04815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.430433
11413	VN	31	Hải An	Hai An	Phường Hải An	Hai An Ward	hai_an	Phường	04814	phuong hai an hai an hai an hai phong 04814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.430583
11443	VN	31	Kiến An	Kien An	Phường Kiến An	Kien An Ward	kien_an	Phường	04616	phuong kien an kien an kien an hai phong 04616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.430733
11446	VN	31	Phù Liễn	Phu Lien	Phường Phù Liễn	Phu Lien Ward	phu_lien	Phường	04617	phuong phu lien phu lien phu lien hai phong 04617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.430878
11455	VN	31	Đồ Sơn	Do Son	Phường Đồ Sơn	Do Son Ward	do_son	Phường	05014	phuong do son do son do son hai phong 05014	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.431022
11473	VN	31	Bạch Đằng	Bach Dang	Phường Bạch Đằng	Bach Dang Ward	bach_dang	Phường	04318	phuong bach dang bach dang bach dang hai phong 04318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.43117
11488	VN	31	Lưu Kiếm	Luu Kiem	Phường Lưu Kiếm	Luu Kiem Ward	luu_kiem	Phường	04330	phuong luu kiem luu kiem luu kiem hai phong 04330	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.434528
11503	VN	31	Việt Khê	Viet Khe	Xã Việt Khê	Viet Khe Commune	viet_khe	Xã	04343	xa viet khe viet khe viet khe hai phong 04343	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.434691
11506	VN	31	Lê Ích Mộc	Le Ich Moc	Phường Lê Ích Mộc	Le Ich Moc Ward	le_ich_moc	Phường	04346	phuong le ich moc le ich moc le ich moc hai phong 04346	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.434845
11533	VN	31	Hoà Bình	Hoa Binh	Phường Hoà Bình	Hoa Binh Ward	hoa_binh	Phường	04308	phuong hoa binh hoa binh hoa binh hai phong 04308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.435019
11542	VN	31	Nam Triệu	Nam Trieu	Phường Nam Triệu	Nam Trieu Ward	nam_trieu	Phường	04345	phuong nam trieu nam trieu nam trieu hai phong 04345	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.435173
11557	VN	31	Thiên Hương	Thien Huong	Phường Thiên Hương	Thien Huong Ward	thien_huong	Phường	04338	phuong thien huong thien huong thien huong hai phong 04338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.435329
11560	VN	31	Thuỷ Nguyên	Thuy Nguyen	Phường Thuỷ Nguyên	Thuy Nguyen Ward	thuy_nguyen	Phường	04344	phuong thuy nguyen thuy nguyen thuy nguyen hai phong 04344	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.435485
11581	VN	31	An Dương	An Duong	Phường An Dương	An Duong Ward	an_duong	Phường	04422	phuong an duong an duong an duong hai phong 04422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.43564
11593	VN	31	An Phong	An Phong	Phường An Phong	An Phong Ward	an_phong	Phường	04424	phuong an phong an phong an phong hai phong 04424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.43579
11602	VN	31	Hồng An	Hong An	Phường Hồng An	Hong An Ward	hong_an	Phường	04118	phuong hong an hong an hong an hai phong 04118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.435954
11617	VN	31	An Hải	An Hai	Phường An Hải	An Hai Ward	an_hai	Phường	04423	phuong an hai an hai an hai hai phong 04423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.436125
11629	VN	31	An Lão	An Lao	Xã An Lão	An Lao Commune	an_lao	Xã	04506	xa an lao an lao an lao hai phong 04506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.436276
11635	VN	31	An Trường	An Truong	Xã An Trường	An Truong Commune	an_truong	Xã	04526	xa an truong an truong an truong hai phong 04526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.436425
11647	VN	31	An Quang	An Quang	Xã An Quang	An Quang Commune	an_quang	Xã	04525	xa an quang an quang an quang hai phong 04525	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.436587
11668	VN	31	An Khánh	An Khanh	Xã An Khánh	An Khanh Commune	an_khanh	Xã	04524	xa an khanh an khanh an khanh hai phong 04524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.436814
11674	VN	31	An Hưng	An Hung	Xã An Hưng	An Hung Commune	an_hung	Xã	04523	xa an hung an hung an hung hai phong 04523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.437027
11680	VN	31	Kiến Thuỵ	Kien Thuy	Xã Kiến Thuỵ	Kien Thuy Commune	kien_thuy	Xã	05124	xa kien thuy kien thuy kien thuy hai phong 05124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.437174
11689	VN	31	Hưng Đạo	Hung Dao	Phường Hưng Đạo	Hung Dao Ward	hung_dao	Phường	04907	phuong hung dao hung dao hung dao hai phong 04907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.43734
11692	VN	31	Dương Kinh	Duong Kinh	Phường Dương Kinh	Duong Kinh Ward	duong_kinh	Phường	04912	phuong duong kinh duong kinh duong kinh hai phong 04912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.437458
11713	VN	31	Nghi Dương	Nghi Duong	Xã Nghi Dương	Nghi Duong Commune	nghi_duong	Xã	05127	xa nghi duong nghi duong nghi duong hai phong 05127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.437609
11725	VN	31	Kiến Minh	Kien Minh	Xã Kiến Minh	Kien Minh Commune	kien_minh	Xã	05125	xa kien minh kien minh kien minh hai phong 05125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.437734
11728	VN	31	Kiến Hưng	Kien Hung	Xã Kiến Hưng	Kien Hung Commune	kien_hung	Xã	05115	xa kien hung kien hung kien hung hai phong 05115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.437908
11737	VN	31	Nam Đồ Sơn	Nam Do Son	Phường Nam Đồ Sơn	Nam Do Son Ward	nam_do_son	Phường	05013	phuong nam do son nam do son nam do son hai phong 05013	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438047
11749	VN	31	Kiến Hải	Kien Hai	Xã Kiến Hải	Kien Hai Commune	kien_hai	Xã	05126	xa kien hai kien hai kien hai hai phong 05126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438191
11755	VN	31	Tiên Lãng	Tien Lang	Xã Tiên Lãng	Tien Lang Commune	tien_lang	Xã	05206	xa tien lang tien lang tien lang hai phong 05206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438313
11761	VN	31	Quyết Thắng	Quyet Thang	Xã Quyết Thắng	Quyet Thang Commune	quyet_thang	Xã	05229	xa quyet thang quyet thang quyet thang hai phong 05229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438437
11779	VN	31	Tân Minh	Tan Minh	Xã Tân Minh	Tan Minh Commune	tan_minh	Xã	05217	xa tan minh tan minh tan minh hai phong 05217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438571
11791	VN	31	Tiên Minh	Tien Minh	Xã Tiên Minh	Tien Minh Commune	tien_minh	Xã	05218	xa tien minh tien minh tien minh hai phong 05218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.43868
11806	VN	31	Chấn Hưng	Chan Hung	Xã Chấn Hưng	Chan Hung Commune	chan_hung	Xã	05230	xa chan hung chan hung chan hung hai phong 05230	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438793
11809	VN	31	Hùng Thắng	Hung Thang	Xã Hùng Thắng	Hung Thang Commune	hung_thang	Xã	05224	xa hung thang hung thang hung thang hai phong 05224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.438899
11824	VN	31	Vĩnh Bảo	Vinh Bao	Xã Vĩnh Bảo	Vinh Bao Commune	vinh_bao	Xã	05306	xa vinh bao vinh bao vinh bao hai phong 05306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439024
11836	VN	31	Vĩnh Thịnh	Vinh Thinh	Xã Vĩnh Thịnh	Vinh Thinh Commune	vinh_thinh	Xã	05338	xa vinh thinh vinh thinh vinh thinh hai phong 05338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439153
11842	VN	31	Vĩnh Thuận	Vinh Thuan	Xã Vĩnh Thuận	Vinh Thuan Commune	vinh_thuan	Xã	05339	xa vinh thuan vinh thuan vinh thuan hai phong 05339	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439308
11848	VN	31	Vĩnh Hoà	Vinh Hoa	Xã Vĩnh Hoà	Vinh Hoa Commune	vinh_hoa	Xã	05314	xa vinh hoa vinh hoa vinh hoa hai phong 05314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439552
11875	VN	31	Vĩnh Hải	Vinh Hai	Xã Vĩnh Hải	Vinh Hai Commune	vinh_hai	Xã	05319	xa vinh hai vinh hai vinh hai hai phong 05319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439724
11887	VN	31	Vĩnh Am	Vinh Am	Xã Vĩnh Am	Vinh Am Commune	vinh_am	Xã	05337	xa vinh am vinh am vinh am hai phong 05337	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439856
11911	VN	31	Nguyễn Bỉnh Khiêm	Nguyen Binh Khiem	Xã Nguyễn Bỉnh Khiêm	Nguyen Binh Khiem Commune	nguyen_binh_khiem	Xã	05336	xa nguyen binh khiem nguyen binh khiem nguyen binh khiem hai phong 05336	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.439965
11914	VN	31	Cát Hải	Cat Hai	Đặc khu Cát Hải	Cat Hai Special administrative region	cat_hai	Đặc khu	05418	dac khu cat hai cat hai cat hai hai phong 05418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440065
11948	VN	31	Bạch Long Vĩ	Bach Long Vi	Đặc khu Bạch Long Vĩ	Bach Long Vi Special administrative region	bach_long_vi	Đặc khu	05506	dac khu bach long vi bach long vi bach long vi hai phong 05506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440172
11953	VN	33	Phố Hiến	Pho Hien	Phường Phố Hiến	Pho Hien Ward	pho_hien	Phường	17123	phuong pho hien pho hien pho hien hung yen 17123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440278
11977	VN	33	Tân Hưng	Tan Hung	Xã Tân Hưng	Tan Hung Commune	tan_hung	Xã	17121	xa tan hung tan hung tan hung hung yen 17121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440374
11980	VN	33	Hồng Châu	Hong Chau	Phường Hồng Châu	Hong Chau Ward	hong_chau	Phường	17110	phuong hong chau hong chau hong chau hung yen 17110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440472
11983	VN	33	Sơn Nam	Son Nam	Phường Sơn Nam	Son Nam Ward	son_nam	Phường	17124	phuong son nam son nam son nam hung yen 17124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440586
11992	VN	33	Lạc Đạo	Lac Dao	Xã Lạc Đạo	Lac Dao Commune	lac_dao	Xã	17607	xa lac dao lac dao lac dao hung yen 17607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440705
11995	VN	33	Đại Đồng	Dai Dong	Xã Đại Đồng	Dai Dong Commune	dai_dong	Xã	17609	xa dai dong dai dong dai dong hung yen 17609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440826
12004	VN	33	Như Quỳnh	Nhu Quynh	Xã Như Quỳnh	Nhu Quynh Commune	nhu_quynh	Xã	17606	xa nhu quynh nhu quynh nhu quynh hung yen 17606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.440952
12019	VN	33	Văn Giang	Van Giang	Xã Văn Giang	Van Giang Commune	van_giang	Xã	17656	xa van giang van giang van giang hung yen 17656	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441065
12025	VN	33	Phụng Công	Phung Cong	Xã Phụng Công	Phung Cong Commune	phung_cong	Xã	17659	xa phung cong phung cong phung cong hung yen 17659	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.44117
12031	VN	33	Nghĩa Trụ	Nghia Tru	Xã Nghĩa Trụ	Nghia Tru Commune	nghia_tru	Xã	17660	xa nghia tru nghia tru nghia tru hung yen 17660	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441278
12049	VN	33	Mễ Sở	Me So	Xã Mễ Sở	Me So Commune	me_so	Xã	17666	xa me so me so me so hung yen 17666	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441383
12064	VN	33	Nguyễn Văn Linh	Nguyen Van Linh	Xã Nguyễn Văn Linh	Nguyen Van Linh Commune	nguyen_van_linh	Xã	17707	xa nguyen van linh nguyen van linh nguyen van linh hung yen 17707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441479
12070	VN	33	Hoàn Long	Hoan Long	Xã Hoàn Long	Hoan Long Commune	hoan_long	Xã	17712	xa hoan long hoan long hoan long hung yen 17712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441582
12073	VN	33	Yên Mỹ	Yen My	Xã Yên Mỹ	Yen My Commune	yen_my	Xã	17706	xa yen my yen my yen my hung yen 17706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441703
12091	VN	33	Việt Yên	Viet Yen	Xã Việt Yên	Viet Yen Commune	viet_yen	Xã	17716	xa viet yen viet yen viet yen hung yen 17716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441811
12103	VN	33	Mỹ Hào	My Hao	Phường Mỹ Hào	My Hao Ward	my_hao	Phường	17519	phuong my hao my hao my hao hung yen 17519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.441919
12127	VN	33	Thượng Hồng	Thuong Hong	Phường Thượng Hồng	Thuong Hong Ward	thuong_hong	Phường	17521	phuong thuong hong thuong hong thuong hong hung yen 17521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.44205
12133	VN	33	Đường Hào	Duong Hao	Phường Đường Hào	Duong Hao Ward	duong_hao	Phường	17520	phuong duong hao duong hao duong hao hung yen 17520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442187
12142	VN	33	Ân Thi	An Thi	Xã Ân Thi	An Thi Commune	an_thi	Xã	17406	xa an thi an thi an thi hung yen 17406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442294
12148	VN	33	Phạm Ngũ Lão	Pham Ngu Lao	Xã Phạm Ngũ Lão	Pham Ngu Lao Commune	pham_ngu_lao	Xã	17427	xa pham ngu lao pham ngu lao pham ngu lao hung yen 17427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442401
12166	VN	33	Xuân Trúc	Xuan Truc	Xã Xuân Trúc	Xuan Truc Commune	xuan_truc	Xã	17414	xa xuan truc xuan truc xuan truc hung yen 17414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442519
12184	VN	33	Nguyễn Trãi	Nguyen Trai	Xã Nguyễn Trãi	Nguyen Trai Commune	nguyen_trai	Xã	17420	xa nguyen trai nguyen trai nguyen trai hung yen 17420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442613
12196	VN	33	Hồng Quang	Hong Quang	Xã Hồng Quang	Hong Quang Commune	hong_quang	Xã	17425	xa hong quang hong quang hong quang hung yen 17425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442714
12205	VN	33	Khoái Châu	Khoai Chau	Xã Khoái Châu	Khoai Chau Commune	khoai_chau	Xã	17806	xa khoai chau khoai chau khoai chau hung yen 17806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442834
12223	VN	33	Triệu Việt Vương	Trieu Viet Vuong	Xã Triệu Việt Vương	Trieu Viet Vuong Commune	trieu_viet_vuong	Xã	17831	xa trieu viet vuong trieu viet vuong trieu viet vuong hung yen 17831	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.442944
12238	VN	33	Việt Tiến	Viet Tien	Xã Việt Tiến	Viet Tien Commune	viet_tien	Xã	17832	xa viet tien viet tien viet tien hung yen 17832	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443064
12247	VN	33	Châu Ninh	Chau Ninh	Xã Châu Ninh	Chau Ninh Commune	chau_ninh	Xã	17833	xa chau ninh chau ninh chau ninh hung yen 17833	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443192
12271	VN	33	Chí Minh	Chi Minh	Xã Chí Minh	Chi Minh Commune	chi_minh	Xã	17826	xa chi minh chi minh chi minh hung yen 17826	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443362
12280	VN	33	Lương Bằng	Luong Bang	Xã Lương Bằng	Luong Bang Commune	luong_bang	Xã	17906	xa luong bang luong bang luong bang hung yen 17906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443498
12286	VN	33	Nghĩa Dân	Nghia Dan	Xã Nghĩa Dân	Nghia Dan Commune	nghia_dan	Xã	17907	xa nghia dan nghia dan nghia dan hung yen 17907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443638
12313	VN	33	Đức Hợp	Duc Hop	Xã Đức Hợp	Duc Hop Commune	duc_hop	Xã	17918	xa duc hop duc hop duc hop hung yen 17918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443753
12322	VN	33	Hiệp Cường	Hiep Cuong	Xã Hiệp Cường	Hiep Cuong Commune	hiep_cuong	Xã	17922	xa hiep cuong hiep cuong hiep cuong hung yen 17922	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443848
12337	VN	33	Hoàng Hoa Thám	Hoang Hoa Tham	Xã Hoàng Hoa Thám	Hoang Hoa Tham Commune	hoang_hoa_tham	Xã	17222	xa hoang hoa tham hoang hoa tham hoang hoa tham hung yen 17222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.443975
12361	VN	33	Tiên Hoa	Tien Hoa	Xã Tiên Hoa	Tien Hoa Commune	tien_hoa	Xã	17223	xa tien hoa tien hoa tien hoa hung yen 17223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444122
12364	VN	33	Tiên Lữ	Tien Lu	Xã Tiên Lữ	Tien Lu Commune	tien_lu	Xã	17221	xa tien lu tien lu tien lu hung yen 17221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444292
12391	VN	33	Quang Hưng	Quang Hung	Xã Quang Hưng	Quang Hung Commune	quang_hung	Xã	17309	xa quang hung quang hung quang hung hung yen 17309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444423
12406	VN	33	Đoàn Đào	Doan Dao	Xã Đoàn Đào	Doan Dao Commune	doan_dao	Xã	17311	xa doan dao doan dao doan dao hung yen 17311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444526
12424	VN	33	Tiên Tiến	Tien Tien	Xã Tiên Tiến	Tien Tien Commune	tien_tien	Xã	17315	xa tien tien tien tien tien tien hung yen 17315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444621
12427	VN	33	Tống Trân	Tong Tran	Xã Tống Trân	Tong Tran Commune	tong_tran	Xã	17319	xa tong tran tong tran tong tran hung yen 17319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444714
12452	VN	33	Trần Hưng Đạo	Tran Hung Dao	Phường Trần Hưng Đạo	Tran Hung Dao Ward	tran_hung_dao	Phường	06106	phuong tran hung dao tran hung dao tran hung dao hung yen 06106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444842
12454	VN	33	Trần Lãm	Tran Lam	Phường Trần Lãm	Tran Lam Ward	tran_lam	Phường	06122	phuong tran lam tran lam tran lam hung yen 06122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.444961
12466	VN	33	Vũ Phúc	Vu Phuc	Phường Vũ Phúc	Vu Phuc Ward	vu_phuc	Phường	06119	phuong vu phuc vu phuc vu phuc hung yen 06119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.445178
12472	VN	33	Quỳnh Phụ	Quynh Phu	Xã Quỳnh Phụ	Quynh Phu Commune	quynh_phu	Xã	06644	xa quynh phu quynh phu quynh phu hung yen 06644	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.445413
12499	VN	33	A Sào	A Sao	Xã A Sào	A Sao Commune	a_sao	Xã	06675	xa a sao a sao a sao hung yen 06675	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.44558
12511	VN	33	Minh Thọ	Minh Tho	Xã Minh Thọ	Minh Tho Commune	minh_tho	Xã	06645	xa minh tho minh tho minh tho hung yen 06645	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.445804
12517	VN	33	Ngọc Lâm	Ngoc Lam	Xã Ngọc Lâm	Ngoc Lam Commune	ngoc_lam	Xã	06648	xa ngoc lam ngoc lam ngoc lam hung yen 06648	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.445966
12523	VN	33	Phụ Dực	Phu Duc	Xã Phụ Dực	Phu Duc Commune	phu_duc	Xã	06676	xa phu duc phu duc phu duc hung yen 06676	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446124
12526	VN	33	Đồng Bằng	Dong Bang	Xã Đồng Bằng	Dong Bang Commune	dong_bang	Xã	06649	xa dong bang dong bang dong bang hung yen 06649	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446314
12532	VN	33	Nguyễn Du	Nguyen Du	Xã Nguyễn Du	Nguyen Du Commune	nguyen_du	Xã	06646	xa nguyen du nguyen du nguyen du hung yen 06646	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446463
12577	VN	33	Quỳnh An	Quynh An	Xã Quỳnh An	Quynh An Commune	quynh_an	Xã	06647	xa quynh an quynh an quynh an hung yen 06647	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446579
12583	VN	33	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	06677	xa tan tien tan tien tan tien hung yen 06677	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446676
12586	VN	33	Hưng Hà	Hung Ha	Xã Hưng Hà	Hung Ha Commune	hung_ha	Xã	06706	xa hung ha hung ha hung ha hung yen 06706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446795
12595	VN	33	Ngự Thiên	Ngu Thien	Xã Ngự Thiên	Ngu Thien Commune	ngu_thien	Xã	06745	xa ngu thien ngu thien ngu thien hung yen 06745	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.446915
12613	VN	33	Long Hưng	Long Hung	Xã Long Hưng	Long Hung Commune	long_hung	Xã	06746	xa long hung long hung long hung hung yen 06746	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447047
12619	VN	33	Diên Hà	Dien Ha	Xã Diên Hà	Dien Ha Commune	dien_ha	Xã	06744	xa dien ha dien ha dien ha hung yen 06744	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447188
12631	VN	33	Thần Khê	Than Khe	Xã Thần Khê	Than Khe Commune	than_khe	Xã	06743	xa than khe than khe than khe hung yen 06743	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447308
12634	VN	33	Tiên La	Tien La	Xã Tiên La	Tien La Commune	tien_la	Xã	06741	xa tien la tien la tien la hung yen 06741	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447459
12676	VN	33	Lê Quý Đôn	Le Quy Don	Xã Lê Quý Đôn	Le Quy Don Commune	le_quy_don	Xã	06742	xa le quy don le quy don le quy don hung yen 06742	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447569
12685	VN	33	Hồng Minh	Hong Minh	Xã Hồng Minh	Hong Minh Commune	hong_minh	Xã	06738	xa hong minh hong minh hong minh hung yen 06738	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447705
12688	VN	33	Đông Hưng	Dong Hung	Xã Đông Hưng	Dong Hung Commune	dong_hung	Xã	06806	xa dong hung dong hung dong hung hung yen 06806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447849
12694	VN	33	Bắc Đông Hưng	Bac Dong Hung	Xã Bắc Đông Hưng	Bac Dong Hung Commune	bac_dong_hung	Xã	06850	xa bac dong hung bac dong hung bac dong hung hung yen 06850	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.447965
12700	VN	33	Bắc Tiên Hưng	Bac Tien Hung	Xã Bắc Tiên Hưng	Bac Tien Hung Commune	bac_tien_hung	Xã	06854	xa bac tien hung bac tien hung bac tien hung hung yen 06854	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448062
12736	VN	33	Đông Tiên Hưng	Dong Tien Hung	Xã Đông Tiên Hưng	Dong Tien Hung Commune	dong_tien_hung	Xã	06853	xa dong tien hung dong tien hung dong tien hung hung yen 06853	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448199
12745	VN	33	Bắc Đông Quan	Bac Dong Quan	Xã Bắc Đông Quan	Bac Dong Quan Commune	bac_dong_quan	Xã	06856	xa bac dong quan bac dong quan bac dong quan hung yen 06856	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448342
12754	VN	33	Tiên Hưng	Tien Hung	Xã Tiên Hưng	Tien Hung Commune	tien_hung	Xã	06852	xa tien hung tien hung tien hung hung yen 06852	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448445
12763	VN	33	Nam Tiên Hưng	Nam Tien Hung	Xã Nam Tiên Hưng	Nam Tien Hung Commune	nam_tien_hung	Xã	06855	xa nam tien hung nam tien hung nam tien hung hung yen 06855	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448542
12775	VN	33	Nam Đông Hưng	Nam Dong Hung	Xã Nam Đông Hưng	Nam Dong Hung Commune	nam_dong_hung	Xã	06851	xa nam dong hung nam dong hung nam dong hung hung yen 06851	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448643
12793	VN	33	Đông Quan	Dong Quan	Xã Đông Quan	Dong Quan Commune	dong_quan	Xã	06843	xa dong quan dong quan dong quan hung yen 06843	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448742
12817	VN	33	Trà Lý	Tra Ly	Phường Trà Lý	Tra Ly Ward	tra_ly	Phường	06126	phuong tra ly tra ly tra ly hung yen 06126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.448837
12826	VN	33	Thái Thuỵ	Thai Thuy	Xã Thái Thuỵ	Thai Thuy Commune	thai_thuy	Xã	06454	xa thai thuy thai thuy thai thuy hung yen 06454	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.449
12850	VN	33	Tây Thuỵ Anh	Tay Thuy Anh	Xã Tây Thuỵ Anh	Tay Thuy Anh Commune	tay_thuy_anh	Xã	06458	xa tay thuy anh tay thuy anh tay thuy anh hung yen 06458	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.449152
12859	VN	33	Bắc Thuỵ Anh	Bac Thuy Anh	Xã Bắc Thuỵ Anh	Bac Thuy Anh Commune	bac_thuy_anh	Xã	06457	xa bac thuy anh bac thuy anh bac thuy anh hung yen 06457	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.449485
12862	VN	33	Đông Thuỵ Anh	Dong Thuy Anh	Xã Đông Thuỵ Anh	Dong Thuy Anh Commune	dong_thuy_anh	Xã	06456	xa dong thuy anh dong thuy anh dong thuy anh hung yen 06456	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.449695
12865	VN	33	Thuỵ Anh	Thuy Anh	Xã Thuỵ Anh	Thuy Anh Commune	thuy_anh	Xã	06455	xa thuy anh thuy anh thuy anh hung yen 06455	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.449839
12904	VN	33	Nam Thuỵ Anh	Nam Thuy Anh	Xã Nam Thuỵ Anh	Nam Thuy Anh Commune	nam_thuy_anh	Xã	06459	xa nam thuy anh nam thuy anh nam thuy anh hung yen 06459	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450039
12916	VN	33	Bắc Thái Ninh	Bac Thai Ninh	Xã Bắc Thái Ninh	Bac Thai Ninh Commune	bac_thai_ninh	Xã	06462	xa bac thai ninh bac thai ninh bac thai ninh hung yen 06462	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450187
12919	VN	33	Tây Thái Ninh	Tay Thai Ninh	Xã Tây Thái Ninh	Tay Thai Ninh Commune	tay_thai_ninh	Xã	06463	xa tay thai ninh tay thai ninh tay thai ninh hung yen 06463	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450312
12922	VN	33	Thái Ninh	Thai Ninh	Xã Thái Ninh	Thai Ninh Commune	thai_ninh	Xã	06460	xa thai ninh thai ninh thai ninh hung yen 06460	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450403
12943	VN	33	Đông Thái Ninh	Dong Thai Ninh	Xã Đông Thái Ninh	Dong Thai Ninh Commune	dong_thai_ninh	Xã	06461	xa dong thai ninh dong thai ninh dong thai ninh hung yen 06461	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450502
12961	VN	33	Nam Thái Ninh	Nam Thai Ninh	Xã Nam Thái Ninh	Nam Thai Ninh Commune	nam_thai_ninh	Xã	06464	xa nam thai ninh nam thai ninh nam thai ninh hung yen 06464	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450615
12970	VN	33	Tiền Hải	Tien Hai	Xã Tiền Hải	Tien Hai Commune	tien_hai	Xã	06306	xa tien hai tien hai tien hai hung yen 06306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450719
12988	VN	33	Đông Tiền Hải	Dong Tien Hai	Xã Đông Tiền Hải	Dong Tien Hai Commune	dong_tien_hai	Xã	06341	xa dong tien hai dong tien hai dong tien hai hung yen 06341	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450823
13003	VN	33	Đồng Châu	Dong Chau	Xã Đồng Châu	Dong Chau Commune	dong_chau	Xã	06344	xa dong chau dong chau dong chau hung yen 06344	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.450927
13021	VN	33	Ái Quốc	Ai Quoc	Xã Ái Quốc	Ai Quoc Commune	ai_quoc	Xã	06325	xa ai quoc ai quoc ai quoc hung yen 06325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451023
13039	VN	33	Tây Tiền Hải	Tay Tien Hai	Xã Tây Tiền Hải	Tay Tien Hai Commune	tay_tien_hai	Xã	06342	xa tay tien hai tay tien hai tay tien hai hung yen 06342	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451111
13057	VN	33	Nam Cường	Nam Cuong	Xã Nam Cường	Nam Cuong Commune	nam_cuong	Xã	06338	xa nam cuong nam cuong nam cuong hung yen 06338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451201
13063	VN	33	Nam Tiền Hải	Nam Tien Hai	Xã Nam Tiền Hải	Nam Tien Hai Commune	nam_tien_hai	Xã	06343	xa nam tien hai nam tien hai nam tien hai hung yen 06343	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451295
13066	VN	33	Hưng Phú	Hung Phu	Xã Hưng Phú	Hung Phu Commune	hung_phu	Xã	06345	xa hung phu hung phu hung phu hung yen 06345	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451388
13075	VN	33	Kiến Xương	Kien Xuong	Xã Kiến Xương	Kien Xuong Commune	kien_xuong	Xã	06206	xa kien xuong kien xuong kien xuong hung yen 06206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451481
13093	VN	33	Trà Giang	Tra Giang	Xã Trà Giang	Tra Giang Commune	tra_giang	Xã	06216	xa tra giang tra giang tra giang hung yen 06216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451571
13096	VN	33	Bình Nguyên	Binh Nguyen	Xã Bình Nguyên	Binh Nguyen Commune	binh_nguyen	Xã	06222	xa binh nguyen binh nguyen binh nguyen hung yen 06222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451664
13120	VN	33	Lê Lợi	Le Loi	Xã Lê Lợi	Le Loi Commune	le_loi	Xã	06213	xa le loi le loi le loi hung yen 06213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451764
13132	VN	33	Quang Lịch	Quang Lich	Xã Quang Lịch	Quang Lich Commune	quang_lich	Xã	06224	xa quang lich quang lich quang lich hung yen 06224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.45186
13141	VN	33	Vũ Quý	Vu Quy	Xã Vũ Quý	Vu Quy Commune	vu_quy	Xã	06227	xa vu quy vu quy vu quy hung yen 06227	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.451954
13159	VN	33	Hồng Vũ	Hong Vu	Xã Hồng Vũ	Hong Vu Commune	hong_vu	Xã	06229	xa hong vu hong vu hong vu hung yen 06229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452094
13183	VN	33	Bình Thanh	Binh Thanh	Xã Bình Thanh	Binh Thanh Commune	binh_thanh	Xã	06235	xa binh thanh binh thanh binh thanh hung yen 06235	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452249
13186	VN	33	Bình Định	Binh Dinh	Xã Bình Định	Binh Dinh Commune	binh_dinh	Xã	06237	xa binh dinh binh dinh binh dinh hung yen 06237	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452362
13192	VN	33	Vũ Thư	Vu Thu	Xã Vũ Thư	Vu Thu Commune	vu_thu	Xã	06906	xa vu thu vu thu vu thu hung yen 06906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452458
13219	VN	33	Vạn Xuân	Van Xuan	Xã Vạn Xuân	Van Xuan Commune	van_xuan	Xã	06940	xa van xuan van xuan van xuan hung yen 06940	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452548
13222	VN	33	Thư Trì	Thu Tri	Xã Thư Trì	Thu Tri Commune	thu_tri	Xã	06936	xa thu tri thu tri thu tri hung yen 06936	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452703
13225	VN	33	Thái Bình	Thai Binh	Phường Thái Bình	Thai Binh Ward	thai_binh	Phường	06125	phuong thai binh thai binh thai binh hung yen 06125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452823
13246	VN	33	Tân Thuận	Tan Thuan	Xã Tân Thuận	Tan Thuan Commune	tan_thuan	Xã	06937	xa tan thuan tan thuan tan thuan hung yen 06937	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.452918
13264	VN	33	Thư Vũ	Thu Vu	Xã Thư Vũ	Thu Vu Commune	thu_vu	Xã	06938	xa thu vu thu vu thu vu hung yen 06938	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453022
13279	VN	33	Vũ Tiên	Vu Tien	Xã Vũ Tiên	Vu Tien Commune	vu_tien	Xã	06939	xa vu tien vu tien vu tien hung yen 06939	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453115
13285	VN	37	Phủ Lý	Phu Ly	Phường Phủ Lý	Phu Ly Ward	phu_ly	Phường	18128	phuong phu ly phu ly phu ly ninh binh 18128	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453213
13291	VN	37	Phù Vân	Phu Van	Phường Phù Vân	Phu Van Ward	phu_van	Phường	18113	phuong phu van phu van phu van ninh binh 18113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453298
13318	VN	37	Châu Sơn	Chau Son	Phường Châu Sơn	Chau Son Ward	chau_son	Phường	18115	phuong chau son chau son chau son ninh binh 18115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.45338
13324	VN	37	Duy Tiên	Duy Tien	Phường Duy Tiên	Duy Tien Ward	duy_tien	Phường	18224	phuong duy tien duy tien duy tien ninh binh 18224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453488
13330	VN	37	Duy Tân	Duy Tan	Phường Duy Tân	Duy Tan Ward	duy_tan	Phường	18225	phuong duy tan duy tan duy tan ninh binh 18225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453582
13336	VN	37	Duy Hà	Duy Ha	Phường Duy Hà	Duy Ha Ward	duy_ha	Phường	18226	phuong duy ha duy ha duy ha ninh binh 18226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453677
13348	VN	37	Đồng Văn	Dong Van	Phường Đồng Văn	Dong Van Ward	dong_van	Phường	18216	phuong dong van dong van dong van ninh binh 18216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453809
13363	VN	37	Tiên Sơn	Tien Son	Phường Tiên Sơn	Tien Son Ward	tien_son	Phường	18219	phuong tien son tien son tien son ninh binh 18219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.453929
13366	VN	37	Hà Nam	Ha Nam	Phường Hà Nam	Ha Nam Ward	ha_nam	Phường	18127	phuong ha nam ha nam ha nam ninh binh 18127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454025
13384	VN	37	Kim Bảng	Kim Bang	Phường Kim Bảng	Kim Bang Ward	kim_bang	Phường	18327	phuong kim bang kim bang kim bang ninh binh 18327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454127
13393	VN	37	Lê Hồ	Le Ho	Phường Lê Hồ	Le Ho Ward	le_ho	Phường	18313	phuong le ho le ho le ho ninh binh 18313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454222
13396	VN	37	Nguyễn Úy	Nguyen Uy	Phường Nguyễn Úy	Nguyen Uy Ward	nguyen_uy	Phường	18314	phuong nguyen uy nguyen uy nguyen uy ninh binh 18314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454343
13402	VN	37	Kim Thanh	Kim Thanh	Phường Kim Thanh	Kim Thanh Ward	kim_thanh	Phường	18326	phuong kim thanh kim thanh kim thanh ninh binh 18326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454473
13420	VN	37	Tam Chúc	Tam Chuc	Phường Tam Chúc	Tam Chuc Ward	tam_chuc	Phường	18324	phuong tam chuc tam chuc tam chuc ninh binh 18324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454589
13435	VN	37	Lý Thường Kiệt	Ly Thuong Kiet	Phường Lý Thường Kiệt	Ly Thuong Kiet Ward	ly_thuong_kiet	Phường	18325	phuong ly thuong kiet ly thuong kiet ly thuong kiet ninh binh 18325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454694
13444	VN	37	Liêm Tuyền	Liem Tuyen	Phường Liêm Tuyền	Liem Tuyen Ward	liem_tuyen	Phường	18129	phuong liem tuyen liem tuyen liem tuyen ninh binh 18129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454782
13456	VN	37	Liêm Hà	Liem Ha	Xã Liêm Hà	Liem Ha Commune	liem_ha	Xã	18423	xa liem ha liem ha liem ha ninh binh 18423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454867
13474	VN	37	Tân Thanh	Tan Thanh	Xã Tân Thanh	Tan Thanh Commune	tan_thanh	Xã	18421	xa tan thanh tan thanh tan thanh ninh binh 18421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.454963
13483	VN	37	Thanh Bình	Thanh Binh	Xã Thanh Bình	Thanh Binh Commune	thanh_binh	Xã	18424	xa thanh binh thanh binh thanh binh ninh binh 18424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455065
13489	VN	37	Thanh Lâm	Thanh Lam	Xã Thanh Lâm	Thanh Lam Commune	thanh_lam	Xã	18425	xa thanh lam thanh lam thanh lam ninh binh 18425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455159
13495	VN	37	Thanh Liêm	Thanh Liem	Xã Thanh Liêm	Thanh Liem Commune	thanh_liem	Xã	18426	xa thanh liem thanh liem thanh liem ninh binh 18426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455249
13501	VN	37	Bình Mỹ	Binh My	Xã Bình Mỹ	Binh My Commune	binh_my	Xã	18506	xa binh my binh my binh my ninh binh 18506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455342
13504	VN	37	Bình Lục	Binh Luc	Xã Bình Lục	Binh Luc Commune	binh_luc	Xã	18525	xa binh luc binh luc binh luc ninh binh 18525	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455451
13531	VN	37	Bình Giang	Binh Giang	Xã Bình Giang	Binh Giang Commune	binh_giang	Xã	18526	xa binh giang binh giang binh giang ninh binh 18526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455542
13540	VN	37	Bình An	Binh An	Xã Bình An	Binh An Commune	binh_an	Xã	18508	xa binh an binh an binh an ninh binh 18508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.45563
13558	VN	37	Bình Sơn	Binh Son	Xã Bình Sơn	Binh Son Commune	binh_son	Xã	18527	xa binh son binh son binh son ninh binh 18527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455715
13573	VN	37	Lý Nhân	Ly Nhan	Xã Lý Nhân	Ly Nhan Commune	ly_nhan	Xã	18629	xa ly nhan ly nhan ly nhan ninh binh 18629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455799
13579	VN	37	Bắc Lý	Bac Ly	Xã Bắc Lý	Bac Ly Commune	bac_ly	Xã	18609	xa bac ly bac ly bac ly ninh binh 18609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455886
13591	VN	37	Nam Xang	Nam Xang	Xã Nam Xang	Nam Xang Commune	nam_xang	Xã	18630	xa nam xang nam xang nam xang ninh binh 18630	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.455996
13594	VN	37	Trần Thương	Tran Thuong	Xã Trần Thương	Tran Thuong Commune	tran_thuong	Xã	18631	xa tran thuong tran thuong tran thuong ninh binh 18631	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456115
13597	VN	37	Vĩnh Trụ	Vinh Tru	Xã Vĩnh Trụ	Vinh Tru Commune	vinh_tru	Xã	18606	xa vinh tru vinh tru vinh tru ninh binh 18606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456244
13609	VN	37	Nhân Hà	Nhan Ha	Xã Nhân Hà	Nhan Ha Commune	nhan_ha	Xã	18632	xa nhan ha nhan ha nhan ha ninh binh 18632	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456361
13627	VN	37	Nam Lý	Nam Ly	Xã Nam Lý	Nam Ly Commune	nam_ly	Xã	18633	xa nam ly nam ly nam ly ninh binh 18633	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456479
13669	VN	37	Nam Định	Nam Dinh	Phường Nam Định	Nam Dinh Ward	nam_dinh	Phường	07131	phuong nam dinh nam dinh nam dinh ninh binh 07131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456654
13684	VN	37	Thiên Trường	Thien Truong	Phường Thiên Trường	Thien Truong Ward	thien_truong	Phường	07139	phuong thien truong thien truong thien truong ninh binh 07139	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456811
13693	VN	37	Đông A	Dong A	Phường Đông A	Dong A Ward	dong_a	Phường	07133	phuong dong a dong a dong a ninh binh 07133	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.456961
13699	VN	37	Thành Nam	Thanh Nam	Phường Thành Nam	Thanh Nam Ward	thanh_nam	Phường	07135	phuong thanh nam thanh nam thanh nam ninh binh 07135	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457116
13708	VN	37	Mỹ Lộc	My Loc	Phường Mỹ Lộc	My Loc Ward	my_loc	Phường	07137	phuong my loc my loc my loc ninh binh 07137	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457244
13741	VN	37	Vụ Bản	Vu Ban	Xã Vụ Bản	Vu Ban Commune	vu_ban	Xã	07274	xa vu ban vu ban vu ban ninh binh 07274	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457363
13750	VN	37	Minh Tân	Minh Tan	Xã Minh Tân	Minh Tan Commune	minh_tan	Xã	07272	xa minh tan minh tan minh tan ninh binh 07272	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457464
13753	VN	37	Hiển Khánh	Hien Khanh	Xã Hiển Khánh	Hien Khanh Commune	hien_khanh	Xã	07268	xa hien khanh hien khanh hien khanh ninh binh 07268	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457594
13777	VN	37	Trường Thi	Truong Thi	Phường Trường Thi	Truong Thi Ward	truong_thi	Phường	07119	phuong truong thi truong thi truong thi ninh binh 07119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457709
13786	VN	37	Liên Minh	Lien Minh	Xã Liên Minh	Lien Minh Commune	lien_minh	Xã	07258	xa lien minh lien minh lien minh ninh binh 07258	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457824
13795	VN	37	Ý Yên	Y Yen	Xã Ý Yên	Y Yen Commune	y_yen	Xã	07338	xa y yen y yen y yen ninh binh 07338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.457941
13807	VN	37	Tân Minh	Tan Minh	Xã Tân Minh	Tan Minh Commune	tan_minh	Xã	07309	xa tan minh tan minh tan minh ninh binh 07309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458077
13822	VN	37	Phong Doanh	Phong Doanh	Xã Phong Doanh	Phong Doanh Commune	phong_doanh	Xã	07341	xa phong doanh phong doanh phong doanh ninh binh 07341	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458219
13834	VN	37	Vũ Dương	Vu Duong	Xã Vũ Dương	Vu Duong Commune	vu_duong	Xã	07340	xa vu duong vu duong vu duong ninh binh 07340	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458318
13864	VN	37	Vạn Thắng	Van Thang	Xã Vạn Thắng	Van Thang Commune	van_thang	Xã	07339	xa van thang van thang van thang ninh binh 07339	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458411
13870	VN	37	Yên Cường	Yen Cuong	Xã Yên Cường	Yen Cuong Commune	yen_cuong	Xã	07331	xa yen cuong yen cuong yen cuong ninh binh 07331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458504
13879	VN	37	Yên Đồng	Yen Dong	Xã Yên Đồng	Yen Dong Commune	yen_dong	Xã	07328	xa yen dong yen dong yen dong ninh binh 07328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458728
13891	VN	37	Nghĩa Hưng	Nghia Hung	Xã Nghĩa Hưng	Nghia Hung Commune	nghia_hung	Xã	07431	xa nghia hung nghia hung nghia hung ninh binh 07431	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.458859
13894	VN	37	Rạng Đông	Rang Dong	Xã Rạng Đông	Rang Dong Commune	rang_dong	Xã	07421	xa rang dong rang dong rang dong ninh binh 07421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459051
13900	VN	37	Đồng Thịnh	Dong Thinh	Xã Đồng Thịnh	Dong Thinh Commune	dong_thinh	Xã	07408	xa dong thinh dong thinh dong thinh ninh binh 07408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459193
13918	VN	37	Nghĩa Sơn	Nghia Son	Xã Nghĩa Sơn	Nghia Son Commune	nghia_son	Xã	07414	xa nghia son nghia son nghia son ninh binh 07414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459308
13927	VN	37	Hồng Phong	Hong Phong	Xã Hồng Phong	Hong Phong Commune	hong_phong	Xã	07432	xa hong phong hong phong hong phong ninh binh 07432	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459402
13939	VN	37	Quỹ Nhất	Quy Nhat	Xã Quỹ Nhất	Quy Nhat Commune	quy_nhat	Xã	07417	xa quy nhat quy nhat quy nhat ninh binh 07417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.45949
13957	VN	37	Nghĩa Lâm	Nghia Lam	Xã Nghĩa Lâm	Nghia Lam Commune	nghia_lam	Xã	07423	xa nghia lam nghia lam nghia lam ninh binh 07423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459577
13966	VN	37	Nam Trực	Nam Truc	Xã Nam Trực	Nam Truc Commune	nam_truc	Xã	07526	xa nam truc nam truc nam truc ninh binh 07526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.45966
13972	VN	37	Vị Khê	Vi Khe	Phường Vị Khê	Vi Khe Ward	vi_khe	Phường	07134	phuong vi khe vi khe vi khe ninh binh 07134	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459744
13984	VN	37	Hồng Quang	Hong Quang	Phường Hồng Quang	Hong Quang Ward	hong_quang	Phường	07515	phuong hong quang hong quang hong quang ninh binh 07515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.459867
13987	VN	37	Nam Hồng	Nam Hong	Xã Nam Hồng	Nam Hong Commune	nam_hong	Xã	07509	xa nam hong nam hong nam hong ninh binh 07509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460035
14005	VN	37	Nam Ninh	Nam Ninh	Xã Nam Ninh	Nam Ninh Commune	nam_ninh	Xã	07529	xa nam ninh nam ninh nam ninh ninh binh 07529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46017
14011	VN	37	Nam Minh	Nam Minh	Xã Nam Minh	Nam Minh Commune	nam_minh	Xã	07527	xa nam minh nam minh nam minh ninh binh 07527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460287
14014	VN	37	Nam Đồng	Nam Dong	Xã Nam Đồng	Nam Dong Commune	nam_dong	Xã	07528	xa nam dong nam dong nam dong ninh binh 07528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460398
14026	VN	37	Cổ Lễ	Co Le	Xã Cổ Lễ	Co Le Commune	co_le	Xã	07606	xa co le co le co le ninh binh 07606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460506
14038	VN	37	Ninh Giang	Ninh Giang	Xã Ninh Giang	Ninh Giang Commune	ninh_giang	Xã	07627	xa ninh giang ninh giang ninh giang ninh binh 07627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460644
14053	VN	37	Trực Ninh	Truc Ninh	Xã Trực Ninh	Truc Ninh Commune	truc_ninh	Xã	07628	xa truc ninh truc ninh truc ninh ninh binh 07628	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460762
14056	VN	37	Cát Thành	Cat Thanh	Xã Cát Thành	Cat Thanh Commune	cat_thanh	Xã	07622	xa cat thanh cat thanh cat thanh ninh binh 07622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460865
14062	VN	37	Quang Hưng	Quang Hung	Xã Quang Hưng	Quang Hung Commune	quang_hung	Xã	07629	xa quang hung quang hung quang hung ninh binh 07629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.460963
14071	VN	37	Minh Thái	Minh Thai	Xã Minh Thái	Minh Thai Commune	minh_thai	Xã	07630	xa minh thai minh thai minh thai ninh binh 07630	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46107
14077	VN	37	Ninh Cường	Ninh Cuong	Xã Ninh Cường	Ninh Cuong Commune	ninh_cuong	Xã	07617	xa ninh cuong ninh cuong ninh cuong ninh binh 07617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46117
14089	VN	37	Xuân Trường	Xuan Truong	Xã Xuân Trường	Xuan Truong Commune	xuan_truong	Xã	07706	xa xuan truong xuan truong xuan truong ninh binh 07706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.461278
14095	VN	37	Xuân Hồng	Xuan Hong	Xã Xuân Hồng	Xuan Hong Commune	xuan_hong	Xã	07721	xa xuan hong xuan hong xuan hong ninh binh 07721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46137
14104	VN	37	Xuân Giang	Xuan Giang	Xã Xuân Giang	Xuan Giang Commune	xuan_giang	Xã	07716	xa xuan giang xuan giang xuan giang ninh binh 07716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.461466
14122	VN	37	Xuân Hưng	Xuan Hung	Xã Xuân Hưng	Xuan Hung Commune	xuan_hung	Xã	07726	xa xuan hung xuan hung xuan hung ninh binh 07726	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.461564
14161	VN	37	Giao Minh	Giao Minh	Xã Giao Minh	Giao Minh Commune	giao_minh	Xã	07828	xa giao minh giao minh giao minh ninh binh 07828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.461657
14167	VN	37	Giao Thuỷ	Giao Thuy	Xã Giao Thuỷ	Giao Thuy Commune	giao_thuy	Xã	07806	xa giao thuy giao thuy giao thuy ninh binh 07806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.461768
14179	VN	37	Giao Hưng	Giao Hung	Xã Giao Hưng	Giao Hung Commune	giao_hung	Xã	07831	xa giao hung giao hung giao hung ninh binh 07831	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46186
14182	VN	37	Giao Hoà	Giao Hoa	Xã Giao Hoà	Giao Hoa Commune	giao_hoa	Xã	07829	xa giao hoa giao hoa giao hoa ninh binh 07829	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46196
14194	VN	37	Giao Bình	Giao Binh	Xã Giao Bình	Giao Binh Commune	giao_binh	Xã	07832	xa giao binh giao binh giao binh ninh binh 07832	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462049
14203	VN	37	Giao Phúc	Giao Phuc	Xã Giao Phúc	Giao Phuc Commune	giao_phuc	Xã	07830	xa giao phuc giao phuc giao phuc ninh binh 07830	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462137
14212	VN	37	Giao Ninh	Giao Ninh	Xã Giao Ninh	Giao Ninh Commune	giao_ninh	Xã	07833	xa giao ninh giao ninh giao ninh ninh binh 07833	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462232
14215	VN	37	Hải Hậu	Hai Hau	Xã Hải Hậu	Hai Hau Commune	hai_hau	Xã	07941	xa hai hau hai hau hai hau ninh binh 07941	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462326
14218	VN	37	Hải Tiến	Hai Tien	Xã Hải Tiến	Hai Tien Commune	hai_tien	Xã	07942	xa hai tien hai tien hai tien ninh binh 07942	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46242
14221	VN	37	Hải Thịnh	Hai Thinh	Xã Hải Thịnh	Hai Thinh Commune	hai_thinh	Xã	07943	xa hai thinh hai thinh hai thinh ninh binh 07943	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462515
14236	VN	37	Hải Anh	Hai Anh	Xã Hải Anh	Hai Anh Commune	hai_anh	Xã	07915	xa hai anh hai anh hai anh ninh binh 07915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462602
14248	VN	37	Hải Hưng	Hai Hung	Xã Hải Hưng	Hai Hung Commune	hai_hung	Xã	07912	xa hai hung hai hung hai hung ninh binh 07912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46269
14281	VN	37	Hải An	Hai An	Xã Hải An	Hai An Commune	hai_an	Xã	07920	xa hai an hai an hai an ninh binh 07920	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462776
14287	VN	37	Hải Quang	Hai Quang	Xã Hải Quang	Hai Quang Commune	hai_quang	Xã	07937	xa hai quang hai quang hai quang ninh binh 07937	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462857
14308	VN	37	Hải Xuân	Hai Xuan	Xã Hải Xuân	Hai Xuan Commune	hai_xuan	Xã	07929	xa hai xuan hai xuan hai xuan ninh binh 07929	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.462944
14329	VN	37	Hoa Lư	Hoa Lu	Phường Hoa Lư	Hoa Lu Ward	hoa_lu	Phường	08120	phuong hoa lu hoa lu hoa lu ninh binh 08120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463029
14359	VN	37	Nam Hoa Lư	Nam Hoa Lu	Phường Nam Hoa Lư	Nam Hoa Lu Ward	nam_hoa_lu	Phường	08123	phuong nam hoa lu nam hoa lu nam hoa lu ninh binh 08123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463117
14362	VN	37	Tam Điệp	Tam Diep	Phường Tam Điệp	Tam Diep Ward	tam_diep	Phường	08515	phuong tam diep tam diep tam diep ninh binh 08515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463204
14365	VN	37	Trung Sơn	Trung Son	Phường Trung Sơn	Trung Son Ward	trung_son	Phường	08507	phuong trung son trung son trung son ninh binh 08507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463292
14371	VN	37	Yên Sơn	Yen Son	Phường Yên Sơn	Yen Son Ward	yen_son	Phường	08510	phuong yen son yen son yen son ninh binh 08510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463401
14389	VN	37	Gia Lâm	Gia Lam	Xã Gia Lâm	Gia Lam Commune	gia_lam	Xã	08412	xa gia lam gia lam gia lam ninh binh 08412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463489
14401	VN	37	Gia Tường	Gia Tuong	Xã Gia Tường	Gia Tuong Commune	gia_tuong	Xã	08410	xa gia tuong gia tuong gia tuong ninh binh 08410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463576
14404	VN	37	Cúc Phương	Cuc Phuong	Xã Cúc Phương	Cuc Phuong Commune	cuc_phuong	Xã	08429	xa cuc phuong cuc phuong cuc phuong ninh binh 08429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463664
14407	VN	37	Phú Sơn	Phu Son	Xã Phú Sơn	Phu Son Commune	phu_son	Xã	08416	xa phu son phu son phu son ninh binh 08416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463751
14428	VN	37	Nho Quan	Nho Quan	Xã Nho Quan	Nho Quan Commune	nho_quan	Xã	08406	xa nho quan nho quan nho quan ninh binh 08406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463832
14434	VN	37	Thanh Sơn	Thanh Son	Xã Thanh Sơn	Thanh Son Commune	thanh_son	Xã	08421	xa thanh son thanh son thanh son ninh binh 08421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463909
14452	VN	37	Quỳnh Lưu	Quynh Luu	Xã Quỳnh Lưu	Quynh Luu Commune	quynh_luu	Xã	08425	xa quynh luu quynh luu quynh luu ninh binh 08425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.463987
14458	VN	37	Phú Long	Phu Long	Xã Phú Long	Phu Long Commune	phu_long	Xã	08431	xa phu long phu long phu long ninh binh 08431	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.464063
14464	VN	37	Gia Viễn	Gia Vien	Xã Gia Viễn	Gia Vien Commune	gia_vien	Xã	08327	xa gia vien gia vien gia vien ninh binh 08327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46414
14482	VN	37	Gia Hưng	Gia Hung	Xã Gia Hưng	Gia Hung Commune	gia_hung	Xã	08312	xa gia hung gia hung gia hung ninh binh 08312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.464215
14488	VN	37	Gia Vân	Gia Van	Xã Gia Vân	Gia Van Commune	gia_van	Xã	08310	xa gia van gia van gia van ninh binh 08310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.464289
14494	VN	37	Gia Trấn	Gia Tran	Xã Gia Trấn	Gia Tran Commune	gia_tran	Xã	08308	xa gia tran gia tran gia tran ninh binh 08308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.464377
14500	VN	37	Đại Hoàng	Dai Hoang	Xã Đại Hoàng	Dai Hoang Commune	dai_hoang	Xã	08328	xa dai hoang dai hoang dai hoang ninh binh 08328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46448
14524	VN	37	Gia Phong	Gia Phong	Xã Gia Phong	Gia Phong Commune	gia_phong	Xã	08325	xa gia phong gia phong gia phong ninh binh 08325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.464569
14533	VN	37	Tây Hoa Lư	Tay Hoa Lu	Phường Tây Hoa Lư	Tay Hoa Lu Ward	tay_hoa_lu	Phường	08122	phuong tay hoa lu tay hoa lu tay hoa lu ninh binh 08122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46469
14560	VN	37	Yên Khánh	Yen Khanh	Xã Yên Khánh	Yen Khanh Commune	yen_khanh	Xã	08825	xa yen khanh yen khanh yen khanh ninh binh 08825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.465008
14563	VN	37	Khánh Thiện	Khanh Thien	Xã Khánh Thiện	Khanh Thien Commune	khanh_thien	Xã	08808	xa khanh thien khanh thien khanh thien ninh binh 08808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.465186
14566	VN	37	Đông Hoa Lư	Dong Hoa Lu	Phường Đông Hoa Lư	Dong Hoa Lu Ward	dong_hoa_lu	Phường	08121	phuong dong hoa lu dong hoa lu dong hoa lu ninh binh 08121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.465411
14608	VN	37	Khánh Trung	Khanh Trung	Xã Khánh Trung	Khanh Trung Commune	khanh_trung	Xã	08818	xa khanh trung khanh trung khanh trung ninh binh 08818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.465723
14611	VN	37	Khánh Nhạc	Khanh Nhac	Xã Khánh Nhạc	Khanh Nhac Commune	khanh_nhac	Xã	08821	xa khanh nhac khanh nhac khanh nhac ninh binh 08821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.465875
14614	VN	37	Khánh Hội	Khanh Hoi	Xã Khánh Hội	Khanh Hoi Commune	khanh_hoi	Xã	08819	xa khanh hoi khanh hoi khanh hoi ninh binh 08819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466011
14620	VN	37	Phát Diệm	Phat Diem	Xã Phát Diệm	Phat Diem Commune	phat_diem	Xã	08706	xa phat diem phat diem phat diem ninh binh 08706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466271
14623	VN	37	Bình Minh	Binh Minh	Xã Bình Minh	Binh Minh Commune	binh_minh	Xã	08732	xa binh minh binh minh binh minh ninh binh 08732	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466388
14638	VN	37	Kim Sơn	Kim Son	Xã Kim Sơn	Kim Son Commune	kim_son	Xã	08733	xa kim son kim son kim son ninh binh 08733	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466509
14647	VN	37	Quang Thiện	Quang Thien	Xã Quang Thiện	Quang Thien Commune	quang_thien	Xã	08708	xa quang thien quang thien quang thien ninh binh 08708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466637
14653	VN	37	Chất Bình	Chat Binh	Xã Chất Bình	Chat Binh Commune	chat_binh	Xã	08713	xa chat binh chat binh chat binh ninh binh 08713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466762
14674	VN	37	Lai Thành	Lai Thanh	Xã Lai Thành	Lai Thanh Commune	lai_thanh	Xã	08723	xa lai thanh lai thanh lai thanh ninh binh 08723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.466857
14677	VN	37	Định Hoá	Dinh Hoa	Xã Định Hoá	Dinh Hoa Commune	dinh_hoa	Xã	08724	xa dinh hoa dinh hoa dinh hoa ninh binh 08724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46695
14698	VN	37	Kim Đông	Kim Dong	Xã Kim Đông	Kim Dong Commune	kim_dong	Xã	08731	xa kim dong kim dong kim dong ninh binh 08731	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.467041
14701	VN	37	Yên Mô	Yen Mo	Xã Yên Mô	Yen Mo Commune	yen_mo	Xã	08623	xa yen mo yen mo yen mo ninh binh 08623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.467131
14725	VN	37	Yên Thắng	Yen Thang	Phường Yên Thắng	Yen Thang Ward	yen_thang	Phường	08124	phuong yen thang yen thang yen thang ninh binh 08124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.467221
14728	VN	37	Yên Từ	Yen Tu	Xã Yên Từ	Yen Tu Commune	yen_tu	Xã	08615	xa yen tu yen tu yen tu ninh binh 08615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.467309
14743	VN	37	Yên Mạc	Yen Mac	Xã Yên Mạc	Yen Mac Commune	yen_mac	Xã	08619	xa yen mac yen mac yen mac ninh binh 08619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.467832
14746	VN	37	Đồng Thái	Dong Thai	Xã Đồng Thái	Dong Thai Commune	dong_thai	Xã	08624	xa dong thai dong thai dong thai ninh binh 08624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.467928
14758	VN	38	Hàm Rồng	Ham Rong	Phường Hàm Rồng	Ham Rong Ward	ham_rong	Phường	40106	phuong ham rong ham rong ham rong thanh hoa 40106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468035
14797	VN	38	Hạc Thành	Hac Thanh	Phường Hạc Thành	Hac Thanh Ward	hac_thanh	Phường	40143	phuong hac thanh hac thanh hac thanh thanh hoa 40143	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468151
14812	VN	38	Bỉm Sơn	Bim Son	Phường Bỉm Sơn	Bim Son Ward	bim_son	Phường	40714	phuong bim son bim son bim son thanh hoa 40714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468243
14818	VN	38	Quang Trung	Quang Trung	Phường Quang Trung	Quang Trung Ward	quang_trung	Phường	40710	phuong quang trung quang trung quang trung thanh hoa 40710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468336
14845	VN	38	Mường Lát	Muong Lat	Xã Mường Lát	Muong Lat Commune	muong_lat	Xã	42106	xa muong lat muong lat muong lat thanh hoa 42106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468425
14848	VN	38	Tam Chung	Tam Chung	Xã Tam Chung	Tam Chung Commune	tam_chung	Xã	42109	xa tam chung tam chung tam chung thanh hoa 42109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468555
14854	VN	38	Mường Lý	Muong Ly	Xã Mường Lý	Muong Ly Commune	muong_ly	Xã	42108	xa muong ly muong ly muong ly thanh hoa 42108	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468688
14857	VN	38	Trung Lý	Trung Ly	Xã Trung Lý	Trung Ly Commune	trung_ly	Xã	42107	xa trung ly trung ly trung ly thanh hoa 42107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468831
14860	VN	38	Quang Chiểu	Quang Chieu	Xã Quang Chiểu	Quang Chieu Commune	quang_chieu	Xã	42113	xa quang chieu quang chieu quang chieu thanh hoa 42113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.468929
14863	VN	38	Pù Nhi	Pu Nhi	Xã Pù Nhi	Pu Nhi Commune	pu_nhi	Xã	42112	xa pu nhi pu nhi pu nhi thanh hoa 42112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469024
14864	VN	38	Nhi Sơn	Nhi Son	Xã Nhi Sơn	Nhi Son Commune	nhi_son	Xã	42111	xa nhi son nhi son nhi son thanh hoa 42111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46911
14866	VN	38	Mường Chanh	Muong Chanh	Xã Mường Chanh	Muong Chanh Commune	muong_chanh	Xã	42114	xa muong chanh muong chanh muong chanh thanh hoa 42114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46919
14869	VN	38	Hồi Xuân	Hoi Xuan	Xã Hồi Xuân	Hoi Xuan Commune	hoi_xuan	Xã	41906	xa hoi xuan hoi xuan hoi xuan thanh hoa 41906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469272
14872	VN	38	Trung Thành	Trung Thanh	Xã Trung Thành	Trung Thanh Commune	trung_thanh	Xã	41921	xa trung thanh trung thanh trung thanh thanh hoa 41921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469354
14875	VN	38	Trung Sơn	Trung Son	Xã Trung Sơn	Trung Son Commune	trung_son	Xã	41923	xa trung son trung son trung son thanh hoa 41923	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469434
14878	VN	38	Phú Lệ	Phu Le	Xã Phú Lệ	Phu Le Commune	phu_le	Xã	41918	xa phu le phu le phu le thanh hoa 41918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469549
14890	VN	38	Phú Xuân	Phu Xuan	Xã Phú Xuân	Phu Xuan Commune	phu_xuan	Xã	41917	xa phu xuan phu xuan phu xuan thanh hoa 41917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469629
14896	VN	38	Hiền Kiệt	Hien Kiet	Xã Hiền Kiệt	Hien Kiet Commune	hien_kiet	Xã	41913	xa hien kiet hien kiet hien kiet thanh hoa 41913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46971
14902	VN	38	Nam Xuân	Nam Xuan	Xã Nam Xuân	Nam Xuan Commune	nam_xuan	Xã	41910	xa nam xuan nam xuan nam xuan thanh hoa 41910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.46979
14908	VN	38	Thiên Phủ	Thien Phu	Xã Thiên Phủ	Thien Phu Commune	thien_phu	Xã	41912	xa thien phu thien phu thien phu thanh hoa 41912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469871
14923	VN	38	Bá Thước	Ba Thuoc	Xã Bá Thước	Ba Thuoc Commune	ba_thuoc	Xã	41429	xa ba thuoc ba thuoc ba thuoc thanh hoa 41429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.469965
14932	VN	38	Điền Quang	Dien Quang	Xã Điền Quang	Dien Quang Commune	dien_quang	Xã	41424	xa dien quang dien quang dien quang thanh hoa 41424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470045
14950	VN	38	Điền Lư	Dien Lu	Xã Điền Lư	Dien Lu Commune	dien_lu	Xã	41419	xa dien lu dien lu dien lu thanh hoa 41419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470125
14953	VN	38	Quý Lương	Quy Luong	Xã Quý Lương	Quy Luong Commune	quy_luong	Xã	41430	xa quy luong quy luong quy luong thanh hoa 41430	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470205
14956	VN	38	Pù Luông	Pu Luong	Xã Pù Luông	Pu Luong Commune	pu_luong	Xã	41431	xa pu luong pu luong pu luong thanh hoa 41431	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470284
14959	VN	38	Cổ Lũng	Co Lung	Xã Cổ Lũng	Co Lung Commune	co_lung	Xã	41412	xa co lung co lung co lung thanh hoa 41412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470363
14974	VN	38	Văn Nho	Van Nho	Xã Văn Nho	Van Nho Commune	van_nho	Xã	41428	xa van nho van nho van nho thanh hoa 41428	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470516
14980	VN	38	Thiết Ống	Thiet Ong	Xã Thiết Ống	Thiet Ong Commune	thiet_ong	Xã	41425	xa thiet ong thiet ong thiet ong thanh hoa 41425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470651
15001	VN	38	Trung Hạ	Trung Ha	Xã Trung Hạ	Trung Ha Commune	trung_ha	Xã	42009	xa trung ha trung ha trung ha thanh hoa 42009	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470759
15007	VN	38	Tam Thanh	Tam Thanh	Xã Tam Thanh	Tam Thanh Commune	tam_thanh	Xã	42014	xa tam thanh tam thanh tam thanh thanh hoa 42014	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470873
15010	VN	38	Sơn Thuỷ	Son Thuy	Xã Sơn Thuỷ	Son Thuy Commune	son_thuy	Xã	42018	xa son thuy son thuy son thuy thanh hoa 42018	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.470959
15013	VN	38	Na Mèo	Na Meo	Xã Na Mèo	Na Meo Commune	na_meo	Xã	42017	xa na meo na meo na meo thanh hoa 42017	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471057
15016	VN	38	Quan Sơn	Quan Son	Xã Quan Sơn	Quan Son Commune	quan_son	Xã	42019	xa quan son quan son quan son thanh hoa 42019	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471147
15019	VN	38	Tam Lư	Tam Lu	Xã Tam Lư	Tam Lu Commune	tam_lu	Xã	42012	xa tam lu tam lu tam lu thanh hoa 42012	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471231
15022	VN	38	Sơn Điện	Son Dien	Xã Sơn Điện	Son Dien Commune	son_dien	Xã	42015	xa son dien son dien son dien thanh hoa 42015	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471318
15025	VN	38	Mường Mìn	Muong Min	Xã Mường Mìn	Muong Min Commune	muong_min	Xã	42016	xa muong min muong min muong min thanh hoa 42016	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471422
15031	VN	38	Yên Khương	Yen Khuong	Xã Yên Khương	Yen Khuong Commune	yen_khuong	Xã	41812	xa yen khuong yen khuong yen khuong thanh hoa 41812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471537
15034	VN	38	Yên Thắng	Yen Thang	Xã Yên Thắng	Yen Thang Commune	yen_thang	Xã	41813	xa yen thang yen thang yen thang thanh hoa 41813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471634
15043	VN	38	Giao An	Giao An	Xã Giao An	Giao An Commune	giao_an	Xã	41815	xa giao an giao an giao an thanh hoa 41815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471721
15049	VN	38	Văn Phú	Van Phu	Xã Văn Phú	Van Phu Commune	van_phu	Xã	41818	xa van phu van phu van phu thanh hoa 41818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471811
15055	VN	38	Linh Sơn	Linh Son	Xã Linh Sơn	Linh Son Commune	linh_son	Xã	41817	xa linh son linh son linh son thanh hoa 41817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.471891
15058	VN	38	Đồng Lương	Dong Luong	Xã Đồng Lương	Dong Luong Commune	dong_luong	Xã	41807	xa dong luong dong luong dong luong thanh hoa 41807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472003
15061	VN	38	Ngọc Lặc	Ngoc Lac	Xã Ngọc Lặc	Ngoc Lac Commune	ngoc_lac	Xã	41706	xa ngoc lac ngoc lac ngoc lac thanh hoa 41706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472127
15085	VN	38	Thạch Lập	Thach Lap	Xã Thạch Lập	Thach Lap Commune	thach_lap	Xã	41716	xa thach lap thach lap thach lap thanh hoa 41716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472238
15091	VN	38	Ngọc Liên	Ngoc Lien	Xã Ngọc Liên	Ngoc Lien Commune	ngoc_lien	Xã	41712	xa ngoc lien ngoc lien ngoc lien thanh hoa 41712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472342
15106	VN	38	Nguyệt Ấn	Nguyet An	Xã Nguyệt Ấn	Nguyet An Commune	nguyet_an	Xã	41723	xa nguyet an nguyet an nguyet an thanh hoa 41723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472433
15112	VN	38	Kiên Thọ	Kien Tho	Xã Kiên Thọ	Kien Tho Commune	kien_tho	Xã	41727	xa kien tho kien tho kien tho thanh hoa 41727	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472586
15124	VN	38	Minh Sơn	Minh Son	Xã Minh Sơn	Minh Son Commune	minh_son	Xã	41720	xa minh son minh son minh son thanh hoa 41720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472743
15127	VN	38	Cẩm Thuỷ	Cam Thuy	Xã Cẩm Thuỷ	Cam Thuy Commune	cam_thuy	Xã	41326	xa cam thuy cam thuy cam thuy thanh hoa 41326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472863
15142	VN	38	Cẩm Thạch	Cam Thach	Xã Cẩm Thạch	Cam Thach Commune	cam_thach	Xã	41314	xa cam thach cam thach cam thach thanh hoa 41314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.472955
15148	VN	38	Cẩm Tú	Cam Tu	Xã Cẩm Tú	Cam Tu Commune	cam_tu	Xã	41309	xa cam tu cam tu cam tu thanh hoa 41309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473058
15163	VN	38	Cẩm Vân	Cam Van	Xã Cẩm Vân	Cam Van Commune	cam_van	Xã	41325	xa cam van cam van cam van thanh hoa 41325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473156
15178	VN	38	Cẩm Tân	Cam Tan	Xã Cẩm Tân	Cam Tan Commune	cam_tan	Xã	41323	xa cam tan cam tan cam tan thanh hoa 41323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473242
15187	VN	38	Kim Tân	Kim Tan	Xã Kim Tân	Kim Tan Commune	kim_tan	Xã	41206	xa kim tan kim tan kim tan thanh hoa 41206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473323
15190	VN	38	Vân Du	Van Du	Xã Vân Du	Van Du Commune	van_du	Xã	41207	xa van du van du van du thanh hoa 41207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473403
15199	VN	38	Thạch Quảng	Thach Quang	Xã Thạch Quảng	Thach Quang Commune	thach_quang	Xã	41218	xa thach quang thach quang thach quang thanh hoa 41218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473484
15211	VN	38	Thạch Bình	Thach Binh	Xã Thạch Bình	Thach Binh Commune	thach_binh	Xã	41221	xa thach binh thach binh thach binh thanh hoa 41221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473596
15229	VN	38	Thành Vinh	Thanh Vinh	Xã Thành Vinh	Thanh Vinh Commune	thanh_vinh	Xã	41213	xa thanh vinh thanh vinh thanh vinh thanh hoa 41213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.47369
15250	VN	38	Ngọc Trạo	Ngoc Trao	Xã Ngọc Trạo	Ngoc Trao Commune	ngoc_trao	Xã	41233	xa ngoc trao ngoc trao ngoc trao thanh hoa 41233	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.473822
15271	VN	38	Hà Trung	Ha Trung	Xã Hà Trung	Ha Trung Commune	ha_trung	Xã	40606	xa ha trung ha trung ha trung thanh hoa 40606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.474247
15274	VN	38	Hà Long	Ha Long	Xã Hà Long	Ha Long Commune	ha_long	Xã	40623	xa ha long ha long ha long thanh hoa 40623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.474471
15286	VN	38	Hoạt Giang	Hoat Giang	Xã Hoạt Giang	Hoat Giang Commune	hoat_giang	Xã	40610	xa hoat giang hoat giang hoat giang thanh hoa 40610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.474616
15298	VN	38	Lĩnh Toại	Linh Toai	Xã Lĩnh Toại	Linh Toai Commune	linh_toai	Xã	40618	xa linh toai linh toai linh toai thanh hoa 40618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.474729
15316	VN	38	Tống Sơn	Tong Son	Xã Tống Sơn	Tong Son Commune	tong_son	Xã	40631	xa tong son tong son tong son thanh hoa 40631	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.474935
15349	VN	38	Vĩnh Lộc	Vinh Loc	Xã Vĩnh Lộc	Vinh Loc Commune	vinh_loc	Xã	41106	xa vinh loc vinh loc vinh loc thanh hoa 41106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.475237
15361	VN	38	Tây Đô	Tay Do	Xã Tây Đô	Tay Do Commune	tay_do	Xã	41122	xa tay do tay do tay do thanh hoa 41122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.475424
15382	VN	38	Biện Thượng	Bien Thuong	Xã Biện Thượng	Bien Thuong Commune	bien_thuong	Xã	41123	xa bien thuong bien thuong bien thuong thanh hoa 41123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.475558
15409	VN	38	Yên Phú	Yen Phu	Xã Yên Phú	Yen Phu Commune	yen_phu	Xã	41027	xa yen phu yen phu yen phu thanh hoa 41027	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.475672
15412	VN	38	Quý Lộc	Quy Loc	Xã Quý Lộc	Quy Loc Commune	quy_loc	Xã	41032	xa quy loc quy loc quy loc thanh hoa 41032	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.47582
15421	VN	38	Yên Trường	Yen Truong	Xã Yên Trường	Yen Truong Commune	yen_truong	Xã	41025	xa yen truong yen truong yen truong thanh hoa 41025	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.47594
15442	VN	38	Yên Ninh	Yen Ninh	Xã Yên Ninh	Yen Ninh Commune	yen_ninh	Xã	41020	xa yen ninh yen ninh yen ninh thanh hoa 41020	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476054
15448	VN	38	Định Hoà	Dinh Hoa	Xã Định Hoà	Dinh Hoa Commune	dinh_hoa	Xã	41015	xa dinh hoa dinh hoa dinh hoa thanh hoa 41015	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476161
15457	VN	38	Định Tân	Dinh Tan	Xã Định Tân	Dinh Tan Commune	dinh_tan	Xã	41009	xa dinh tan dinh tan dinh tan thanh hoa 41009	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476249
15469	VN	38	Yên Định	Yen Dinh	Xã Yên Định	Yen Dinh Commune	yen_dinh	Xã	41035	xa yen dinh yen dinh yen dinh thanh hoa 41035	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476387
15499	VN	38	Thọ Xuân	Tho Xuan	Xã Thọ Xuân	Tho Xuan Commune	tho_xuan	Xã	41606	xa tho xuan tho xuan tho xuan thanh hoa 41606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476556
15505	VN	38	Thọ Long	Tho Long	Xã Thọ Long	Tho Long Commune	tho_long	Xã	41647	xa tho long tho long tho long thanh hoa 41647	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476673
15520	VN	38	Xuân Hoà	Xuan Hoa	Xã Xuân Hoà	Xuan Hoa Commune	xuan_hoa	Xã	41613	xa xuan hoa xuan hoa xuan hoa thanh hoa 41613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.47679
15544	VN	38	Lam Sơn	Lam Son	Xã Lam Sơn	Lam Son Commune	lam_son	Xã	41628	xa lam son lam son lam son thanh hoa 41628	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.476902
15553	VN	38	Sao Vàng	Sao Vang	Xã Sao Vàng	Sao Vang Commune	sao_vang	Xã	41629	xa sao vang sao vang sao vang thanh hoa 41629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477021
15568	VN	38	Thọ Lập	Tho Lap	Xã Thọ Lập	Tho Lap Commune	tho_lap	Xã	41621	xa tho lap tho lap tho lap thanh hoa 41621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477155
15574	VN	38	Xuân Tín	Xuan Tin	Xã Xuân Tín	Xuan Tin Commune	xuan_tin	Xã	41620	xa xuan tin xuan tin xuan tin thanh hoa 41620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477266
15592	VN	38	Xuân Lập	Xuan Lap	Xã Xuân Lập	Xuan Lap Commune	xuan_lap	Xã	41616	xa xuan lap xuan lap xuan lap thanh hoa 41616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477368
15607	VN	38	Bát Mọt	Bat Mot	Xã Bát Mọt	Bat Mot Commune	bat_mot	Xã	42212	xa bat mot bat mot bat mot thanh hoa 42212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477483
15610	VN	38	Yên Nhân	Yen Nhan	Xã Yên Nhân	Yen Nhan Commune	yen_nhan	Xã	42211	xa yen nhan yen nhan yen nhan thanh hoa 42211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477585
15622	VN	38	Vạn Xuân	Van Xuan	Xã Vạn Xuân	Van Xuan Commune	van_xuan	Xã	42213	xa van xuan van xuan van xuan thanh hoa 42213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477671
15628	VN	38	Lương Sơn	Luong Son	Xã Lương Sơn	Luong Son Commune	luong_son	Xã	42210	xa luong son luong son luong son thanh hoa 42210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477759
15634	VN	38	Luận Thành	Luan Thanh	Xã Luận Thành	Luan Thanh Commune	luan_thanh	Xã	42220	xa luan thanh luan thanh luan thanh thanh hoa 42220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477836
15643	VN	38	Thắng Lộc	Thang Loc	Xã Thắng Lộc	Thang Loc Commune	thang_loc	Xã	42223	xa thang loc thang loc thang loc thanh hoa 42223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.477916
15646	VN	38	Thường Xuân	Thuong Xuan	Xã Thường Xuân	Thuong Xuan Commune	thuong_xuan	Xã	42206	xa thuong xuan thuong xuan thuong xuan thanh hoa 42206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478004
15658	VN	38	Xuân Chinh	Xuan Chinh	Xã Xuân Chinh	Xuan Chinh Commune	xuan_chinh	Xã	42217	xa xuan chinh xuan chinh xuan chinh thanh hoa 42217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478094
15661	VN	38	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	42221	xa tan thanh tan thanh tan thanh thanh hoa 42221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478217
15664	VN	38	Triệu Sơn	Trieu Son	Xã Triệu Sơn	Trieu Son Commune	trieu_son	Xã	41506	xa trieu son trieu son trieu son thanh hoa 41506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478484
15667	VN	38	Thọ Bình	Tho Binh	Xã Thọ Bình	Tho Binh Commune	tho_binh	Xã	41524	xa tho binh tho binh tho binh thanh hoa 41524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478573
15682	VN	38	Hợp Tiến	Hop Tien	Xã Hợp Tiến	Hop Tien Commune	hop_tien	Xã	41526	xa hop tien hop tien hop tien thanh hoa 41526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478652
15715	VN	38	Tân Ninh	Tan Ninh	Xã Tân Ninh	Tan Ninh Commune	tan_ninh	Xã	41542	xa tan ninh tan ninh tan ninh thanh hoa 41542	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478734
15724	VN	38	Đồng Tiến	Dong Tien	Xã Đồng Tiến	Dong Tien Commune	dong_tien	Xã	41540	xa dong tien dong tien dong tien thanh hoa 41540	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478811
15754	VN	38	Thọ Ngọc	Tho Ngoc	Xã Thọ Ngọc	Tho Ngoc Commune	tho_ngoc	Xã	41519	xa tho ngoc tho ngoc tho ngoc thanh hoa 41519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478897
15763	VN	38	Thọ Phú	Tho Phu	Xã Thọ Phú	Tho Phu Commune	tho_phu	Xã	41513	xa tho phu tho phu tho phu thanh hoa 41513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.478978
15766	VN	38	An Nông	An Nong	Xã An Nông	An Nong Commune	an_nong	Xã	41532	xa an nong an nong an nong thanh hoa 41532	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479079
15772	VN	38	Thiệu Hoá	Thieu Hoa	Xã Thiệu Hoá	Thieu Hoa Commune	thieu_hoa	Xã	40934	xa thieu hoa thieu hoa thieu hoa thanh hoa 40934	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479162
15778	VN	38	Thiệu Tiến	Thieu Tien	Xã Thiệu Tiến	Thieu Tien Commune	thieu_tien	Xã	40921	xa thieu tien thieu tien thieu tien thanh hoa 40921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479239
15796	VN	38	Thiệu Quang	Thieu Quang	Xã Thiệu Quang	Thieu Quang Commune	thieu_quang	Xã	40911	xa thieu quang thieu quang thieu quang thanh hoa 40911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479352
15820	VN	38	Thiệu Toán	Thieu Toan	Xã Thiệu Toán	Thieu Toan Commune	thieu_toan	Xã	40922	xa thieu toan thieu toan thieu toan thanh hoa 40922	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479465
15835	VN	38	Thiệu Trung	Thieu Trung	Xã Thiệu Trung	Thieu Trung Commune	thieu_trung	Xã	40931	xa thieu trung thieu trung thieu trung thanh hoa 40931	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479556
15853	VN	38	Đông Tiến	Dong Tien	Phường Đông Tiến	Dong Tien Ward	dong_tien	Phường	40807	phuong dong tien dong tien dong tien thanh hoa 40807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479637
15865	VN	38	Hoằng Hoá	Hoang Hoa	Xã Hoằng Hoá	Hoang Hoa Commune	hoang_hoa	Xã	40349	xa hoang hoa hoang hoa hoang hoa thanh hoa 40349	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479712
15880	VN	38	Hoằng Giang	Hoang Giang	Xã Hoằng Giang	Hoang Giang Commune	hoang_giang	Xã	40332	xa hoang giang hoang giang hoang giang thanh hoa 40332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479786
15889	VN	38	Hoằng Phú	Hoang Phu	Xã Hoằng Phú	Hoang Phu Commune	hoang_phu	Xã	40331	xa hoang phu hoang phu hoang phu thanh hoa 40331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.479855
15910	VN	38	Hoằng Sơn	Hoang Son	Xã Hoằng Sơn	Hoang Son Commune	hoang_son	Xã	40323	xa hoang son hoang son hoang son thanh hoa 40323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.47993
15925	VN	38	Nguyệt Viên	Nguyet Vien	Phường Nguyệt Viên	Nguyet Vien Ward	nguyet_vien	Phường	40145	phuong nguyet vien nguyet vien nguyet vien thanh hoa 40145	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480003
15961	VN	38	Hoằng Lộc	Hoang Loc	Xã Hoằng Lộc	Hoang Loc Commune	hoang_loc	Xã	40340	xa hoang loc hoang loc hoang loc thanh hoa 40340	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48008
15976	VN	38	Hoằng Châu	Hoang Chau	Xã Hoằng Châu	Hoang Chau Commune	hoang_chau	Xã	40348	xa hoang chau hoang chau hoang chau thanh hoa 40348	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480154
15991	VN	38	Hoằng Tiến	Hoang Tien	Xã Hoằng Tiến	Hoang Tien Commune	hoang_tien	Xã	40312	xa hoang tien hoang tien hoang tien thanh hoa 40312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480228
16000	VN	38	Hoằng Thanh	Hoang Thanh	Xã Hoằng Thanh	Hoang Thanh Commune	hoang_thanh	Xã	40311	xa hoang thanh hoang thanh hoang thanh thanh hoa 40311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480314
16012	VN	38	Hậu Lộc	Hau Loc	Xã Hậu Lộc	Hau Loc Commune	hau_loc	Xã	40406	xa hau loc hau loc hau loc thanh hoa 40406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480406
16021	VN	38	Triệu Lộc	Trieu Loc	Xã Triệu Lộc	Trieu Loc Commune	trieu_loc	Xã	40426	xa trieu loc trieu loc trieu loc thanh hoa 40426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480484
16033	VN	38	Đông Thành	Dong Thanh	Xã Đông Thành	Dong Thanh Commune	dong_thanh	Xã	40433	xa dong thanh dong thanh dong thanh thanh hoa 40433	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480575
16072	VN	38	Hoa Lộc	Hoa Loc	Xã Hoa Lộc	Hoa Loc Commune	hoa_loc	Xã	40413	xa hoa loc hoa loc hoa loc thanh hoa 40413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48065
16078	VN	38	Vạn Lộc	Van Loc	Xã Vạn Lộc	Van Loc Commune	van_loc	Xã	40434	xa van loc van loc van loc thanh hoa 40434	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480722
16093	VN	38	Nga Sơn	Nga Son	Xã Nga Sơn	Nga Son Commune	nga_son	Xã	40506	xa nga son nga son nga son thanh hoa 40506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480804
16108	VN	38	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	40534	xa tan tien tan tien tan tien thanh hoa 40534	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.480889
16114	VN	38	Nga Thắng	Nga Thang	Xã Nga Thắng	Nga Thang Commune	nga_thang	Xã	40522	xa nga thang nga thang nga thang thanh hoa 40522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48098
16138	VN	38	Hồ Vương	Ho Vuong	Xã Hồ Vương	Ho Vuong Commune	ho_vuong	Xã	40533	xa ho vuong ho vuong ho vuong thanh hoa 40533	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481064
16144	VN	38	Nga An	Nga An	Xã Nga An	Nga An Commune	nga_an	Xã	40511	xa nga an nga an nga an thanh hoa 40511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481149
16171	VN	38	Ba Đình	Ba Dinh	Xã Ba Đình	Ba Dinh Commune	ba_dinh	Xã	40519	xa ba dinh ba dinh ba dinh thanh hoa 40519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481225
16174	VN	38	Như Xuân	Nhu Xuan	Xã Như Xuân	Nhu Xuan Commune	nhu_xuan	Xã	42524	xa nhu xuan nhu xuan nhu xuan thanh hoa 42524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481302
16177	VN	38	Xuân Bình	Xuan Binh	Xã Xuân Bình	Xuan Binh Commune	xuan_binh	Xã	42522	xa xuan binh xuan binh xuan binh thanh hoa 42522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481386
16186	VN	38	Hoá Quỳ	Hoa Quy	Xã Hoá Quỳ	Hoa Quy Commune	hoa_quy	Xã	42511	xa hoa quy hoa quy hoa quy thanh hoa 42511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481462
16213	VN	38	Thanh Phong	Thanh Phong	Xã Thanh Phong	Thanh Phong Commune	thanh_phong	Xã	42516	xa thanh phong thanh phong thanh phong thanh hoa 42516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481536
16222	VN	38	Thanh Quân	Thanh Quan	Xã Thanh Quân	Thanh Quan Commune	thanh_quan	Xã	42515	xa thanh quan thanh quan thanh quan thanh hoa 42515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48162
16225	VN	38	Thượng Ninh	Thuong Ninh	Xã Thượng Ninh	Thuong Ninh Commune	thuong_ninh	Xã	42509	xa thuong ninh thuong ninh thuong ninh thanh hoa 42509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481697
16228	VN	38	Như Thanh	Nhu Thanh	Xã Như Thanh	Nhu Thanh Commune	nhu_thanh	Xã	42423	xa nhu thanh nhu thanh nhu thanh thanh hoa 42423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481768
16234	VN	38	Xuân Du	Xuan Du	Xã Xuân Du	Xuan Du Commune	xuan_du	Xã	42410	xa xuan du xuan du xuan du thanh hoa 42410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481837
16249	VN	38	Mậu Lâm	Mau Lam	Xã Mậu Lâm	Mau Lam Commune	mau_lam	Xã	42408	xa mau lam mau lam mau lam thanh hoa 42408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.481964
16258	VN	38	Xuân Thái	Xuan Thai	Xã Xuân Thái	Xuan Thai Commune	xuan_thai	Xã	42416	xa xuan thai xuan thai xuan thai thanh hoa 42416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482064
16264	VN	38	Yên Thọ	Yen Tho	Xã Yên Thọ	Yen Tho Commune	yen_tho	Xã	42418	xa yen tho yen tho yen tho thanh hoa 42418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482143
16273	VN	38	Thanh Kỳ	Thanh Ky	Xã Thanh Kỳ	Thanh Ky Commune	thanh_ky	Xã	42422	xa thanh ky thanh ky thanh ky thanh hoa 42422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48223
16279	VN	38	Nông Cống	Nong Cong	Xã Nông Cống	Nong Cong Commune	nong_cong	Xã	42306	xa nong cong nong cong nong cong thanh hoa 42306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482316
16297	VN	38	Trung Chính	Trung Chinh	Xã Trung Chính	Trung Chinh Commune	trung_chinh	Xã	42324	xa trung chinh trung chinh trung chinh thanh hoa 42324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.4824
16309	VN	38	Thắng Lợi	Thang Loi	Xã Thắng Lợi	Thang Loi Commune	thang_loi	Xã	42338	xa thang loi thang loi thang loi thanh hoa 42338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482489
16342	VN	38	Thăng Bình	Thang Binh	Xã Thăng Bình	Thang Binh Commune	thang_binh	Xã	42328	xa thang binh thang binh thang binh thanh hoa 42328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482575
16348	VN	38	Trường Văn	Truong Van	Xã Trường Văn	Truong Van Commune	truong_van	Xã	42339	xa truong van truong van truong van thanh hoa 42339	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482678
16363	VN	38	Tượng Lĩnh	Tuong Linh	Xã Tượng Lĩnh	Tuong Linh Commune	tuong_linh	Xã	42332	xa tuong linh tuong linh tuong linh thanh hoa 42332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482759
16369	VN	38	Công Chính	Cong Chinh	Xã Công Chính	Cong Chinh Commune	cong_chinh	Xã	42335	xa cong chinh cong chinh cong chinh thanh hoa 42335	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48284
16378	VN	38	Đông Sơn	Dong Son	Phường Đông Sơn	Dong Son Ward	dong_son	Phường	40144	phuong dong son dong son dong son thanh hoa 40144	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.482921
16417	VN	38	Đông Quang	Dong Quang	Phường Đông Quang	Dong Quang Ward	dong_quang	Phường	40819	phuong dong quang dong quang dong quang thanh hoa 40819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483006
16438	VN	38	Lưu Vệ	Luu Ve	Xã Lưu Vệ	Luu Ve Commune	luu_ve	Xã	42636	xa luu ve luu ve luu ve thanh hoa 42636	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483106
16480	VN	38	Quảng Yên	Quang Yen	Xã Quảng Yên	Quang Yen Commune	quang_yen	Xã	42614	xa quang yen quang yen quang yen thanh hoa 42614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483189
16489	VN	38	Quảng Chính	Quang Chinh	Xã Quảng Chính	Quang Chinh Commune	quang_chinh	Xã	42633	xa quang chinh quang chinh quang chinh thanh hoa 42633	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483273
16498	VN	38	Quảng Ngọc	Quang Ngoc	Xã Quảng Ngọc	Quang Ngoc Commune	quang_ngoc	Xã	42623	xa quang ngoc quang ngoc quang ngoc thanh hoa 42623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483375
16516	VN	38	Nam Sầm Sơn	Nam Sam Son	Phường Nam Sầm Sơn	Nam Sam Son Ward	nam_sam_son	Phường	40218	phuong nam sam son nam sam son nam sam son thanh hoa 40218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483455
16522	VN	38	Quảng Phú	Quang Phu	Phường Quảng Phú	Quang Phu Ward	quang_phu	Phường	40140	phuong quang phu quang phu quang phu thanh hoa 40140	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483557
16531	VN	38	Sầm Sơn	Sam Son	Phường Sầm Sơn	Sam Son Ward	sam_son	Phường	40217	phuong sam son sam son sam son thanh hoa 40217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48365
16540	VN	38	Quảng Ninh	Quang Ninh	Xã Quảng Ninh	Quang Ninh Commune	quang_ninh	Xã	42617	xa quang ninh quang ninh quang ninh thanh hoa 42617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483764
16543	VN	38	Quảng Bình	Quang Binh	Xã Quảng Bình	Quang Binh Commune	quang_binh	Xã	42621	xa quang binh quang binh quang binh thanh hoa 42621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483859
16549	VN	38	Tiên Trang	Tien Trang	Xã Tiên Trang	Tien Trang Commune	tien_trang	Xã	42627	xa tien trang tien trang tien trang thanh hoa 42627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.483951
16561	VN	38	Tĩnh Gia	Tinh Gia	Phường Tĩnh Gia	Tinh Gia Ward	tinh_gia	Phường	42741	phuong tinh gia tinh gia tinh gia thanh hoa 42741	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484036
16576	VN	38	Ngọc Sơn	Ngoc Son	Phường Ngọc Sơn	Ngoc Son Ward	ngoc_son	Phường	42740	phuong ngoc son ngoc son ngoc son thanh hoa 42740	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48412
16591	VN	38	Các Sơn	Cac Son	Xã Các Sơn	Cac Son Commune	cac_son	Xã	42722	xa cac son cac son cac son thanh hoa 42722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484206
16594	VN	38	Tân Dân	Tan Dan	Phường Tân Dân	Tan Dan Ward	tan_dan	Phường	42712	phuong tan dan tan dan tan dan thanh hoa 42712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484295
16597	VN	38	Hải Lĩnh	Hai Linh	Phường Hải Lĩnh	Hai Linh Ward	hai_linh	Phường	42711	phuong hai linh hai linh hai linh thanh hoa 42711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484404
16609	VN	38	Đào Duy Từ	Dao Duy Tu	Phường Đào Duy Từ	Dao Duy Tu Ward	dao_duy_tu	Phường	42742	phuong dao duy tu dao duy tu dao duy tu thanh hoa 42742	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484486
16624	VN	38	Trúc Lâm	Truc Lam	Phường Trúc Lâm	Truc Lam Ward	truc_lam	Phường	42730	phuong truc lam truc lam truc lam thanh hoa 42730	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484574
16636	VN	38	Trường Lâm	Truong Lam	Xã Trường Lâm	Truong Lam Commune	truong_lam	Xã	42736	xa truong lam truong lam truong lam thanh hoa 42736	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484667
16645	VN	38	Hải Bình	Hai Binh	Phường Hải Bình	Hai Binh Ward	hai_binh	Phường	42727	phuong hai binh hai binh hai binh thanh hoa 42727	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484739
16654	VN	38	Nghi Sơn	Nghi Son	Phường Nghi Sơn	Nghi Son Ward	nghi_son	Phường	42739	phuong nghi son nghi son nghi son thanh hoa 42739	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484824
16681	VN	40	Thành Vinh	Thanh Vinh	Phường Thành Vinh	Thanh Vinh Ward	thanh_vinh	Phường	43132	phuong thanh vinh thanh vinh thanh vinh nghe an 43132	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484906
16690	VN	40	Trường Vinh	Truong Vinh	Phường Trường Vinh	Truong Vinh Ward	truong_vinh	Phường	43131	phuong truong vinh truong vinh truong vinh nghe an 43131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.484995
16702	VN	40	Vinh Phú	Vinh Phu	Phường Vinh Phú	Vinh Phu Ward	vinh_phu	Phường	43134	phuong vinh phu vinh phu vinh phu nghe an 43134	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485069
16708	VN	40	Vinh Lộc	Vinh Loc	Phường Vinh Lộc	Vinh Loc Ward	vinh_loc	Phường	43135	phuong vinh loc vinh loc vinh loc nghe an 43135	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485209
16732	VN	40	Cửa Lò	Cua Lo	Phường Cửa Lò	Cua Lo Ward	cua_lo	Phường	43136	phuong cua lo cua lo cua lo nghe an 43136	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485291
16738	VN	40	Quế Phong	Que Phong	Xã Quế Phong	Que Phong Commune	que_phong	Xã	44070	xa que phong que phong que phong nghe an 44070	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485376
16744	VN	40	Thông Thụ	Thong Thu	Xã Thông Thụ	Thong Thu Commune	thong_thu	Xã	44066	xa thong thu thong thu thong thu nghe an 44066	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485463
16750	VN	40	Tiền Phong	Tien Phong	Xã Tiền Phong	Tien Phong Commune	tien_phong	Xã	44064	xa tien phong tien phong tien phong nghe an 44064	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485547
16756	VN	40	Tri Lễ	Tri Le	Xã Tri Lễ	Tri Le Commune	tri_le	Xã	44069	xa tri le tri le tri le nghe an 44069	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485626
16774	VN	40	Mường Quàng	Muong Quang	Xã Mường Quàng	Muong Quang Commune	muong_quang	Xã	44071	xa muong quang muong quang muong quang nghe an 44071	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485704
16777	VN	40	Quỳ Châu	Quy Chau	Xã Quỳ Châu	Quy Chau Commune	quy_chau	Xã	44018	xa quy chau quy chau quy chau nghe an 44018	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485802
16792	VN	40	Châu Tiến	Chau Tien	Xã Châu Tiến	Chau Tien Commune	chau_tien	Xã	44013	xa chau tien chau tien chau tien nghe an 44013	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485883
16801	VN	40	Hùng Chân	Hung Chan	Xã Hùng Chân	Hung Chan Commune	hung_chan	Xã	44019	xa hung chan hung chan hung chan nghe an 44019	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.485974
16804	VN	40	Châu Bình	Chau Binh	Xã Châu Bình	Chau Binh Commune	chau_binh	Xã	44007	xa chau binh chau binh chau binh nghe an 44007	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486073
16813	VN	40	Mường Xén	Muong Xen	Xã Mường Xén	Muong Xen Commune	muong_xen	Xã	44406	xa muong xen muong xen muong xen nghe an 44406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486154
16816	VN	40	Mỹ Lý	My Ly	Xã Mỹ Lý	My Ly Commune	my_ly	Xã	44419	xa my ly my ly my ly nghe an 44419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486233
16819	VN	40	Bắc Lý	Bac Ly	Xã Bắc Lý	Bac Ly Commune	bac_ly	Xã	44418	xa bac ly bac ly bac ly nghe an 44418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486307
16822	VN	40	Keng Đu	Keng Du	Xã Keng Đu	Keng Du Commune	keng_du	Xã	44417	xa keng du keng du keng du nghe an 44417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486375
16828	VN	40	Huồi Tụ	Huoi Tu	Xã Huồi Tụ	Huoi Tu Commune	huoi_tu	Xã	44414	xa huoi tu huoi tu huoi tu nghe an 44414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486444
16831	VN	40	Mường Lống	Muong Long	Xã Mường Lống	Muong Long Commune	muong_long	Xã	44411	xa muong long muong long muong long nghe an 44411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486514
16834	VN	40	Na Loi	Na Loi	Xã Na Loi	Na Loi Commune	na_loi	Xã	44415	xa na loi na loi na loi nghe an 44415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486582
16837	VN	40	Nậm Cắn	Nam Can	Xã Nậm Cắn	Nam Can Commune	nam_can	Xã	44413	xa nam can nam can nam can nghe an 44413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486649
16849	VN	40	Hữu Kiệm	Huu Kiem	Xã Hữu Kiệm	Huu Kiem Commune	huu_kiem	Xã	44420	xa huu kiem huu kiem huu kiem nghe an 44420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486717
16855	VN	40	Chiêu Lưu	Chieu Luu	Xã Chiêu Lưu	Chieu Luu Commune	chieu_luu	Xã	44407	xa chieu luu chieu luu chieu luu nghe an 44407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48679
16858	VN	40	Mường Típ	Muong Tip	Xã Mường Típ	Muong Tip Commune	muong_tip	Xã	44423	xa muong tip muong tip muong tip nghe an 44423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486873
16870	VN	40	Na Ngoi	Na Ngoi	Xã Na Ngoi	Na Ngoi Commune	na_ngoi	Xã	44425	xa na ngoi na ngoi na ngoi nghe an 44425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.486963
16876	VN	40	Tương Dương	Tuong Duong	Xã Tương Dương	Tuong Duong Commune	tuong_duong	Xã	44374	xa tuong duong tuong duong tuong duong nghe an 44374	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487032
16882	VN	40	Nhôn Mai	Nhon Mai	Xã Nhôn Mai	Nhon Mai Commune	nhon_mai	Xã	44367	xa nhon mai nhon mai nhon mai nghe an 44367	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487107
16885	VN	40	Hữu Khuông	Huu Khuong	Xã Hữu Khuông	Huu Khuong Commune	huu_khuong	Xã	44365	xa huu khuong huu khuong huu khuong nghe an 44365	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487184
16903	VN	40	Nga My	Nga My	Xã Nga My	Nga My Commune	nga_my	Xã	44362	xa nga my nga my nga my nghe an 44362	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487254
16906	VN	40	Lượng Minh	Luong Minh	Xã Lượng Minh	Luong Minh Commune	luong_minh	Xã	44364	xa luong minh luong minh luong minh nghe an 44364	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487323
16909	VN	40	Yên Hoà	Yen Hoa	Xã Yên Hoà	Yen Hoa Commune	yen_hoa	Xã	44360	xa yen hoa yen hoa yen hoa nghe an 44360	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487399
16912	VN	40	Yên Na	Yen Na	Xã Yên Na	Yen Na Commune	yen_na	Xã	44359	xa yen na yen na yen na nghe an 44359	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487469
16933	VN	40	Tam Quang	Tam Quang	Xã Tam Quang	Tam Quang Commune	tam_quang	Xã	44370	xa tam quang tam quang tam quang nghe an 44370	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487539
16936	VN	40	Tam Thái	Tam Thai	Xã Tam Thái	Tam Thai Commune	tam_thai	Xã	44369	xa tam thai tam thai tam thai nghe an 44369	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487609
16939	VN	40	Thái Hoà	Thai Hoa	Phường Thái Hoà	Thai Hoa Ward	thai_hoa	Phường	44816	phuong thai hoa thai hoa thai hoa nghe an 44816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487678
16941	VN	40	Nghĩa Đàn	Nghia Dan	Xã Nghĩa Đàn	Nghia Dan Commune	nghia_dan	Xã	43706	xa nghia dan nghia dan nghia dan nghe an 43706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487749
16951	VN	40	Nghĩa Lâm	Nghia Lam	Xã Nghĩa Lâm	Nghia Lam Commune	nghia_lam	Xã	43713	xa nghia lam nghia lam nghia lam nghe an 43713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487818
16969	VN	40	Nghĩa Thọ	Nghia Tho	Xã Nghĩa Thọ	Nghia Tho Commune	nghia_tho	Xã	43708	xa nghia tho nghia tho nghia tho nghe an 43708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487904
16972	VN	40	Nghĩa Hưng	Nghia Hung	Xã Nghĩa Hưng	Nghia Hung Commune	nghia_hung	Xã	43721	xa nghia hung nghia hung nghia hung nghe an 43721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.487977
16975	VN	40	Nghĩa Mai	Nghia Mai	Xã Nghĩa Mai	Nghia Mai Commune	nghia_mai	Xã	43718	xa nghia mai nghia mai nghia mai nghe an 43718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488047
17011	VN	40	Tây Hiếu	Tay Hieu	Phường Tây Hiếu	Tay Hieu Ward	tay_hieu	Phường	44813	phuong tay hieu tay hieu tay hieu nghe an 44813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488204
17017	VN	40	Đông Hiếu	Dong Hieu	Xã Đông Hiếu	Dong Hieu Commune	dong_hieu	Xã	44815	xa dong hieu dong hieu dong hieu nghe an 44815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488361
17029	VN	40	Nghĩa Lộc	Nghia Loc	Xã Nghĩa Lộc	Nghia Loc Commune	nghia_loc	Xã	43730	xa nghia loc nghia loc nghia loc nghe an 43730	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488458
17032	VN	40	Nghĩa Khánh	Nghia Khanh	Xã Nghĩa Khánh	Nghia Khanh Commune	nghia_khanh	Xã	43728	xa nghia khanh nghia khanh nghia khanh nghe an 43728	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488535
17035	VN	40	Quỳ Hợp	Quy Hop	Xã Quỳ Hợp	Quy Hop Commune	quy_hop	Xã	43906	xa quy hop quy hop quy hop nghe an 43906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48863
17044	VN	40	Châu Hồng	Chau Hong	Xã Châu Hồng	Chau Hong Commune	chau_hong	Xã	43917	xa chau hong chau hong chau hong nghe an 43917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488709
17056	VN	40	Châu Lộc	Chau Loc	Xã Châu Lộc	Chau Loc Commune	chau_loc	Xã	43911	xa chau loc chau loc chau loc nghe an 43911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488793
17059	VN	40	Tam Hợp	Tam Hop	Xã Tam Hợp	Tam Hop Commune	tam_hop	Xã	43912	xa tam hop tam hop tam hop nghe an 43912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488883
17071	VN	40	Minh Hợp	Minh Hop	Xã Minh Hợp	Minh Hop Commune	minh_hop	Xã	43907	xa minh hop minh hop minh hop nghe an 43907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.488953
17077	VN	40	Mường Ham	Muong Ham	Xã Mường Ham	Muong Ham Commune	muong_ham	Xã	43927	xa muong ham muong ham muong ham nghe an 43927	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.48902
17089	VN	40	Mường Chọng	Muong Chong	Xã Mường Chọng	Muong Chong Commune	muong_chong	Xã	43928	xa muong chong muong chong muong chong nghe an 43928	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489086
17110	VN	40	Hoàng Mai	Hoang Mai	Phường Hoàng Mai	Hoang Mai Ward	hoang_mai	Phường	44916	phuong hoang mai hoang mai hoang mai nghe an 44916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489162
17125	VN	40	Quỳnh Mai	Quynh Mai	Phường Quỳnh Mai	Quynh Mai Ward	quynh_mai	Phường	44918	phuong quynh mai quynh mai quynh mai nghe an 44918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489239
17128	VN	40	Tân Mai	Tan Mai	Phường Tân Mai	Tan Mai Ward	tan_mai	Phường	44917	phuong tan mai tan mai tan mai nghe an 44917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489319
17143	VN	40	Quỳnh Văn	Quynh Van	Xã Quỳnh Văn	Quynh Van Commune	quynh_van	Xã	43531	xa quynh van quynh van quynh van nghe an 43531	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489408
17149	VN	40	Quỳnh Tam	Quynh Tam	Xã Quỳnh Tam	Quynh Tam Commune	quynh_tam	Xã	43536	xa quynh tam quynh tam quynh tam nghe an 43536	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489525
17170	VN	40	Quỳnh Sơn	Quynh Son	Xã Quỳnh Sơn	Quynh Son Commune	quynh_son	Xã	43529	xa quynh son quynh son quynh son nghe an 43529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489612
17176	VN	40	Quỳnh Anh	Quynh Anh	Xã Quỳnh Anh	Quynh Anh Commune	quynh_anh	Xã	43540	xa quynh anh quynh anh quynh anh nghe an 43540	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489681
17179	VN	40	Quỳnh Lưu	Quynh Luu	Xã Quỳnh Lưu	Quynh Luu Commune	quynh_luu	Xã	43539	xa quynh luu quynh luu quynh luu nghe an 43539	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489747
17212	VN	40	Quỳnh Phú	Quynh Phu	Xã Quỳnh Phú	Quynh Phu Commune	quynh_phu	Xã	43541	xa quynh phu quynh phu quynh phu nghe an 43541	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489821
17224	VN	40	Quỳnh Thắng	Quynh Thang	Xã Quỳnh Thắng	Quynh Thang Commune	quynh_thang	Xã	43534	xa quynh thang quynh thang quynh thang nghe an 43534	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489892
17230	VN	40	Bình Chuẩn	Binh Chuan	Xã Bình Chuẩn	Binh Chuan Commune	binh_chuan	Xã	44318	xa binh chuan binh chuan binh chuan nghe an 44318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.489988
17239	VN	40	Mậu Thạch	Mau Thach	Xã Mậu Thạch	Mau Thach Commune	mau_thach	Xã	44320	xa mau thach mau thach mau thach nghe an 44320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490111
17242	VN	40	Cam Phục	Cam Phuc	Xã Cam Phục	Cam Phuc Commune	cam_phuc	Xã	44321	xa cam phuc cam phuc cam phuc nghe an 44321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490234
17248	VN	40	Châu Khê	Chau Khe	Xã Châu Khê	Chau Khe Commune	chau_khe	Xã	44310	xa chau khe chau khe chau khe nghe an 44310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.49031
17254	VN	40	Con Cuông	Con Cuong	Xã Con Cuông	Con Cuong Commune	con_cuong	Xã	44319	xa con cuong con cuong con cuong nghe an 44319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490389
17263	VN	40	Môn Sơn	Mon Son	Xã Môn Sơn	Mon Son Commune	mon_son	Xã	44312	xa mon son mon son mon son nghe an 44312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490459
17266	VN	40	Tân Kỳ	Tan Ky	Xã Tân Kỳ	Tan Ky Commune	tan_ky	Xã	43806	xa tan ky tan ky tan ky nghe an 43806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490528
17272	VN	40	Tân Phú	Tan Phu	Xã Tân Phú	Tan Phu Commune	tan_phu	Xã	43811	xa tan phu tan phu tan phu nghe an 43811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490596
17278	VN	40	Giai Xuân	Giai Xuan	Xã Giai Xuân	Giai Xuan Commune	giai_xuan	Xã	43817	xa giai xuan giai xuan giai xuan nghe an 43817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490662
17284	VN	40	Nghĩa Đồng	Nghia Dong	Xã Nghĩa Đồng	Nghia Dong Commune	nghia_dong	Xã	43815	xa nghia dong nghia dong nghia dong nghe an 43815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.49073
17287	VN	40	Tiên Đồng	Tien Dong	Xã Tiên Đồng	Tien Dong Commune	tien_dong	Xã	43828	xa tien dong tien dong tien dong nghe an 43828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490805
17305	VN	40	Tân An	Tan An	Xã Tân An	Tan An Commune	tan_an	Xã	43821	xa tan an tan an tan an nghe an 43821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490884
17326	VN	40	Nghĩa Hành	Nghia Hanh	Xã Nghĩa Hành	Nghia Hanh Commune	nghia_hanh	Xã	43825	xa nghia hanh nghia hanh nghia hanh nghe an 43825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.490961
17329	VN	40	Anh Sơn	Anh Son	Xã Anh Sơn	Anh Son Commune	anh_son	Xã	44227	xa anh son anh son anh son nghe an 44227	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491031
17335	VN	40	Thành Bình Thọ	Thanh Binh Tho	Xã Thành Bình Thọ	Thanh Binh Tho Commune	thanh_binh_tho	Xã	44232	xa thanh binh tho thanh binh tho thanh binh tho nghe an 44232	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491108
17344	VN	40	Nhân Hoà	Nhan Hoa	Xã Nhân Hoà	Nhan Hoa Commune	nhan_hoa	Xã	44229	xa nhan hoa nhan hoa nhan hoa nghe an 44229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491177
17357	VN	40	Vĩnh Tường	Vinh Tuong	Xã Vĩnh Tường	Vinh Tuong Commune	vinh_tuong	Xã	44231	xa vinh tuong vinh tuong vinh tuong nghe an 44231	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491244
17365	VN	40	Anh Sơn Đông	Anh Son Dong	Xã Anh Sơn Đông	Anh Son Dong Commune	anh_son_dong	Xã	44230	xa anh son dong anh son dong anh son dong nghe an 44230	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491311
17380	VN	40	Yên Xuân	Yen Xuan	Xã Yên Xuân	Yen Xuan Commune	yen_xuan	Xã	44228	xa yen xuan yen xuan yen xuan nghe an 44228	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491388
17395	VN	40	Hùng Châu	Hung Chau	Xã Hùng Châu	Hung Chau Commune	hung_chau	Xã	43476	xa hung chau hung chau hung chau nghe an 43476	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491459
17416	VN	40	Đức Châu	Duc Chau	Xã Đức Châu	Duc Chau Commune	duc_chau	Xã	43446	xa duc chau duc chau duc chau nghe an 43446	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491534
17419	VN	40	Hải Châu	Hai Chau	Xã Hải Châu	Hai Chau Commune	hai_chau	Xã	43448	xa hai chau hai chau hai chau nghe an 43448	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.49162
17443	VN	40	Quảng Châu	Quang Chau	Xã Quảng Châu	Quang Chau Commune	quang_chau	Xã	43447	xa quang chau quang chau quang chau nghe an 43447	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491696
17464	VN	40	Diễn Châu	Dien Chau	Xã Diễn Châu	Dien Chau Commune	dien_chau	Xã	43445	xa dien chau dien chau dien chau nghe an 43445	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491765
17476	VN	40	Minh Châu	Minh Chau	Xã Minh Châu	Minh Chau Commune	minh_chau	Xã	43411	xa minh chau minh chau minh chau nghe an 43411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491837
17479	VN	40	An Châu	An Chau	Xã An Châu	An Chau Commune	an_chau	Xã	43475	xa an chau an chau an chau nghe an 43475	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.491918
17488	VN	40	Tân Châu	Tan Chau	Xã Tân Châu	Tan Chau Commune	tan_chau	Xã	43449	xa tan chau tan chau tan chau nghe an 43449	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492001
17506	VN	40	Yên Thành	Yen Thanh	Xã Yên Thành	Yen Thanh Commune	yen_thanh	Xã	43645	xa yen thanh yen thanh yen thanh nghe an 43645	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492076
17515	VN	40	Bình Minh	Binh Minh	Xã Bình Minh	Binh Minh Commune	binh_minh	Xã	43676	xa binh minh binh minh binh minh nghe an 43676	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492143
17521	VN	40	Quang Đồng	Quang Dong	Xã Quang Đồng	Quang Dong Commune	quang_dong	Xã	43649	xa quang dong quang dong quang dong nghe an 43649	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492221
17524	VN	40	Giai Lạc	Giai Lac	Xã Giai Lạc	Giai Lac Commune	giai_lac	Xã	43675	xa giai lac giai lac giai lac nghe an 43675	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492313
17530	VN	40	Đông Thành	Dong Thanh	Xã Đông Thành	Dong Thanh Commune	dong_thanh	Xã	43677	xa dong thanh dong thanh dong thanh nghe an 43677	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492392
17560	VN	40	Vân Du	Van Du	Xã Vân Du	Van Du Commune	van_du	Xã	43648	xa van du van du van du nghe an 43648	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492473
17569	VN	40	Quan Thành	Quan Thanh	Xã Quan Thành	Quan Thanh Commune	quan_thanh	Xã	43646	xa quan thanh quan thanh quan thanh nghe an 43646	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492556
17605	VN	40	Hợp Minh	Hop Minh	Xã Hợp Minh	Hop Minh Commune	hop_minh	Xã	43647	xa hop minh hop minh hop minh nghe an 43647	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492635
17611	VN	40	Vân Tụ	Van Tu	Xã Vân Tụ	Van Tu Commune	van_tu	Xã	43620	xa van tu van tu van tu nghe an 43620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492707
17623	VN	40	Bạch Ngọc	Bach Ngoc	Xã Bạch Ngọc	Bach Ngoc Commune	bach_ngoc	Xã	44129	xa bach ngoc bach ngoc bach ngoc nghe an 44129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492793
17641	VN	40	Lương Sơn	Luong Son	Xã Lương Sơn	Luong Son Commune	luong_son	Xã	44142	xa luong son luong son luong son nghe an 44142	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492862
17662	VN	40	Đô Lương	Do Luong	Xã Đô Lương	Do Luong Commune	do_luong	Xã	44106	xa do luong do luong do luong nghe an 44106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492927
17677	VN	40	Văn Hiến	Van Hien	Xã Văn Hiến	Van Hien Commune	van_hien	Xã	44139	xa van hien van hien van hien nghe an 44139	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.492997
17689	VN	40	Thuần Trung	Thuan Trung	Xã Thuần Trung	Thuan Trung Commune	thuan_trung	Xã	44141	xa thuan trung thuan trung thuan trung nghe an 44141	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493072
17707	VN	40	Bạch Hà	Bach Ha	Xã Bạch Hà	Bach Ha Commune	bach_ha	Xã	44140	xa bach ha bach ha bach ha nghe an 44140	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.49318
17713	VN	40	Đại Đồng	Dai Dong	Xã Đại Đồng	Dai Dong Commune	dai_dong	Xã	44710	xa dai dong dai dong dai dong nghe an 44710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493277
17722	VN	40	Hạnh Lâm	Hanh Lam	Xã Hạnh Lâm	Hanh Lam Commune	hanh_lam	Xã	44720	xa hanh lam hanh lam hanh lam nghe an 44720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493356
17728	VN	40	Cát Ngạn	Cat Ngan	Xã Cát Ngạn	Cat Ngan Commune	cat_ngan	Xã	44747	xa cat ngan cat ngan cat ngan nghe an 44747	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493429
17743	VN	40	Tam Đồng	Tam Dong	Xã Tam Đồng	Tam Dong Commune	tam_dong	Xã	44746	xa tam dong tam dong tam dong nghe an 44746	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493514
17759	VN	40	Sơn Lâm	Son Lam	Xã Sơn Lâm	Son Lam Commune	son_lam	Xã	44748	xa son lam son lam son lam nghe an 44748	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493593
17770	VN	40	Hoa Quân	Hoa Quan	Xã Hoa Quân	Hoa Quan Commune	hoa_quan	Xã	44749	xa hoa quan hoa quan hoa quan nghe an 44749	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493673
17779	VN	40	Xuân Lâm	Xuan Lam	Xã Xuân Lâm	Xuan Lam Commune	xuan_lam	Xã	44776	xa xuan lam xuan lam xuan lam nghe an 44776	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493746
17791	VN	40	Kim Bảng	Kim Bang	Xã Kim Bảng	Kim Bang Commune	kim_bang	Xã	44733	xa kim bang kim bang kim bang nghe an 44733	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493816
17818	VN	40	Bích Hào	Bich Hao	Xã Bích Hào	Bich Hao Commune	bich_hao	Xã	44775	xa bich hao bich hao bich hao nghe an 44775	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493886
17827	VN	40	Nghi Lộc	Nghi Loc	Xã Nghi Lộc	Nghi Loc Commune	nghi_loc	Xã	43336	xa nghi loc nghi loc nghi loc nghe an 43336	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.493967
17833	VN	40	Hải Lộc	Hai Loc	Xã Hải Lộc	Hai Loc Commune	hai_loc	Xã	43341	xa hai loc hai loc hai loc nghe an 43341	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.49406
17842	VN	40	Thần Lĩnh	Than Linh	Xã Thần Lĩnh	Than Linh Commune	than_linh	Xã	43340	xa than linh than linh than linh nghe an 43340	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494164
17854	VN	40	Văn Kiều	Van Kieu	Xã Văn Kiều	Van Kieu Commune	van_kieu	Xã	43342	xa van kieu van kieu van kieu nghe an 43342	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494294
17857	VN	40	Phúc Lộc	Phuc Loc	Xã Phúc Lộc	Phuc Loc Commune	phuc_loc	Xã	43337	xa phuc loc phuc loc phuc loc nghe an 43337	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494393
17866	VN	40	Trung Lộc	Trung Loc	Xã Trung Lộc	Trung Loc Commune	trung_loc	Xã	43339	xa trung loc trung loc trung loc nghe an 43339	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494467
17878	VN	40	Đông Lộc	Dong Loc	Xã Đông Lộc	Dong Loc Commune	dong_loc	Xã	43338	xa dong loc dong loc dong loc nghe an 43338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494538
17920	VN	40	Vinh Hưng	Vinh Hung	Phường Vinh Hưng	Vinh Hung Ward	vinh_hung	Phường	43133	phuong vinh hung vinh hung vinh hung nghe an 43133	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494606
17935	VN	40	Nam Đàn	Nam Dan	Xã Nam Đàn	Nam Dan Commune	nam_dan	Xã	44631	xa nam dan nam dan nam dan nghe an 44631	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494675
17944	VN	40	Đại Huệ	Dai Hue	Xã Đại Huệ	Dai Hue Commune	dai_hue	Xã	44632	xa dai hue dai hue dai hue nghe an 44632	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494749
17950	VN	40	Vạn An	Van An	Xã Vạn An	Van An Commune	van_an	Xã	44630	xa van an van an van an nghe an 44630	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494831
17971	VN	40	Kim Liên	Kim Lien	Xã Kim Liên	Kim Lien Commune	kim_lien	Xã	44617	xa kim lien kim lien kim lien nghe an 44617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.494922
17989	VN	40	Thiên Nhẫn	Thien Nhan	Xã Thiên Nhẫn	Thien Nhan Commune	thien_nhan	Xã	44633	xa thien nhan thien nhan thien nhan nghe an 44633	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495014
18001	VN	40	Hưng Nguyên	Hung Nguyen	Xã Hưng Nguyên	Hung Nguyen Commune	hung_nguyen	Xã	44506	xa hung nguyen hung nguyen hung nguyen nghe an 44506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495112
18007	VN	40	Yên Trung	Yen Trung	Xã Yên Trung	Yen Trung Commune	yen_trung	Xã	44529	xa yen trung yen trung yen trung nghe an 44529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495187
18028	VN	40	Hưng Nguyên Nam	Hung Nguyen Nam	Xã Hưng Nguyên Nam	Hung Nguyen Nam Commune	hung_nguyen_nam	Xã	44530	xa hung nguyen nam hung nguyen nam hung nguyen nam nghe an 44530	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495274
18040	VN	40	Lam Thành	Lam Thanh	Xã Lam Thành	Lam Thanh Commune	lam_thanh	Xã	44531	xa lam thanh lam thanh lam thanh nghe an 44531	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495382
18073	VN	42	Thành Sen	Thanh Sen	Phường Thành Sen	Thanh Sen Ward	thanh_sen	Phường	45122	phuong thanh sen thanh sen thanh sen ha tinh 45122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495459
18100	VN	42	Trần Phú	Tran Phu	Phường Trần Phú	Tran Phu Ward	tran_phu	Phường	45123	phuong tran phu tran phu tran phu ha tinh 45123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495532
18115	VN	42	Bắc Hồng Lĩnh	Bac Hong Linh	Phường Bắc Hồng Lĩnh	Bac Hong Linh Ward	bac_hong_linh	Phường	45612	phuong bac hong linh bac hong linh bac hong linh ha tinh 45612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495605
18118	VN	42	Nam Hồng Lĩnh	Nam Hong Linh	Phường Nam Hồng Lĩnh	Nam Hong Linh Ward	nam_hong_linh	Phường	45613	phuong nam hong linh nam hong linh nam hong linh ha tinh 45613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495677
18133	VN	42	Hương Sơn	Huong Son	Xã Hương Sơn	Huong Son Commune	huong_son	Xã	45838	xa huong son huong son huong son ha tinh 45838	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495749
18160	VN	42	Sơn Hồng	Son Hong	Xã Sơn Hồng	Son Hong Commune	son_hong	Xã	45835	xa son hong son hong son hong ha tinh 45835	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495818
18163	VN	42	Sơn Tiến	Son Tien	Xã Sơn Tiến	Son Tien Commune	son_tien	Xã	45820	xa son tien son tien son tien ha tinh 45820	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495887
18172	VN	42	Sơn Tây	Son Tay	Xã Sơn Tây	Son Tay Commune	son_tay	Xã	45833	xa son tay son tay son tay ha tinh 45833	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.495955
18184	VN	42	Sơn Giang	Son Giang	Xã Sơn Giang	Son Giang Commune	son_giang	Xã	45822	xa son giang son giang son giang ha tinh 45822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496082
18196	VN	42	Sơn Kim 1	Son Kim 1	Xã Sơn Kim 1	Commune Son Kim 1	son_kim_1	Xã	45836	xa son kim 1 son kim 1 son kim 1 ha tinh 45836	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496207
18199	VN	42	Sơn Kim 2	Son Kim 2	Xã Sơn Kim 2	Commune Son Kim 2	son_kim_2	Xã	45837	xa son kim 2 son kim 2 son kim 2 ha tinh 45837	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496306
18202	VN	42	Tứ Mỹ	Tu My	Xã Tứ Mỹ	Tu My Commune	tu_my	Xã	45839	xa tu my tu my tu my ha tinh 45839	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496382
18223	VN	42	Kim Hoa	Kim Hoa	Xã Kim Hoa	Kim Hoa Commune	kim_hoa	Xã	45829	xa kim hoa kim hoa kim hoa ha tinh 45829	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496457
18229	VN	42	Đức Thọ	Duc Tho	Xã Đức Thọ	Duc Tho Commune	duc_tho	Xã	45706	xa duc tho duc tho duc tho ha tinh 45706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496539
18244	VN	42	Đức Minh	Duc Minh	Xã Đức Minh	Duc Minh Commune	duc_minh	Xã	45736	xa duc minh duc minh duc minh ha tinh 45736	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496621
18262	VN	42	Đức Quang	Duc Quang	Xã Đức Quang	Duc Quang Commune	duc_quang	Xã	45734	xa duc quang duc quang duc quang ha tinh 45734	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496695
18277	VN	42	Đức Thịnh	Duc Thinh	Xã Đức Thịnh	Duc Thinh Commune	duc_thinh	Xã	45735	xa duc thinh duc thinh duc thinh ha tinh 45735	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496779
18304	VN	42	Đức Đồng	Duc Dong	Xã Đức Đồng	Duc Dong Commune	duc_dong	Xã	45731	xa duc dong duc dong duc dong ha tinh 45731	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496852
18313	VN	42	Vũ Quang	Vu Quang	Xã Vũ Quang	Vu Quang Commune	vu_quang	Xã	45906	xa vu quang vu quang vu quang ha tinh 45906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496923
18322	VN	42	Mai Hoa	Mai Hoa	Xã Mai Hoa	Mai Hoa Commune	mai_hoa	Xã	45918	xa mai hoa mai hoa mai hoa ha tinh 45918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.496993
18328	VN	42	Thượng Đức	Thuong Duc	Xã Thượng Đức	Thuong Duc Commune	thuong_duc	Xã	45919	xa thuong duc thuong duc thuong duc ha tinh 45919	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497063
18352	VN	42	Nghi Xuân	Nghi Xuan	Xã Nghi Xuân	Nghi Xuan Commune	nghi_xuan	Xã	45525	xa nghi xuan nghi xuan nghi xuan ha tinh 45525	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497133
18364	VN	42	Đan Hải	Dan Hai	Xã Đan Hải	Dan Hai Commune	dan_hai	Xã	45526	xa dan hai dan hai dan hai ha tinh 45526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497232
18373	VN	42	Tiên Điền	Tien Dien	Xã Tiên Điền	Tien Dien Commune	tien_dien	Xã	45506	xa tien dien tien dien tien dien ha tinh 45506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497337
18394	VN	42	Cổ Đạm	Co Dam	Xã Cổ Đạm	Co Dam Commune	co_dam	Xã	45519	xa co dam co dam co dam ha tinh 45519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497437
18406	VN	42	Can Lộc	Can Loc	Xã Can Lộc	Can Loc Commune	can_loc	Xã	45329	xa can loc can loc can loc ha tinh 45329	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497534
18409	VN	42	Hồng Lộc	Hong Loc	Xã Hồng Lộc	Hong Loc Commune	hong_loc	Xã	45410	xa hong loc hong loc hong loc ha tinh 45410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497617
18418	VN	42	Tùng Lộc	Tung Loc	Xã Tùng Lộc	Tung Loc Commune	tung_loc	Xã	45310	xa tung loc tung loc tung loc ha tinh 45310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497688
18436	VN	42	Trường Lưu	Truong Luu	Xã Trường Lưu	Truong Luu Commune	truong_luu	Xã	45330	xa truong luu truong luu truong luu ha tinh 45330	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497758
18466	VN	42	Gia Hanh	Gia Hanh	Xã Gia Hanh	Gia Hanh Commune	gia_hanh	Xã	45321	xa gia hanh gia hanh gia hanh ha tinh 45321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497828
18481	VN	42	Xuân Lộc	Xuan Loc	Xã Xuân Lộc	Xuan Loc Commune	xuan_loc	Xã	45324	xa xuan loc xuan loc xuan loc ha tinh 45324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.497897
18484	VN	42	Đồng Lộc	Dong Loc	Xã Đồng Lộc	Dong Loc Commune	dong_loc	Xã	45325	xa dong loc dong loc dong loc ha tinh 45325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.49799
18496	VN	42	Hương Khê	Huong Khe	Xã Hương Khê	Huong Khe Commune	huong_khe	Xã	46006	xa huong khe huong khe huong khe ha tinh 46006	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498105
18502	VN	42	Hà Linh	Ha Linh	Xã Hà Linh	Ha Linh Commune	ha_linh	Xã	46011	xa ha linh ha linh ha linh ha tinh 46011	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498198
18523	VN	42	Hương Bình	Huong Binh	Xã Hương Bình	Huong Binh Commune	huong_binh	Xã	46016	xa huong binh huong binh huong binh ha tinh 46016	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498298
18532	VN	42	Hương Phố	Huong Pho	Xã Hương Phố	Huong Pho Commune	huong_pho	Xã	46028	xa huong pho huong pho huong pho ha tinh 46028	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498386
18544	VN	42	Hương Xuân	Huong Xuan	Xã Hương Xuân	Huong Xuan Commune	huong_xuan	Xã	46022	xa huong xuan huong xuan huong xuan ha tinh 46022	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498499
18547	VN	42	Phúc Trạch	Phuc Trach	Xã Phúc Trạch	Phuc Trach Commune	phuc_trach	Xã	46026	xa phuc trach phuc trach phuc trach ha tinh 46026	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498599
18550	VN	42	Hương Đô	Huong Do	Xã Hương Đô	Huong Do Commune	huong_do	Xã	46007	xa huong do huong do huong do ha tinh 46007	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498706
18562	VN	42	Thạch Hà	Thach Ha	Xã Thạch Hà	Thach Ha Commune	thach_ha	Xã	45206	xa thach ha thach ha thach ha ha tinh 45206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498805
18568	VN	42	Lộc Hà	Loc Ha	Xã Lộc Hà	Loc Ha Commune	loc_ha	Xã	45413	xa loc ha loc ha loc ha ha tinh 45413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.498916
18583	VN	42	Mai Phụ	Mai Phu	Xã Mai Phụ	Mai Phu Commune	mai_phu	Xã	45417	xa mai phu mai phu mai phu ha tinh 45417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499012
18586	VN	42	Đông Kinh	Dong Kinh	Xã Đông Kinh	Dong Kinh Commune	dong_kinh	Xã	45239	xa dong kinh dong kinh dong kinh ha tinh 45239	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499099
18601	VN	42	Việt Xuyên	Viet Xuyen	Xã Việt Xuyên	Viet Xuyen Commune	viet_xuyen	Xã	45238	xa viet xuyen viet xuyen viet xuyen ha tinh 45238	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499199
18604	VN	42	Thạch Khê	Thach Khe	Xã Thạch Khê	Thach Khe Commune	thach_khe	Xã	45211	xa thach khe thach khe thach khe ha tinh 45211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499348
18619	VN	42	Đồng Tiến	Dong Tien	Xã Đồng Tiến	Dong Tien Commune	dong_tien	Xã	45125	xa dong tien dong tien dong tien ha tinh 45125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499429
18628	VN	42	Thạch Lạc	Thach Lac	Xã Thạch Lạc	Thach Lac Commune	thach_lac	Xã	45213	xa thach lac thach lac thach lac ha tinh 45213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499509
18634	VN	42	Toàn Lưu	Toan Luu	Xã Toàn Lưu	Toan Luu Commune	toan_luu	Xã	45237	xa toan luu toan luu toan luu ha tinh 45237	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499586
18652	VN	42	Hà Huy Tập	Ha Huy Tap	Phường Hà Huy Tập	Ha Huy Tap Ward	ha_huy_tap	Phường	45124	phuong ha huy tap ha huy tap ha huy tap ha tinh 45124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499664
18667	VN	42	Thạch Xuân	Thach Xuan	Xã Thạch Xuân	Thach Xuan Commune	thach_xuan	Xã	45234	xa thach xuan thach xuan thach xuan ha tinh 45234	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499741
18673	VN	42	Cẩm Xuyên	Cam Xuyen	Xã Cẩm Xuyên	Cam Xuyen Commune	cam_xuyen	Xã	46106	xa cam xuyen cam xuyen cam xuyen ha tinh 46106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499817
18676	VN	42	Thiên Cầm	Thien Cam	Xã Thiên Cầm	Thien Cam Commune	thien_cam	Xã	46109	xa thien cam thien cam thien cam ha tinh 46109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.499896
18682	VN	42	Yên Hoà	Yen Hoa	Xã Yên Hoà	Yen Hoa Commune	yen_hoa	Xã	46112	xa yen hoa yen hoa yen hoa ha tinh 46112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500017
18685	VN	42	Cẩm Bình	Cam Binh	Xã Cẩm Bình	Cam Binh Commune	cam_binh	Xã	46117	xa cam binh cam binh cam binh ha tinh 46117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500117
18736	VN	42	Cẩm Hưng	Cam Hung	Xã Cẩm Hưng	Cam Hung Commune	cam_hung	Xã	46124	xa cam hung cam hung cam hung ha tinh 46124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500203
18739	VN	42	Cẩm Duệ	Cam Due	Xã Cẩm Duệ	Cam Due Commune	cam_due	Xã	46120	xa cam due cam due cam due ha tinh 46120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50028
18742	VN	42	Cẩm Trung	Cam Trung	Xã Cẩm Trung	Cam Trung Commune	cam_trung	Xã	46131	xa cam trung cam trung cam trung ha tinh 46131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500359
18748	VN	42	Cẩm Lạc	Cam Lac	Xã Cẩm Lạc	Cam Lac Commune	cam_lac	Xã	46127	xa cam lac cam lac cam lac ha tinh 46127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500436
18754	VN	42	Sông Trí	Song Tri	Phường Sông Trí	Song Tri Ward	song_tri	Phường	46218	phuong song tri song tri song tri ha tinh 46218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50052
18766	VN	42	Kỳ Xuân	Ky Xuan	Xã Kỳ Xuân	Ky Xuan Commune	ky_xuan	Xã	46308	xa ky xuan ky xuan ky xuan ha tinh 46308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500601
18775	VN	42	Kỳ Anh	Ky Anh	Xã Kỳ Anh	Ky Anh Commune	ky_anh	Xã	46327	xa ky anh ky anh ky anh ha tinh 46327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500682
18781	VN	42	Hải Ninh	Hai Ninh	Phường Hải Ninh	Hai Ninh Ward	hai_ninh	Phường	46219	phuong hai ninh hai ninh hai ninh ha tinh 46219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500759
18787	VN	42	Kỳ Văn	Ky Van	Xã Kỳ Văn	Ky Van Commune	ky_van	Xã	46315	xa ky van ky van ky van ha tinh 46315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500838
18790	VN	42	Kỳ Khang	Ky Khang	Xã Kỳ Khang	Ky Khang Commune	ky_khang	Xã	46313	xa ky khang ky khang ky khang ha tinh 46313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500914
18814	VN	42	Kỳ Hoa	Ky Hoa	Xã Kỳ Hoa	Ky Hoa Commune	ky_hoa	Xã	46217	xa ky hoa ky hoa ky hoa ha tinh 46217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.500991
18823	VN	42	Vũng Áng	Vung Ang	Phường Vũng Áng	Vung Ang Ward	vung_ang	Phường	46221	phuong vung ang vung ang vung ang ha tinh 46221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501066
18832	VN	42	Hoành Sơn	Hoanh Son	Phường Hoành Sơn	Hoanh Son Ward	hoanh_son	Phường	46220	phuong hoanh son hoanh son hoanh son ha tinh 46220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501139
18838	VN	42	Kỳ Lạc	Ky Lac	Xã Kỳ Lạc	Ky Lac Commune	ky_lac	Xã	46326	xa ky lac ky lac ky lac ha tinh 46326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501212
18844	VN	42	Kỳ Thượng	Ky Thuong	Xã Kỳ Thượng	Ky Thuong Commune	ky_thuong	Xã	46323	xa ky thuong ky thuong ky thuong ha tinh 46323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501288
18859	VN	44	Đồng Thuận	Dong Thuan	Phường Đồng Thuận	Dong Thuan Ward	dong_thuan	Phường	47123	phuong dong thuan dong thuan dong thuan quang tri 47123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501357
18871	VN	44	Đồng Sơn	Dong Son	Phường Đồng Sơn	Dong Son Ward	dong_son	Phường	47110	phuong dong son dong son dong son quang tri 47110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501424
18880	VN	44	Đồng Hới	Dong Hoi	Phường Đồng Hới	Dong Hoi Ward	dong_hoi	Phường	47122	phuong dong hoi dong hoi dong hoi quang tri 47122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501489
18901	VN	44	Minh Hoá	Minh Hoa	Xã Minh Hoá	Minh Hoa Commune	minh_hoa	Xã	47622	xa minh hoa minh hoa minh hoa quang tri 47622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501556
18904	VN	44	Dân Hoá	Dan Hoa	Xã Dân Hoá	Dan Hoa Commune	dan_hoa	Xã	47613	xa dan hoa dan hoa dan hoa quang tri 47613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501622
18919	VN	44	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	47610	xa tan thanh tan thanh tan thanh quang tri 47610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501688
18922	VN	44	Kim Điền	Kim Dien	Xã Kim Điền	Kim Dien Commune	kim_dien	Xã	47623	xa kim dien kim dien kim dien quang tri 47623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501755
18943	VN	44	Kim Phú	Kim Phu	Xã Kim Phú	Kim Phu Commune	kim_phu	Xã	47624	xa kim phu kim phu kim phu quang tri 47624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501819
18949	VN	44	Đồng Lê	Dong Le	Xã Đồng Lê	Dong Le Commune	dong_le	Xã	47506	xa dong le dong le dong le quang tri 47506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501884
18952	VN	44	Tuyên Sơn	Tuyen Son	Xã Tuyên Sơn	Tuyen Son Commune	tuyen_son	Xã	47526	xa tuyen son tuyen son tuyen son quang tri 47526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.501974
18958	VN	44	Tuyên Lâm	Tuyen Lam	Xã Tuyên Lâm	Tuyen Lam Commune	tuyen_lam	Xã	47527	xa tuyen lam tuyen lam tuyen lam quang tri 47527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502054
18985	VN	44	Tuyên Phú	Tuyen Phu	Xã Tuyên Phú	Tuyen Phu Commune	tuyen_phu	Xã	47528	xa tuyen phu tuyen phu tuyen phu quang tri 47528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502138
18991	VN	44	Tuyên Bình	Tuyen Binh	Xã Tuyên Bình	Tuyen Binh Commune	tuyen_binh	Xã	47529	xa tuyen binh tuyen binh tuyen binh quang tri 47529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502214
18997	VN	44	Tuyên Hoá	Tuyen Hoa	Xã Tuyên Hoá	Tuyen Hoa Commune	tuyen_hoa	Xã	47530	xa tuyen hoa tuyen hoa tuyen hoa quang tri 47530	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50231
19009	VN	44	Ba Đồn	Ba Don	Phường Ba Đồn	Ba Don Ward	ba_don	Phường	47306	phuong ba don ba don ba don quang tri 47306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502383
19021	VN	44	Phú Trạch	Phu Trach	Xã Phú Trạch	Phu Trach Commune	phu_trach	Xã	47427	xa phu trach phu trach phu trach quang tri 47427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50245
19030	VN	44	Trung Thuần	Trung Thuan	Xã Trung Thuần	Trung Thuan Commune	trung_thuan	Xã	47425	xa trung thuan trung thuan trung thuan quang tri 47425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502525
19033	VN	44	Hoà Trạch	Hoa Trach	Xã Hoà Trạch	Hoa Trach Commune	hoa_trach	Xã	47426	xa hoa trach hoa trach hoa trach quang tri 47426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502607
19051	VN	44	Tân Gianh	Tan Gianh	Xã Tân Gianh	Tan Gianh Commune	tan_gianh	Xã	47428	xa tan gianh tan gianh tan gianh quang tri 47428	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502673
19057	VN	44	Quảng Trạch	Quang Trach	Xã Quảng Trạch	Quang Trach Commune	quang_trach	Xã	47424	xa quang trach quang trach quang trach quang tri 47424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502753
19066	VN	44	Bắc Gianh	Bac Gianh	Phường Bắc Gianh	Bac Gianh Ward	bac_gianh	Phường	47322	phuong bac gianh bac gianh bac gianh quang tri 47322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502822
19075	VN	44	Nam Ba Đồn	Nam Ba Don	Xã Nam Ba Đồn	Nam Ba Don Commune	nam_ba_don	Xã	47323	xa nam ba don nam ba don nam ba don quang tri 47323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502902
19093	VN	44	Nam Gianh	Nam Gianh	Xã Nam Gianh	Nam Gianh Commune	nam_gianh	Xã	47324	xa nam gianh nam gianh nam gianh quang tri 47324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.502973
19111	VN	44	Hoàn Lão	Hoan Lao	Xã Hoàn Lão	Hoan Lao Commune	hoan_lao	Xã	47206	xa hoan lao hoan lao hoan lao quang tri 47206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503037
19126	VN	44	Bắc Trạch	Bac Trach	Xã Bắc Trạch	Bac Trach Commune	bac_trach	Xã	47212	xa bac trach bac trach bac trach quang tri 47212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503114
19138	VN	44	Phong Nha	Phong Nha	Xã Phong Nha	Phong Nha Commune	phong_nha	Xã	47232	xa phong nha phong nha phong nha quang tri 47232	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503185
19141	VN	44	Bố Trạch	Bo Trach	Xã Bố Trạch	Bo Trach Commune	bo_trach	Xã	47237	xa bo trach bo trach bo trach quang tri 47237	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503253
19147	VN	44	Thượng Trạch	Thuong Trach	Xã Thượng Trạch	Thuong Trach Commune	thuong_trach	Xã	47230	xa thuong trach thuong trach thuong trach quang tri 47230	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503319
19159	VN	44	Đông Trạch	Dong Trach	Xã Đông Trạch	Dong Trach Commune	dong_trach	Xã	47236	xa dong trach dong trach dong trach quang tri 47236	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503384
19198	VN	44	Nam Trạch	Nam Trach	Xã Nam Trạch	Nam Trach Commune	nam_trach	Xã	47238	xa nam trach nam trach nam trach quang tri 47238	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503457
19204	VN	44	Trường Sơn	Truong Son	Xã Trường Sơn	Truong Son Commune	truong_son	Xã	47720	xa truong son truong son truong son quang tri 47720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503524
19207	VN	44	Quảng Ninh	Quang Ninh	Xã Quảng Ninh	Quang Ninh Commune	quang_ninh	Xã	47721	xa quang ninh quang ninh quang ninh quang tri 47721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503589
19225	VN	44	Ninh Châu	Ninh Chau	Xã Ninh Châu	Ninh Chau Commune	ninh_chau	Xã	47722	xa ninh chau ninh chau ninh chau quang tri 47722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503662
19237	VN	44	Trường Ninh	Truong Ninh	Xã Trường Ninh	Truong Ninh Commune	truong_ninh	Xã	47723	xa truong ninh truong ninh truong ninh quang tri 47723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50374
19246	VN	44	Lệ Ninh	Le Ninh	Xã Lệ Ninh	Le Ninh Commune	le_ninh	Xã	47839	xa le ninh le ninh le ninh quang tri 47839	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503808
19249	VN	44	Lệ Thuỷ	Le Thuy	Xã Lệ Thuỷ	Le Thuy Commune	le_thuy	Xã	47834	xa le thuy le thuy le thuy quang tri 47834	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503873
19255	VN	44	Cam Hồng	Cam Hong	Xã Cam Hồng	Cam Hong Commune	cam_hong	Xã	47835	xa cam hong cam hong cam hong quang tri 47835	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.503946
19288	VN	44	Sen Ngư	Sen Ngu	Xã Sen Ngư	Sen Ngu Commune	sen_ngu	Xã	47836	xa sen ngu sen ngu sen ngu quang tri 47836	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504023
19291	VN	44	Tân Mỹ	Tan My	Xã Tân Mỹ	Tan My Commune	tan_my	Xã	47837	xa tan my tan my tan my quang tri 47837	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50409
19309	VN	44	Trường Phú	Truong Phu	Xã Trường Phú	Truong Phu Commune	truong_phu	Xã	47838	xa truong phu truong phu truong phu quang tri 47838	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504155
19318	VN	44	Kim Ngân	Kim Ngan	Xã Kim Ngân	Kim Ngan Commune	kim_ngan	Xã	47840	xa kim ngan kim ngan kim ngan quang tri 47840	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504228
19333	VN	44	Đông Hà	Dong Ha	Phường Đông Hà	Dong Ha Ward	dong_ha	Phường	48115	phuong dong ha dong ha dong ha quang tri 48115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504306
19351	VN	44	Nam Đông Hà	Nam Dong Ha	Phường Nam Đông Hà	Nam Dong Ha Ward	nam_dong_ha	Phường	48116	phuong nam dong ha nam dong ha nam dong ha quang tri 48116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504375
19360	VN	44	Quảng Trị	Quang Tri	Phường Quảng Trị	Quang Tri Ward	quang_tri	Phường	48811	phuong quang tri quang tri quang tri quang tri 48811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50444
19363	VN	44	Vĩnh Linh	Vinh Linh	Xã Vĩnh Linh	Vinh Linh Commune	vinh_linh	Xã	48428	xa vinh linh vinh linh vinh linh quang tri 48428	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504504
19366	VN	44	Bến Quan	Ben Quan	Xã Bến Quan	Ben Quan Commune	ben_quan	Xã	48423	xa ben quan ben quan ben quan quang tri 48423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504578
19372	VN	44	Vĩnh Hoàng	Vinh Hoang	Xã Vĩnh Hoàng	Vinh Hoang Commune	vinh_hoang	Xã	48429	xa vinh hoang vinh hoang vinh hoang quang tri 48429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504656
19405	VN	44	Vĩnh Thuỷ	Vinh Thuy	Xã Vĩnh Thuỷ	Vinh Thuy Commune	vinh_thuy	Xã	48424	xa vinh thuy vinh thuy vinh thuy quang tri 48424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504727
19414	VN	44	Cửa Tùng	Cua Tung	Xã Cửa Tùng	Cua Tung Commune	cua_tung	Xã	48419	xa cua tung cua tung cua tung quang tri 48419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5048
19429	VN	44	Khe Sanh	Khe Sanh	Xã Khe Sanh	Khe Sanh Commune	khe_sanh	Xã	48506	xa khe sanh khe sanh khe sanh quang tri 48506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504882
19432	VN	44	Lao Bảo	Lao Bao	Xã Lao Bảo	Lao Bao Commune	lao_bao	Xã	48515	xa lao bao lao bao lao bao quang tri 48515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.504953
19435	VN	44	Hướng Lập	Huong Lap	Xã Hướng Lập	Huong Lap Commune	huong_lap	Xã	48510	xa huong lap huong lap huong lap quang tri 48510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505021
19441	VN	44	Hướng Phùng	Huong Phung	Xã Hướng Phùng	Huong Phung Commune	huong_phung	Xã	48512	xa huong phung huong phung huong phung quang tri 48512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505103
19462	VN	44	Tân Lập	Tan Lap	Xã Tân Lập	Tan Lap Commune	tan_lap	Xã	48517	xa tan lap tan lap tan lap quang tri 48517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50518
19483	VN	44	A Dơi	A Doi	Xã A Dơi	A Doi Commune	a_doi	Xã	48526	xa a doi a doi a doi quang tri 48526	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505284
19489	VN	44	Lìa	Lia	Xã Lìa	Lia Commune	lia	Xã	48523	xa lia lia lia quang tri 48523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505423
19495	VN	44	Gio Linh	Gio Linh	Xã Gio Linh	Gio Linh Commune	gio_linh	Xã	48306	xa gio linh gio linh gio linh quang tri 48306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505548
19496	VN	44	Cửa Việt	Cua Viet	Xã Cửa Việt	Cua Viet Commune	cua_viet	Xã	48319	xa cua viet cua viet cua viet quang tri 48319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505663
19501	VN	44	Bến Hải	Ben Hai	Xã Bến Hải	Ben Hai Commune	ben_hai	Xã	48328	xa ben hai ben hai ben hai quang tri 48328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505755
19537	VN	44	Cồn Tiên	Con Tien	Xã Cồn Tiên	Con Tien Commune	con_tien	Xã	48327	xa con tien con tien con tien quang tri 48327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505855
19555	VN	44	Hướng Hiệp	Huong Hiep	Xã Hướng Hiệp	Huong Hiep Commune	huong_hiep	Xã	48607	xa huong hiep huong hiep huong hiep quang tri 48607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.505958
19564	VN	44	Đakrông	Dakrong	Xã Đakrông	Dakrong Commune	dakrong	Xã	48608	xa dakrong dakrong dakrong quang tri 48608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506067
19567	VN	44	Ba Lòng	Ba Long	Xã Ba Lòng	Ba Long Commune	ba_long	Xã	48612	xa ba long ba long ba long quang tri 48612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506146
19588	VN	44	Tà Rụt	Ta Rut	Xã Tà Rụt	Ta Rut Commune	ta_rut	Xã	48617	xa ta rut ta rut ta rut quang tri 48617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506218
19594	VN	44	La Lay	La Lay	Xã La Lay	La Lay Commune	la_lay	Xã	48620	xa la lay la lay la lay quang tri 48620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506295
19597	VN	44	Cam Lộ	Cam Lo	Xã Cam Lộ	Cam Lo Commune	cam_lo	Xã	48206	xa cam lo cam lo cam lo quang tri 48206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506365
19603	VN	44	Hiếu Giang	Hieu Giang	Xã Hiếu Giang	Hieu Giang Commune	hieu_giang	Xã	48215	xa hieu giang hieu giang hieu giang quang tri 48215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506432
19624	VN	44	Triệu Phong	Trieu Phong	Xã Triệu Phong	Trieu Phong Commune	trieu_phong	Xã	48725	xa trieu phong trieu phong trieu phong quang tri 48725	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506497
19639	VN	44	Nam Cửa Việt	Nam Cua Viet	Xã Nam Cửa Việt	Nam Cua Viet Commune	nam_cua_viet	Xã	48728	xa nam cua viet nam cua viet nam cua viet quang tri 48728	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506562
19645	VN	44	Triệu Bình	Trieu Binh	Xã Triệu Bình	Trieu Binh Commune	trieu_binh	Xã	48727	xa trieu binh trieu binh trieu binh quang tri 48727	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506635
19654	VN	44	Triệu Cơ	Trieu Co	Xã Triệu Cơ	Trieu Co Commune	trieu_co	Xã	48711	xa trieu co trieu co trieu co quang tri 48711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506714
19669	VN	44	Ái Tử	Ai Tu	Xã Ái Tử	Ai Tu Commune	ai_tu	Xã	48726	xa ai tu ai tu ai tu quang tri 48726	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506783
19681	VN	44	Diên Sanh	Dien Sanh	Xã Diên Sanh	Dien Sanh Commune	dien_sanh	Xã	48906	xa dien sanh dien sanh dien sanh quang tri 48906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506849
19699	VN	44	Vĩnh Định	Vinh Dinh	Xã Vĩnh Định	Vinh Dinh Commune	vinh_dinh	Xã	48929	xa vinh dinh vinh dinh vinh dinh quang tri 48929	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506915
19702	VN	44	Hải Lăng	Hai Lang	Xã Hải Lăng	Hai Lang Commune	hai_lang	Xã	48927	xa hai lang hai lang hai lang quang tri 48927	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.506991
19735	VN	44	Nam Hải Lăng	Nam Hai Lang	Xã Nam Hải Lăng	Nam Hai Lang Commune	nam_hai_lang	Xã	48928	xa nam hai lang nam hai lang nam hai lang quang tri 48928	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507059
19741	VN	44	Mỹ Thuỷ	My Thuy	Xã Mỹ Thuỷ	My Thuy Commune	my_thuy	Xã	48926	xa my thuy my thuy my thuy quang tri 48926	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507128
19742	VN	44	Cồn Cỏ	Con Co	Đặc khu Cồn Cỏ	Con Co Special administrative region	con_co	Đặc khu	48956	dac khu con co con co con co quang tri 48956	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507268
19753	VN	46	Phú Xuân	Phu Xuan	Phường Phú Xuân	Phu Xuan Ward	phu_xuan	Phường	49133	phuong phu xuan phu xuan phu xuan hue 49133	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507392
19774	VN	46	Kim Long	Kim Long	Phường Kim Long	Kim Long Ward	kim_long	Phường	49122	phuong kim long kim long kim long hue 49122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507539
19777	VN	46	Vỹ Dạ	Vy Da	Phường Vỹ Dạ	Vy Da Ward	vy_da	Phường	49107	phuong vy da vy da vy da hue 49107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507666
19789	VN	46	Thuận Hoá	Thuan Hoa	Phường Thuận Hoá	Thuan Hoa Ward	thuan_hoa	Phường	49135	phuong thuan hoa thuan hoa thuan hoa hue 49135	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507751
19804	VN	46	Hương An	Huong An	Phường Hương An	Huong An Ward	huong_an	Phường	49136	phuong huong an huong an huong an hue 49136	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507837
19813	VN	46	Thuỷ Xuân	Thuy Xuan	Phường Thuỷ Xuân	Thuy Xuan Ward	thuy_xuan	Phường	49131	phuong thuy xuan thuy xuan thuy xuan hue 49131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.507959
19815	VN	46	An Cựu	An Cuu	Phường An Cựu	An Cuu Ward	an_cuu	Phường	49129	phuong an cuu an cuu an cuu hue 49129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.508183
19819	VN	46	Phong Điền	Phong Dien	Phường Phong Điền	Phong Dien Ward	phong_dien	Phường	49322	phuong phong dien phong dien phong dien hue 49322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.508391
19828	VN	46	Phong Phú	Phong Phu	Phường Phong Phú	Phong Phu Ward	phong_phu	Phường	49309	phuong phong phu phong phu phong phu hue 49309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.508517
19831	VN	46	Phong Dinh	Phong Dinh	Phường Phong Dinh	Phong Dinh Ward	phong_dinh	Phường	49325	phuong phong dinh phong dinh phong dinh hue 49325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.508634
19858	VN	46	Phong Thái	Phong Thai	Phường Phong Thái	Phong Thai Ward	phong_thai	Phường	49323	phuong phong thai phong thai phong thai hue 49323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.508816
19867	VN	46	Quảng Điền	Quang Dien	Xã Quảng Điền	Quang Dien Commune	quang_dien	Xã	49217	xa quang dien quang dien quang dien hue 49217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.508967
19873	VN	46	Phong Quảng	Phong Quang	Phường Phong Quảng	Phong Quang Ward	phong_quang	Phường	49324	phuong phong quang phong quang phong quang hue 49324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509056
19885	VN	46	Đan Điền	Dan Dien	Xã Đan Điền	Dan Dien Commune	dan_dien	Xã	49218	xa dan dien dan dien dan dien hue 49218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509126
19900	VN	46	Thuận An	Thuan An	Phường Thuận An	Thuan An Ward	thuan_an	Phường	49141	phuong thuan an thuan an thuan an hue 49141	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.50923
19909	VN	46	Dương Nỗ	Duong No	Phường Dương Nỗ	Duong No Ward	duong_no	Phường	49142	phuong duong no duong no duong no hue 49142	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509439
19918	VN	46	Phú Hồ	Phu Ho	Xã Phú Hồ	Phu Ho Commune	phu_ho	Xã	49925	xa phu ho phu ho phu ho hue 49925	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509526
19930	VN	46	Mỹ Thượng	My Thuong	Phường Mỹ Thượng	My Thuong Ward	my_thuong	Phường	49927	phuong my thuong my thuong my thuong hue 49927	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509624
19942	VN	46	Phú Vang	Phu Vang	Xã Phú Vang	Phu Vang Commune	phu_vang	Xã	49929	xa phu vang phu vang phu vang hue 49929	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509703
19945	VN	46	Phú Vinh	Phu Vinh	Xã Phú Vinh	Phu Vinh Commune	phu_vinh	Xã	49928	xa phu vinh phu vinh phu vinh hue 49928	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509832
19960	VN	46	Phú Bài	Phu Bai	Phường Phú Bài	Phu Bai Ward	phu_bai	Phường	49612	phuong phu bai phu bai phu bai hue 49612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509912
19969	VN	46	Thanh Thuỷ	Thanh Thuy	Phường Thanh Thuỷ	Thanh Thuy Ward	thanh_thuy	Phường	49619	phuong thanh thuy thanh thuy thanh thuy hue 49619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.509993
19975	VN	46	Hương Thuỷ	Huong Thuy	Phường Hương Thuỷ	Huong Thuy Ward	huong_thuy	Phường	49620	phuong huong thuy huong thuy huong thuy hue 49620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510074
19996	VN	46	Hương Trà	Huong Tra	Phường Hương Trà	Huong Tra Ward	huong_tra	Phường	49422	phuong huong tra huong tra huong tra hue 49422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510213
20014	VN	46	Hoá Châu	Hoa Chau	Phường Hoá Châu	Hoa Chau Ward	hoa_chau	Phường	49134	phuong hoa chau hoa chau hoa chau hue 49134	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510298
20017	VN	46	Kim Trà	Kim Tra	Phường Kim Trà	Kim Tra Ward	kim_tra	Phường	49423	phuong kim tra kim tra kim tra hue 49423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510393
20035	VN	46	Bình Điền	Binh Dien	Xã Bình Điền	Binh Dien Commune	binh_dien	Xã	49424	xa binh dien binh dien binh dien hue 49424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510473
20044	VN	46	A Lưới 2	A Luoi 2	Xã A Lưới 2	Commune A Luoi 2	a_luoi_2	Xã	49528	xa a luoi 2 a luoi 2 a luoi 2 hue 49528	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51055
20050	VN	46	A Lưới 5	A Luoi 5	Xã A Lưới 5	Commune A Luoi 5	a_luoi_5	Xã	49531	xa a luoi 5 a luoi 5 a luoi 5 hue 49531	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510622
20056	VN	46	A Lưới 1	A Luoi 1	Xã A Lưới 1	Commune A Luoi 1	a_luoi_1	Xã	49527	xa a luoi 1 a luoi 1 a luoi 1 hue 49527	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510697
20071	VN	46	A Lưới 3	A Luoi 3	Xã A Lưới 3	Commune A Luoi 3	a_luoi_3	Xã	49529	xa a luoi 3 a luoi 3 a luoi 3 hue 49529	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510788
20101	VN	46	A Lưới 4	A Luoi 4	Xã A Lưới 4	Commune A Luoi 4	a_luoi_4	Xã	49530	xa a luoi 4 a luoi 4 a luoi 4 hue 49530	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510869
20107	VN	46	Phú Lộc	Phu Loc	Xã Phú Lộc	Phu Loc Commune	phu_loc	Xã	49806	xa phu loc phu loc phu loc hue 49806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.510972
20122	VN	46	Vinh Lộc	Vinh Loc	Xã Vinh Lộc	Vinh Loc Commune	vinh_loc	Xã	49824	xa vinh loc vinh loc vinh loc hue 49824	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511066
20131	VN	46	Hưng Lộc	Hung Loc	Xã Hưng Lộc	Hung Loc Commune	hung_loc	Xã	49828	xa hung loc hung loc hung loc hue 49828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511155
20137	VN	46	Chân Mây - Lăng Cô	Chan May - Lang Co	Xã Chân Mây - Lăng Cô	Chan May - Lang Co Commune	chan_may_lang_co	Xã	49825	xa chan may lang co chan may lang co chan may lang co hue 49825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511244
20140	VN	46	Lộc An	Loc An	Xã Lộc An	Loc An Commune	loc_an	Xã	49814	xa loc an loc an loc an hue 49814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511355
20161	VN	46	Khe Tre	Khe Tre	Xã Khe Tre	Khe Tre Commune	khe_tre	Xã	49706	xa khe tre khe tre khe tre hue 49706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511483
20179	VN	46	Nam Đông	Nam Dong	Xã Nam Đông	Nam Dong Commune	nam_dong	Xã	49827	xa nam dong nam dong nam dong hue 49827	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511664
20182	VN	46	Long Quảng	Long Quang	Xã Long Quảng	Long Quang Commune	long_quang	Xã	49826	xa long quang long quang long quang hue 49826	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51178
20194	VN	48	Hải Vân	Hai Van	Phường Hải Vân	Hai Van Ward	hai_van	Phường	50611	phuong hai van hai van hai van da nang 50611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511864
20197	VN	48	Liên Chiểu	Lien Chieu	Phường Liên Chiểu	Lien Chieu Ward	lien_chieu	Phường	50612	phuong lien chieu lien chieu lien chieu da nang 50612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.511953
20200	VN	48	Hoà Khánh	Hoa Khanh	Phường Hoà Khánh	Hoa Khanh Ward	hoa_khanh	Phường	50613	phuong hoa khanh hoa khanh hoa khanh da nang 50613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512035
20209	VN	48	Thanh Khê	Thanh Khe	Phường Thanh Khê	Thanh Khe Ward	thanh_khe	Phường	50316	phuong thanh khe thanh khe thanh khe da nang 50316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512112
20242	VN	48	Hải Châu	Hai Chau	Phường Hải Châu	Hai Chau Ward	hai_chau	Phường	50206	phuong hai chau hai chau hai chau da nang 50206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512189
20257	VN	48	Hoà Cường	Hoa Cuong	Phường Hoà Cường	Hoa Cuong Ward	hoa_cuong	Phường	50219	phuong hoa cuong hoa cuong hoa cuong da nang 50219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512271
20260	VN	48	Cẩm Lệ	Cam Le	Phường Cẩm Lệ	Cam Le Ward	cam_le	Phường	50712	phuong cam le cam le cam le da nang 50712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512343
20263	VN	48	Sơn Trà	Son Tra	Phường Sơn Trà	Son Tra Ward	son_tra	Phường	50414	phuong son tra son tra son tra da nang 50414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512412
20275	VN	48	An Hải	An Hai	Phường An Hải	An Hai Ward	an_hai	Phường	50413	phuong an hai an hai an hai da nang 50413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512485
20285	VN	48	Ngũ Hành Sơn	Ngu Hanh Son	Phường Ngũ Hành Sơn	Ngu Hanh Son Ward	ngu_hanh_son	Phường	50510	phuong ngu hanh son ngu hanh son ngu hanh son da nang 50510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512558
20305	VN	48	An Khê	An Khe	Phường An Khê	An Khe Ward	an_khe	Phường	50309	phuong an khe an khe an khe da nang 50309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512634
20308	VN	48	Bà Nà	Ba Na	Xã Bà Nà	Ba Na Commune	ba_na	Xã	50818	xa ba na ba na ba na da nang 50818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512722
20314	VN	48	Hoà Xuân	Hoa Xuan	Phường Hoà Xuân	Hoa Xuan Ward	hoa_xuan	Phường	50707	phuong hoa xuan hoa xuan hoa xuan da nang 50707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51281
20320	VN	48	Hoà Vang	Hoa Vang	Xã Hoà Vang	Hoa Vang Commune	hoa_vang	Xã	50817	xa hoa vang hoa vang hoa vang da nang 50817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.512912
20332	VN	48	Hoà Tiến	Hoa Tien	Xã Hoà Tiến	Hoa Tien Commune	hoa_tien	Xã	50814	xa hoa tien hoa tien hoa tien da nang 50814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513015
20333	VN	48	Hoàng Sa	Paracel	Đặc khu Hoàng Sa	Paracel Special administrative region	hoang_sa	Đặc khu	50906	dac khu hoang sa hoang sa paracel da nang 50906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513093
20335	VN	48	Bàn Thạch	Ban Thach	Phường Bàn Thạch	Ban Thach Ward	ban_thach	Phường	51121	phuong ban thach ban thach ban thach da nang 51121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513172
20341	VN	48	Tam Kỳ	Tam Ky	Phường Tam Kỳ	Tam Ky Ward	tam_ky	Phường	51119	phuong tam ky tam ky tam ky da nang 51119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513245
20350	VN	48	Hương Trà	Huong Tra	Phường Hương Trà	Huong Tra Ward	huong_tra	Phường	51122	phuong huong tra huong tra huong tra da nang 51122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513324
20356	VN	48	Quảng Phú	Quang Phu	Phường Quảng Phú	Quang Phu Ward	quang_phu	Phường	51120	phuong quang phu quang phu quang phu da nang 51120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513421
20364	VN	48	Chiên Đàn	Chien Dan	Xã Chiên Đàn	Chien Dan Commune	chien_dan	Xã	52718	xa chien dan chien dan chien dan da nang 52718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513511
20380	VN	48	Tây Hồ	Tay Ho	Xã Tây Hồ	Tay Ho Commune	tay_ho	Xã	52717	xa tay ho tay ho tay ho da nang 52717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513586
20392	VN	48	Phú Ninh	Phu Ninh	Xã Phú Ninh	Phu Ninh Commune	phu_ninh	Xã	52719	xa phu ninh phu ninh phu ninh da nang 52719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513663
20401	VN	48	Hội An Tây	Hoi An Tay	Phường Hội An Tây	Hoi An Tay Ward	hoi_an_tay	Phường	51321	phuong hoi an tay hoi an tay hoi an tay da nang 51321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513736
20410	VN	48	Hội An	Hoi An	Phường Hội An	Hoi An Ward	hoi_an	Phường	51319	phuong hoi an hoi an hoi an da nang 51319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513819
20413	VN	48	Hội An Đông	Hoi An Dong	Phường Hội An Đông	Hoi An Dong Ward	hoi_an_dong	Phường	51320	phuong hoi an dong hoi an dong hoi an dong da nang 51320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513898
20434	VN	48	Tân Hiệp	Tan Hiep	Xã Tân Hiệp	Tan Hiep Commune	tan_hiep	Xã	51318	xa tan hiep tan hiep tan hiep da nang 51318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.513985
20443	VN	48	Hùng Sơn	Hung Son	Xã Hùng Sơn	Hung Son Commune	hung_son	Xã	51817	xa hung son hung son hung son da nang 51817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514059
20455	VN	48	Tây Giang	Tay Giang	Xã Tây Giang	Tay Giang Commune	tay_giang	Xã	51816	xa tay giang tay giang tay giang da nang 51816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514156
20458	VN	48	Avương	Avuong	Xã Avương	Avuong Commune	avuong	Xã	51807	xa avuong avuong avuong da nang 51807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514248
20467	VN	48	Đông Giang	Dong Giang	Xã Đông Giang	Dong Giang Commune	dong_giang	Xã	51717	xa dong giang dong giang dong giang da nang 51717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514319
20476	VN	48	Sông Kôn	Song Kon	Xã Sông Kôn	Song Kon Commune	song_kon	Xã	51708	xa song kon song kon song kon da nang 51708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514394
20485	VN	48	Sông Vàng	Song Vang	Xã Sông Vàng	Song Vang Commune	song_vang	Xã	51718	xa song vang song vang song vang da nang 51718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514481
20494	VN	48	Bến Hiên	Ben Hien	Xã Bến Hiên	Ben Hien Commune	ben_hien	Xã	51719	xa ben hien ben hien ben hien da nang 51719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514554
20500	VN	48	Đại Lộc	Dai Loc	Xã Đại Lộc	Dai Loc Commune	dai_loc	Xã	51624	xa dai loc dai loc dai loc da nang 51624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514675
20506	VN	48	Thượng Đức	Thuong Duc	Xã Thượng Đức	Thuong Duc Commune	thuong_duc	Xã	51626	xa thuong duc thuong duc thuong duc da nang 51626	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514773
20515	VN	48	Hà Nha	Ha Nha	Xã Hà Nha	Ha Nha Commune	ha_nha	Xã	51625	xa ha nha ha nha ha nha da nang 51625	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514853
20539	VN	48	Vu Gia	Vu Gia	Xã Vu Gia	Vu Gia Commune	vu_gia	Xã	51627	xa vu gia vu gia vu gia da nang 51627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.514931
20542	VN	48	Phú Thuận	Phu Thuan	Xã Phú Thuận	Phu Thuan Commune	phu_thuan	Xã	51628	xa phu thuan phu thuan phu thuan da nang 51628	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515016
20551	VN	48	Điện Bàn	Dien Ban	Phường Điện Bàn	Dien Ban Ward	dien_ban	Phường	51426	phuong dien ban dien ban dien ban da nang 51426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515087
20557	VN	48	Điện Bàn Bắc	Dien Ban Bac	Phường Điện Bàn Bắc	Dien Ban Bac Ward	dien_ban_bac	Phường	51429	phuong dien ban bac dien ban bac dien ban bac da nang 51429	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515157
20569	VN	48	Điện Bàn Tây	Dien Ban Tay	Xã Điện Bàn Tây	Dien Ban Tay Commune	dien_ban_tay	Xã	51430	xa dien ban tay dien ban tay dien ban tay da nang 51430	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515229
20575	VN	48	An Thắng	An Thang	Phường An Thắng	An Thang Ward	an_thang	Phường	51428	phuong an thang an thang an thang da nang 51428	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515299
20579	VN	48	Điện Bàn Đông	Dien Ban Dong	Phường Điện Bàn Đông	Dien Ban Dong Ward	dien_ban_dong	Phường	51427	phuong dien ban dong dien ban dong dien ban dong da nang 51427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515368
20587	VN	48	Gò Nổi	Go Noi	Xã Gò Nổi	Go Noi Commune	go_noi	Xã	51431	xa go noi go noi go noi da nang 51431	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515438
20599	VN	48	Nam Phước	Nam Phuoc	Xã Nam Phước	Nam Phuoc Commune	nam_phuoc	Xã	51506	xa nam phuoc nam phuoc nam phuoc da nang 51506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515546
20611	VN	48	Thu Bồn	Thu Bon	Xã Thu Bồn	Thu Bon Commune	thu_bon	Xã	51521	xa thu bon thu bon thu bon da nang 51521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.515843
20623	VN	48	Duy Xuyên	Duy Xuyen	Xã Duy Xuyên	Duy Xuyen Commune	duy_xuyen	Xã	51520	xa duy xuyen duy xuyen duy xuyen da nang 51520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.516089
20635	VN	48	Duy Nghĩa	Duy Nghia	Xã Duy Nghĩa	Duy Nghia Commune	duy_nghia	Xã	51510	xa duy nghia duy nghia duy nghia da nang 51510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51626
20641	VN	48	Quế Sơn	Que Son	Xã Quế Sơn	Que Son Commune	que_son	Xã	52121	xa que son que son que son da nang 52121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51647
20650	VN	48	Xuân Phú	Xuan Phu	Xã Xuân Phú	Xuan Phu Commune	xuan_phu	Xã	52120	xa xuan phu xuan phu xuan phu da nang 52120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.516734
20656	VN	48	Nông Sơn	Nong Son	Xã Nông Sơn	Nong Son Commune	nong_son	Xã	52123	xa nong son nong son nong son da nang 52123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.516861
20662	VN	48	Quế Sơn Trung	Que Son Trung	Xã Quế Sơn Trung	Que Son Trung Commune	que_son_trung	Xã	52122	xa que son trung que son trung que son trung da nang 52122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.516941
20669	VN	48	Quế Phước	Que Phuoc	Xã Quế Phước	Que Phuoc Commune	que_phuoc	Xã	52124	xa que phuoc que phuoc que phuoc da nang 52124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517017
20695	VN	48	Thạnh Mỹ	Thanh My	Xã Thạnh Mỹ	Thanh My Commune	thanh_my	Xã	51906	xa thanh my thanh my thanh my da nang 51906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517106
20698	VN	48	La Êê	La Ee	Xã La Êê	La Ee Commune	la_ee	Xã	51909	xa la ee la ee la ee da nang 51909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517187
20704	VN	48	La Dêê	La Dee	Xã La Dêê	La Dee Commune	la_dee	Xã	51911	xa la dee la dee la dee da nang 51911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517257
20707	VN	48	Nam Giang	Nam Giang	Xã Nam Giang	Nam Giang Commune	nam_giang	Xã	51919	xa nam giang nam giang nam giang da nang 51919	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517338
20710	VN	48	Bến Giằng	Ben Giang	Xã Bến Giằng	Ben Giang Commune	ben_giang	Xã	51918	xa ben giang ben giang ben giang da nang 51918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517417
20716	VN	48	Đắc Pring	Dac Pring	Xã Đắc Pring	Dac Pring Commune	dac_pring	Xã	51915	xa dac pring dac pring dac pring da nang 51915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517495
20722	VN	48	Khâm Đức	Kham Duc	Xã Khâm Đức	Kham Duc Commune	kham_duc	Xã	52306	xa kham duc kham duc kham duc da nang 52306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517577
20728	VN	48	Phước Hiệp	Phuoc Hiep	Xã Phước Hiệp	Phuoc Hiep Commune	phuoc_hiep	Xã	52317	xa phuoc hiep phuoc hiep phuoc hiep da nang 52317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517657
20734	VN	48	Phước Năng	Phuoc Nang	Xã Phước Năng	Phuoc Nang Commune	phuoc_nang	Xã	52309	xa phuoc nang phuoc nang phuoc nang da nang 52309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517728
20740	VN	48	Phước Chánh	Phuoc Chanh	Xã Phước Chánh	Phuoc Chanh Commune	phuoc_chanh	Xã	52311	xa phuoc chanh phuoc chanh phuoc chanh da nang 52311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51782
20752	VN	48	Phước Thành	Phuoc Thanh	Xã Phước Thành	Phuoc Thanh Commune	phuoc_thanh	Xã	52314	xa phuoc thanh phuoc thanh phuoc thanh da nang 52314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517901
20767	VN	48	Việt An	Viet An	Xã Việt An	Viet An Commune	viet_an	Xã	52219	xa viet an viet an viet an da nang 52219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.517977
20770	VN	48	Phước Trà	Phuoc Tra	Xã Phước Trà	Phuoc Tra Commune	phuoc_tra	Xã	52214	xa phuoc tra phuoc tra phuoc tra da nang 52214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518056
20779	VN	48	Hiệp Đức	Hiep Duc	Xã Hiệp Đức	Hiep Duc Commune	hiep_duc	Xã	52218	xa hiep duc hiep duc hiep duc da nang 52218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518133
20791	VN	48	Thăng Bình	Thang Binh	Xã Thăng Bình	Thang Binh Commune	thang_binh	Xã	51228	xa thang binh thang binh thang binh da nang 51228	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518209
20794	VN	48	Thăng An	Thang An	Xã Thăng An	Thang An Commune	thang_an	Xã	51229	xa thang an thang an thang an da nang 51229	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51828
20818	VN	48	Đồng Dương	Dong Duong	Xã Đồng Dương	Dong Duong Commune	dong_duong	Xã	51233	xa dong duong dong duong dong duong da nang 51233	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518356
20827	VN	48	Thăng Phú	Thang Phu	Xã Thăng Phú	Thang Phu Commune	thang_phu	Xã	51232	xa thang phu thang phu thang phu da nang 51232	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518426
20836	VN	48	Thăng Trường	Thang Truong	Xã Thăng Trường	Thang Truong Commune	thang_truong	Xã	51230	xa thang truong thang truong thang truong da nang 51230	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518502
20848	VN	48	Thăng Điền	Thang Dien	Xã Thăng Điền	Thang Dien Commune	thang_dien	Xã	51231	xa thang dien thang dien thang dien da nang 51231	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518578
20854	VN	48	Tiên Phước	Tien Phuoc	Xã Tiên Phước	Tien Phuoc Commune	tien_phuoc	Xã	52622	xa tien phuoc tien phuoc tien phuoc da nang 52622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518661
20857	VN	48	Sơn Cẩm Hà	Son Cam Ha	Xã Sơn Cẩm Hà	Son Cam Ha Commune	son_cam_ha	Xã	52624	xa son cam ha son cam ha son cam ha da nang 52624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518739
20875	VN	48	Lãnh Ngọc	Lanh Ngoc	Xã Lãnh Ngọc	Lanh Ngoc Commune	lanh_ngoc	Xã	52621	xa lanh ngoc lanh ngoc lanh ngoc da nang 52621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.51882
20878	VN	48	Thạnh Bình	Thanh Binh	Xã Thạnh Bình	Thanh Binh Commune	thanh_binh	Xã	52623	xa thanh binh thanh binh thanh binh da nang 52623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518899
20900	VN	48	Trà My	Tra My	Xã Trà My	Tra My Commune	tra_my	Xã	52506	xa tra my tra my tra my da nang 52506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.518978
20908	VN	48	Trà Liên	Tra Lien	Xã Trà Liên	Tra Lien Commune	tra_lien	Xã	52519	xa tra lien tra lien tra lien da nang 52519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519052
20920	VN	48	Trà Đốc	Tra Doc	Xã Trà Đốc	Tra Doc Commune	tra_doc	Xã	52509	xa tra doc tra doc tra doc da nang 52509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519128
20923	VN	48	Trà Tân	Tra Tan	Xã Trà Tân	Tra Tan Commune	tra_tan	Xã	52511	xa tra tan tra tan tra tan da nang 52511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5192
20929	VN	48	Trà Giáp	Tra Giap	Xã Trà Giáp	Tra Giap Commune	tra_giap	Xã	52517	xa tra giap tra giap tra giap da nang 52517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519271
20938	VN	48	Trà Leng	Tra Leng	Xã Trà Leng	Tra Leng Commune	tra_leng	Xã	52409	xa tra leng tra leng tra leng da nang 52409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519344
20941	VN	48	Trà Tập	Tra Tap	Xã Trà Tập	Tra Tap Commune	tra_tap	Xã	52407	xa tra tap tra tap tra tap da nang 52407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519423
20944	VN	48	Nam Trà My	Nam Tra My	Xã Nam Trà My	Nam Tra My Commune	nam_tra_my	Xã	52416	xa nam tra my nam tra my nam tra my da nang 52416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519496
20950	VN	48	Trà Linh	Tra Linh	Xã Trà Linh	Tra Linh Commune	tra_linh	Xã	52410	xa tra linh tra linh tra linh da nang 52410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519566
20959	VN	48	Trà Vân	Tra Van	Xã Trà Vân	Tra Van Commune	tra_van	Xã	52414	xa tra van tra van tra van da nang 52414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519639
20965	VN	48	Núi Thành	Nui Thanh	Xã Núi Thành	Nui Thanh Commune	nui_thanh	Xã	52806	xa nui thanh nui thanh nui thanh da nang 52806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519712
20971	VN	48	Tam Xuân	Tam Xuan	Xã Tam Xuân	Tam Xuan Commune	tam_xuan	Xã	52826	xa tam xuan tam xuan tam xuan da nang 52826	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519801
20977	VN	48	Đức Phú	Duc Phu	Xã Đức Phú	Duc Phu Commune	duc_phu	Xã	52825	xa duc phu duc phu duc phu da nang 52825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519896
20984	VN	48	Tam Anh	Tam Anh	Xã Tam Anh	Tam Anh Commune	tam_anh	Xã	52824	xa tam anh tam anh tam anh da nang 52824	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.519976
20992	VN	48	Tam Hải	Tam Hai	Xã Tam Hải	Tam Hai Commune	tam_hai	Xã	52809	xa tam hai tam hai tam hai da nang 52809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520049
21004	VN	48	Tam Mỹ	Tam My	Xã Tam Mỹ	Tam My Commune	tam_my	Xã	52823	xa tam my tam my tam my da nang 52823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520125
21025	VN	51	Cẩm Thành	Cam Thanh	Phường Cẩm Thành	Cam Thanh Ward	cam_thanh	Phường	53129	phuong cam thanh cam thanh cam thanh quang ngai 53129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520195
21028	VN	51	Nghĩa Lộ	Nghia Lo	Phường Nghĩa Lộ	Nghia Lo Ward	nghia_lo	Phường	53114	phuong nghia lo nghia lo nghia lo quang ngai 53114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520265
21034	VN	51	An Phú	An Phu	Xã An Phú	An Phu Commune	an_phu	Xã	53122	xa an phu an phu an phu quang ngai 53122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520416
21040	VN	51	Bình Sơn	Binh Son	Xã Bình Sơn	Binh Son Commune	binh_son	Xã	53331	xa binh son binh son binh son quang ngai 53331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520559
21061	VN	51	Vạn Tường	Van Tuong	Xã Vạn Tường	Van Tuong Commune	van_tuong	Xã	53332	xa van tuong van tuong van tuong quang ngai 53332	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520636
21085	VN	51	Bình Minh	Binh Minh	Xã Bình Minh	Binh Minh Commune	binh_minh	Xã	53322	xa binh minh binh minh binh minh quang ngai 53322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520714
21100	VN	51	Bình Chương	Binh Chuong	Xã Bình Chương	Binh Chuong Commune	binh_chuong	Xã	53312	xa binh chuong binh chuong binh chuong quang ngai 53312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520786
21109	VN	51	Đông Sơn	Dong Son	Xã Đông Sơn	Dong Son Commune	dong_son	Xã	53333	xa dong son dong son dong son quang ngai 53333	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520856
21115	VN	51	Trà Bồng	Tra Bong	Xã Trà Bồng	Tra Bong Commune	tra_bong	Xã	53416	xa tra bong tra bong tra bong quang ngai 53416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520926
21124	VN	51	Thanh Bồng	Thanh Bong	Xã Thanh Bồng	Thanh Bong Commune	thanh_bong	Xã	53420	xa thanh bong thanh bong thanh bong quang ngai 53420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.520999
21127	VN	51	Đông Trà Bồng	Dong Tra Bong	Xã Đông Trà Bồng	Dong Tra Bong Commune	dong_tra_bong	Xã	53417	xa dong tra bong dong tra bong dong tra bong quang ngai 53417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521067
21136	VN	51	Cà Đam	Ca Dam	Xã Cà Đam	Ca Dam Commune	ca_dam	Xã	53418	xa ca dam ca dam ca dam quang ngai 53418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521135
21154	VN	51	Tây Trà	Tay Tra	Xã Tây Trà	Tay Tra Commune	tay_tra	Xã	53419	xa tay tra tay tra tay tra quang ngai 53419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52121
21157	VN	51	Tây Trà Bồng	Tay Tra Bong	Xã Tây Trà Bồng	Tay Tra Bong Commune	tay_tra_bong	Xã	53421	xa tay tra bong tay tra bong tay tra bong quang ngai 53421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521279
21172	VN	51	Trương Quang Trọng	Truong Quang Trong	Phường Trương Quang Trọng	Truong Quang Trong Ward	truong_quang_trong	Phường	53111	phuong truong quang trong truong quang trong truong quang trong quang ngai 53111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521349
21181	VN	51	Thọ Phong	Tho Phong	Xã Thọ Phong	Tho Phong Commune	tho_phong	Xã	53220	xa tho phong tho phong tho phong quang ngai 53220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521419
21196	VN	51	Trường Giang	Truong Giang	Xã Trường Giang	Truong Giang Commune	truong_giang	Xã	53218	xa truong giang truong giang truong giang quang ngai 53218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52149
21205	VN	51	Ba Gia	Ba Gia	Xã Ba Gia	Ba Gia Commune	ba_gia	Xã	53219	xa ba gia ba gia ba gia quang ngai 53219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521561
21211	VN	51	Tịnh Khê	Tinh Khe	Xã Tịnh Khê	Tinh Khe Commune	tinh_khe	Xã	53125	xa tinh khe tinh khe tinh khe quang ngai 53125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521632
21220	VN	51	Sơn Tịnh	Son Tinh	Xã Sơn Tịnh	Son Tinh Commune	son_tinh	Xã	53217	xa son tinh son tinh son tinh quang ngai 53217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521702
21235	VN	51	Tư Nghĩa	Tu Nghia	Xã Tư Nghĩa	Tu Nghia Commune	tu_nghia	Xã	53921	xa tu nghia tu nghia tu nghia quang ngai 53921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521822
21238	VN	51	Vệ Giang	Ve Giang	Xã Vệ Giang	Ve Giang Commune	ve_giang	Xã	53922	xa ve giang ve giang ve giang quang ngai 53922	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.521954
21244	VN	51	Trà Giang	Tra Giang	Xã Trà Giang	Tra Giang Commune	tra_giang	Xã	53924	xa tra giang tra giang tra giang quang ngai 53924	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522066
21250	VN	51	Nghĩa Giang	Nghia Giang	Xã Nghĩa Giang	Nghia Giang Commune	nghia_giang	Xã	53923	xa nghia giang nghia giang nghia giang quang ngai 53923	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522141
21289	VN	51	Sơn Hà	Son Ha	Xã Sơn Hà	Son Ha Commune	son_ha	Xã	53820	xa son ha son ha son ha quang ngai 53820	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522213
21292	VN	51	Sơn Hạ	Son Ha	Xã Sơn Hạ	Son Ha Commune	son_ha	Xã	53815	xa son ha son ha son ha quang ngai 53815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522282
21307	VN	51	Sơn Linh	Son Linh	Xã Sơn Linh	Son Linh Commune	son_linh	Xã	53813	xa son linh son linh son linh quang ngai 53813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522381
21319	VN	51	Sơn Thuỷ	Son Thuy	Xã Sơn Thuỷ	Son Thuy Commune	son_thuy	Xã	53817	xa son thuy son thuy son thuy quang ngai 53817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522502
21325	VN	51	Sơn Kỳ	Son Ky	Xã Sơn Kỳ	Son Ky Commune	son_ky	Xã	53818	xa son ky son ky son ky quang ngai 53818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522592
21334	VN	51	Sơn Tây Thượng	Son Tay Thuong	Xã Sơn Tây Thượng	Son Tay Thuong Commune	son_tay_thuong	Xã	53616	xa son tay thuong son tay thuong son tay thuong quang ngai 53616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522691
21340	VN	51	Sơn Tây	Son Tay	Xã Sơn Tây	Son Tay Commune	son_tay	Xã	53615	xa son tay son tay son tay quang ngai 53615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.522788
21343	VN	51	Sơn Tây Hạ	Son Tay Ha	Xã Sơn Tây Hạ	Son Tay Ha Commune	son_tay_ha	Xã	53617	xa son tay ha son tay ha son tay ha quang ngai 53617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523042
21349	VN	51	Sơn Mai	Son Mai	Xã Sơn Mai	Son Mai Commune	son_mai	Xã	53712	xa son mai son mai son mai quang ngai 53712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52312
21361	VN	51	Minh Long	Minh Long	Xã Minh Long	Minh Long Commune	minh_long	Xã	53711	xa minh long minh long minh long quang ngai 53711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523193
21364	VN	51	Nghĩa Hành	Nghia Hanh	Xã Nghĩa Hành	Nghia Hanh Commune	nghia_hanh	Xã	54018	xa nghia hanh nghia hanh nghia hanh quang ngai 54018	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523293
21370	VN	51	Phước Giang	Phuoc Giang	Xã Phước Giang	Phuoc Giang Commune	phuoc_giang	Xã	54021	xa phuoc giang phuoc giang phuoc giang quang ngai 54021	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523365
21385	VN	51	Đình Cương	Dinh Cuong	Xã Đình Cương	Dinh Cuong Commune	dinh_cuong	Xã	54019	xa dinh cuong dinh cuong dinh cuong quang ngai 54019	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523439
21388	VN	51	Thiện Tín	Thien Tin	Xã Thiện Tín	Thien Tin Commune	thien_tin	Xã	54020	xa thien tin thien tin thien tin quang ngai 54020	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523514
21400	VN	51	Mộ Đức	Mo Duc	Xã Mộ Đức	Mo Duc Commune	mo_duc	Xã	54119	xa mo duc mo duc mo duc quang ngai 54119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523604
21409	VN	51	Long Phụng	Long Phung	Xã Long Phụng	Long Phung Commune	long_phung	Xã	54120	xa long phung long phung long phung quang ngai 54120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523687
21421	VN	51	Mỏ Cày	Mo Cay	Xã Mỏ Cày	Mo Cay Commune	mo_cay	Xã	54121	xa mo cay mo cay mo cay quang ngai 54121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523781
21433	VN	51	Lân Phong	Lan Phong	Xã Lân Phong	Lan Phong Commune	lan_phong	Xã	54122	xa lan phong lan phong lan phong quang ngai 54122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523897
21439	VN	51	Đức Phổ	Duc Pho	Phường Đức Phổ	Duc Pho Ward	duc_pho	Phường	54321	phuong duc pho duc pho duc pho quang ngai 54321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.523985
21451	VN	51	Trà Câu	Tra Cau	Phường Trà Câu	Tra Cau Ward	tra_cau	Phường	54322	phuong tra cau tra cau tra cau quang ngai 54322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524059
21457	VN	51	Nguyễn Nghiêm	Nguyen Nghiem	Xã Nguyễn Nghiêm	Nguyen Nghiem Commune	nguyen_nghiem	Xã	54323	xa nguyen nghiem nguyen nghiem nguyen nghiem quang ngai 54323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524146
21472	VN	51	Khánh Cường	Khanh Cuong	Xã Khánh Cường	Khanh Cuong Commune	khanh_cuong	Xã	54324	xa khanh cuong khanh cuong khanh cuong quang ngai 54324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524227
21478	VN	51	Sa Huỳnh	Sa Huynh	Phường Sa Huỳnh	Sa Huynh Ward	sa_huynh	Phường	54325	phuong sa huynh sa huynh sa huynh quang ngai 54325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524298
21484	VN	51	Ba Tơ	Ba To	Xã Ba Tơ	Ba To Commune	ba_to	Xã	54206	xa ba to ba to ba to quang ngai 54206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524372
21490	VN	51	Ba Vinh	Ba Vinh	Xã Ba Vinh	Ba Vinh Commune	ba_vinh	Xã	54216	xa ba vinh ba vinh ba vinh quang ngai 54216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524448
21496	VN	51	Ba Động	Ba Dong	Xã Ba Động	Ba Dong Commune	ba_dong	Xã	54214	xa ba dong ba dong ba dong quang ngai 54214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524532
21499	VN	51	Ba Dinh	Ba Dinh	Xã Ba Dinh	Ba Dinh Commune	ba_dinh	Xã	54209	xa ba dinh ba dinh ba dinh quang ngai 54209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524658
21520	VN	51	Đặng Thuỳ Trâm	Dang Thuy Tram	Xã Đặng Thuỳ Trâm	Dang Thuy Tram Commune	dang_thuy_tram	Xã	54226	xa dang thuy tram dang thuy tram dang thuy tram quang ngai 54226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.524769
21523	VN	51	Ba Tô	Ba To	Xã Ba Tô	Ba To Commune	ba_to	Xã	54222	xa ba to ba to ba to quang ngai 54222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52489
21529	VN	51	Ba Vì	Ba Vi	Xã Ba Vì	Ba Vi Commune	ba_vi	Xã	54221	xa ba vi ba vi ba vi quang ngai 54221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525023
21538	VN	51	Ba Xa	Ba Xa	Xã Ba Xa	Ba Xa Commune	ba_xa	Xã	54223	xa ba xa ba xa ba xa quang ngai 54223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525116
21548	VN	51	Lý Sơn	Ly Son	Đặc khu Lý Sơn	Ly Son Special administrative region	ly_son	Đặc khu	54409	dac khu ly son ly son ly son quang ngai 54409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525192
23284	VN	51	Đăk Cấm	Dak Cam	Phường Đăk Cấm	Dak Cam Ward	dak_cam	Phường	60118	phuong dak cam dak cam dak cam quang ngai 60118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525271
23293	VN	51	Kon Tum	Kon Tum	Phường Kon Tum	Kon Tum Ward	kon_tum	Phường	60127	phuong kon tum kon tum kon tum quang ngai 60127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525351
23302	VN	51	Đăk Bla	Dak Bla	Phường Đăk Bla	Dak Bla Ward	dak_bla	Phường	60128	phuong dak bla dak bla dak bla quang ngai 60128	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525422
23317	VN	51	Ngọk Bay	Ngok Bay	Xã Ngọk Bay	Ngok Bay Commune	ngok_bay	Xã	60120	xa ngok bay ngok bay ngok bay quang ngai 60120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525495
23326	VN	51	Ia Chim	Ia Chim	Xã Ia Chim	Ia Chim Commune	ia_chim	Xã	60124	xa ia chim ia chim ia chim quang ngai 60124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525568
23332	VN	51	Đăk Rơ Wa	Dak Ro Wa	Xã Đăk Rơ Wa	Dak Ro Wa Commune	dak_ro_wa	Xã	60116	xa dak ro wa dak ro wa dak ro wa quang ngai 60116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525642
23341	VN	51	Đăk Pék	Dak Pek	Xã Đăk Pék	Dak Pek Commune	dak_pek	Xã	60414	xa dak pek dak pek dak pek quang ngai 60414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525733
23344	VN	51	Đăk Plô	Dak Plo	Xã Đăk Plô	Dak Plo Commune	dak_plo	Xã	60412	xa dak plo dak plo dak plo quang ngai 60412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525821
23356	VN	51	Xốp	Xop	Xã Xốp	Xop Commune	xop	Xã	60407	xa xop xop xop quang ngai 60407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525902
23365	VN	51	Ngọc Linh	Ngoc Linh	Xã Ngọc Linh	Ngoc Linh Commune	ngoc_linh	Xã	60408	xa ngoc linh ngoc linh ngoc linh quang ngai 60408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.525985
23368	VN	51	Đăk Long	Dak Long	Xã Đăk Long	Dak Long Commune	dak_long	Xã	60417	xa dak long dak long dak long quang ngai 60417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526066
23374	VN	51	Đăk Môn	Dak Mon	Xã Đăk Môn	Dak Mon Commune	dak_mon	Xã	60416	xa dak mon dak mon dak mon quang ngai 60416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526141
23377	VN	51	Bờ Y	Bo Y	Xã Bờ Y	Bo Y Commune	bo_y	Xã	60514	xa bo y bo y bo y quang ngai 60514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526266
23383	VN	51	Dục Nông	Duc Nong	Xã Dục Nông	Duc Nong Commune	duc_nong	Xã	60515	xa duc nong duc nong duc nong quang ngai 60515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526366
23392	VN	51	Sa Loong	Sa Loong	Xã Sa Loong	Sa Loong Commune	sa_loong	Xã	60513	xa sa loong sa loong sa loong quang ngai 60513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526461
23401	VN	51	Đăk Tô	Dak To	Xã Đăk Tô	Dak To Commune	dak_to	Xã	60656	xa dak to dak to dak to quang ngai 60656	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526544
23416	VN	51	Đăk Sao	Dak Sao	Xã Đăk Sao	Dak Sao Commune	dak_sao	Xã	60313	xa dak sao dak sao dak sao quang ngai 60313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52664
23419	VN	51	Đăk Tờ Kan	Dak To Kan	Xã Đăk Tờ Kan	Dak To Kan Commune	dak_to_kan	Xã	60316	xa dak to kan dak to kan dak to kan quang ngai 60316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526719
23425	VN	51	Tu Mơ Rông	Tu Mo Rong	Xã Tu Mơ Rông	Tu Mo Rong Commune	tu_mo_rong	Xã	60307	xa tu mo rong tu mo rong tu mo rong quang ngai 60307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526803
23428	VN	51	Ngọk Tụ	Ngok Tu	Xã Ngọk Tụ	Ngok Tu Commune	ngok_tu	Xã	60661	xa ngok tu ngok tu ngok tu quang ngai 60661	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52688
23430	VN	51	Kon Đào	Kon Dao	Xã Kon Đào	Kon Dao Commune	kon_dao	Xã	60657	xa kon dao kon dao kon dao quang ngai 60657	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.526963
23446	VN	51	Măng Ri	Mang Ri	Xã Măng Ri	Mang Ri Commune	mang_ri	Xã	60311	xa mang ri mang ri mang ri quang ngai 60311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527039
23455	VN	51	Măng Bút	Mang But	Xã Măng Bút	Mang But Commune	mang_but	Xã	60262	xa mang but mang but mang but quang ngai 60262	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52715
23473	VN	51	Măng Đen	Mang Den	Xã Măng Đen	Mang Den Commune	mang_den	Xã	60256	xa mang den mang den mang den quang ngai 60256	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527256
23476	VN	51	Kon Plông	Kon Plong	Xã Kon Plông	Kon Plong Commune	kon_plong	Xã	60265	xa kon plong kon plong kon plong quang ngai 60265	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5274
23479	VN	51	Đăk Rve	Dak Rve	Xã Đăk Rve	Dak Rve Commune	dak_rve	Xã	60206	xa dak rve dak rve dak rve quang ngai 60206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527513
23485	VN	51	Đăk Kôi	Dak Koi	Xã Đăk Kôi	Dak Koi Commune	dak_koi	Xã	60207	xa dak koi dak koi dak koi quang ngai 60207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527589
23497	VN	51	Kon Braih	Kon Braih	Xã Kon Braih	Kon Braih Commune	kon_braih	Xã	60213	xa kon braih kon braih kon braih quang ngai 60213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527662
23500	VN	51	Đăk Hà	Dak Ha	Xã Đăk Hà	Dak Ha Commune	dak_ha	Xã	60606	xa dak ha dak ha dak ha quang ngai 60606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527755
23504	VN	51	Đăk Pxi	Dak Pxi	Xã Đăk Pxi	Dak Pxi Commune	dak_pxi	Xã	60608	xa dak pxi dak pxi dak pxi quang ngai 60608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.527847
23510	VN	51	Đăk Ui	Dak Ui	Xã Đăk Ui	Dak Ui Commune	dak_ui	Xã	60609	xa dak ui dak ui dak ui quang ngai 60609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5285
23512	VN	51	Đăk Mar	Dak Mar	Xã Đăk Mar	Dak Mar Commune	dak_mar	Xã	60612	xa dak mar dak mar dak mar quang ngai 60612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52867
23515	VN	51	Ngọk Réo	Ngok Reo	Xã Ngọk Réo	Ngok Reo Commune	ngok_reo	Xã	60616	xa ngok reo ngok reo ngok reo quang ngai 60616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.528857
23527	VN	51	Sa Thầy	Sa Thay	Xã Sa Thầy	Sa Thay Commune	sa_thay	Xã	60706	xa sa thay sa thay sa thay quang ngai 60706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.528954
23530	VN	51	Rờ Kơi	Ro Koi	Xã Rờ Kơi	Ro Koi Commune	ro_koi	Xã	60710	xa ro koi ro koi ro koi quang ngai 60710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52903
23534	VN	51	Sa Bình	Sa Binh	Xã Sa Bình	Sa Binh Commune	sa_binh	Xã	60714	xa sa binh sa binh sa binh quang ngai 60714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529113
23535	VN	51	Ia Đal	Ia Dal	Xã Ia Đal	Ia Dal Commune	ia_dal	Xã	60808	xa ia dal ia dal ia dal quang ngai 60808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529202
23536	VN	51	Mô Rai	Mo Rai	Xã Mô Rai	Mo Rai Commune	mo_rai	Xã	60711	xa mo rai mo rai mo rai quang ngai 60711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529282
23538	VN	51	Ia Tơi	Ia Toi	Xã Ia Tơi	Ia Toi Commune	ia_toi	Xã	60806	xa ia toi ia toi ia toi quang ngai 60806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529365
23548	VN	51	Ya Ly	Ya Ly	Xã Ya Ly	Ya Ly Commune	ya_ly	Xã	60715	xa ya ly ya ly ya ly quang ngai 60715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.52947
21553	VN	52	Quy Nhơn Bắc	Quy Nhon Bac	Phường Quy Nhơn Bắc	Quy Nhon Bac Ward	quy_nhon_bac	Phường	55129	phuong quy nhon bac quy nhon bac quy nhon bac gia lai 55129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529564
21583	VN	52	Quy Nhơn	Quy Nhon	Phường Quy Nhơn	Quy Nhon Ward	quy_nhon	Phường	55127	phuong quy nhon quy nhon quy nhon gia lai 55127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529641
21589	VN	52	Quy Nhơn Tây	Quy Nhon Tay	Phường Quy Nhơn Tây	Quy Nhon Tay Ward	quy_nhon_tay	Phường	55130	phuong quy nhon tay quy nhon tay quy nhon tay gia lai 55130	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529736
21592	VN	52	Quy Nhơn Nam	Quy Nhon Nam	Phường Quy Nhơn Nam	Quy Nhon Nam Ward	quy_nhon_nam	Phường	55131	phuong quy nhon nam quy nhon nam quy nhon nam gia lai 55131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529818
21601	VN	52	Quy Nhơn Đông	Quy Nhon Dong	Phường Quy Nhơn Đông	Quy Nhon Dong Ward	quy_nhon_dong	Phường	55128	phuong quy nhon dong quy nhon dong quy nhon dong gia lai 55128	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529888
21607	VN	52	Nhơn Châu	Nhon Chau	Xã Nhơn Châu	Nhon Chau Commune	nhon_chau	Xã	55126	xa nhon chau nhon chau nhon chau gia lai 55126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.529959
21609	VN	52	An Lão	An Lao	Xã An Lão	An Lao Commune	an_lao	Xã	55506	xa an lao an lao an lao gia lai 55506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530031
21616	VN	52	An Vinh	An Vinh	Xã An Vinh	An Vinh Commune	an_vinh	Xã	55510	xa an vinh an vinh an vinh gia lai 55510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530104
21622	VN	52	An Toàn	An Toan	Xã An Toàn	An Toan Commune	an_toan	Xã	55514	xa an toan an toan an toan gia lai 55514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530172
21628	VN	52	An Hoà	An Hoa	Xã An Hoà	An Hoa Commune	an_hoa	Xã	55513	xa an hoa an hoa an hoa gia lai 55513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530242
21637	VN	52	Tam Quan	Tam Quan	Phường Tam Quan	Tam Quan Ward	tam_quan	Phường	55417	phuong tam quan tam quan tam quan gia lai 55417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530316
21640	VN	52	Bồng Sơn	Bong Son	Phường Bồng Sơn	Bong Son Ward	bong_son	Phường	55406	phuong bong son bong son bong son gia lai 55406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530392
21655	VN	52	Hoài Nhơn Bắc	Hoai Nhon Bac	Phường Hoài Nhơn Bắc	Hoai Nhon Bac Ward	hoai_nhon_bac	Phường	55425	phuong hoai nhon bac hoai nhon bac hoai nhon bac gia lai 55425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530463
21661	VN	52	Hoài Nhơn Tây	Hoai Nhon Tay	Phường Hoài Nhơn Tây	Hoai Nhon Tay Ward	hoai_nhon_tay	Phường	55426	phuong hoai nhon tay hoai nhon tay hoai nhon tay gia lai 55426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530536
21664	VN	52	Hoài Nhơn	Hoai Nhon	Phường Hoài Nhơn	Hoai Nhon Ward	hoai_nhon	Phường	55423	phuong hoai nhon hoai nhon hoai nhon gia lai 55423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530608
21670	VN	52	Hoài Nhơn Đông	Hoai Nhon Dong	Phường Hoài Nhơn Đông	Hoai Nhon Dong Ward	hoai_nhon_dong	Phường	55424	phuong hoai nhon dong hoai nhon dong hoai nhon dong gia lai 55424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530676
21673	VN	52	Hoài Nhơn Nam	Hoai Nhon Nam	Phường Hoài Nhơn Nam	Hoai Nhon Nam Ward	hoai_nhon_nam	Phường	55427	phuong hoai nhon nam hoai nhon nam hoai nhon nam gia lai 55427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530747
21688	VN	52	Hoài Ân	Hoai An	Xã Hoài Ân	Hoai An Commune	hoai_an	Xã	55621	xa hoai an hoai an hoai an gia lai 55621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530818
21697	VN	52	Ân Hảo	An Hao	Xã Ân Hảo	An Hao Commune	an_hao	Xã	55625	xa an hao an hao an hao gia lai 55625	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530886
21703	VN	52	Vạn Đức	Van Duc	Xã Vạn Đức	Van Duc Commune	van_duc	Xã	55624	xa van duc van duc van duc gia lai 55624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.530955
21715	VN	52	Ân Tường	An Tuong	Xã Ân Tường	An Tuong Commune	an_tuong	Xã	55622	xa an tuong an tuong an tuong gia lai 55622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531024
21727	VN	52	Kim Sơn	Kim Son	Xã Kim Sơn	Kim Son Commune	kim_son	Xã	55623	xa kim son kim son kim son gia lai 55623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531093
21730	VN	52	Phù Mỹ	Phu My	Xã Phù Mỹ	Phu My Commune	phu_my	Xã	55356	xa phu my phu my phu my gia lai 55356	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53121
21733	VN	52	Bình Dương	Binh Duong	Xã Bình Dương	Binh Duong Commune	binh_duong	Xã	55372	xa binh duong binh duong binh duong gia lai 55372	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531436
21739	VN	52	Phù Mỹ Bắc	Phu My Bac	Xã Phù Mỹ Bắc	Phu My Bac Commune	phu_my_bac	Xã	55377	xa phu my bac phu my bac phu my bac gia lai 55377	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531534
21751	VN	52	Phù Mỹ Đông	Phu My Dong	Xã Phù Mỹ Đông	Phu My Dong Commune	phu_my_dong	Xã	55376	xa phu my dong phu my dong phu my dong gia lai 55376	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531628
21757	VN	52	Phù Mỹ Tây	Phu My Tay	Xã Phù Mỹ Tây	Phu My Tay Commune	phu_my_tay	Xã	55378	xa phu my tay phu my tay phu my tay gia lai 55378	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531716
21769	VN	52	An Lương	An Luong	Xã An Lương	An Luong Commune	an_luong	Xã	55375	xa an luong an luong an luong gia lai 55375	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531793
21775	VN	52	Phù Mỹ Nam	Phu My Nam	Xã Phù Mỹ Nam	Phu My Nam Commune	phu_my_nam	Xã	55379	xa phu my nam phu my nam phu my nam gia lai 55379	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53191
21786	VN	52	Vĩnh Thạnh	Vinh Thanh	Xã Vĩnh Thạnh	Vinh Thanh Commune	vinh_thanh	Xã	55706	xa vinh thanh vinh thanh vinh thanh gia lai 55706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.531992
21787	VN	52	Vĩnh Sơn	Vinh Son	Xã Vĩnh Sơn	Vinh Son Commune	vinh_son	Xã	55714	xa vinh son vinh son vinh son gia lai 55714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.532088
21796	VN	52	Vĩnh Thịnh	Vinh Thinh	Xã Vĩnh Thịnh	Vinh Thinh Commune	vinh_thinh	Xã	55707	xa vinh thinh vinh thinh vinh thinh gia lai 55707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.532161
21805	VN	52	Vĩnh Quang	Vinh Quang	Xã Vĩnh Quang	Vinh Quang Commune	vinh_quang	Xã	55711	xa vinh quang vinh quang vinh quang gia lai 55711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.532491
21808	VN	52	Tây Sơn	Tay Son	Xã Tây Sơn	Tay Son Commune	tay_son	Xã	55821	xa tay son tay son tay son gia lai 55821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.532888
21817	VN	52	Bình Hiệp	Binh Hiep	Xã Bình Hiệp	Binh Hiep Commune	binh_hiep	Xã	55824	xa binh hiep binh hiep binh hiep gia lai 55824	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.533154
21820	VN	52	Bình Khê	Binh Khe	Xã Bình Khê	Binh Khe Commune	binh_khe	Xã	55822	xa binh khe binh khe binh khe gia lai 55822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.533453
21829	VN	52	Bình An	Binh An	Xã Bình An	Binh An Commune	binh_an	Xã	55825	xa binh an binh an binh an gia lai 55825	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.533666
21835	VN	52	Bình Phú	Binh Phu	Xã Bình Phú	Binh Phu Commune	binh_phu	Xã	55823	xa binh phu binh phu binh phu gia lai 55823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.533862
21853	VN	52	Phù Cát	Phu Cat	Xã Phù Cát	Phu Cat Commune	phu_cat	Xã	55324	xa phu cat phu cat phu cat gia lai 55324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534021
21859	VN	52	Đề Gi	De Gi	Xã Đề Gi	De Gi Commune	de_gi	Xã	55327	xa de gi de gi de gi gia lai 55327	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534123
21868	VN	52	Hội Sơn	Hoi Son	Xã Hội Sơn	Hoi Son Commune	hoi_son	Xã	55329	xa hoi son hoi son hoi son gia lai 55329	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534305
21871	VN	52	Hoà Hội	Hoa Hoi	Xã Hoà Hội	Hoa Hoi Commune	hoa_hoi	Xã	55328	xa hoa hoi hoa hoi hoa hoi gia lai 55328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53446
21880	VN	52	Cát Tiến	Cat Tien	Xã Cát Tiến	Cat Tien Commune	cat_tien	Xã	55319	xa cat tien cat tien cat tien gia lai 55319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534572
21892	VN	52	Xuân An	Xuan An	Xã Xuân An	Xuan An Commune	xuan_an	Xã	55325	xa xuan an xuan an xuan an gia lai 55325	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534654
21901	VN	52	Ngô Mây	Ngo May	Xã Ngô Mây	Ngo May Commune	ngo_may	Xã	55326	xa ngo may ngo may ngo may gia lai 55326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53473
21907	VN	52	Bình Định	Binh Dinh	Phường Bình Định	Binh Dinh Ward	binh_dinh	Phường	55256	phuong binh dinh binh dinh binh dinh gia lai 55256	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534822
21910	VN	52	An Nhơn	An Nhon	Phường An Nhơn	An Nhon Ward	an_nhon	Phường	55271	phuong an nhon an nhon an nhon gia lai 55271	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534909
21925	VN	52	An Nhơn Bắc	An Nhon Bac	Phường An Nhơn Bắc	An Nhon Bac Ward	an_nhon_bac	Phường	55273	phuong an nhon bac an nhon bac an nhon bac gia lai 55273	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.534993
21934	VN	52	An Nhơn Đông	An Nhon Dong	Phường An Nhơn Đông	An Nhon Dong Ward	an_nhon_dong	Phường	55272	phuong an nhon dong an nhon dong an nhon dong gia lai 55272	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.535084
21940	VN	52	An Nhơn Tây	An Nhon Tay	Xã An Nhơn Tây	An Nhon Tay Commune	an_nhon_tay	Xã	55274	xa an nhon tay an nhon tay an nhon tay gia lai 55274	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53523
21943	VN	52	An Nhơn Nam	An Nhon Nam	Phường An Nhơn Nam	An Nhon Nam Ward	an_nhon_nam	Phường	55275	phuong an nhon nam an nhon nam an nhon nam gia lai 55275	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.535362
21952	VN	52	Tuy Phước	Tuy Phuoc	Xã Tuy Phước	Tuy Phuoc Commune	tuy_phuoc	Xã	55206	xa tuy phuoc tuy phuoc tuy phuoc gia lai 55206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53546
21964	VN	52	Tuy Phước Bắc	Tuy Phuoc Bac	Xã Tuy Phước Bắc	Tuy Phuoc Bac Commune	tuy_phuoc_bac	Xã	55220	xa tuy phuoc bac tuy phuoc bac tuy phuoc bac gia lai 55220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.535602
21970	VN	52	Tuy Phước Đông	Tuy Phuoc Dong	Xã Tuy Phước Đông	Tuy Phuoc Dong Commune	tuy_phuoc_dong	Xã	55219	xa tuy phuoc dong tuy phuoc dong tuy phuoc dong gia lai 55219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.535688
21985	VN	52	Tuy Phước Tây	Tuy Phuoc Tay	Xã Tuy Phước Tây	Tuy Phuoc Tay Commune	tuy_phuoc_tay	Xã	55221	xa tuy phuoc tay tuy phuoc tay tuy phuoc tay gia lai 55221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.535763
21994	VN	52	Vân Canh	Van Canh	Xã Vân Canh	Van Canh Commune	van_canh	Xã	55906	xa van canh van canh van canh gia lai 55906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.535847
21997	VN	52	Canh Liên	Canh Lien	Xã Canh Liên	Canh Lien Commune	canh_lien	Xã	55912	xa canh lien canh lien canh lien gia lai 55912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53595
22006	VN	52	Canh Vinh	Canh Vinh	Xã Canh Vinh	Canh Vinh Commune	canh_vinh	Xã	55911	xa canh vinh canh vinh canh vinh gia lai 55911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536035
23563	VN	52	Diên Hồng	Dien Hong	Phường Diên Hồng	Dien Hong Ward	dien_hong	Phường	61112	phuong dien hong dien hong dien hong gia lai 61112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536122
23575	VN	52	Pleiku	Pleiku	Phường Pleiku	Pleiku Ward	pleiku	Phường	61129	phuong pleiku pleiku pleiku gia lai 61129	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53621
23584	VN	52	Thống Nhất	Thong Nhat	Phường Thống Nhất	Thong Nhat Ward	thong_nhat	Phường	61110	phuong thong nhat thong nhat thong nhat gia lai 61110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53629
23586	VN	52	Hội Phú	Hoi Phu	Phường Hội Phú	Hoi Phu Ward	hoi_phu	Phường	61114	phuong hoi phu hoi phu hoi phu gia lai 61114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536387
23590	VN	52	Biển Hồ	Bien Ho	Xã Biển Hồ	Bien Ho Commune	bien_ho	Xã	61121	xa bien ho bien ho bien ho gia lai 61121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536473
23602	VN	52	An Phú	An Phu	Phường An Phú	An Phu Ward	an_phu	Phường	61118	phuong an phu an phu an phu gia lai 61118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536576
23611	VN	52	Gào	Gao	Xã Gào	Gao Commune	gao	Xã	61126	xa gao gao gao gia lai 61126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536656
23614	VN	52	An Bình	An Binh	Phường An Bình	An Binh Ward	an_binh	Phường	62516	phuong an binh an binh an binh gia lai 62516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536734
23617	VN	52	An Khê	An Khe	Phường An Khê	An Khe Ward	an_khe	Phường	62517	phuong an khe an khe an khe gia lai 62517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536815
23629	VN	52	Cửu An	Cuu An	Xã Cửu An	Cuu An Commune	cuu_an	Xã	62511	xa cuu an cuu an cuu an gia lai 62511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.536895
23638	VN	52	Kbang	Kbang	Xã Kbang	Kbang Commune	kbang	Xã	62606	xa kbang kbang kbang gia lai 62606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537056
23644	VN	52	Đak Rong	Dak Rong	Xã Đak Rong	Dak Rong Commune	dak_rong	Xã	62610	xa dak rong dak rong dak rong gia lai 62610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537234
23647	VN	52	Sơn Lang	Son Lang	Xã Sơn Lang	Son Lang Commune	son_lang	Xã	62609	xa son lang son lang son lang gia lai 62609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537336
23650	VN	52	Krong	Krong	Xã Krong	Krong Commune	krong	Xã	62612	xa krong krong krong gia lai 62612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537433
23668	VN	52	Tơ Tung	To Tung	Xã Tơ Tung	To Tung Commune	to_tung	Xã	62614	xa to tung to tung to tung gia lai 62614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537513
23674	VN	52	Kông Bơ La	Kong Bo La	Xã Kông Bơ La	Kong Bo La Commune	kong_bo_la	Xã	62617	xa kong bo la kong bo la kong bo la gia lai 62617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537607
23677	VN	52	Đak Đoa	Dak Doa	Xã Đak Đoa	Dak Doa Commune	dak_doa	Xã	61206	xa dak doa dak doa dak doa gia lai 61206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537786
23683	VN	52	Đak Sơmei	Dak Somei	Xã Đak Sơmei	Dak Somei Commune	dak_somei	Xã	61212	xa dak somei dak somei dak somei gia lai 61212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.537915
23701	VN	52	Kon Gang	Kon Gang	Xã Kon Gang	Kon Gang Commune	kon_gang	Xã	61210	xa kon gang kon gang kon gang gia lai 61210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53806
23710	VN	52	Ia Băng	Ia Bang	Xã Ia Băng	Ia Bang Commune	ia_bang	Xã	61222	xa ia bang ia bang ia bang gia lai 61222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538207
23714	VN	52	KDang	KDang	Xã KDang	KDang Commune	kdang	Xã	61208	xa kdang kdang kdang gia lai 61208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538307
23722	VN	52	Chư Păh	Chu Pah	Xã Chư Păh	Chu Pah Commune	chu_pah	Xã	61321	xa chu pah chu pah chu pah gia lai 61321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538415
23728	VN	52	Ia Khươl	Ia Khuol	Xã Ia Khươl	Ia Khuol Commune	ia_khuol	Xã	61312	xa ia khuol ia khuol ia khuol gia lai 61312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5385
23734	VN	52	Ia Ly	Ia Ly	Xã Ia Ly	Ia Ly Commune	ia_ly	Xã	61315	xa ia ly ia ly ia ly gia lai 61315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538578
23749	VN	52	Ia Phí	Ia Phi	Xã Ia Phí	Ia Phi Commune	ia_phi	Xã	61314	xa ia phi ia phi ia phi gia lai 61314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.53867
23764	VN	52	Ia Grai	Ia Grai	Xã Ia Grai	Ia Grai Commune	ia_grai	Xã	61419	xa ia grai ia grai ia grai gia lai 61419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538754
23767	VN	52	Ia Hrung	Ia Hrung	Xã Ia Hrung	Ia Hrung Commune	ia_hrung	Xã	61407	xa ia hrung ia hrung ia hrung gia lai 61407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538843
23776	VN	52	Ia Krái	Ia Krai	Xã Ia Krái	Ia Krai Commune	ia_krai	Xã	61414	xa ia krai ia krai ia krai gia lai 61414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.538926
23782	VN	52	Ia O	Ia O	Xã Ia O	Ia O Commune	ia_o	Xã	61415	xa ia o ia o ia o gia lai 61415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539009
23788	VN	52	Ia Chia	Ia Chia	Xã Ia Chia	Ia Chia Commune	ia_chia	Xã	61416	xa ia chia ia chia ia chia gia lai 61416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539117
23794	VN	52	Mang Yang	Mang Yang	Xã Mang Yang	Mang Yang Commune	mang_yang	Xã	62718	xa mang yang mang yang mang yang gia lai 62718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539212
23798	VN	52	Ayun	Ayun	Xã Ayun	Ayun Commune	ayun	Xã	62711	xa ayun ayun ayun gia lai 62711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539312
23799	VN	52	Hra	Hra	Xã Hra	Hra Commune	hra	Xã	62709	xa hra hra hra gia lai 62709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539459
23812	VN	52	Lơ Pang	Lo Pang	Xã Lơ Pang	Lo Pang Commune	lo_pang	Xã	62713	xa lo pang lo pang lo pang gia lai 62713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539539
23818	VN	52	Kon Chiêng	Kon Chieng	Xã Kon Chiêng	Kon Chieng Commune	kon_chieng	Xã	62717	xa kon chieng kon chieng kon chieng gia lai 62717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539629
23824	VN	52	Kông Chro	Kong Chro	Xã Kông Chro	Kong Chro Commune	kong_chro	Xã	62306	xa kong chro kong chro kong chro gia lai 62306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539706
23830	VN	52	Chư Krey	Chu Krey	Xã Chư Krey	Chu Krey Commune	chu_krey	Xã	62311	xa chu krey chu krey chu krey gia lai 62311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539779
23833	VN	52	Ya Ma	Ya Ma	Xã Ya Ma	Ya Ma Commune	ya_ma	Xã	62307	xa ya ma ya ma ya ma gia lai 62307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539853
23839	VN	52	SRó	SRo	Xã SRó	SRo Commune	sro	Xã	62317	xa sro sro sro gia lai 62317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.539944
23842	VN	52	Đăk Song	Dak Song	Xã Đăk Song	Dak Song Commune	dak_song	Xã	62318	xa dak song dak song dak song gia lai 62318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540066
23851	VN	52	Chơ Long	Cho Long	Xã Chơ Long	Cho Long Commune	cho_long	Xã	62314	xa cho long cho long cho long gia lai 62314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540217
23857	VN	52	Đức Cơ	Duc Co	Xã Đức Cơ	Duc Co Commune	duc_co	Xã	61516	xa duc co duc co duc co gia lai 61516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540306
23866	VN	52	Ia Krêl	Ia Krel	Xã Ia Krêl	Ia Krel Commune	ia_krel	Xã	61508	xa ia krel ia krel ia krel gia lai 61508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540389
23869	VN	52	Ia Dơk	Ia Dok	Xã Ia Dơk	Ia Dok Commune	ia_dok	Xã	61507	xa ia dok ia dok ia dok gia lai 61507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54048
23872	VN	52	Ia Dom	Ia Dom	Xã Ia Dom	Ia Dom Commune	ia_dom	Xã	61511	xa ia dom ia dom ia dom gia lai 61511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540572
23881	VN	52	Ia Pnôn	Ia Pnon	Xã Ia Pnôn	Ia Pnon Commune	ia_pnon	Xã	61514	xa ia pnon ia pnon ia pnon gia lai 61514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540654
23884	VN	52	Ia Nan	Ia Nan	Xã Ia Nan	Ia Nan Commune	ia_nan	Xã	61515	xa ia nan ia nan ia nan gia lai 61515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540736
23887	VN	52	Chư Prông	Chu Prong	Xã Chư Prông	Chu Prong Commune	chu_prong	Xã	61606	xa chu prong chu prong chu prong gia lai 61606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540813
23896	VN	52	Bàu Cạn	Bau Can	Xã Bàu Cạn	Bau Can Commune	bau_can	Xã	61612	xa bau can bau can bau can gia lai 61612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.540888
23908	VN	52	Ia Tôr	Ia Tor	Xã Ia Tôr	Ia Tor Commune	ia_tor	Xã	61608	xa ia tor ia tor ia tor gia lai 61608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54096
23911	VN	52	Ia Boòng	Ia Boong	Xã Ia Boòng	Ia Boong Commune	ia_boong	Xã	61617	xa ia boong ia boong ia boong gia lai 61617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54104
23917	VN	52	Ia Púch	Ia Puch	Xã Ia Púch	Ia Puch Commune	ia_puch	Xã	61623	xa ia puch ia puch ia puch gia lai 61623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541113
23926	VN	52	Ia Pia	Ia Pia	Xã Ia Pia	Ia Pia Commune	ia_pia	Xã	61619	xa ia pia ia pia ia pia gia lai 61619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541188
23935	VN	52	Ia Lâu	Ia Lau	Xã Ia Lâu	Ia Lau Commune	ia_lau	Xã	61621	xa ia lau ia lau ia lau gia lai 61621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541264
23938	VN	52	Ia Mơ	Ia Mo	Xã Ia Mơ	Ia Mo Commune	ia_mo	Xã	61624	xa ia mo ia mo ia mo gia lai 61624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541337
23941	VN	52	Chư Sê	Chu Se	Xã Chư Sê	Chu Se Commune	chu_se	Xã	61906	xa chu se chu se chu se gia lai 61906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54141
23942	VN	52	Chư Pưh	Chu Puh	Xã Chư Pưh	Chu Puh Commune	chu_puh	Xã	61815	xa chu puh chu puh chu puh gia lai 61815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54148
23947	VN	52	Bờ Ngoong	Bo Ngoong	Xã Bờ Ngoong	Bo Ngoong Commune	bo_ngoong	Xã	61909	xa bo ngoong bo ngoong bo ngoong gia lai 61909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541566
23954	VN	52	Al Bá	Al Ba	Xã Al Bá	Al Ba Commune	al_ba	Xã	61908	xa al ba al ba al ba gia lai 61908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54165
23971	VN	52	Ia Hrú	Ia Hru	Xã Ia Hrú	Ia Hru Commune	ia_hru	Xã	61808	xa ia hru ia hru ia hru gia lai 61808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541728
23977	VN	52	Ia Ko	Ia Ko	Xã Ia Ko	Ia Ko Commune	ia_ko	Xã	61915	xa ia ko ia ko ia ko gia lai 61915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541801
23986	VN	52	Ia Le	Ia Le	Xã Ia Le	Ia Le Commune	ia_le	Xã	61813	xa ia le ia le ia le gia lai 61813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541877
23995	VN	52	Đak Pơ	Dak Po	Xã Đak Pơ	Dak Po Commune	dak_po	Xã	62406	xa dak po dak po dak po gia lai 62406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.541953
24007	VN	52	Ya Hội	Ya Hoi	Xã Ya Hội	Ya Hoi Commune	ya_hoi	Xã	62410	xa ya hoi ya hoi ya hoi gia lai 62410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542024
24013	VN	52	Pờ Tó	Po To	Xã Pờ Tó	Po To Commune	po_to	Xã	62208	xa po to po to po to gia lai 62208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542094
24022	VN	52	Ia Pa	Ia Pa	Xã Ia Pa	Ia Pa Commune	ia_pa	Xã	62215	xa ia pa ia pa ia pa gia lai 62215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542168
24028	VN	52	Ia Tul	Ia Tul	Xã Ia Tul	Ia Tul Commune	ia_tul	Xã	62212	xa ia tul ia tul ia tul gia lai 62212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54224
24043	VN	52	Phú Thiện	Phu Thien	Xã Phú Thiện	Phu Thien Commune	phu_thien	Xã	61706	xa phu thien phu thien phu thien gia lai 61706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54231
24044	VN	52	Ayun Pa	Ayun Pa	Phường Ayun Pa	Ayun Pa Ward	ayun_pa	Phường	62014	phuong ayun pa ayun pa ayun pa gia lai 62014	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542386
24049	VN	52	Chư A Thai	Chu A Thai	Xã Chư A Thai	Chu A Thai Commune	chu_a_thai	Xã	61707	xa chu a thai chu a thai chu a thai gia lai 61707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542465
24061	VN	52	Ia Hiao	Ia Hiao	Xã Ia Hiao	Ia Hiao Commune	ia_hiao	Xã	61715	xa ia hiao ia hiao ia hiao gia lai 61715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542535
24065	VN	52	Ia Rbol	Ia Rbol	Xã Ia Rbol	Ia Rbol Commune	ia_rbol	Xã	62011	xa ia rbol ia rbol ia rbol gia lai 62011	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542605
24073	VN	52	Ia Sao	Ia Sao	Xã Ia Sao	Ia Sao Commune	ia_sao	Xã	62012	xa ia sao ia sao ia sao gia lai 62012	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54268
24076	VN	52	Phú Túc	Phu Tuc	Xã Phú Túc	Phu Tuc Commune	phu_tuc	Xã	62106	xa phu tuc phu tuc phu tuc gia lai 62106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542751
24100	VN	52	Ia Dreh	Ia Dreh	Xã Ia Dreh	Ia Dreh Commune	ia_dreh	Xã	62118	xa ia dreh ia dreh ia dreh gia lai 62118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.542825
24109	VN	52	Uar	Uar	Xã Uar	Uar Commune	uar	Xã	62113	xa uar uar uar gia lai 62113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54292
24112	VN	52	Ia Rsai	Ia Rsai	Xã Ia Rsai	Ia Rsai Commune	ia_rsai	Xã	62111	xa ia rsai ia rsai ia rsai gia lai 62111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543039
22333	VN	56	Bắc Nha Trang	Bac Nha Trang	Phường Bắc Nha Trang	Bac Nha Trang Ward	bac_nha_trang	Phường	57134	phuong bac nha trang bac nha trang bac nha trang khanh hoa 57134	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543176
22366	VN	56	Nha Trang	Nha Trang	Phường Nha Trang	Nha Trang Ward	nha_trang	Phường	57133	phuong nha trang nha trang nha trang khanh hoa 57133	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543292
22390	VN	56	Tây Nha Trang	Tay Nha Trang	Phường Tây Nha Trang	Tay Nha Trang Ward	tay_nha_trang	Phường	57135	phuong tay nha trang tay nha trang tay nha trang khanh hoa 57135	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543396
22402	VN	56	Nam Nha Trang	Nam Nha Trang	Phường Nam Nha Trang	Nam Nha Trang Ward	nam_nha_trang	Phường	57136	phuong nam nha trang nam nha trang nam nha trang khanh hoa 57136	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543479
22411	VN	56	Bắc Cam Ranh	Bac Cam Ranh	Phường Bắc Cam Ranh	Bac Cam Ranh Ward	bac_cam_ranh	Phường	57822	phuong bac cam ranh bac cam ranh bac cam ranh khanh hoa 57822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543571
22420	VN	56	Cam Ranh	Cam Ranh	Phường Cam Ranh	Cam Ranh Ward	cam_ranh	Phường	57821	phuong cam ranh cam ranh cam ranh khanh hoa 57821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.543792
22423	VN	56	Ba Ngòi	Ba Ngoi	Phường Ba Ngòi	Ba Ngoi Ward	ba_ngoi	Phường	57811	phuong ba ngoi ba ngoi ba ngoi khanh hoa 57811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544066
22432	VN	56	Cam Linh	Cam Linh	Phường Cam Linh	Cam Linh Ward	cam_linh	Phường	57809	phuong cam linh cam linh cam linh khanh hoa 57809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544216
22435	VN	56	Cam Hiệp	Cam Hiep	Xã Cam Hiệp	Cam Hiep Commune	cam_hiep	Xã	57622	xa cam hiep cam hiep cam hiep khanh hoa 57622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544328
22453	VN	56	Cam Lâm	Cam Lam	Xã Cam Lâm	Cam Lam Commune	cam_lam	Xã	57620	xa cam lam cam lam cam lam khanh hoa 57620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544419
22465	VN	56	Cam An	Cam An	Xã Cam An	Cam An Commune	cam_an	Xã	57623	xa cam an cam an cam an khanh hoa 57623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544505
22480	VN	56	Nam Cam Ranh	Nam Cam Ranh	Xã Nam Cam Ranh	Nam Cam Ranh Commune	nam_cam_ranh	Xã	57823	xa nam cam ranh nam cam ranh nam cam ranh khanh hoa 57823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544587
22489	VN	56	Vạn Ninh	Van Ninh	Xã Vạn Ninh	Van Ninh Commune	van_ninh	Xã	57219	xa van ninh van ninh van ninh khanh hoa 57219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544685
22498	VN	56	Tu Bông	Tu Bong	Xã Tu Bông	Tu Bong Commune	tu_bong	Xã	57220	xa tu bong tu bong tu bong khanh hoa 57220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544786
22504	VN	56	Đại Lãnh	Dai Lanh	Xã Đại Lãnh	Dai Lanh Commune	dai_lanh	Xã	57216	xa dai lanh dai lanh dai lanh khanh hoa 57216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544878
22516	VN	56	Vạn Thắng	Van Thang	Xã Vạn Thắng	Van Thang Commune	van_thang	Xã	57212	xa van thang van thang van thang khanh hoa 57212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.544959
22525	VN	56	Vạn Hưng	Van Hung	Xã Vạn Hưng	Van Hung Commune	van_hung	Xã	57207	xa van hung van hung van hung khanh hoa 57207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545034
22528	VN	56	Ninh Hoà	Ninh Hoa	Phường Ninh Hoà	Ninh Hoa Ward	ninh_hoa	Phường	57333	phuong ninh hoa ninh hoa ninh hoa khanh hoa 57333	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545126
22546	VN	56	Bắc Ninh Hoà	Bac Ninh Hoa	Xã Bắc Ninh Hoà	Bac Ninh Hoa Commune	bac_ninh_hoa	Xã	57336	xa bac ninh hoa bac ninh hoa bac ninh hoa khanh hoa 57336	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545204
22552	VN	56	Tây Ninh Hoà	Tay Ninh Hoa	Xã Tây Ninh Hoà	Tay Ninh Hoa Commune	tay_ninh_hoa	Xã	57337	xa tay ninh hoa tay ninh hoa tay ninh hoa khanh hoa 57337	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545283
22558	VN	56	Hoà Trí	Hoa Tri	Xã Hoà Trí	Hoa Tri Commune	hoa_tri	Xã	57340	xa hoa tri hoa tri hoa tri khanh hoa 57340	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545352
22561	VN	56	Đông Ninh Hoà	Dong Ninh Hoa	Phường Đông Ninh Hoà	Dong Ninh Hoa Ward	dong_ninh_hoa	Phường	57335	phuong dong ninh hoa dong ninh hoa dong ninh hoa khanh hoa 57335	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54543
22576	VN	56	Tân Định	Tan Dinh	Xã Tân Định	Tan Dinh Commune	tan_dinh	Xã	57339	xa tan dinh tan dinh tan dinh khanh hoa 57339	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545505
22591	VN	56	Hoà Thắng	Hoa Thang	Phường Hoà Thắng	Hoa Thang Ward	hoa_thang	Phường	57334	phuong hoa thang hoa thang hoa thang khanh hoa 57334	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545584
22597	VN	56	Nam Ninh Hoà	Nam Ninh Hoa	Xã Nam Ninh Hoà	Nam Ninh Hoa Commune	nam_ninh_hoa	Xã	57338	xa nam ninh hoa nam ninh hoa nam ninh hoa khanh hoa 57338	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545664
22609	VN	56	Khánh Vĩnh	Khanh Vinh	Xã Khánh Vĩnh	Khanh Vinh Commune	khanh_vinh	Xã	57406	xa khanh vinh khanh vinh khanh vinh khanh hoa 57406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545734
22612	VN	56	Trung Khánh Vĩnh	Trung Khanh Vinh	Xã Trung Khánh Vĩnh	Trung Khanh Vinh Commune	trung_khanh_vinh	Xã	57421	xa trung khanh vinh trung khanh vinh trung khanh vinh khanh hoa 57421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545802
22615	VN	56	Bắc Khánh Vĩnh	Bac Khanh Vinh	Xã Bắc Khánh Vĩnh	Bac Khanh Vinh Commune	bac_khanh_vinh	Xã	57420	xa bac khanh vinh bac khanh vinh bac khanh vinh khanh hoa 57420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545897
22624	VN	56	Tây Khánh Vĩnh	Tay Khanh Vinh	Xã Tây Khánh Vĩnh	Tay Khanh Vinh Commune	tay_khanh_vinh	Xã	57422	xa tay khanh vinh tay khanh vinh tay khanh vinh khanh hoa 57422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.545977
22648	VN	56	Nam Khánh Vĩnh	Nam Khanh Vinh	Xã Nam Khánh Vĩnh	Nam Khanh Vinh Commune	nam_khanh_vinh	Xã	57423	xa nam khanh vinh nam khanh vinh nam khanh vinh khanh hoa 57423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546059
22651	VN	56	Diên Khánh	Dien Khanh	Xã Diên Khánh	Dien Khanh Commune	dien_khanh	Xã	57506	xa dien khanh dien khanh dien khanh khanh hoa 57506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546141
22657	VN	56	Diên Điền	Dien Dien	Xã Diên Điền	Dien Dien Commune	dien_dien	Xã	57508	xa dien dien dien dien dien dien khanh hoa 57508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546221
22660	VN	56	Diên Lâm	Dien Lam	Xã Diên Lâm	Dien Lam Commune	dien_lam	Xã	57510	xa dien lam dien lam dien lam khanh hoa 57510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546312
22672	VN	56	Diên Thọ	Dien Tho	Xã Diên Thọ	Dien Tho Commune	dien_tho	Xã	57513	xa dien tho dien tho dien tho khanh hoa 57513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546437
22678	VN	56	Diên Lạc	Dien Lac	Xã Diên Lạc	Dien Lac Commune	dien_lac	Xã	57519	xa dien lac dien lac dien lac khanh hoa 57519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546557
22702	VN	56	Suối Hiệp	Suoi Hiep	Xã Suối Hiệp	Suoi Hiep Commune	suoi_hiep	Xã	57522	xa suoi hiep suoi hiep suoi hiep khanh hoa 57522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546693
22708	VN	56	Suối Dầu	Suoi Dau	Xã Suối Dầu	Suoi Dau Commune	suoi_dau	Xã	57621	xa suoi dau suoi dau suoi dau khanh hoa 57621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.546806
22714	VN	56	Khánh Sơn	Khanh Son	Xã Khánh Sơn	Khanh Son Commune	khanh_son	Xã	57564	xa khanh son khanh son khanh son khanh hoa 57564	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547006
22720	VN	56	Tây Khánh Sơn	Tay Khanh Son	Xã Tây Khánh Sơn	Tay Khanh Son Commune	tay_khanh_son	Xã	57565	xa tay khanh son tay khanh son tay khanh son khanh hoa 57565	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547128
22732	VN	56	Đông Khánh Sơn	Dong Khanh Son	Xã Đông Khánh Sơn	Dong Khanh Son Commune	dong_khanh_son	Xã	57566	xa dong khanh son dong khanh son dong khanh son khanh hoa 57566	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547237
22736	VN	56	Trường Sa	Spratly	Đặc khu Trường Sa	Spratly Special administrative region	truong_sa	Đặc khu	57906	dac khu truong sa truong sa spratly khanh hoa 57906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547334
22738	VN	56	Đô Vinh	Do Vinh	Phường Đô Vinh	Do Vinh Ward	do_vinh	Phường	59121	phuong do vinh do vinh do vinh khanh hoa 59121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547434
22741	VN	56	Bảo An	Bao An	Phường Bảo An	Bao An Ward	bao_an	Phường	59117	phuong bao an bao an bao an khanh hoa 59117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547521
22759	VN	56	Phan Rang	Phan Rang	Phường Phan Rang	Phan Rang Ward	phan_rang	Phường	59122	phuong phan rang phan rang phan rang khanh hoa 59122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547617
22780	VN	56	Đông Hải	Dong Hai	Phường Đông Hải	Dong Hai Ward	dong_hai	Phường	59119	phuong dong hai dong hai dong hai khanh hoa 59119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547713
22786	VN	56	Bác Ái Tây	Bac Ai Tay	Xã Bác Ái Tây	Bac Ai Tay Commune	bac_ai_tay	Xã	59417	xa bac ai tay bac ai tay bac ai tay khanh hoa 59417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547819
22795	VN	56	Bác Ái	Bac Ai	Xã Bác Ái	Bac Ai Commune	bac_ai	Xã	59415	xa bac ai bac ai bac ai khanh hoa 59415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.547945
22801	VN	56	Bác Ái Đông	Bac Ai Dong	Xã Bác Ái Đông	Bac Ai Dong Commune	bac_ai_dong	Xã	59416	xa bac ai dong bac ai dong bac ai dong khanh hoa 59416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.548259
22810	VN	56	Ninh Sơn	Ninh Son	Xã Ninh Sơn	Ninh Son Commune	ninh_son	Xã	59514	xa ninh son ninh son ninh son khanh hoa 59514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.548459
22813	VN	56	Lâm Sơn	Lam Son	Xã Lâm Sơn	Lam Son Commune	lam_son	Xã	59508	xa lam son lam son lam son khanh hoa 59508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.548648
22822	VN	56	Mỹ Sơn	My Son	Xã Mỹ Sơn	My Son Commune	my_son	Xã	59511	xa my son my son my son khanh hoa 59511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.548831
22828	VN	56	Anh Dũng	Anh Dung	Xã Anh Dũng	Anh Dung Commune	anh_dung	Xã	59515	xa anh dung anh dung anh dung khanh hoa 59515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549036
22834	VN	56	Ninh Chử	Ninh Chu	Phường Ninh Chử	Ninh Chu Ward	ninh_chu	Phường	59123	phuong ninh chu ninh chu ninh chu khanh hoa 59123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549164
22840	VN	56	Công Hải	Cong Hai	Xã Công Hải	Cong Hai Commune	cong_hai	Xã	59307	xa cong hai cong hai cong hai khanh hoa 59307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54929
22846	VN	56	Vĩnh Hải	Vinh Hai	Xã Vĩnh Hải	Vinh Hai Commune	vinh_hai	Xã	59214	xa vinh hai vinh hai vinh hai khanh hoa 59214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549384
22849	VN	56	Thuận Bắc	Thuan Bac	Xã Thuận Bắc	Thuan Bac Commune	thuan_bac	Xã	59312	xa thuan bac thuan bac thuan bac khanh hoa 59312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549472
22852	VN	56	Ninh Hải	Ninh Hai	Xã Ninh Hải	Ninh Hai Commune	ninh_hai	Xã	59215	xa ninh hai ninh hai ninh hai khanh hoa 59215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549555
22861	VN	56	Xuân Hải	Xuan Hai	Xã Xuân Hải	Xuan Hai Commune	xuan_hai	Xã	59210	xa xuan hai xuan hai xuan hai khanh hoa 59210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549636
22870	VN	56	Ninh Phước	Ninh Phuoc	Xã Ninh Phước	Ninh Phuoc Commune	ninh_phuoc	Xã	59615	xa ninh phuoc ninh phuoc ninh phuoc khanh hoa 59615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549731
22873	VN	56	Phước Hậu	Phuoc Hau	Xã Phước Hậu	Phuoc Hau Commune	phuoc_hau	Xã	59609	xa phuoc hau phuoc hau phuoc hau khanh hoa 59609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.549892
22888	VN	56	Phước Dinh	Phuoc Dinh	Xã Phước Dinh	Phuoc Dinh Commune	phuoc_dinh	Xã	59713	xa phuoc dinh phuoc dinh phuoc dinh khanh hoa 59713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.54999
22891	VN	56	Phước Hữu	Phuoc Huu	Xã Phước Hữu	Phuoc Huu Commune	phuoc_huu	Xã	59613	xa phuoc huu phuoc huu phuoc huu khanh hoa 59613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550072
22897	VN	56	Thuận Nam	Thuan Nam	Xã Thuận Nam	Thuan Nam Commune	thuan_nam	Xã	59714	xa thuan nam thuan nam thuan nam khanh hoa 59714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550157
22900	VN	56	Phước Hà	Phuoc Ha	Xã Phước Hà	Phuoc Ha Commune	phuoc_ha	Xã	59707	xa phuoc ha phuoc ha phuoc ha khanh hoa 59707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550248
22909	VN	56	Cà Ná	Ca Na	Xã Cà Ná	Ca Na Commune	ca_na	Xã	59711	xa ca na ca na ca na khanh hoa 59711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550328
22015	VN	66	Tuy Hoà	Tuy Hoa	Phường Tuy Hoà	Tuy Hoa Ward	tuy_hoa	Phường	56122	phuong tuy hoa tuy hoa tuy hoa dak lak 56122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550411
22045	VN	66	Bình Kiến	Binh Kien	Phường Bình Kiến	Binh Kien Ward	binh_kien	Phường	56119	phuong binh kien binh kien binh kien dak lak 56119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550497
22051	VN	66	Sông Cầu	Song Cau	Phường Sông Cầu	Song Cau Ward	song_cau	Phường	56320	phuong song cau song cau song cau dak lak 56320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550572
22057	VN	66	Xuân Lộc	Xuan Loc	Xã Xuân Lộc	Xuan Loc Commune	xuan_loc	Xã	56318	xa xuan loc xuan loc xuan loc dak lak 56318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550643
22060	VN	66	Xuân Cảnh	Xuan Canh	Xã Xuân Cảnh	Xuan Canh Commune	xuan_canh	Xã	56315	xa xuan canh xuan canh xuan canh dak lak 56315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550712
22075	VN	66	Xuân Thọ	Xuan Tho	Xã Xuân Thọ	Xuan Tho Commune	xuan_tho	Xã	56321	xa xuan tho xuan tho xuan tho dak lak 56321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550782
22076	VN	66	Xuân Đài	Xuan Dai	Phường Xuân Đài	Xuan Dai Ward	xuan_dai	Phường	56308	phuong xuan dai xuan dai xuan dai dak lak 56308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550853
22081	VN	66	Đồng Xuân	Dong Xuan	Xã Đồng Xuân	Dong Xuan Commune	dong_xuan	Xã	56417	xa dong xuan dong xuan dong xuan dak lak 56417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.550961
22090	VN	66	Xuân Lãnh	Xuan Lanh	Xã Xuân Lãnh	Xuan Lanh Commune	xuan_lanh	Xã	56415	xa xuan lanh xuan lanh xuan lanh dak lak 56415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551091
22096	VN	66	Phú Mỡ	Phu Mo	Xã Phú Mỡ	Phu Mo Commune	phu_mo	Xã	56416	xa phu mo phu mo phu mo dak lak 56416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551188
22111	VN	66	Xuân Phước	Xuan Phuoc	Xã Xuân Phước	Xuan Phuoc Commune	xuan_phuoc	Xã	56410	xa xuan phuoc xuan phuoc xuan phuoc dak lak 56410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551267
22114	VN	66	Tuy An Bắc	Tuy An Bac	Xã Tuy An Bắc	Tuy An Bac Commune	tuy_an_bac	Xã	56222	xa tuy an bac tuy an bac tuy an bac dak lak 56222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551341
22120	VN	66	Tuy An Đông	Tuy An Dong	Xã Tuy An Đông	Tuy An Dong Commune	tuy_an_dong	Xã	56223	xa tuy an dong tuy an dong tuy an dong dak lak 56223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551418
22132	VN	66	Tuy An Tây	Tuy An Tay	Xã Tuy An Tây	Tuy An Tay Commune	tuy_an_tay	Xã	56226	xa tuy an tay tuy an tay tuy an tay dak lak 56226	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551512
22147	VN	66	Ô Loan	O Loan	Xã Ô Loan	O Loan Commune	o_loan	Xã	56224	xa o loan o loan o loan dak lak 56224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551597
22153	VN	66	Tuy An Nam	Tuy An Nam	Xã Tuy An Nam	Tuy An Nam Commune	tuy_an_nam	Xã	56225	xa tuy an nam tuy an nam tuy an nam dak lak 56225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551675
22165	VN	66	Sơn Hoà	Son Hoa	Xã Sơn Hoà	Son Hoa Commune	son_hoa	Xã	56520	xa son hoa son hoa son hoa dak lak 56520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551746
22171	VN	66	Tây Sơn	Tay Son	Xã Tây Sơn	Tay Son Commune	tay_son	Xã	56522	xa tay son tay son tay son dak lak 56522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551833
22177	VN	66	Vân Hoà	Van Hoa	Xã Vân Hoà	Van Hoa Commune	van_hoa	Xã	56521	xa van hoa van hoa van hoa dak lak 56521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551915
22192	VN	66	Suối Trai	Suoi Trai	Xã Suối Trai	Suoi Trai Commune	suoi_trai	Xã	56518	xa suoi trai suoi trai suoi trai dak lak 56518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.551987
22207	VN	66	Sông Hinh	Song Hinh	Xã Sông Hinh	Song Hinh Commune	song_hinh	Xã	56611	xa song hinh song hinh song hinh dak lak 56611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552058
22222	VN	66	Đức Bình	Duc Binh	Xã Đức Bình	Duc Binh Commune	duc_binh	Xã	56618	xa duc binh duc binh duc binh dak lak 56618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552132
22225	VN	66	Ea Bá	Ea Ba	Xã Ea Bá	Ea Ba Commune	ea_ba	Xã	56615	xa ea ba ea ba ea ba dak lak 56615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552203
22237	VN	66	Ea Ly	Ea Ly	Xã Ea Ly	Ea Ly Commune	ea_ly	Xã	56614	xa ea ly ea ly ea ly dak lak 56614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552275
22240	VN	66	Phú Yên	Phu Yen	Phường Phú Yên	Phu Yen Ward	phu_yen	Phường	56123	phuong phu yen phu yen phu yen dak lak 56123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552379
22250	VN	66	Sơn Thành	Son Thanh	Xã Sơn Thành	Son Thanh Commune	son_thanh	Xã	56719	xa son thanh son thanh son thanh dak lak 56719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552477
22255	VN	66	Tây Hoà	Tay Hoa	Xã Tây Hoà	Tay Hoa Commune	tay_hoa	Xã	56717	xa tay hoa tay hoa tay hoa dak lak 56717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552612
22258	VN	66	Đông Hoà	Dong Hoa	Phường Đông Hoà	Dong Hoa Ward	dong_hoa	Phường	56816	phuong dong hoa dong hoa dong hoa dak lak 56816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552699
22261	VN	66	Hoà Hiệp	Hoa Hiep	Phường Hoà Hiệp	Hoa Hiep Ward	hoa_hiep	Phường	56817	phuong hoa hiep hoa hiep hoa hiep dak lak 56817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552778
22276	VN	66	Hoà Thịnh	Hoa Thinh	Xã Hoà Thịnh	Hoa Thinh Commune	hoa_thinh	Xã	56710	xa hoa thinh hoa thinh hoa thinh dak lak 56710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.552919
22285	VN	66	Hoà Mỹ	Hoa My	Xã Hoà Mỹ	Hoa My Commune	hoa_my	Xã	56718	xa hoa my hoa my hoa my dak lak 56718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553006
22291	VN	66	Hoà Xuân	Hoa Xuan	Xã Hoà Xuân	Hoa Xuan Commune	hoa_xuan	Xã	56818	xa hoa xuan hoa xuan hoa xuan dak lak 56818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55309
22303	VN	66	Phú Hoà 2	Phu Hoa 2	Xã Phú Hoà 2	Commune Phu Hoa 2	phu_hoa_2	Xã	56916	xa phu hoa 2 phu hoa 2 phu hoa 2 dak lak 56916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55317
22319	VN	66	Phú Hoà 1	Phu Hoa 1	Xã Phú Hoà 1	Commune Phu Hoa 1	phu_hoa_1	Xã	56915	xa phu hoa 1 phu hoa 1 phu hoa 1 dak lak 56915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553243
24121	VN	66	Tân Lập	Tan Lap	Phường Tân Lập	Tan Lap Ward	tan_lap	Phường	63108	phuong tan lap tan lap tan lap dak lak 63108	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553316
24133	VN	66	Buôn Ma Thuột	Buon Ma Thuot	Phường Buôn Ma Thuột	Buon Ma Thuot Ward	buon_ma_thuot	Phường	63127	phuong buon ma thuot buon ma thuot buon ma thuot dak lak 63127	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553402
24154	VN	66	Thành Nhất	Thanh Nhat	Phường Thành Nhất	Thanh Nhat Ward	thanh_nhat	Phường	63116	phuong thanh nhat thanh nhat thanh nhat dak lak 63116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553486
24163	VN	66	Tân An	Tan An	Phường Tân An	Tan An Ward	tan_an	Phường	63109	phuong tan an tan an tan an dak lak 63109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553562
24169	VN	66	Ea Kao	Ea Kao	Phường Ea Kao	Ea Kao Ward	ea_kao	Phường	63123	phuong ea kao ea kao ea kao dak lak 63123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553688
24175	VN	66	Hoà Phú	Hoa Phu	Xã Hoà Phú	Hoa Phu Commune	hoa_phu	Xã	63121	xa hoa phu hoa phu hoa phu dak lak 63121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553763
24181	VN	66	Ea Drăng	Ea Drang	Xã Ea Drăng	Ea Drang Commune	ea_drang	Xã	63606	xa ea drang ea drang ea drang dak lak 63606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553849
24184	VN	66	Ea H'Leo	Ea H'Leo	Xã Ea H'Leo	Ea H'Leo Commune	ea_hleo	Xã	63614	xa ea h leo ea h leo ea h leo dak lak 63614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.553946
24187	VN	66	Ea Hiao	Ea Hiao	Xã Ea Hiao	Ea Hiao Commune	ea_hiao	Xã	63612	xa ea hiao ea hiao ea hiao dak lak 63612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554043
24193	VN	66	Ea Wy	Ea Wy	Xã Ea Wy	Ea Wy Commune	ea_wy	Xã	63615	xa ea wy ea wy ea wy dak lak 63615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554157
24208	VN	66	Ea Khăl	Ea Khal	Xã Ea Khăl	Ea Khal Commune	ea_khal	Xã	63609	xa ea khal ea khal ea khal dak lak 63609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554251
24211	VN	66	Ea Súp	Ea Sup	Xã Ea Súp	Ea Sup Commune	ea_sup	Xã	63706	xa ea sup ea sup ea sup dak lak 63706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554335
24214	VN	66	Ia Lốp	Ia Lop	Xã Ia Lốp	Ia Lop Commune	ia_lop	Xã	63711	xa ia lop ia lop ia lop dak lak 63711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554417
24217	VN	66	Ea Rốk	Ea Rok	Xã Ea Rốk	Ea Rok Commune	ea_rok	Xã	63709	xa ea rok ea rok ea rok dak lak 63709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554497
24221	VN	66	Ia Rvê	Ia Rve	Xã Ia Rvê	Ia Rve Commune	ia_rve	Xã	63713	xa ia rve ia rve ia rve dak lak 63713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554578
24229	VN	66	Ea Bung	Ea Bung	Xã Ea Bung	Ea Bung Commune	ea_bung	Xã	63714	xa ea bung ea bung ea bung dak lak 63714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554661
24235	VN	66	Buôn Đôn	Buon Don	Xã Buôn Đôn	Buon Don Commune	buon_don	Xã	63812	xa buon don buon don buon don dak lak 63812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55474
24241	VN	66	Ea Wer	Ea Wer	Xã Ea Wer	Ea Wer Commune	ea_wer	Xã	63806	xa ea wer ea wer ea wer dak lak 63806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554819
24250	VN	66	Ea Nuôl	Ea Nuol	Xã Ea Nuôl	Ea Nuol Commune	ea_nuol	Xã	63808	xa ea nuol ea nuol ea nuol dak lak 63808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554903
24259	VN	66	Quảng Phú	Quang Phu	Xã Quảng Phú	Quang Phu Commune	quang_phu	Xã	63906	xa quang phu quang phu quang phu dak lak 63906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.554985
24265	VN	66	Ea Kiết	Ea Kiet	Xã Ea Kiết	Ea Kiet Commune	ea_kiet	Xã	63916	xa ea kiet ea kiet ea kiet dak lak 63916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555063
24277	VN	66	Ea Tul	Ea Tul	Xã Ea Tul	Ea Tul Commune	ea_tul	Xã	63920	xa ea tul ea tul ea tul dak lak 63920	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55514
24280	VN	66	Cư M'gar	Cu M'gar	Xã Cư M'gar	Cu M'gar Commune	cu_mgar	Xã	63912	xa cu m gar cu m gar cu m gar dak lak 63912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555219
24286	VN	66	Ea M'Droh	Ea M'Droh	Xã Ea M'Droh	Ea M'Droh Commune	ea_mdroh	Xã	63915	xa ea m droh ea m droh ea m droh dak lak 63915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555325
24301	VN	66	Cuôr Đăng	Cuor Dang	Xã Cuôr Đăng	Cuor Dang Commune	cuor_dang	Xã	63922	xa cuor dang cuor dang cuor dang dak lak 63922	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555486
24305	VN	66	Buôn Hồ	Buon Ho	Phường Buôn Hồ	Buon Ho Ward	buon_ho	Phường	64018	phuong buon ho buon ho buon ho dak lak 64018	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555599
24310	VN	66	Krông Búk	Krong Buk	Xã Krông Búk	Krong Buk Commune	krong_buk	Xã	63513	xa krong buk krong buk krong buk dak lak 63513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55578
24313	VN	66	Cư Pơng	Cu Pong	Xã Cư Pơng	Cu Pong Commune	cu_pong	Xã	63509	xa cu pong cu pong cu pong dak lak 63509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555874
24316	VN	66	Pơng Drang	Pong Drang	Xã Pơng Drang	Pong Drang Commune	pong_drang	Xã	63511	xa pong drang pong drang pong drang dak lak 63511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.555975
24328	VN	66	Ea Drông	Ea Drong	Xã Ea Drông	Ea Drong Commune	ea_drong	Xã	64017	xa ea drong ea drong ea drong dak lak 64017	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55607
24340	VN	66	Cư Bao	Cu Bao	Phường Cư Bao	Cu Bao Ward	cu_bao	Phường	64014	phuong cu bao cu bao cu bao dak lak 64014	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.556161
24343	VN	66	Krông Năng	Krong Nang	Xã Krông Năng	Krong Nang Commune	krong_nang	Xã	63406	xa krong nang krong nang krong nang dak lak 63406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.556259
24346	VN	66	Dliê Ya	Dlie Ya	Xã Dliê Ya	Dlie Ya Commune	dlie_ya	Xã	63415	xa dlie ya dlie ya dlie ya dak lak 63415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.556623
24352	VN	66	Tam Giang	Tam Giang	Xã Tam Giang	Tam Giang Commune	tam_giang	Xã	63410	xa tam giang tam giang tam giang dak lak 63410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.556981
24364	VN	66	Phú Xuân	Phu Xuan	Xã Phú Xuân	Phu Xuan Commune	phu_xuan	Xã	63407	xa phu xuan phu xuan phu xuan dak lak 63407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557157
24373	VN	66	Ea Kar	Ea Kar	Xã Ea Kar	Ea Kar Commune	ea_kar	Xã	63306	xa ea kar ea kar ea kar dak lak 63306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557258
24376	VN	66	Ea Knốp	Ea Knop	Xã Ea Knốp	Ea Knop Commune	ea_knop	Xã	63313	xa ea knop ea knop ea knop dak lak 63313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557399
24400	VN	66	Ea Păl	Ea Pal	Xã Ea Păl	Ea Pal Commune	ea_pal	Xã	63317	xa ea pal ea pal ea pal dak lak 63317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557586
24403	VN	66	Ea Ô	Ea O	Xã Ea Ô	Ea O Commune	ea_o	Xã	63316	xa ea o ea o ea o dak lak 63316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557696
24406	VN	66	Cư Yang	Cu Yang	Xã Cư Yang	Cu Yang Commune	cu_yang	Xã	63319	xa cu yang cu yang cu yang dak lak 63319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557792
24412	VN	66	M'Drắk	M'Drak	Xã M'Drắk	M'Drak Commune	mdrak	Xã	64506	xa m drak m drak m drak dak lak 64506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557892
24415	VN	66	Cư Prao	Cu Prao	Xã Cư Prao	Cu Prao Commune	cu_prao	Xã	64518	xa cu prao cu prao cu prao dak lak 64518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.557979
24433	VN	66	Ea Riêng	Ea Rieng	Xã Ea Riêng	Ea Rieng Commune	ea_rieng	Xã	64508	xa ea rieng ea rieng ea rieng dak lak 64508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558071
24436	VN	66	Cư M'ta	Cu M'ta	Xã Cư M'ta	Cu M'ta Commune	cu_mta	Xã	64507	xa cu m ta cu m ta cu m ta dak lak 64507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558156
24444	VN	66	Krông Á	Krong A	Xã Krông Á	Krong A Commune	krong_a	Xã	64510	xa krong a krong a krong a dak lak 64510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558238
24445	VN	66	Ea Trang	Ea Trang	Xã Ea Trang	Ea Trang Commune	ea_trang	Xã	64512	xa ea trang ea trang ea trang dak lak 64512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55835
24448	VN	66	Krông Bông	Krong Bong	Xã Krông Bông	Krong Bong Commune	krong_bong	Xã	64420	xa krong bong krong bong krong bong dak lak 64420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558446
24454	VN	66	Dang Kang	Dang Kang	Xã Dang Kang	Dang Kang Commune	dang_kang	Xã	64413	xa dang kang dang kang dang kang dak lak 64413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558531
24472	VN	66	Hoà Sơn	Hoa Son	Xã Hoà Sơn	Hoa Son Commune	hoa_son	Xã	64408	xa hoa son hoa son hoa son dak lak 64408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558636
24478	VN	66	Cư Pui	Cu Pui	Xã Cư Pui	Cu Pui Commune	cu_pui	Xã	64417	xa cu pui cu pui cu pui dak lak 64417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558723
24484	VN	66	Yang Mao	Yang Mao	Xã Yang Mao	Yang Mao Commune	yang_mao	Xã	64419	xa yang mao yang mao yang mao dak lak 64419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558803
24490	VN	66	Krông Pắc	Krong Pac	Xã Krông Pắc	Krong Pac Commune	krong_pac	Xã	63222	xa krong pac krong pac krong pac dak lak 63222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558884
24496	VN	66	Ea Kly	Ea Kly	Xã Ea Kly	Ea Kly Commune	ea_kly	Xã	63210	xa ea kly ea kly ea kly dak lak 63210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.558977
24502	VN	66	Ea Phê	Ea Phe	Xã Ea Phê	Ea Phe Commune	ea_phe	Xã	63208	xa ea phe ea phe ea phe dak lak 63208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55908
24505	VN	66	Ea Knuếc	Ea Knuec	Xã Ea Knuếc	Ea Knuec Commune	ea_knuec	Xã	63220	xa ea knuec ea knuec ea knuec dak lak 63220	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55918
24526	VN	66	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	63216	xa tan tien tan tien tan tien dak lak 63216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.55928
24529	VN	66	Vụ Bổn	Vu Bon	Xã Vụ Bổn	Vu Bon Commune	vu_bon	Xã	63212	xa vu bon vu bon vu bon dak lak 63212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.559467
24538	VN	66	Krông Ana	Krong Ana	Xã Krông Ana	Krong Ana Commune	krong_ana	Xã	64214	xa krong ana krong ana krong ana dak lak 64214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.559658
24540	VN	66	Ea Ning	Ea Ning	Xã Ea Ning	Ea Ning Commune	ea_ning	Xã	64112	xa ea ning ea ning ea ning dak lak 64112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.559761
24544	VN	66	Ea Ktur	Ea Ktur	Xã Ea Ktur	Ea Ktur Commune	ea_ktur	Xã	64113	xa ea ktur ea ktur ea ktur dak lak 64113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.559841
24559	VN	66	Ea Na	Ea Na	Xã Ea Na	Ea Na Commune	ea_na	Xã	64212	xa ea na ea na ea na dak lak 64212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.559915
24561	VN	66	Dray Bhăng	Dray Bhang	Xã Dray Bhăng	Dray Bhang Commune	dray_bhang	Xã	64106	xa dray bhang dray bhang dray bhang dak lak 64106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.559991
24568	VN	66	Dur Kmăl	Dur Kmal	Xã Dur Kmăl	Dur Kmal Commune	dur_kmal	Xã	64209	xa dur kmal dur kmal dur kmal dak lak 64209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560066
24580	VN	66	Liên Sơn Lắk	Lien Son Lak	Xã Liên Sơn Lắk	Lien Son Lak Commune	lien_son_lak	Xã	64317	xa lien son lak lien son lak lien son lak dak lak 64317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560139
24595	VN	66	Đắk Liêng	Dak Lieng	Xã Đắk Liêng	Dak Lieng Commune	dak_lieng	Xã	64307	xa dak lieng dak lieng dak lieng dak lak 64307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560209
24598	VN	66	Đắk Phơi	Dak Phoi	Xã Đắk Phơi	Dak Phoi Commune	dak_phoi	Xã	64313	xa dak phoi dak phoi dak phoi dak lak 64313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56028
24604	VN	66	Krông Nô	Krong No	Xã Krông Nô	Krong No Commune	krong_no	Xã	64314	xa krong no krong no krong no dak lak 64314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560376
24607	VN	66	Nam Ka	Nam Ka	Xã Nam Ka	Nam Ka Commune	nam_ka	Xã	64311	xa nam ka nam ka nam ka dak lak 64311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560452
22918	VN	68	Mũi Né	Mui Ne	Phường Mũi Né	Mui Ne Ward	mui_ne	Phường	77118	phuong mui ne mui ne mui ne lam dong 77118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56052
22924	VN	68	Phú Thuỷ	Phu Thuy	Phường Phú Thuỷ	Phu Thuy Ward	phu_thuy	Phường	77120	phuong phu thuy phu thuy phu thuy lam dong 77120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560589
22933	VN	68	Hàm Thắng	Ham Thang	Phường Hàm Thắng	Ham Thang Ward	ham_thang	Phường	77420	phuong ham thang ham thang ham thang lam dong 77420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560656
22945	VN	68	Phan Thiết	Phan Thiet	Phường Phan Thiết	Phan Thiet Ward	phan_thiet	Phường	77124	phuong phan thiet phan thiet phan thiet lam dong 77124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560725
22954	VN	68	Tiến Thành	Tien Thanh	Phường Tiến Thành	Tien Thanh Ward	tien_thanh	Phường	77123	phuong tien thanh tien thanh tien thanh lam dong 77123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.560878
22960	VN	68	Bình Thuận	Binh Thuan	Phường Bình Thuận	Binh Thuan Ward	binh_thuan	Phường	77125	phuong binh thuan binh thuan binh thuan lam dong 77125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561005
22963	VN	68	Tuyên Quang	Tuyen Quang	Xã Tuyên Quang	Tuyen Quang Commune	tuyen_quang	Xã	77425	xa tuyen quang tuyen quang tuyen quang lam dong 77425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561092
22969	VN	68	Liên Hương	Lien Huong	Xã Liên Hương	Lien Huong Commune	lien_huong	Xã	77206	xa lien huong lien huong lien huong lam dong 77206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56116
22972	VN	68	Phan Rí Cửa	Phan Ri Cua	Xã Phan Rí Cửa	Phan Ri Cua Commune	phan_ri_cua	Xã	77216	xa phan ri cua phan ri cua phan ri cua lam dong 77216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561228
22978	VN	68	Tuy Phong	Tuy Phong	Xã Tuy Phong	Tuy Phong Commune	tuy_phong	Xã	77218	xa tuy phong tuy phong tuy phong lam dong 77218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561308
22981	VN	68	Vĩnh Hảo	Vinh Hao	Xã Vĩnh Hảo	Vinh Hao Commune	vinh_hao	Xã	77209	xa vinh hao vinh hao vinh hao lam dong 77209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561377
23005	VN	68	Bắc Bình	Bac Binh	Xã Bắc Bình	Bac Binh Commune	bac_binh	Xã	77324	xa bac binh bac binh bac binh lam dong 77324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561448
23008	VN	68	Phan Sơn	Phan Son	Xã Phan Sơn	Phan Son Commune	phan_son	Xã	77312	xa phan son phan son phan son lam dong 77312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561515
23020	VN	68	Hải Ninh	Hai Ninh	Xã Hải Ninh	Hai Ninh Commune	hai_ninh	Xã	77314	xa hai ninh hai ninh hai ninh lam dong 77314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561583
23023	VN	68	Sông Luỹ	Song Luy	Xã Sông Luỹ	Song Luy Commune	song_luy	Xã	77317	xa song luy song luy song luy lam dong 77317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56165
23032	VN	68	Lương Sơn	Luong Son	Xã Lương Sơn	Luong Son Commune	luong_son	Xã	77320	xa luong son luong son luong son lam dong 77320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561716
23041	VN	68	Hồng Thái	Hong Thai	Xã Hồng Thái	Hong Thai Commune	hong_thai	Xã	77321	xa hong thai hong thai hong thai lam dong 77321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56179
23053	VN	68	Hoà Thắng	Hoa Thang	Xã Hoà Thắng	Hoa Thang Commune	hoa_thang	Xã	77322	xa hoa thang hoa thang hoa thang lam dong 77322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561857
23059	VN	68	Hàm Thuận	Ham Thuan	Xã Hàm Thuận	Ham Thuan Commune	ham_thuan	Xã	77423	xa ham thuan ham thuan ham thuan lam dong 77423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.561924
23065	VN	68	La Dạ	La Da	Xã La Dạ	La Da Commune	la_da	Xã	77413	xa la da la da la da lam dong 77413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56199
23074	VN	68	Đông Giang	Dong Giang	Xã Đông Giang	Dong Giang Commune	dong_giang	Xã	77414	xa dong giang dong giang dong giang lam dong 77414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562058
23086	VN	68	Hồng Sơn	Hong Son	Xã Hồng Sơn	Hong Son Commune	hong_son	Xã	77407	xa hong son hong son hong son lam dong 77407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562266
23089	VN	68	Hàm Thuận Bắc	Ham Thuan Bac	Xã Hàm Thuận Bắc	Ham Thuan Bac Commune	ham_thuan_bac	Xã	77424	xa ham thuan bac ham thuan bac ham thuan bac lam dong 77424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562354
23095	VN	68	Hàm Liêm	Ham Liem	Xã Hàm Liêm	Ham Liem Commune	ham_liem	Xã	77417	xa ham liem ham liem ham liem lam dong 77417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562425
23110	VN	68	Hàm Thuận Nam	Ham Thuan Nam	Xã Hàm Thuận Nam	Ham Thuan Nam Commune	ham_thuan_nam	Xã	77719	xa ham thuan nam ham thuan nam ham thuan nam lam dong 77719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562495
23122	VN	68	Hàm Thạnh	Ham Thanh	Xã Hàm Thạnh	Ham Thanh Commune	ham_thanh	Xã	77714	xa ham thanh ham thanh ham thanh lam dong 77714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562564
23128	VN	68	Hàm Kiệm	Ham Kiem	Xã Hàm Kiệm	Ham Kiem Commune	ham_kiem	Xã	77711	xa ham kiem ham kiem ham kiem lam dong 77711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562634
23134	VN	68	Tân Lập	Tan Lap	Xã Tân Lập	Tan Lap Commune	tan_lap	Xã	77715	xa tan lap tan lap tan lap lam dong 77715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562704
23143	VN	68	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	77718	xa tan thanh tan thanh tan thanh lam dong 77718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.562919
23149	VN	68	Tánh Linh	Tanh Linh	Xã Tánh Linh	Tanh Linh Commune	tanh_linh	Xã	77520	xa tanh linh tanh linh tanh linh lam dong 77520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563028
23152	VN	68	Bắc Ruộng	Bac Ruong	Xã Bắc Ruộng	Bac Ruong Commune	bac_ruong	Xã	77511	xa bac ruong bac ruong bac ruong lam dong 77511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563119
23158	VN	68	Nghị Đức	Nghi Duc	Xã Nghị Đức	Nghi Duc Commune	nghi_duc	Xã	77513	xa nghi duc nghi duc nghi duc lam dong 77513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563198
23173	VN	68	Đồng Kho	Dong Kho	Xã Đồng Kho	Dong Kho Commune	dong_kho	Xã	77508	xa dong kho dong kho dong kho lam dong 77508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563312
23188	VN	68	Suối Kiết	Suoi Kiet	Xã Suối Kiết	Suoi Kiet Commune	suoi_kiet	Xã	77519	xa suoi kiet suoi kiet suoi kiet lam dong 77519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563624
23191	VN	68	Đức Linh	Duc Linh	Xã Đức Linh	Duc Linh Commune	duc_linh	Xã	77569	xa duc linh duc linh duc linh lam dong 77569	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563764
23194	VN	68	Hoài Đức	Hoai Duc	Xã Hoài Đức	Hoai Duc Commune	hoai_duc	Xã	77571	xa hoai duc hoai duc hoai duc lam dong 77571	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563852
23200	VN	68	Nam Thành	Nam Thanh	Xã Nam Thành	Nam Thanh Commune	nam_thanh	Xã	77570	xa nam thanh nam thanh nam thanh lam dong 77570	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.563986
23227	VN	68	Trà Tân	Tra Tan	Xã Trà Tân	Tra Tan Commune	tra_tan	Xã	77567	xa tra tan tra tan tra tan lam dong 77567	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.564098
23230	VN	68	Tân Minh	Tan Minh	Xã Tân Minh	Tan Minh Commune	tan_minh	Xã	77609	xa tan minh tan minh tan minh lam dong 77609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.564263
23231	VN	68	Phước Hội	Phuoc Hoi	Phường Phước Hội	Phuoc Hoi Ward	phuoc_hoi	Phường	77656	phuong phuoc hoi phuoc hoi phuoc hoi lam dong 77656	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.564586
23235	VN	68	La Gi	La Gi	Phường La Gi	La Gi Ward	la_gi	Phường	77665	phuong la gi la gi la gi lam dong 77665	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.564873
23236	VN	68	Hàm Tân	Ham Tan	Xã Hàm Tân	Ham Tan Commune	ham_tan	Xã	77616	xa ham tan ham tan ham tan lam dong 77616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.564945
23246	VN	68	Tân Hải	Tan Hai	Xã Tân Hải	Tan Hai Commune	tan_hai	Xã	77660	xa tan hai tan hai tan hai lam dong 77660	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.565027
23266	VN	68	Sơn Mỹ	Son My	Xã Sơn Mỹ	Son My Commune	son_my	Xã	77613	xa son my son my son my lam dong 77613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56517
23272	VN	68	Phú Quý	Phu Quy	Đặc khu Phú Quý	Phu Quy Special administrative region	phu_quy	Đặc khu	77809	dac khu phu quy phu quy phu quy lam dong 77809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.565459
24611	VN	68	Bắc Gia Nghĩa	Bac Gia Nghia	Phường Bắc Gia Nghĩa	Bac Gia Nghia Ward	bac_gia_nghia	Phường	65115	phuong bac gia nghia bac gia nghia bac gia nghia lam dong 65115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.565609
24615	VN	68	Nam Gia Nghĩa	Nam Gia Nghia	Phường Nam Gia Nghĩa	Nam Gia Nghia Ward	nam_gia_nghia	Phường	65116	phuong nam gia nghia nam gia nghia nam gia nghia lam dong 65116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56582
24616	VN	68	Quảng Sơn	Quang Son	Xã Quảng Sơn	Quang Son Commune	quang_son	Xã	65211	xa quang son quang son quang son lam dong 65211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.566016
24617	VN	68	Đông Gia Nghĩa	Dong Gia Nghia	Phường Đông Gia Nghĩa	Dong Gia Nghia Ward	dong_gia_nghia	Phường	65114	phuong dong gia nghia dong gia nghia dong gia nghia lam dong 65114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.566387
24620	VN	68	Quảng Hoà	Quang Hoa	Xã Quảng Hoà	Quang Hoa Commune	quang_hoa	Xã	65212	xa quang hoa quang hoa quang hoa lam dong 65212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.567179
24631	VN	68	Quảng Khê	Quang Khe	Xã Quảng Khê	Quang Khe Commune	quang_khe	Xã	65206	xa quang khe quang khe quang khe lam dong 65206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.567592
24637	VN	68	Tà Đùng	Ta Dung	Xã Tà Đùng	Ta Dung Commune	ta_dung	Xã	65213	xa ta dung ta dung ta dung lam dong 65213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.567881
24640	VN	68	Cư Jút	Cu Jut	Xã Cư Jút	Cu Jut Commune	cu_jut	Xã	65414	xa cu jut cu jut cu jut lam dong 65414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.568017
24646	VN	68	Đắk Wil	Dak Wil	Xã Đắk Wil	Dak Wil Commune	dak_wil	Xã	65413	xa dak wil dak wil dak wil lam dong 65413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.568097
24649	VN	68	Nam Dong	Nam Dong	Xã Nam Dong	Nam Dong Commune	nam_dong	Xã	65410	xa nam dong nam dong nam dong lam dong 65410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5683
24664	VN	68	Đức Lập	Duc Lap	Xã Đức Lập	Duc Lap Commune	duc_lap	Xã	65516	xa duc lap duc lap duc lap lam dong 65516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.568447
24670	VN	68	Đắk Mil	Dak Mil	Xã Đắk Mil	Dak Mil Commune	dak_mil	Xã	65517	xa dak mil dak mil dak mil lam dong 65517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.56862
24678	VN	68	Đắk Sắk	Dak Sak	Xã Đắk Sắk	Dak Sak Commune	dak_sak	Xã	65509	xa dak sak dak sak dak sak lam dong 65509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.568916
24682	VN	68	Thuận An	Thuan An	Xã Thuận An	Thuan An Commune	thuan_an	Xã	65507	xa thuan an thuan an thuan an lam dong 65507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.569307
24688	VN	68	Krông Nô	Krong No	Xã Krông Nô	Krong No Commune	krong_no	Xã	65318	xa krong no krong no krong no lam dong 65318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.569591
24697	VN	68	Nam Đà	Nam Da	Xã Nam Đà	Nam Da Commune	nam_da	Xã	65308	xa nam da nam da nam da lam dong 65308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.569842
24703	VN	68	Nâm Nung	Nam Nung	Xã Nâm Nung	Nam Nung Commune	nam_nung	Xã	65313	xa nam nung nam nung nam nung lam dong 65313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.570493
24712	VN	68	Quảng Phú	Quang Phu	Xã Quảng Phú	Quang Phu Commune	quang_phu	Xã	65317	xa quang phu quang phu quang phu lam dong 65317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.57073
24717	VN	68	Đức An	Duc An	Xã Đức An	Duc An Commune	duc_an	Xã	65606	xa duc an duc an duc an lam dong 65606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.570914
24718	VN	68	Đắk Song	Dak Song	Xã Đắk Song	Dak Song Commune	dak_song	Xã	65615	xa dak song dak song dak song lam dong 65615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571058
24722	VN	68	Thuận Hạnh	Thuan Hanh	Xã Thuận Hạnh	Thuan Hanh Commune	thuan_hanh	Xã	65610	xa thuan hanh thuan hanh thuan hanh lam dong 65610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571166
24730	VN	68	Trường Xuân	Truong Xuan	Xã Trường Xuân	Truong Xuan Commune	truong_xuan	Xã	65614	xa truong xuan truong xuan truong xuan lam dong 65614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571277
24733	VN	68	Kiến Đức	Kien Duc	Xã Kiến Đức	Kien Duc Commune	kien_duc	Xã	65806	xa kien duc kien duc kien duc lam dong 65806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571382
24736	VN	68	Quảng Trực	Quang Truc	Xã Quảng Trực	Quang Truc Commune	quang_truc	Xã	65711	xa quang truc quang truc quang truc lam dong 65711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571492
24739	VN	68	Tuy Đức	Tuy Duc	Xã Tuy Đức	Tuy Duc Commune	tuy_duc	Xã	65712	xa tuy duc tuy duc tuy duc lam dong 65712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571779
24748	VN	68	Quảng Tân	Quang Tan	Xã Quảng Tân	Quang Tan Commune	quang_tan	Xã	65709	xa quang tan quang tan quang tan lam dong 65709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.571955
24751	VN	68	Nhân Cơ	Nhan Co	Xã Nhân Cơ	Nhan Co Commune	nhan_co	Xã	65810	xa nhan co nhan co nhan co lam dong 65810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.572146
24760	VN	68	Quảng Tín	Quang Tin	Xã Quảng Tín	Quang Tin Commune	quang_tin	Xã	65807	xa quang tin quang tin quang tin lam dong 65807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.572332
24778	VN	68	Lâm Viên - Đà Lạt	Lam Vien - Da Lat	Phường Lâm Viên - Đà Lạt	Lam Vien - Da Lat Ward	lam_vien_da_lat	Phường	66124	phuong lam vien da lat lam vien da lat lam vien da lat lam dong 66124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.572713
24781	VN	68	Xuân Hương - Đà Lạt	Xuan Huong - Da Lat	Phường Xuân Hương - Đà Lạt	Xuan Huong - Da Lat Ward	xuan_huong_da_lat	Phường	66122	phuong xuan huong da lat xuan huong da lat xuan huong da lat lam dong 66122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.573722
24787	VN	68	Cam Ly - Đà Lạt	Cam Ly - Da Lat	Phường Cam Ly - Đà Lạt	Cam Ly - Da Lat Ward	cam_ly_da_lat	Phường	66123	phuong cam ly da lat cam ly da lat cam ly da lat lam dong 66123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.574119
24805	VN	68	Xuân Trường - Đà Lạt	Xuan Truong - Da Lat	Phường Xuân Trường - Đà Lạt	Xuan Truong - Da Lat Ward	xuan_truong_da_lat	Phường	66125	phuong xuan truong da lat xuan truong da lat xuan truong da lat lam dong 66125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.574469
24820	VN	68	2 Bảo Lộc	2 Bao Loc	Phường 2 Bảo Lộc	Ward 2 Bao Loc	2_bao_loc	Phường	66468	phuong 2 bao loc 2 bao loc 2 bao loc lam dong 66468	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.574767
24823	VN	68	1 Bảo Lộc	1 Bao Loc	Phường 1 Bảo Lộc	Ward 1 Bao Loc	1_bao_loc	Phường	66467	phuong 1 bao loc 1 bao loc 1 bao loc lam dong 66467	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.575447
24829	VN	68	B'Lao	B'Lao	Phường B'Lao	B'Lao Ward	blao	Phường	66459	phuong b lao b lao b lao lam dong 66459	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.575739
24841	VN	68	3 Bảo Lộc	3 Bao Loc	Phường 3 Bảo Lộc	Ward 3 Bao Loc	3_bao_loc	Phường	66469	phuong 3 bao loc 3 bao loc 3 bao loc lam dong 66469	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.57588
24846	VN	68	Lang Biang - Đà Lạt	Lang Biang - Da Lat	Phường Lang Biang - Đà Lạt	Lang Biang - Da Lat Ward	lang_biang_da_lat	Phường	66126	phuong lang biang da lat lang biang da lat lang biang da lat lam dong 66126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.575979
24848	VN	68	Lạc Dương	Lac Duong	Xã Lạc Dương	Lac Duong Commune	lac_duong	Xã	66917	xa lac duong lac duong lac duong lam dong 66917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576097
24853	VN	68	Đam Rông 4	Dam Rong 4	Xã Đam Rông 4	Commune Dam Rong 4	dam_rong_4	Xã	66267	xa dam rong 4 dam rong 4 dam rong 4 lam dong 66267	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576204
24868	VN	68	Nam Ban Lâm Hà	Nam Ban Lam Ha	Xã Nam Ban Lâm Hà	Nam Ban Lam Ha Commune	nam_ban_lam_ha	Xã	66313	xa nam ban lam ha nam ban lam ha nam ban lam ha lam dong 66313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576318
24871	VN	68	Đinh Văn Lâm Hà	Dinh Van Lam Ha	Xã Đinh Văn Lâm Hà	Dinh Van Lam Ha Commune	dinh_van_lam_ha	Xã	66322	xa dinh van lam ha dinh van lam ha dinh van lam ha lam dong 66322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576479
24875	VN	68	Đam Rông 3	Dam Rong 3	Xã Đam Rông 3	Commune Dam Rong 3	dam_rong_3	Xã	66266	xa dam rong 3 dam rong 3 dam rong 3 lam dong 66266	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576611
24877	VN	68	Đam Rông 2	Dam Rong 2	Xã Đam Rông 2	Commune Dam Rong 2	dam_rong_2	Xã	66265	xa dam rong 2 dam rong 2 dam rong 2 lam dong 66265	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576731
24883	VN	68	Nam Hà Lâm Hà	Nam Ha Lam Ha	Xã Nam Hà Lâm Hà	Nam Ha Lam Ha Commune	nam_ha_lam_ha	Xã	66307	xa nam ha lam ha nam ha lam ha nam ha lam ha lam dong 66307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.576851
24886	VN	68	Đam Rông 1	Dam Rong 1	Xã Đam Rông 1	Commune Dam Rong 1	dam_rong_1	Xã	66264	xa dam rong 1 dam rong 1 dam rong 1 lam dong 66264	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.57695
24895	VN	68	Phú Sơn Lâm Hà	Phu Son Lam Ha	Xã Phú Sơn Lâm Hà	Phu Son Lam Ha Commune	phu_son_lam_ha	Xã	66316	xa phu son lam ha phu son lam ha phu son lam ha lam dong 66316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577074
24907	VN	68	Phúc Thọ Lâm Hà	Phuc Tho Lam Ha	Xã Phúc Thọ Lâm Hà	Phuc Tho Lam Ha Commune	phuc_tho_lam_ha	Xã	66317	xa phuc tho lam ha phuc tho lam ha phuc tho lam ha lam dong 66317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5772
24916	VN	68	Tân Hà Lâm Hà	Tan Ha Lam Ha	Xã Tân Hà Lâm Hà	Tan Ha Lam Ha Commune	tan_ha_lam_ha	Xã	66311	xa tan ha lam ha tan ha lam ha tan ha lam ha lam dong 66311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577342
24931	VN	68	Đơn Dương	Don Duong	Xã Đơn Dương	Don Duong Commune	don_duong	Xã	66916	xa don duong don duong don duong lam dong 66916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577485
24934	VN	68	D'Ran	D'Ran	Xã D'Ran	D'Ran Commune	dran	Xã	66915	xa d ran d ran d ran lam dong 66915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577594
24943	VN	68	Ka Đô	Ka Do	Xã Ka Đô	Ka Do Commune	ka_do	Xã	66913	xa ka do ka do ka do lam dong 66913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577691
24955	VN	68	Quảng Lập	Quang Lap	Xã Quảng Lập	Quang Lap Commune	quang_lap	Xã	66907	xa quang lap quang lap quang lap lam dong 66907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577769
24958	VN	68	Đức Trọng	Duc Trong	Xã Đức Trọng	Duc Trong Commune	duc_trong	Xã	66821	xa duc trong duc trong duc trong lam dong 66821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577845
24967	VN	68	Hiệp Thạnh	Hiep Thanh	Xã Hiệp Thạnh	Hiep Thanh Commune	hiep_thanh	Xã	66807	xa hiep thanh hiep thanh hiep thanh lam dong 66807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577916
24976	VN	68	Tân Hội	Tan Hoi	Xã Tân Hội	Tan Hoi Commune	tan_hoi	Xã	66810	xa tan hoi tan hoi tan hoi lam dong 66810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.577988
24985	VN	68	Ninh Gia	Ninh Gia	Xã Ninh Gia	Ninh Gia Commune	ninh_gia	Xã	66815	xa ninh gia ninh gia ninh gia lam dong 66815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.578055
24988	VN	68	Tà Năng	Ta Nang	Xã Tà Năng	Ta Nang Commune	ta_nang	Xã	66819	xa ta nang ta nang ta nang lam dong 66819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.578155
24991	VN	68	Tà Hine	Ta Hine	Xã Tà Hine	Ta Hine Commune	ta_hine	Xã	66816	xa ta hine ta hine ta hine lam dong 66816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.578254
25000	VN	68	Di Linh	Di Linh	Xã Di Linh	Di Linh Commune	di_linh	Xã	66706	xa di linh di linh di linh lam dong 66706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.578575
25007	VN	68	Đinh Trang Thượng	Dinh Trang Thuong	Xã Đinh Trang Thượng	Dinh Trang Thuong Commune	dinh_trang_thuong	Xã	66716	xa dinh trang thuong dinh trang thuong dinh trang thuong lam dong 66716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.57869
25015	VN	68	Gia Hiệp	Gia Hiep	Xã Gia Hiệp	Gia Hiep Commune	gia_hiep	Xã	66713	xa gia hiep gia hiep gia hiep lam dong 66713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.578796
25018	VN	68	Bảo Thuận	Bao Thuan	Xã Bảo Thuận	Bao Thuan Commune	bao_thuan	Xã	66711	xa bao thuan bao thuan bao thuan lam dong 66711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.578902
25036	VN	68	Hoà Ninh	Hoa Ninh	Xã Hoà Ninh	Hoa Ninh Commune	hoa_ninh	Xã	66720	xa hoa ninh hoa ninh hoa ninh lam dong 66720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579009
25042	VN	68	Hoà Bắc	Hoa Bac	Xã Hoà Bắc	Hoa Bac Commune	hoa_bac	Xã	66722	xa hoa bac hoa bac hoa bac lam dong 66722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579104
25051	VN	68	Sơn Điền	Son Dien	Xã Sơn Điền	Son Dien Commune	son_dien	Xã	66723	xa son dien son dien son dien lam dong 66723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579206
25054	VN	68	Bảo Lâm 1	Bao Lam 1	Xã Bảo Lâm 1	Commune Bao Lam 1	bao_lam_1	Xã	66420	xa bao lam 1 bao lam 1 bao lam 1 lam dong 66420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579337
25057	VN	68	Bảo Lâm 5	Bao Lam 5	Xã Bảo Lâm 5	Commune Bao Lam 5	bao_lam_5	Xã	66424	xa bao lam 5 bao lam 5 bao lam 5 lam dong 66424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579433
25063	VN	68	Bảo Lâm 4	Bao Lam 4	Xã Bảo Lâm 4	Commune Bao Lam 4	bao_lam_4	Xã	66423	xa bao lam 4 bao lam 4 bao lam 4 lam dong 66423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579506
25084	VN	68	Bảo Lâm 2	Bao Lam 2	Xã Bảo Lâm 2	Commune Bao Lam 2	bao_lam_2	Xã	66421	xa bao lam 2 bao lam 2 bao lam 2 lam dong 66421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579596
25093	VN	68	Bảo Lâm 3	Bao Lam 3	Xã Bảo Lâm 3	Commune Bao Lam 3	bao_lam_3	Xã	66422	xa bao lam 3 bao lam 3 bao lam 3 lam dong 66422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579673
25099	VN	68	Đạ Huoai	Da Huoai	Xã Đạ Huoai	Da Huoai Commune	da_huoai	Xã	66666	xa da huoai da huoai da huoai lam dong 66666	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579768
25105	VN	68	Đạ Huoai 2	Da Huoai 2	Xã Đạ Huoai 2	Commune Da Huoai 2	da_huoai_2	Xã	66667	xa da huoai 2 da huoai 2 da huoai 2 lam dong 66667	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579849
25114	VN	68	Đạ Huoai 3	Da Huoai 3	Xã Đạ Huoai 3	Commune Da Huoai 3	da_huoai_3	Xã	66662	xa da huoai 3 da huoai 3 da huoai 3 lam dong 66662	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579922
25126	VN	68	Đạ Tẻh	Da Teh	Xã Đạ Tẻh	Da Teh Commune	da_teh	Xã	66606	xa da teh da teh da teh lam dong 66606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.579994
25135	VN	68	Đạ Tẻh 3	Da Teh 3	Xã Đạ Tẻh 3	Commune Da Teh 3	da_teh_3	Xã	66618	xa da teh 3 da teh 3 da teh 3 lam dong 66618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580065
25138	VN	68	Đạ Tẻh 2	Da Teh 2	Xã Đạ Tẻh 2	Commune Da Teh 2	da_teh_2	Xã	66617	xa da teh 2 da teh 2 da teh 2 lam dong 66617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580137
25159	VN	68	Cát Tiên	Cat Tien	Xã Cát Tiên	Cat Tien Commune	cat_tien	Xã	66506	xa cat tien cat tien cat tien lam dong 66506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580223
25162	VN	68	Cát Tiên 3	Cat Tien 3	Xã Cát Tiên 3	Commune Cat Tien 3	cat_tien_3	Xã	66518	xa cat tien 3 cat tien 3 cat tien 3 lam dong 66518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580304
25180	VN	68	Cát Tiên 2	Cat Tien 2	Xã Cát Tiên 2	Commune Cat Tien 2	cat_tien_2	Xã	66517	xa cat tien 2 cat tien 2 cat tien 2 lam dong 66517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580378
25195	VN	75	Bình Phước	Binh Phuoc	Phường Bình Phước	Binh Phuoc Ward	binh_phuoc	Phường	67114	phuong binh phuoc binh phuoc binh phuoc dong nai 67114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580455
25210	VN	75	Đồng Xoài	Dong Xoai	Phường Đồng Xoài	Dong Xoai Ward	dong_xoai	Phường	67115	phuong dong xoai dong xoai dong xoai dong nai 67115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580529
25217	VN	75	Phước Long	Phuoc Long	Phường Phước Long	Phuoc Long Ward	phuoc_long	Phường	67716	phuong phuoc long phuoc long phuoc long dong nai 67716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58063
25220	VN	75	Phước Bình	Phuoc Binh	Phường Phước Bình	Phuoc Binh Ward	phuoc_binh	Phường	67407	phuong phuoc binh phuoc binh phuoc binh dong nai 67407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580747
25222	VN	75	Bù Gia Mập	Bu Gia Map	Xã Bù Gia Mập	Bu Gia Map Commune	bu_gia_map	Xã	67513	xa bu gia map bu gia map bu gia map dong nai 67513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580838
25225	VN	75	Đăk Ơ	Dak O	Xã Đăk Ơ	Dak O Commune	dak_o	Xã	67512	xa dak o dak o dak o dong nai 67512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.580917
25231	VN	75	Đa Kia	Da Kia	Xã Đa Kia	Da Kia Commune	da_kia	Xã	67509	xa da kia da kia da kia dong nai 67509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.581022
25246	VN	75	Bình Tân	Binh Tan	Xã Bình Tân	Binh Tan Commune	binh_tan	Xã	67714	xa binh tan binh tan binh tan dong nai 67714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.581111
25252	VN	75	Phú Riềng	Phu Rieng	Xã Phú Riềng	Phu Rieng Commune	phu_rieng	Xã	67706	xa phu rieng phu rieng phu rieng dong nai 67706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.581194
25255	VN	75	Long Hà	Long Ha	Xã Long Hà	Long Ha Commune	long_ha	Xã	67711	xa long ha long ha long ha dong nai 67711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58129
25261	VN	75	Phú Trung	Phu Trung	Xã Phú Trung	Phu Trung Commune	phu_trung	Xã	67707	xa phu trung phu trung phu trung dong nai 67707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.581454
25267	VN	75	Phú Nghĩa	Phu Nghia	Xã Phú Nghĩa	Phu Nghia Commune	phu_nghia	Xã	67506	xa phu nghia phu nghia phu nghia dong nai 67506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.581843
25270	VN	75	Lộc Ninh	Loc Ninh	Phường Lộc Ninh	Loc Ninh Ward	loc_ninh	Phường	67606	phuong loc ninh loc ninh loc ninh dong nai 67606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.581975
25279	VN	75	Lộc Tấn	Loc Tan	Xã Lộc Tấn	Loc Tan Commune	loc_tan	Xã	67612	xa loc tan loc tan loc tan dong nai 67612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582183
25280	VN	75	Lộc Thạnh	Loc Thanh	Xã Lộc Thạnh	Loc Thanh Commune	loc_thanh	Xã	67611	xa loc thanh loc thanh loc thanh dong nai 67611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582349
25292	VN	75	Lộc Quang	Loc Quang	Xã Lộc Quang	Loc Quang Commune	loc_quang	Xã	67620	xa loc quang loc quang loc quang dong nai 67620	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582432
25294	VN	75	Lộc Thành	Loc Thanh	Xã Lộc Thành	Loc Thanh Commune	loc_thanh	Xã	67614	xa loc thanh loc thanh loc thanh dong nai 67614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582534
25303	VN	75	Lộc Hưng	Loc Hung	Xã Lộc Hưng	Loc Hung Commune	loc_hung	Xã	67616	xa loc hung loc hung loc hung dong nai 67616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582631
25308	VN	75	Thiện Hưng	Thien Hung	Xã Thiện Hưng	Thien Hung Commune	thien_hung	Xã	67659	xa thien hung thien hung thien hung dong nai 67659	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582723
25309	VN	75	Hưng Phước	Hung Phuoc	Xã Hưng Phước	Hung Phuoc Commune	hung_phuoc	Xã	67658	xa hung phuoc hung phuoc hung phuoc dong nai 67658	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582813
25318	VN	75	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	67662	xa tan tien tan tien tan tien dong nai 67662	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582891
25326	VN	75	Bình Long	Binh Long	Phường Bình Long	Binh Long Ward	binh_long	Phường	67862	phuong binh long binh long binh long dong nai 67862	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.582962
25333	VN	75	An Lộc	An Loc	Phường An Lộc	An Loc Ward	an_loc	Phường	67863	phuong an loc an loc an loc dong nai 67863	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583036
25345	VN	75	Tân Hưng	Tan Hung	Xã Tân Hưng	Tan Hung Commune	tan_hung	Xã	67809	xa tan hung tan hung tan hung dong nai 67809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583221
25349	VN	75	Minh Đức	Minh Duc	Xã Minh Đức	Minh Duc Commune	minh_duc	Xã	67816	xa minh duc minh duc minh duc dong nai 67816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583321
25351	VN	75	Tân Quan	Tan Quan	Xã Tân Quan	Tan Quan Commune	tan_quan	Xã	67807	xa tan quan tan quan tan quan dong nai 67807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583413
25357	VN	75	Tân Khai	Tan Khai	Phường Tân Khai	Tan Khai Ward	tan_khai	Phường	67806	phuong tan khai tan khai tan khai dong nai 67806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583551
25363	VN	75	Đồng Phú	Dong Phu	Phường Đồng Phú	Dong Phu Ward	dong_phu	Phường	67217	phuong dong phu dong phu dong phu dong nai 67217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5837
25378	VN	75	Tân Lợi	Tan Loi	Xã Tân Lợi	Tan Loi Commune	tan_loi	Xã	67210	xa tan loi tan loi tan loi dong nai 67210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583804
25387	VN	75	Thuận Lợi	Thuan Loi	Xã Thuận Lợi	Thuan Loi Commune	thuan_loi	Xã	67216	xa thuan loi thuan loi thuan loi dong nai 67216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.583956
25390	VN	75	Đồng Tâm	Dong Tam	Xã Đồng Tâm	Dong Tam Commune	dong_tam	Xã	67213	xa dong tam dong tam dong tam dong nai 67213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584039
25396	VN	75	Bù Đăng	Bu Dang	Xã Bù Đăng	Bu Dang Commune	bu_dang	Xã	67322	xa bu dang bu dang bu dang dong nai 67322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584143
25399	VN	75	Đak Nhau	Dak Nhau	Xã Đak Nhau	Dak Nhau Commune	dak_nhau	Xã	67310	xa dak nhau dak nhau dak nhau dong nai 67310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584227
25402	VN	75	Thọ Sơn	Tho Son	Xã Thọ Sơn	Tho Son Commune	tho_son	Xã	67308	xa tho son tho son tho son dong nai 67308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584305
25405	VN	75	Bom Bo	Bom Bo	Xã Bom Bo	Bom Bo Commune	bom_bo	Xã	67312	xa bom bo bom bo bom bo dong nai 67312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584382
25417	VN	75	Nghĩa Trung	Nghia Trung	Xã Nghĩa Trung	Nghia Trung Commune	nghia_trung	Xã	67317	xa nghia trung nghia trung nghia trung dong nai 67317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584461
25420	VN	75	Phước Sơn	Phuoc Son	Xã Phước Sơn	Phuoc Son Commune	phuoc_son	Xã	67320	xa phuoc son phuoc son phuoc son dong nai 67320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584538
25432	VN	75	Chơn Thành	Chon Thanh	Phường Chơn Thành	Chon Thanh Ward	chon_thanh	Phường	67915	phuong chon thanh chon thanh chon thanh dong nai 67915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584636
25441	VN	75	Minh Hưng	Minh Hung	Phường Minh Hưng	Minh Hung Ward	minh_hung	Phường	67912	phuong minh hung minh hung minh hung dong nai 67912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584717
25450	VN	75	Nha Bích	Nha Bich	Xã Nha Bích	Nha Bich Commune	nha_bich	Xã	67908	xa nha bich nha bich nha bich dong nai 67908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584799
25993	VN	75	Trảng Dài	Trang Dai	Phường Trảng Dài	Trang Dai Ward	trang_dai	Phường	76116	phuong trang dai trang dai trang dai dong nai 76116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58488
26005	VN	75	Hố Nai	Ho Nai	Phường Hố Nai	Ho Nai Ward	ho_nai	Phường	76138	phuong ho nai ho nai ho nai dong nai 76138	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.584959
26017	VN	75	Tam Hiệp	Tam Hiep	Phường Tam Hiệp	Tam Hiep Ward	tam_hiep	Phường	76109	phuong tam hiep tam hiep tam hiep dong nai 76109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585037
26020	VN	75	Long Bình	Long Binh	Phường Long Bình	Long Binh Ward	long_binh	Phường	76134	phuong long binh long binh long binh dong nai 76134	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585117
26041	VN	75	Trấn Biên	Tran Bien	Phường Trấn Biên	Tran Bien Ward	tran_bien	Phường	76137	phuong tran bien tran bien tran bien dong nai 76137	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585196
26068	VN	75	Biên Hoà	Bien Hoa	Phường Biên Hoà	Bien Hoa Ward	bien_hoa	Phường	76136	phuong bien hoa bien hoa bien hoa dong nai 76136	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585275
26080	VN	75	Long Khánh	Long Khanh	Phường Long Khánh	Long Khanh Ward	long_khanh	Phường	76471	phuong long khanh long khanh long khanh dong nai 76471	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585344
26089	VN	75	Bình Lộc	Binh Loc	Phường Bình Lộc	Binh Loc Ward	binh_loc	Phường	76461	phuong binh loc binh loc binh loc dong nai 76461	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585412
26098	VN	75	Bảo Vinh	Bao Vinh	Phường Bảo Vinh	Bao Vinh Ward	bao_vinh	Phường	76459	phuong bao vinh bao vinh bao vinh dong nai 76459	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585488
26104	VN	75	Xuân Lập	Xuan Lap	Phường Xuân Lập	Xuan Lap Ward	xuan_lap	Phường	76468	phuong xuan lap xuan lap xuan lap dong nai 76468	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585565
26113	VN	75	Hàng Gòn	Hang Gon	Phường Hàng Gòn	Hang Gon Ward	hang_gon	Phường	76470	phuong hang gon hang gon hang gon dong nai 76470	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585634
26116	VN	75	Tân Phú	Tan Phu	Phường Tân Phú	Tan Phu Ward	tan_phu	Phường	76806	phuong tan phu tan phu tan phu dong nai 76806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585754
26119	VN	75	Đak Lua	Dak Lua	Xã Đak Lua	Dak Lua Commune	dak_lua	Xã	76814	xa dak lua dak lua dak lua dong nai 76814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585827
26122	VN	75	Nam Cát Tiên	Nam Cat Tien	Xã Nam Cát Tiên	Nam Cat Tien Commune	nam_cat_tien	Xã	76813	xa nam cat tien nam cat tien nam cat tien dong nai 76813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.585962
26134	VN	75	Tà Lài	Ta Lai	Xã Tà Lài	Ta Lai Commune	ta_lai	Xã	76817	xa ta lai ta lai ta lai dong nai 76817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586093
26158	VN	75	Phú Lâm	Phu Lam	Xã Phú Lâm	Phu Lam Commune	phu_lam	Xã	76821	xa phu lam phu lam phu lam dong nai 76821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586172
26170	VN	75	Trị An	Tri An	Phường Trị An	Tri An Ward	tri_an	Phường	76910	phuong tri an tri an tri an dong nai 76910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586246
26173	VN	75	Phú Lý	Phu Ly	Xã Phú Lý	Phu Ly Commune	phu_ly	Xã	76908	xa phu ly phu ly phu ly dong nai 76908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586311
26179	VN	75	Tân An	Tan An	Xã Tân An	Tan An Commune	tan_an	Xã	76911	xa tan an tan an tan an dong nai 76911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586393
26188	VN	75	Tân Triều	Tan Trieu	Phường Tân Triều	Tan Trieu Ward	tan_trieu	Phường	76139	phuong tan trieu tan trieu tan trieu dong nai 76139	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586472
26206	VN	75	Định Quán	Dinh Quan	Xã Định Quán	Dinh Quan Commune	dinh_quan	Xã	76706	xa dinh quan dinh quan dinh quan dong nai 76706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586552
26209	VN	75	Thanh Sơn	Thanh Son	Xã Thanh Sơn	Thanh Son Commune	thanh_son	Xã	76711	xa thanh son thanh son thanh son dong nai 76711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586629
26215	VN	75	Phú Vinh	Phu Vinh	Xã Phú Vinh	Phu Vinh Commune	phu_vinh	Xã	76709	xa phu vinh phu vinh phu vinh dong nai 76709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586705
26221	VN	75	Phú Hoà	Phu Hoa	Xã Phú Hoà	Phu Hoa Commune	phu_hoa	Xã	76707	xa phu hoa phu hoa phu hoa dong nai 76707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58685
26227	VN	75	La Ngà	La Nga	Xã La Ngà	La Nga Commune	la_nga	Xã	76714	xa la nga la nga la nga dong nai 76714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.586934
26248	VN	75	Trảng Bom	Trang Bom	Phường Trảng Bom	Trang Bom Ward	trang_bom	Phường	76306	phuong trang bom trang bom trang bom dong nai 76306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587012
26254	VN	75	Bàu Hàm	Bau Ham	Xã Bàu Hàm	Bau Ham Commune	bau_ham	Xã	76309	xa bau ham bau ham bau ham dong nai 76309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587089
26278	VN	75	Bình Minh	Binh Minh	Xã Bình Minh	Binh Minh Commune	binh_minh	Xã	76315	xa binh minh binh minh binh minh dong nai 76315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587166
26281	VN	75	Hưng Thịnh	Hung Thinh	Xã Hưng Thịnh	Hung Thinh Commune	hung_thinh	Xã	76322	xa hung thinh hung thinh hung thinh dong nai 76322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587242
26296	VN	75	An Viễn	An Vien	Xã An Viễn	An Vien Commune	an_vien	Xã	76320	xa an vien an vien an vien dong nai 76320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58732
26299	VN	75	Thống Nhất	Thong Nhat	Xã Thống Nhất	Thong Nhat Commune	thong_nhat	Xã	76323	xa thong nhat thong nhat thong nhat dong nai 76323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587399
26311	VN	75	Gia Kiệm	Gia Kiem	Xã Gia Kiệm	Gia Kiem Commune	gia_kiem	Xã	76412	xa gia kiem gia kiem gia kiem dong nai 76412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587468
26326	VN	75	Dầu Giây	Dau Giay	Phường Dầu Giây	Dau Giay Ward	dau_giay	Phường	76406	phuong dau giay dau giay dau giay dong nai 76406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587534
26332	VN	75	Xuân Quế	Xuan Que	Xã Xuân Quế	Xuan Que Commune	xuan_que	Xã	76507	xa xuan que xuan que xuan que dong nai 76507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5876
26341	VN	75	Cẩm Mỹ	Cam My	Xã Cẩm Mỹ	Cam My Commune	cam_my	Xã	76519	xa cam my cam my cam my dong nai 76519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587665
26347	VN	75	Xuân Đường	Xuan Duong	Xã Xuân Đường	Xuan Duong Commune	xuan_duong	Xã	76516	xa xuan duong xuan duong xuan duong dong nai 76516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587731
26359	VN	75	Xuân Đông	Xuan Dong	Xã Xuân Đông	Xuan Dong Commune	xuan_dong	Xã	76513	xa xuan dong xuan dong xuan dong dong nai 76513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.5878
26362	VN	75	Sông Ray	Song Ray	Xã Sông Ray	Song Ray Commune	song_ray	Xã	76509	xa song ray song ray song ray dong nai 76509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587882
26368	VN	75	Long Thành	Long Thanh	Phường Long Thành	Long Thanh Ward	long_thanh	Phường	76206	phuong long thanh long thanh long thanh dong nai 76206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.587961
26374	VN	75	Tam Phước	Tam Phuoc	Phường Tam Phước	Tam Phuoc Ward	tam_phuoc	Phường	76133	phuong tam phuoc tam phuoc tam phuoc dong nai 76133	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588041
26377	VN	75	Phước Tân	Phuoc Tan	Phường Phước Tân	Phuoc Tan Ward	phuoc_tan	Phường	76132	phuong phuoc tan phuoc tan phuoc tan dong nai 76132	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588186
26380	VN	75	Long Hưng	Long Hung	Phường Long Hưng	Long Hung Ward	long_hung	Phường	76131	phuong long hung long hung long hung dong nai 76131	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588376
26383	VN	75	An Phước	An Phuoc	Xã An Phước	An Phuoc Commune	an_phuoc	Xã	76210	xa an phuoc an phuoc an phuoc dong nai 76210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588469
26389	VN	75	Bình An	Binh An	Xã Bình An	Binh An Commune	binh_an	Xã	76208	xa binh an binh an binh an dong nai 76208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588564
26413	VN	75	Long Phước	Long Phuoc	Xã Long Phước	Long Phuoc Commune	long_phuoc	Xã	76213	xa long phuoc long phuoc long phuoc dong nai 76213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588639
26422	VN	75	Phước Thái	Phuoc Thai	Xã Phước Thái	Phuoc Thai Commune	phuoc_thai	Xã	76214	xa phuoc thai phuoc thai phuoc thai dong nai 76214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58871
26425	VN	75	Xuân Lộc	Xuan Loc	Phường Xuân Lộc	Xuan Loc Ward	xuan_loc	Phường	76621	phuong xuan loc xuan loc xuan loc dong nai 76621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588781
26428	VN	75	Xuân Bắc	Xuan Bac	Xã Xuân Bắc	Xuan Bac Commune	xuan_bac	Xã	76610	xa xuan bac xuan bac xuan bac dong nai 76610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.588851
26434	VN	75	Xuân Thành	Xuan Thanh	Xã Xuân Thành	Xuan Thanh Commune	xuan_thanh	Xã	76608	xa xuan thanh xuan thanh xuan thanh dong nai 76608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.58892
26446	VN	75	Xuân Hoà	Xuan Hoa	Xã Xuân Hoà	Xuan Hoa Commune	xuan_hoa	Xã	76619	xa xuan hoa xuan hoa xuan hoa dong nai 76619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589021
26458	VN	75	Xuân Phú	Xuan Phu	Xã Xuân Phú	Xuan Phu Commune	xuan_phu	Xã	76615	xa xuan phu xuan phu xuan phu dong nai 76615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589103
26461	VN	75	Xuân Định	Xuan Dinh	Xã Xuân Định	Xuan Dinh Commune	xuan_dinh	Xã	76614	xa xuan dinh xuan dinh xuan dinh dong nai 76614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589175
26485	VN	75	Nhơn Trạch	Nhon Trach	Phường Nhơn Trạch	Nhon Trach Ward	nhon_trach	Phường	76268	phuong nhon trach nhon trach nhon trach dong nai 76268	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589251
26491	VN	75	Đại Phước	Dai Phuoc	Xã Đại Phước	Dai Phuoc Commune	dai_phuoc	Xã	76259	xa dai phuoc dai phuoc dai phuoc dong nai 76259	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589351
26503	VN	75	Phước An	Phuoc An	Xã Phước An	Phuoc An Commune	phuoc_an	Xã	76267	xa phuoc an phuoc an phuoc an dong nai 76267	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589438
25747	VN	79	Thủ Dầu Một	Thu Dau Mot	Phường Thủ Dầu Một	Thu Dau Mot Ward	thu_dau_mot	Phường	75123	phuong thu dau mot thu dau mot thu dau mot ho chi minh 75123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589584
25750	VN	79	Phú Lợi	Phu Loi	Phường Phú Lợi	Phu Loi Ward	phu_loi	Phường	75110	phuong phu loi phu loi phu loi ho chi minh 75110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589685
25760	VN	79	Bình Dương	Binh Duong	Phường Bình Dương	Binh Duong Ward	binh_duong	Phường	75121	phuong binh duong binh duong binh duong ho chi minh 75121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589775
25768	VN	79	Phú An	Phu An	Phường Phú An	Phu An Ward	phu_an	Phường	75124	phuong phu an phu an phu an ho chi minh 75124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589863
25771	VN	79	Chánh Hiệp	Chanh Hiep	Phường Chánh Hiệp	Chanh Hiep Ward	chanh_hiep	Phường	75122	phuong chanh hiep chanh hiep chanh hiep ho chi minh 75122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.589954
25777	VN	79	Dầu Tiếng	Dau Tieng	Xã Dầu Tiếng	Dau Tieng Commune	dau_tieng	Xã	75806	xa dau tieng dau tieng dau tieng ho chi minh 75806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590058
25780	VN	79	Minh Thạnh	Minh Thanh	Xã Minh Thạnh	Minh Thanh Commune	minh_thanh	Xã	75815	xa minh thanh minh thanh minh thanh ho chi minh 75815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59016
25792	VN	79	Long Hoà	Long Hoa	Xã Long Hoà	Long Hoa Commune	long_hoa	Xã	75812	xa long hoa long hoa long hoa ho chi minh 75812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590239
25807	VN	79	Thanh An	Thanh An	Xã Thanh An	Thanh An Commune	thanh_an	Xã	75807	xa thanh an thanh an thanh an ho chi minh 75807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590364
25813	VN	79	Bến Cát	Ben Cat	Phường Bến Cát	Ben Cat Ward	ben_cat	Phường	75915	phuong ben cat ben cat ben cat ho chi minh 75915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590456
25819	VN	79	Trừ Văn Thố	Tru Van Tho	Xã Trừ Văn Thố	Tru Van Tho Commune	tru_van_tho	Xã	75707	xa tru van tho tru van tho tru van tho ho chi minh 75707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590542
25822	VN	79	Bàu Bàng	Bau Bang	Xã Bàu Bàng	Bau Bang Commune	bau_bang	Xã	75713	xa bau bang bau bang bau bang ho chi minh 75713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590621
25837	VN	79	Chánh Phú Hoà	Chanh Phu Hoa	Phường Chánh Phú Hoà	Chanh Phu Hoa Ward	chanh_phu_hoa	Phường	75913	phuong chanh phu hoa chanh phu hoa chanh phu hoa ho chi minh 75913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590706
25840	VN	79	Long Nguyên	Long Nguyen	Phường Long Nguyên	Long Nguyen Ward	long_nguyen	Phường	75709	phuong long nguyen long nguyen long nguyen ho chi minh 75709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590787
25843	VN	79	Tây Nam	Tay Nam	Phường Tây Nam	Tay Nam Ward	tay_nam	Phường	75914	phuong tay nam tay nam tay nam ho chi minh 75914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.590937
25846	VN	79	Thới Hoà	Thoi Hoa	Phường Thới Hoà	Thoi Hoa Ward	thoi_hoa	Phường	75911	phuong thoi hoa thoi hoa thoi hoa ho chi minh 75911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591034
25849	VN	79	Hoà Lợi	Hoa Loi	Phường Hoà Lợi	Hoa Loi Ward	hoa_loi	Phường	75912	phuong hoa loi hoa loi hoa loi ho chi minh 75912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591111
25858	VN	79	Phú Giáo	Phu Giao	Xã Phú Giáo	Phu Giao Commune	phu_giao	Xã	75618	xa phu giao phu giao phu giao ho chi minh 75618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59119
25864	VN	79	Phước Thành	Phuoc Thanh	Xã Phước Thành	Phuoc Thanh Commune	phuoc_thanh	Xã	75617	xa phuoc thanh phuoc thanh phuoc thanh ho chi minh 75617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591269
25867	VN	79	An Long	An Long	Xã An Long	An Long Commune	an_long	Xã	75610	xa an long an long an long ho chi minh 75610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591369
25882	VN	79	Phước Hoà	Phuoc Hoa	Xã Phước Hoà	Phuoc Hoa Commune	phuoc_hoa	Xã	75614	xa phuoc hoa phuoc hoa phuoc hoa ho chi minh 75614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591457
25888	VN	79	Tân Uyên	Tan Uyen	Phường Tân Uyên	Tan Uyen Ward	tan_uyen	Phường	75419	phuong tan uyen tan uyen tan uyen ho chi minh 75419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591531
25891	VN	79	Tân Khánh	Tan Khanh	Phường Tân Khánh	Tan Khanh Ward	tan_khanh	Phường	75420	phuong tan khanh tan khanh tan khanh ho chi minh 75420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591606
25906	VN	79	Bắc Tân Uyên	Bac Tan Uyen	Xã Bắc Tân Uyên	Bac Tan Uyen Commune	bac_tan_uyen	Xã	75516	xa bac tan uyen bac tan uyen bac tan uyen ho chi minh 75516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591696
25909	VN	79	Thường Tân	Thuong Tan	Xã Thường Tân	Thuong Tan Commune	thuong_tan	Xã	75515	xa thuong tan thuong tan thuong tan ho chi minh 75515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591784
25912	VN	79	Vĩnh Tân	Vinh Tan	Phường Vĩnh Tân	Vinh Tan Ward	vinh_tan	Phường	75409	phuong vinh tan vinh tan vinh tan ho chi minh 75409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591881
25915	VN	79	Bình Cơ	Binh Co	Phường Bình Cơ	Binh Co Ward	binh_co	Phường	75418	phuong binh co binh co binh co ho chi minh 75418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.591963
25920	VN	79	Tân Hiệp	Tan Hiep	Phường Tân Hiệp	Tan Hiep Ward	tan_hiep	Phường	75408	phuong tan hiep tan hiep tan hiep ho chi minh 75408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592039
25942	VN	79	Dĩ An	Di An	Phường Dĩ An	Di An Ward	di_an	Phường	75306	phuong di an di an di an ho chi minh 75306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592109
25945	VN	79	Tân Đông Hiệp	Tan Dong Hiep	Phường Tân Đông Hiệp	Tan Dong Hiep Ward	tan_dong_hiep	Phường	75311	phuong tan dong hiep tan dong hiep tan dong hiep ho chi minh 75311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592176
25951	VN	79	Đông Hoà	Dong Hoa	Phường Đông Hoà	Dong Hoa Ward	dong_hoa	Phường	75308	phuong dong hoa dong hoa dong hoa ho chi minh 75308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592253
25966	VN	79	Lái Thiêu	Lai Thieu	Phường Lái Thiêu	Lai Thieu Ward	lai_thieu	Phường	75206	phuong lai thieu lai thieu lai thieu ho chi minh 75206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592331
25969	VN	79	Thuận Giao	Thuan Giao	Phường Thuận Giao	Thuan Giao Ward	thuan_giao	Phường	75211	phuong thuan giao thuan giao thuan giao ho chi minh 75211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592419
25975	VN	79	An Phú	An Phu	Phường An Phú	An Phu Ward	an_phu	Phường	75209	phuong an phu an phu an phu ho chi minh 75209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592501
25978	VN	79	Thuận An	Thuan An	Phường Thuận An	Thuan An Ward	thuan_an	Phường	75216	phuong thuan an thuan an thuan an ho chi minh 75216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592595
25987	VN	79	Bình Hoà	Binh Hoa	Phường Bình Hoà	Binh Hoa Ward	binh_hoa	Phường	75208	phuong binh hoa binh hoa binh hoa ho chi minh 75208	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592679
26506	VN	79	Vũng Tàu	Vung Tau	Phường Vũng Tàu	Vung Tau Ward	vung_tau	Phường	78223	phuong vung tau vung tau vung tau ho chi minh 78223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592759
26526	VN	79	Tam Thắng	Tam Thang	Phường Tam Thắng	Tam Thang Ward	tam_thang	Phường	78224	phuong tam thang tam thang tam thang ho chi minh 78224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592845
26536	VN	79	Rạch Dừa	Rach Dua	Phường Rạch Dừa	Rach Dua Ward	rach_dua	Phường	78219	phuong rach dua rach dua rach dua ho chi minh 78219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.592919
26542	VN	79	Phước Thắng	Phuoc Thang	Phường Phước Thắng	Phuoc Thang Ward	phuoc_thang	Phường	78225	phuong phuoc thang phuoc thang phuoc thang ho chi minh 78225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593005
26545	VN	79	Long Sơn	Long Son	Xã Long Sơn	Long Son Commune	long_son	Xã	78222	xa long son long son long son ho chi minh 78222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59312
26560	VN	79	Bà Rịa	Ba Ria	Phường Bà Rịa	Ba Ria Ward	ba_ria	Phường	78117	phuong ba ria ba ria ba ria ho chi minh 78117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593273
26566	VN	79	Long Hương	Long Huong	Phường Long Hương	Long Huong Ward	long_huong	Phường	78116	phuong long huong long huong long huong ho chi minh 78116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593381
26572	VN	79	Tam Long	Tam Long	Phường Tam Long	Tam Long Ward	tam_long	Phường	78118	phuong tam long tam long tam long ho chi minh 78118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593498
26575	VN	79	Ngãi Giao	Ngai Giao	Xã Ngãi Giao	Ngai Giao Commune	ngai_giao	Xã	78606	xa ngai giao ngai giao ngai giao ho chi minh 78606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593644
26584	VN	79	Xuân Sơn	Xuan Son	Xã Xuân Sơn	Xuan Son Commune	xuan_son	Xã	78619	xa xuan son xuan son xuan son ho chi minh 78619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593764
26590	VN	79	Bình Giã	Binh Gia	Xã Bình Giã	Binh Gia Commune	binh_gia	Xã	78607	xa binh gia binh gia binh gia ho chi minh 78607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.593874
26596	VN	79	Châu Đức	Chau Duc	Xã Châu Đức	Chau Duc Commune	chau_duc	Xã	78622	xa chau duc chau duc chau duc ho chi minh 78622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59396
26608	VN	79	Kim Long	Kim Long	Xã Kim Long	Kim Long Commune	kim_long	Xã	78611	xa kim long kim long kim long ho chi minh 78611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594053
26617	VN	79	Nghĩa Thành	Nghia Thanh	Xã Nghĩa Thành	Nghia Thanh Commune	nghia_thanh	Xã	78617	xa nghia thanh nghia thanh nghia thanh ho chi minh 78617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594153
26620	VN	79	Hồ Tràm	Ho Tram	Xã Hồ Tràm	Ho Tram Commune	ho_tram	Xã	78519	xa ho tram ho tram ho tram ho chi minh 78519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594229
26632	VN	79	Xuyên Mộc	Xuyen Moc	Xã Xuyên Mộc	Xuyen Moc Commune	xuyen_moc	Xã	78518	xa xuyen moc xuyen moc xuyen moc ho chi minh 78518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594309
26638	VN	79	Bàu Lâm	Bau Lam	Xã Bàu Lâm	Bau Lam Commune	bau_lam	Xã	78514	xa bau lam bau lam bau lam ho chi minh 78514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594414
26641	VN	79	Hoà Hội	Hoa Hoi	Xã Hoà Hội	Hoa Hoi Commune	hoa_hoi	Xã	78511	xa hoa hoi hoa hoi hoa hoi ho chi minh 78511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594499
26647	VN	79	Hoà Hiệp	Hoa Hiep	Xã Hoà Hiệp	Hoa Hiep Commune	hoa_hiep	Xã	78512	xa hoa hiep hoa hiep hoa hiep ho chi minh 78512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59459
26656	VN	79	Bình Châu	Binh Chau	Xã Bình Châu	Binh Chau Commune	binh_chau	Xã	78510	xa binh chau binh chau binh chau ho chi minh 78510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594677
26659	VN	79	Long Điền	Long Dien	Xã Long Điền	Long Dien Commune	long_dien	Xã	78406	xa long dien long dien long dien ho chi minh 78406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59477
26662	VN	79	Long Hải	Long Hai	Xã Long Hải	Long Hai Commune	long_hai	Xã	78412	xa long hai long hai long hai ho chi minh 78412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594857
26680	VN	79	Đất Đỏ	Dat Do	Xã Đất Đỏ	Dat Do Commune	dat_do	Xã	78306	xa dat do dat do dat do ho chi minh 78306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.594955
26686	VN	79	Phước Hải	Phuoc Hai	Xã Phước Hải	Phuoc Hai Commune	phuoc_hai	Xã	78313	xa phuoc hai phuoc hai phuoc hai ho chi minh 78313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59513
26704	VN	79	Phú Mỹ	Phu My	Phường Phú Mỹ	Phu My Ward	phu_my	Phường	78706	phuong phu my phu my phu my ho chi minh 78706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.595274
26710	VN	79	Tân Hải	Tan Hai	Phường Tân Hải	Tan Hai Ward	tan_hai	Phường	78714	phuong tan hai tan hai tan hai ho chi minh 78714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.595397
26713	VN	79	Tân Phước	Tan Phuoc	Phường Tân Phước	Tan Phuoc Ward	tan_phuoc	Phường	78711	phuong tan phuoc tan phuoc tan phuoc ho chi minh 78711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.595517
26725	VN	79	Tân Thành	Tan Thanh	Phường Tân Thành	Tan Thanh Ward	tan_thanh	Phường	78716	phuong tan thanh tan thanh tan thanh ho chi minh 78716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.595631
26728	VN	79	Châu Pha	Chau Pha	Xã Châu Pha	Chau Pha Commune	chau_pha	Xã	78712	xa chau pha chau pha chau pha ho chi minh 78712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.595727
26732	VN	79	Côn Đảo	Con Dao	Đặc khu Côn Đảo	Con Dao Special administrative region	con_dao	Đặc khu	78807	dac khu con dao con dao con dao ho chi minh 78807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.595865
26737	VN	79	Tân Định	Tan Dinh	Phường Tân Định	Tan Dinh Ward	tan_dinh	Phường	71008	phuong tan dinh tan dinh tan dinh ho chi minh 71008	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.596024
26740	VN	79	Sài Gòn	Sai Gon	Phường Sài Gòn	Sai Gon Ward	sai_gon	Phường	71016	phuong sai gon sai gon sai gon ho chi minh 71016	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.596152
26743	VN	79	Bến Thành	Ben Thanh	Phường Bến Thành	Ben Thanh Ward	ben_thanh	Phường	71009	phuong ben thanh ben thanh ben thanh ho chi minh 71009	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59626
26758	VN	79	Cầu Ông Lãnh	Cau Ong Lanh	Phường Cầu Ông Lãnh	Cau Ong Lanh Ward	cau_ong_lanh	Phường	71011	phuong cau ong lanh cau ong lanh cau ong lanh ho chi minh 71011	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.596394
26767	VN	79	An Phú Đông	An Phu Dong	Phường An Phú Đông	An Phu Dong Ward	an_phu_dong	Phường	71516	phuong an phu dong an phu dong an phu dong ho chi minh 71516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.596584
26773	VN	79	Thới An	Thoi An	Phường Thới An	Thoi An Ward	thoi_an	Phường	71513	phuong thoi an thoi an thoi an ho chi minh 71513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.596827
26782	VN	79	Tân Thới Hiệp	Tan Thoi Hiep	Phường Tân Thới Hiệp	Tan Thoi Hiep Ward	tan_thoi_hiep	Phường	71511	phuong tan thoi hiep tan thoi hiep tan thoi hiep ho chi minh 71511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59704
26785	VN	79	Trung Mỹ Tây	Trung My Tay	Phường Trung Mỹ Tây	Trung My Tay Ward	trung_my_tay	Phường	71507	phuong trung my tay trung my tay trung my tay ho chi minh 71507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597208
26791	VN	79	Đông Hưng Thuận	Dong Hung Thuan	Phường Đông Hưng Thuận	Dong Hung Thuan Ward	dong_hung_thuan	Phường	71508	phuong dong hung thuan dong hung thuan dong hung thuan ho chi minh 71508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597498
26800	VN	79	Linh Xuân	Linh Xuan	Phường Linh Xuân	Linh Xuan Ward	linh_xuan	Phường	71309	phuong linh xuan linh xuan linh xuan ho chi minh 71309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597601
26803	VN	79	Tam Bình	Tam Binh	Phường Tam Bình	Tam Binh Ward	tam_binh	Phường	71312	phuong tam binh tam binh tam binh ho chi minh 71312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597707
26809	VN	79	Hiệp Bình	Hiep Binh	Phường Hiệp Bình	Hiep Binh Ward	hiep_binh	Phường	71318	phuong hiep binh hiep binh hiep binh ho chi minh 71318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597794
26824	VN	79	Thủ Đức	Thu Duc	Phường Thủ Đức	Thu Duc Ward	thu_duc	Phường	71319	phuong thu duc thu duc thu duc ho chi minh 71319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597875
26833	VN	79	Long Bình	Long Binh	Phường Long Bình	Long Binh Ward	long_binh	Phường	71217	phuong long binh long binh long binh ho chi minh 71217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.597957
26842	VN	79	Tăng Nhơn Phú	Tang Nhon Phu	Phường Tăng Nhơn Phú	Tang Nhon Phu Ward	tang_nhon_phu	Phường	71320	phuong tang nhon phu tang nhon phu tang nhon phu ho chi minh 71320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598037
26848	VN	79	Phước Long	Phuoc Long	Phường Phước Long	Phuoc Long Ward	phuoc_long	Phường	71321	phuong phuoc long phuoc long phuoc long ho chi minh 71321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59812
26857	VN	79	Long Phước	Long Phuoc	Phường Long Phước	Long Phuoc Ward	long_phuoc	Phường	71214	phuong long phuoc long phuoc long phuoc ho chi minh 71214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598203
26860	VN	79	Long Trường	Long Truong	Phường Long Trường	Long Truong Ward	long_truong	Phường	71213	phuong long truong long truong long truong ho chi minh 71213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598284
26876	VN	79	An Nhơn	An Nhon	Phường An Nhơn	An Nhon Ward	an_nhon	Phường	71424	phuong an nhon an nhon an nhon ho chi minh 71424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598361
26878	VN	79	An Hội Đông	An Hoi Dong	Phường An Hội Đông	An Hoi Dong Ward	an_hoi_dong	Phường	71425	phuong an hoi dong an hoi dong an hoi dong ho chi minh 71425	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598462
26882	VN	79	An Hội Tây	An Hoi Tay	Phường An Hội Tây	An Hoi Tay Ward	an_hoi_tay	Phường	71427	phuong an hoi tay an hoi tay an hoi tay ho chi minh 71427	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598562
26884	VN	79	Gò Vấp	Go Vap	Phường Gò Vấp	Go Vap Ward	go_vap	Phường	71422	phuong go vap go vap go vap ho chi minh 71422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598649
26890	VN	79	Hạnh Thông	Hanh Thong	Phường Hạnh Thông	Hanh Thong Ward	hanh_thong	Phường	71423	phuong hanh thong hanh thong hanh thong ho chi minh 71423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598729
26898	VN	79	Thông Tây Hội	Thong Tay Hoi	Phường Thông Tây Hội	Thong Tay Hoi Ward	thong_tay_hoi	Phường	71426	phuong thong tay hoi thong tay hoi thong tay hoi ho chi minh 71426	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.598809
26905	VN	79	Bình Lợi Trung	Binh Loi Trung	Phường Bình Lợi Trung	Binh Loi Trung Ward	binh_loi_trung	Phường	72329	phuong binh loi trung binh loi trung binh loi trung ho chi minh 72329	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599032
26911	VN	79	Bình Quới	Binh Quoi	Phường Bình Quới	Binh Quoi Ward	binh_quoi	Phường	72328	phuong binh quoi binh quoi binh quoi ho chi minh 72328	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599167
26929	VN	79	Bình Thạnh	Binh Thanh	Phường Bình Thạnh	Binh Thanh Ward	binh_thanh	Phường	72326	phuong binh thanh binh thanh binh thanh ho chi minh 72326	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599277
26944	VN	79	Gia Định	Gia Dinh	Phường Gia Định	Gia Dinh Ward	gia_dinh	Phường	72330	phuong gia dinh gia dinh gia dinh ho chi minh 72330	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599421
26956	VN	79	Thạnh Mỹ Tây	Thanh My Tay	Phường Thạnh Mỹ Tây	Thanh My Tay Ward	thanh_my_tay	Phường	72331	phuong thanh my tay thanh my tay thanh my tay ho chi minh 72331	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599531
26968	VN	79	Tân Sơn Nhất	Tan Son Nhat	Phường Tân Sơn Nhất	Tan Son Nhat Ward	tan_son_nhat	Phường	72121	phuong tan son nhat tan son nhat tan son nhat ho chi minh 72121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599713
26977	VN	79	Tân Sơn Hoà	Tan Son Hoa	Phường Tân Sơn Hoà	Tan Son Hoa Ward	tan_son_hoa	Phường	72122	phuong tan son hoa tan son hoa tan son hoa ho chi minh 72122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.59985
26983	VN	79	Bảy Hiền	Bay Hien	Phường Bảy Hiền	Bay Hien Ward	bay_hien	Phường	72124	phuong bay hien bay hien bay hien ho chi minh 72124	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.599984
26995	VN	79	Tân Hoà	Tan Hoa	Phường Tân Hoà	Tan Hoa Ward	tan_hoa	Phường	72125	phuong tan hoa tan hoa tan hoa ho chi minh 72125	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.600107
27004	VN	79	Tân Bình	Tan Binh	Phường Tân Bình	Tan Binh Ward	tan_binh	Phường	72123	phuong tan binh tan binh tan binh ho chi minh 72123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.600226
27007	VN	79	Tân Sơn	Tan Son	Phường Tân Sơn	Tan Son Ward	tan_son	Phường	72126	phuong tan son tan son tan son ho chi minh 72126	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.600444
27013	VN	79	Tây Thạnh	Tay Thanh	Phường Tây Thạnh	Tay Thanh Ward	tay_thanh	Phường	72009	phuong tay thanh tay thanh tay thanh ho chi minh 72009	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.600675
27019	VN	79	Tân Sơn Nhì	Tan Son Nhi	Phường Tân Sơn Nhì	Tan Son Nhi Ward	tan_son_nhi	Phường	72008	phuong tan son nhi tan son nhi tan son nhi ho chi minh 72008	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.600907
27022	VN	79	Phú Thọ Hoà	Phu Tho Hoa	Phường Phú Thọ Hoà	Phu Tho Hoa Ward	phu_tho_hoa	Phường	72012	phuong phu tho hoa phu tho hoa phu tho hoa ho chi minh 72012	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60107
27028	VN	79	Phú Thạnh	Phu Thanh	Phường Phú Thạnh	Phu Thanh Ward	phu_thanh	Phường	72013	phuong phu thanh phu thanh phu thanh ho chi minh 72013	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.601393
27031	VN	79	Tân Phú	Tan Phu	Phường Tân Phú	Tan Phu Ward	tan_phu	Phường	72017	phuong tan phu tan phu tan phu ho chi minh 72017	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.601539
27043	VN	79	Đức Nhuận	Duc Nhuan	Phường Đức Nhuận	Duc Nhuan Ward	duc_nhuan	Phường	72223	phuong duc nhuan duc nhuan duc nhuan ho chi minh 72223	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.601664
27058	VN	79	Cầu Kiệu	Cau Kieu	Phường Cầu Kiệu	Cau Kieu Ward	cau_kieu	Phường	72222	phuong cau kieu cau kieu cau kieu ho chi minh 72222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.601751
27073	VN	79	Phú Nhuận	Phu Nhuan	Phường Phú Nhuận	Phu Nhuan Ward	phu_nhuan	Phường	72221	phuong phu nhuan phu nhuan phu nhuan ho chi minh 72221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.601831
27094	VN	79	An Khánh	An Khanh	Phường An Khánh	An Khanh Ward	an_khanh	Phường	71108	phuong an khanh an khanh an khanh ho chi minh 71108	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.601917
27097	VN	79	Bình Trưng	Binh Trung	Phường Bình Trưng	Binh Trung Ward	binh_trung	Phường	71322	phuong binh trung binh trung binh trung ho chi minh 71322	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602044
27112	VN	79	Cát Lái	Cat Lai	Phường Cát Lái	Cat Lai Ward	cat_lai	Phường	71115	phuong cat lai cat lai cat lai ho chi minh 71115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602139
27139	VN	79	Xuân Hoà	Xuan Hoa	Phường Xuân Hoà	Xuan Hoa Ward	xuan_hoa	Phường	72421	phuong xuan hoa xuan hoa xuan hoa ho chi minh 72421	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602242
27142	VN	79	Nhiêu Lộc	Nhieu Loc	Phường Nhiêu Lộc	Nhieu Loc Ward	nhieu_loc	Phường	72422	phuong nhieu loc nhieu loc nhieu loc ho chi minh 72422	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602334
27154	VN	79	Bàn Cờ	Ban Co	Phường Bàn Cờ	Ban Co Ward	ban_co	Phường	72420	phuong ban co ban co ban co ho chi minh 72420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60242
27163	VN	79	Hoà Hưng	Hoa Hung	Phường Hoà Hưng	Hoa Hung Ward	hoa_hung	Phường	72523	phuong hoa hung hoa hung hoa hung ho chi minh 72523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602503
27169	VN	79	Diên Hồng	Dien Hong	Phường Diên Hồng	Dien Hong Ward	dien_hong	Phường	72521	phuong dien hong dien hong dien hong ho chi minh 72521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60258
27190	VN	79	Vườn Lài	Vuon Lai	Phường Vườn Lài	Vuon Lai Ward	vuon_lai	Phường	72522	phuong vuon lai vuon lai vuon lai ho chi minh 72522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602704
27211	VN	79	Hoà Bình	Hoa Binh	Phường Hoà Bình	Hoa Binh Ward	hoa_binh	Phường	72623	phuong hoa binh hoa binh hoa binh ho chi minh 72623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60289
27226	VN	79	Phú Thọ	Phu Tho	Phường Phú Thọ	Phu Tho Ward	phu_tho	Phường	72625	phuong phu tho phu tho phu tho ho chi minh 72625	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.602987
27232	VN	79	Bình Thới	Binh Thoi	Phường Bình Thới	Binh Thoi Ward	binh_thoi	Phường	72622	phuong binh thoi binh thoi binh thoi ho chi minh 72622	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603097
27238	VN	79	Minh Phụng	Minh Phung	Phường Minh Phụng	Minh Phung Ward	minh_phung	Phường	72624	phuong minh phung minh phung minh phung ho chi minh 72624	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603185
27259	VN	79	Xóm Chiếu	Xom Chieu	Phường Xóm Chiếu	Xom Chieu Ward	xom_chieu	Phường	72823	phuong xom chieu xom chieu xom chieu ho chi minh 72823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603281
27265	VN	79	Khánh Hội	Khanh Hoi	Phường Khánh Hội	Khanh Hoi Ward	khanh_hoi	Phường	72822	phuong khanh hoi khanh hoi khanh hoi ho chi minh 72822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603364
27286	VN	79	Vĩnh Hội	Vinh Hoi	Phường Vĩnh Hội	Vinh Hoi Ward	vinh_hoi	Phường	72821	phuong vinh hoi vinh hoi vinh hoi ho chi minh 72821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603447
27301	VN	79	Chợ Quán	Cho Quan	Phường Chợ Quán	Cho Quan Ward	cho_quan	Phường	72722	phuong cho quan cho quan cho quan ho chi minh 72722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603527
27316	VN	79	An Đông	An Dong	Phường An Đông	An Dong Ward	an_dong	Phường	72721	phuong an dong an dong an dong ho chi minh 72721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603611
27343	VN	79	Chợ Lớn	Cho Lon	Phường Chợ Lớn	Cho Lon Ward	cho_lon	Phường	72723	phuong cho lon cho lon cho lon ho chi minh 72723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60374
27349	VN	79	Phú Lâm	Phu Lam	Phường Phú Lâm	Phu Lam Ward	phu_lam	Phường	73123	phuong phu lam phu lam phu lam ho chi minh 73123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.603828
27364	VN	79	Bình Phú	Binh Phu	Phường Bình Phú	Binh Phu Ward	binh_phu	Phường	73122	phuong binh phu binh phu binh phu ho chi minh 73122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60392
27367	VN	79	Bình Tây	Binh Tay	Phường Bình Tây	Binh Tay Ward	binh_tay	Phường	73121	phuong binh tay binh tay binh tay ho chi minh 73121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604001
27373	VN	79	Bình Tiên	Binh Tien	Phường Bình Tiên	Binh Tien Ward	binh_tien	Phường	73120	phuong binh tien binh tien binh tien ho chi minh 73120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604082
27418	VN	79	Chánh Hưng	Chanh Hung	Phường Chánh Hưng	Chanh Hung Ward	chanh_hung	Phường	73023	phuong chanh hung chanh hung chanh hung ho chi minh 73023	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604177
27424	VN	79	Bình Đông	Binh Dong	Phường Bình Đông	Binh Dong Ward	binh_dong	Phường	73024	phuong binh dong binh dong binh dong ho chi minh 73024	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60426
27427	VN	79	Phú Định	Phu Dinh	Phường Phú Định	Phu Dinh Ward	phu_dinh	Phường	73022	phuong phu dinh phu dinh phu dinh ho chi minh 73022	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604361
27439	VN	79	Bình Hưng Hoà	Binh Hung Hoa	Phường Bình Hưng Hoà	Binh Hung Hoa Ward	binh_hung_hoa	Phường	71913	phuong binh hung hoa binh hung hoa binh hung hoa ho chi minh 71913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604446
27442	VN	79	Bình Tân	Binh Tan	Phường Bình Tân	Binh Tan Ward	binh_tan	Phường	71916	phuong binh tan binh tan binh tan ho chi minh 71916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604525
27448	VN	79	Bình Trị Đông	Binh Tri Dong	Phường Bình Trị Đông	Binh Tri Dong Ward	binh_tri_dong	Phường	71910	phuong binh tri dong binh tri dong binh tri dong ho chi minh 71910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604605
27457	VN	79	Tân Tạo	Tan Tao	Phường Tân Tạo	Tan Tao Ward	tan_tao	Phường	71915	phuong tan tao tan tao tan tao ho chi minh 71915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604683
27460	VN	79	An Lạc	An Lac	Phường An Lạc	An Lac Ward	an_lac	Phường	71906	phuong an lac an lac an lac ho chi minh 71906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604756
27475	VN	79	Tân Hưng	Tan Hung	Phường Tân Hưng	Tan Hung Ward	tan_hung	Phường	72912	phuong tan hung tan hung tan hung ho chi minh 72912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604825
27478	VN	79	Tân Thuận	Tan Thuan	Phường Tân Thuận	Tan Thuan Ward	tan_thuan	Phường	72917	phuong tan thuan tan thuan tan thuan ho chi minh 72917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604903
27484	VN	79	Phú Thuận	Phu Thuan	Phường Phú Thuận	Phu Thuan Ward	phu_thuan	Phường	72907	phuong phu thuan phu thuan phu thuan ho chi minh 72907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.604981
27487	VN	79	Tân Mỹ	Tan My	Phường Tân Mỹ	Tan My Ward	tan_my	Phường	72916	phuong tan my tan my tan my ho chi minh 72916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605062
27496	VN	79	Tân An Hội	Tan An Hoi	Xã Tân An Hội	Tan An Hoi Commune	tan_an_hoi	Xã	71607	xa tan an hoi tan an hoi tan an hoi ho chi minh 71607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60514
27508	VN	79	An Nhơn Tây	An Nhon Tay	Xã An Nhơn Tây	An Nhon Tay Commune	an_nhon_tay	Xã	71619	xa an nhon tay an nhon tay an nhon tay ho chi minh 71619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605212
27511	VN	79	Nhuận Đức	Nhuan Duc	Xã Nhuận Đức	Nhuan Duc Commune	nhuan_duc	Xã	71618	xa nhuan duc nhuan duc nhuan duc ho chi minh 71618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605296
27526	VN	79	Thái Mỹ	Thai My	Xã Thái Mỹ	Thai My Commune	thai_my	Xã	71625	xa thai my thai my thai my ho chi minh 71625	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605401
27541	VN	79	Phú Hoà Đông	Phu Hoa Dong	Xã Phú Hoà Đông	Phu Hoa Dong Commune	phu_hoa_dong	Xã	71616	xa phu hoa dong phu hoa dong phu hoa dong ho chi minh 71616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605485
27544	VN	79	Bình Mỹ	Binh My	Xã Bình Mỹ	Binh My Commune	binh_my	Xã	71611	xa binh my binh my binh my ho chi minh 71611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605565
27553	VN	79	Củ Chi	Cu Chi	Xã Củ Chi	Cu Chi Commune	cu_chi	Xã	71627	xa cu chi cu chi cu chi ho chi minh 71627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605642
27559	VN	79	Hóc Môn	Hoc Mon	Xã Hóc Môn	Hoc Mon Commune	hoc_mon	Xã	71706	xa hoc mon hoc mon hoc mon ho chi minh 71706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60572
27568	VN	79	Đông Thạnh	Dong Thanh	Xã Đông Thạnh	Dong Thanh Commune	dong_thanh	Xã	71708	xa dong thanh dong thanh dong thanh ho chi minh 71708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605802
27577	VN	79	Xuân Thới Sơn	Xuan Thoi Son	Xã Xuân Thới Sơn	Xuan Thoi Son Commune	xuan_thoi_son	Xã	71712	xa xuan thoi son xuan thoi son xuan thoi son ho chi minh 71712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605885
27592	VN	79	Bà Điểm	Ba Diem	Xã Bà Điểm	Ba Diem Commune	ba_diem	Xã	71714	xa ba diem ba diem ba diem ho chi minh 71714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.605993
27595	VN	79	Tân Nhựt	Tan Nhut	Xã Tân Nhựt	Tan Nhut Commune	tan_nhut	Xã	71816	xa tan nhut tan nhut tan nhut ho chi minh 71816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606077
27601	VN	79	Vĩnh Lộc	Vinh Loc	Xã Vĩnh Lộc	Vinh Loc Commune	vinh_loc	Xã	71823	xa vinh loc vinh loc vinh loc ho chi minh 71823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606157
27604	VN	79	Tân Vĩnh Lộc	Tan Vinh Loc	Xã Tân Vĩnh Lộc	Tan Vinh Loc Commune	tan_vinh_loc	Xã	71822	xa tan vinh loc tan vinh loc tan vinh loc ho chi minh 71822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606247
27610	VN	79	Bình Lợi	Binh Loi	Xã Bình Lợi	Binh Loi Commune	binh_loi	Xã	71818	xa binh loi binh loi binh loi ho chi minh 71818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606359
27619	VN	79	Bình Hưng	Binh Hung	Xã Bình Hưng	Binh Hung Commune	binh_hung	Xã	71813	xa binh hung binh hung binh hung ho chi minh 71813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606495
27628	VN	79	Hưng Long	Hung Long	Xã Hưng Long	Hung Long Commune	hung_long	Xã	71809	xa hung long hung long hung long ho chi minh 71809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60658
27637	VN	79	Bình Chánh	Binh Chanh	Xã Bình Chánh	Binh Chanh Commune	binh_chanh	Xã	71814	xa binh chanh binh chanh binh chanh ho chi minh 71814	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606667
27655	VN	79	Nhà Bè	Nha Be	Xã Nhà Bè	Nha Be Commune	nha_be	Xã	73206	xa nha be nha be nha be ho chi minh 73206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606744
27658	VN	79	Hiệp Phước	Hiep Phuoc	Xã Hiệp Phước	Hiep Phuoc Commune	hiep_phuoc	Xã	73212	xa hiep phuoc hiep phuoc hiep phuoc ho chi minh 73212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.606995
27664	VN	79	Cần Giờ	Can Gio	Xã Cần Giờ	Can Gio Commune	can_gio	Xã	72018	xa can gio can gio can gio ho chi minh 72018	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.607122
27667	VN	79	Bình Khánh	Binh Khanh	Xã Bình Khánh	Binh Khanh Commune	binh_khanh	Xã	73310	xa binh khanh binh khanh binh khanh ho chi minh 73310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.607336
27673	VN	79	An Thới Đông	An Thoi Dong	Xã An Thới Đông	An Thoi Dong Commune	an_thoi_dong	Xã	73311	xa an thoi dong an thoi dong an thoi dong ho chi minh 73311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.607537
27676	VN	79	Thạnh An	Thanh An	Xã Thạnh An	Thanh An Commune	thanh_an	Xã	73308	xa thanh an thanh an thanh an ho chi minh 73308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60775
25459	VN	80	Tân Ninh	Tan Ninh	Phường Tân Ninh	Tan Ninh Ward	tan_ninh	Phường	80116	phuong tan ninh tan ninh tan ninh tay ninh 80116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.607857
25480	VN	80	Bình Minh	Binh Minh	Phường Bình Minh	Binh Minh Ward	binh_minh	Phường	80115	phuong binh minh binh minh binh minh tay ninh 80115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60903
25486	VN	80	Tân Biên	Tan Bien	Xã Tân Biên	Tan Bien Commune	tan_bien	Xã	80406	xa tan bien tan bien tan bien tay ninh 80406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609159
25489	VN	80	Tân Lập	Tan Lap	Xã Tân Lập	Tan Lap Commune	tan_lap	Xã	80409	xa tan lap tan lap tan lap tay ninh 80409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609242
25498	VN	80	Thạnh Bình	Thanh Binh	Xã Thạnh Bình	Thanh Binh Commune	thanh_binh	Xã	80407	xa thanh binh thanh binh thanh binh tay ninh 80407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609335
25510	VN	80	Trà Vong	Tra Vong	Xã Trà Vong	Tra Vong Commune	tra_vong	Xã	80415	xa tra vong tra vong tra vong tay ninh 80415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609416
25516	VN	80	Tân Châu	Tan Chau	Xã Tân Châu	Tan Chau Commune	tan_chau	Xã	80306	xa tan chau tan chau tan chau tay ninh 80306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609488
25522	VN	80	Tân Đông	Tan Dong	Xã Tân Đông	Tan Dong Commune	tan_dong	Xã	80311	xa tan dong tan dong tan dong tay ninh 80311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609562
25525	VN	80	Tân Hội	Tan Hoi	Xã Tân Hội	Tan Hoi Commune	tan_hoi	Xã	80313	xa tan hoi tan hoi tan hoi tay ninh 80313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609639
25531	VN	80	Tân Hoà	Tan Hoa	Xã Tân Hoà	Tan Hoa Commune	tan_hoa	Xã	80309	xa tan hoa tan hoa tan hoa tay ninh 80309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609714
25534	VN	80	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	80308	xa tan thanh tan thanh tan thanh tay ninh 80308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.60979
25549	VN	80	Tân Phú	Tan Phu	Xã Tân Phú	Tan Phu Commune	tan_phu	Xã	80316	xa tan phu tan phu tan phu tay ninh 80316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609862
25552	VN	80	Dương Minh Châu	Duong Minh Chau	Xã Dương Minh Châu	Duong Minh Chau Commune	duong_minh_chau	Xã	80206	xa duong minh chau duong minh chau duong minh chau tay ninh 80206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.609936
25567	VN	80	Ninh Thạnh	Ninh Thanh	Phường Ninh Thạnh	Ninh Thanh Ward	ninh_thanh	Phường	80111	phuong ninh thanh ninh thanh ninh thanh tay ninh 80111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61002
25573	VN	80	Cầu Khởi	Cau Khoi	Xã Cầu Khởi	Cau Khoi Commune	cau_khoi	Xã	80210	xa cau khoi cau khoi cau khoi tay ninh 80210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610121
25579	VN	80	Lộc Ninh	Loc Ninh	Xã Lộc Ninh	Loc Ninh Commune	loc_ninh	Xã	80212	xa loc ninh loc ninh loc ninh tay ninh 80212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610227
25585	VN	80	Châu Thành	Chau Thanh	Xã Châu Thành	Chau Thanh Commune	chau_thanh	Xã	80506	xa chau thanh chau thanh chau thanh tay ninh 80506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610318
25588	VN	80	Hảo Đước	Hao Duoc	Xã Hảo Đước	Hao Duoc Commune	hao_duoc	Xã	80509	xa hao duoc hao duoc hao duoc tay ninh 80509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610395
25591	VN	80	Phước Vinh	Phuoc Vinh	Xã Phước Vinh	Phuoc Vinh Commune	phuoc_vinh	Xã	80511	xa phuoc vinh phuoc vinh phuoc vinh tay ninh 80511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610471
25606	VN	80	Hoà Hội	Hoa Hoi	Xã Hoà Hội	Hoa Hoi Commune	hoa_hoi	Xã	80514	xa hoa hoi hoa hoi hoa hoi tay ninh 80514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61056
25621	VN	80	Ninh Điền	Ninh Dien	Xã Ninh Điền	Ninh Dien Commune	ninh_dien	Xã	80517	xa ninh dien ninh dien ninh dien tay ninh 80517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610637
25630	VN	80	Long Hoa	Long Hoa	Phường Long Hoa	Long Hoa Ward	long_hoa	Phường	80606	phuong long hoa long hoa long hoa tay ninh 80606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.610774
25633	VN	80	Thanh Điền	Thanh Dien	Phường Thanh Điền	Thanh Dien Ward	thanh_dien	Phường	80615	phuong thanh dien thanh dien thanh dien tay ninh 80615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61093
25645	VN	80	Hoà Thành	Hoa Thanh	Phường Hoà Thành	Hoa Thanh Ward	hoa_thanh	Phường	80614	phuong hoa thanh hoa thanh hoa thanh tay ninh 80614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611037
25654	VN	80	Gò Dầu	Go Dau	Phường Gò Dầu	Go Dau Ward	go_dau	Phường	80706	phuong go dau go dau go dau tay ninh 80706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611139
25657	VN	80	Thạnh Đức	Thanh Duc	Xã Thạnh Đức	Thanh Duc Commune	thanh_duc	Xã	80712	xa thanh duc thanh duc thanh duc tay ninh 80712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611242
25663	VN	80	Phước Thạnh	Phuoc Thanh	Xã Phước Thạnh	Phuoc Thanh Commune	phuoc_thanh	Xã	80708	xa phuoc thanh phuoc thanh phuoc thanh tay ninh 80708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611317
25666	VN	80	Truông Mít	Truong Mit	Xã Truông Mít	Truong Mit Commune	truong_mit	Xã	80211	xa truong mit truong mit truong mit tay ninh 80211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611413
25672	VN	80	Gia Lộc	Gia Loc	Phường Gia Lộc	Gia Loc Ward	gia_loc	Phường	80907	phuong gia loc gia loc gia loc tay ninh 80907	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611489
25681	VN	80	Bến Cầu	Ben Cau	Xã Bến Cầu	Ben Cau Commune	ben_cau	Xã	80806	xa ben cau ben cau ben cau tay ninh 80806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61156
25684	VN	80	Long Chữ	Long Chu	Xã Long Chữ	Long Chu Commune	long_chu	Xã	80808	xa long chu long chu long chu tay ninh 80808	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611636
25702	VN	80	Long Thuận	Long Thuan	Xã Long Thuận	Long Thuan Commune	long_thuan	Xã	80812	xa long thuan long thuan long thuan tay ninh 80812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611706
25708	VN	80	Trảng Bàng	Trang Bang	Phường Trảng Bàng	Trang Bang Ward	trang_bang	Phường	80906	phuong trang bang trang bang trang bang tay ninh 80906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611785
25711	VN	80	Hưng Thuận	Hung Thuan	Xã Hưng Thuận	Hung Thuan Commune	hung_thuan	Xã	80909	xa hung thuan hung thuan hung thuan tay ninh 80909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611857
25729	VN	80	Phước Chỉ	Phuoc Chi	Xã Phước Chỉ	Phuoc Chi Commune	phuoc_chi	Xã	80914	xa phuoc chi phuoc chi phuoc chi tay ninh 80914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.611938
25732	VN	80	An Tịnh	An Tinh	Phường An Tịnh	An Tinh Ward	an_tinh	Phường	80916	phuong an tinh an tinh an tinh tay ninh 80916	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612011
27694	VN	80	Long An	Long An	Phường Long An	Long An Ward	long_an	Phường	82120	phuong long an long an long an tay ninh 82120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612081
27712	VN	80	Tân An	Tan An	Phường Tân An	Tan An Ward	tan_an	Phường	82121	phuong tan an tan an tan an tay ninh 82121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612151
27715	VN	80	Khánh Hậu	Khanh Hau	Phường Khánh Hậu	Khanh Hau Ward	khanh_hau	Phường	82113	phuong khanh hau khanh hau khanh hau tay ninh 82113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612222
27721	VN	80	Tân Hưng	Tan Hung	Xã Tân Hưng	Tan Hung Commune	tan_hung	Xã	83306	xa tan hung tan hung tan hung tay ninh 83306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612303
27727	VN	80	Hưng Điền	Hung Dien	Xã Hưng Điền	Hung Dien Commune	hung_dien	Xã	83311	xa hung dien hung dien hung dien tay ninh 83311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612384
27736	VN	80	Vĩnh Thạnh	Vinh Thanh	Xã Vĩnh Thạnh	Vinh Thanh Commune	vinh_thanh	Xã	83318	xa vinh thanh vinh thanh vinh thanh tay ninh 83318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612458
27748	VN	80	Vĩnh Châu	Vinh Chau	Xã Vĩnh Châu	Vinh Chau Commune	vinh_chau	Xã	83319	xa vinh chau vinh chau vinh chau tay ninh 83319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612527
27757	VN	80	Vĩnh Hưng	Vinh Hung	Xã Vĩnh Hưng	Vinh Hung Commune	vinh_hung	Xã	83206	xa vinh hung vinh hung vinh hung tay ninh 83206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612598
27763	VN	80	Khánh Hưng	Khanh Hung	Xã Khánh Hưng	Khanh Hung Commune	khanh_hung	Xã	83210	xa khanh hung khanh hung khanh hung tay ninh 83210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612765
27775	VN	80	Tuyên Bình	Tuyen Binh	Xã Tuyên Bình	Tuyen Binh Commune	tuyen_binh	Xã	83215	xa tuyen binh tuyen binh tuyen binh tay ninh 83215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612842
27787	VN	80	Kiến Tường	Kien Tuong	Phường Kiến Tường	Kien Tuong Ward	kien_tuong	Phường	83014	phuong kien tuong kien tuong kien tuong tay ninh 83014	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.612913
27793	VN	80	Bình Hiệp	Binh Hiep	Xã Bình Hiệp	Binh Hiep Commune	binh_hiep	Xã	83009	xa binh hiep binh hiep binh hiep tay ninh 83009	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613007
27811	VN	80	Bình Hoà	Binh Hoa	Xã Bình Hoà	Binh Hoa Commune	binh_hoa	Xã	83113	xa binh hoa binh hoa binh hoa tay ninh 83113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613082
27817	VN	80	Tuyên Thạnh	Tuyen Thanh	Xã Tuyên Thạnh	Tuyen Thanh Commune	tuyen_thanh	Xã	83012	xa tuyen thanh tuyen thanh tuyen thanh tay ninh 83012	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613152
27823	VN	80	Mộc Hoá	Moc Hoa	Xã Mộc Hoá	Moc Hoa Commune	moc_hoa	Xã	83114	xa moc hoa moc hoa moc hoa tay ninh 83114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613223
27826	VN	80	Tân Thạnh	Tan Thanh	Xã Tân Thạnh	Tan Thanh Commune	tan_thanh	Xã	83406	xa tan thanh tan thanh tan thanh tay ninh 83406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613294
27838	VN	80	Nhơn Hoà Lập	Nhon Hoa Lap	Xã Nhơn Hoà Lập	Nhon Hoa Lap Commune	nhon_hoa_lap	Xã	83410	xa nhon hoa lap nhon hoa lap nhon hoa lap tay ninh 83410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613365
27841	VN	80	Hậu Thạnh	Hau Thanh	Xã Hậu Thạnh	Hau Thanh Commune	hau_thanh	Xã	83419	xa hau thanh hau thanh hau thanh tay ninh 83419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613438
27856	VN	80	Nhơn Ninh	Nhon Ninh	Xã Nhơn Ninh	Nhon Ninh Commune	nhon_ninh	Xã	83416	xa nhon ninh nhon ninh nhon ninh tay ninh 83416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613522
27865	VN	80	Thạnh Hoá	Thanh Hoa	Xã Thạnh Hoá	Thanh Hoa Commune	thanh_hoa	Xã	82906	xa thanh hoa thanh hoa thanh hoa tay ninh 82906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613596
27868	VN	80	Bình Thành	Binh Thanh	Xã Bình Thành	Binh Thanh Commune	binh_thanh	Xã	82917	xa binh thanh binh thanh binh thanh tay ninh 82917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613666
27877	VN	80	Thạnh Phước	Thanh Phuoc	Xã Thạnh Phước	Thanh Phuoc Commune	thanh_phuoc	Xã	82911	xa thanh phuoc thanh phuoc thanh phuoc tay ninh 82911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613756
27889	VN	80	Tân Tây	Tan Tay	Xã Tân Tây	Tan Tay Commune	tan_tay	Xã	82915	xa tan tay tan tay tan tay tay ninh 82915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613839
27898	VN	80	Đông Thành	Dong Thanh	Xã Đông Thành	Dong Thanh Commune	dong_thanh	Xã	82806	xa dong thanh dong thanh dong thanh tay ninh 82806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613918
27907	VN	80	Mỹ Quý	My Quy	Xã Mỹ Quý	My Quy Commune	my_quy	Xã	82817	xa my quy my quy my quy tay ninh 82817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.613995
27925	VN	80	Đức Huệ	Duc Hue	Xã Đức Huệ	Duc Hue Commune	duc_hue	Xã	82818	xa duc hue duc hue duc hue tay ninh 82818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614071
27931	VN	80	Hậu Nghĩa	Hau Nghia	Xã Hậu Nghĩa	Hau Nghia Commune	hau_nghia	Xã	82706	xa hau nghia hau nghia hau nghia tay ninh 82706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614145
27937	VN	80	Đức Hoà	Duc Hoa	Xã Đức Hoà	Duc Hoa Commune	duc_hoa	Xã	82722	xa duc hoa duc hoa duc hoa tay ninh 82722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614218
27943	VN	80	An Ninh	An Ninh	Xã An Ninh	An Ninh Commune	an_ninh	Xã	82726	xa an ninh an ninh an ninh tay ninh 82726	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614335
27952	VN	80	Hiệp Hoà	Hiep Hoa	Xã Hiệp Hoà	Hiep Hoa Commune	hiep_hoa	Xã	82713	xa hiep hoa hiep hoa hiep hoa tay ninh 82713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614413
27964	VN	80	Đức Lập	Duc Lap	Xã Đức Lập	Duc Lap Commune	duc_lap	Xã	82728	xa duc lap duc lap duc lap tay ninh 82728	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614496
27976	VN	80	Mỹ Hạnh	My Hanh	Xã Mỹ Hạnh	My Hanh Commune	my_hanh	Xã	82729	xa my hanh my hanh my hanh tay ninh 82729	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614571
27979	VN	80	Hoà Khánh	Hoa Khanh	Xã Hoà Khánh	Hoa Khanh Commune	hoa_khanh	Xã	82727	xa hoa khanh hoa khanh hoa khanh tay ninh 82727	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61465
27991	VN	80	Bến Lức	Ben Luc	Xã Bến Lức	Ben Luc Commune	ben_luc	Xã	82606	xa ben luc ben luc ben luc tay ninh 82606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.614836
27994	VN	80	Thạnh Lợi	Thanh Loi	Xã Thạnh Lợi	Thanh Loi Commune	thanh_loi	Xã	82612	xa thanh loi thanh loi thanh loi tay ninh 82612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.615013
28003	VN	80	Lương Hoà	Luong Hoa	Xã Lương Hoà	Luong Hoa Commune	luong_hoa	Xã	82614	xa luong hoa luong hoa luong hoa tay ninh 82614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61515
28015	VN	80	Bình Đức	Binh Duc	Xã Bình Đức	Binh Duc Commune	binh_duc	Xã	82615	xa binh duc binh duc binh duc tay ninh 82615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.615288
28018	VN	80	Mỹ Yên	My Yen	Xã Mỹ Yên	My Yen Commune	my_yen	Xã	82607	xa my yen my yen my yen tay ninh 82607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61541
28036	VN	80	Thủ Thừa	Thu Thua	Xã Thủ Thừa	Thu Thua Commune	thu_thua	Xã	83506	xa thu thua thu thua thu thua tay ninh 83506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.615526
28051	VN	80	Mỹ Thạnh	My Thanh	Xã Mỹ Thạnh	My Thanh Commune	my_thanh	Xã	83513	xa my thanh my thanh my thanh tay ninh 83513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.615678
28066	VN	80	Mỹ An	My An	Xã Mỹ An	My An Commune	my_an	Xã	83514	xa my an my an my an tay ninh 83514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.615794
28072	VN	80	Tân Long	Tan Long	Xã Tân Long	Tan Long Commune	tan_long	Xã	83508	xa tan long tan long tan long tay ninh 83508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.615888
28075	VN	80	Tân Trụ	Tan Tru	Xã Tân Trụ	Tan Tru Commune	tan_tru	Xã	82306	xa tan tru tan tru tan tru tay ninh 82306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616041
28087	VN	80	Nhựt Tảo	Nhut Tao	Xã Nhựt Tảo	Nhut Tao Commune	nhut_tao	Xã	82318	xa nhut tao nhut tao nhut tao tay ninh 82318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616161
28093	VN	80	Vàm Cỏ	Vam Co	Xã Vàm Cỏ	Vam Co Commune	vam_co	Xã	82317	xa vam co vam co vam co tay ninh 82317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616246
28108	VN	80	Cần Đước	Can Duoc	Xã Cần Đước	Can Duoc Commune	can_duoc	Xã	82406	xa can duoc can duoc can duoc tay ninh 82406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616336
28114	VN	80	Rạch Kiến	Rach Kien	Xã Rạch Kiến	Rach Kien Commune	rach_kien	Xã	82423	xa rach kien rach kien rach kien tay ninh 82423	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616418
28126	VN	80	Long Cang	Long Cang	Xã Long Cang	Long Cang Commune	long_cang	Xã	82420	xa long cang long cang long cang tay ninh 82420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616494
28132	VN	80	Mỹ Lệ	My Le	Xã Mỹ Lệ	My Le Commune	my_le	Xã	82408	xa my le my le my le tay ninh 82408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616572
28138	VN	80	Tân Lân	Tan Lan	Xã Tân Lân	Tan Lan Commune	tan_lan	Xã	82407	xa tan lan tan lan tan lan tay ninh 82407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616719
28144	VN	80	Long Hựu	Long Huu	Xã Long Hựu	Long Huu Commune	long_huu	Xã	82424	xa long huu long huu long huu tay ninh 82424	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616851
28159	VN	80	Cần Giuộc	Can Giuoc	Xã Cần Giuộc	Can Giuoc Commune	can_giuoc	Xã	82506	xa can giuoc can giuoc can giuoc tay ninh 82506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.616974
28165	VN	80	Phước Lý	Phuoc Ly	Xã Phước Lý	Phuoc Ly Commune	phuoc_ly	Xã	82511	xa phuoc ly phuoc ly phuoc ly tay ninh 82511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617083
28177	VN	80	Mỹ Lộc	My Loc	Xã Mỹ Lộc	My Loc Commune	my_loc	Xã	82509	xa my loc my loc my loc tay ninh 82509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617187
28201	VN	80	Phước Vĩnh Tây	Phuoc Vinh Tay	Xã Phước Vĩnh Tây	Phuoc Vinh Tay Commune	phuoc_vinh_tay	Xã	82518	xa phuoc vinh tay phuoc vinh tay phuoc vinh tay tay ninh 82518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617304
28207	VN	80	Tân Tập	Tan Tap	Xã Tân Tập	Tan Tap Commune	tan_tap	Xã	82522	xa tan tap tan tap tan tap tay ninh 82522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61739
28210	VN	80	Tầm Vu	Tam Vu	Xã Tầm Vu	Tam Vu Commune	tam_vu	Xã	82206	xa tam vu tam vu tam vu tay ninh 82206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617517
28222	VN	80	Vĩnh Công	Vinh Cong	Xã Vĩnh Công	Vinh Cong Commune	vinh_cong	Xã	82214	xa vinh cong vinh cong vinh cong tay ninh 82214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617617
28225	VN	80	Thuận Mỹ	Thuan My	Xã Thuận Mỹ	Thuan My Commune	thuan_my	Xã	82210	xa thuan my thuan my thuan my tay ninh 82210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6177
28243	VN	80	An Lục Long	An Luc Long	Xã An Lục Long	An Luc Long Commune	an_luc_long	Xã	82218	xa an luc long an luc long an luc long tay ninh 82218	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617797
28249	VN	82	Đạo Thạnh	Dao Thanh	Phường Đạo Thạnh	Dao Thanh Ward	dao_thanh	Phường	84113	phuong dao thanh dao thanh dao thanh dong thap 84113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617881
28261	VN	82	Mỹ Tho	My Tho	Phường Mỹ Tho	My Tho Ward	my_tho	Phường	84123	phuong my tho my tho my tho dong thap 84123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.617966
28270	VN	82	Thới Sơn	Thoi Son	Phường Thới Sơn	Thoi Son Ward	thoi_son	Phường	84122	phuong thoi son thoi son thoi son dong thap 84122	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618087
28273	VN	82	Mỹ Phong	My Phong	Phường Mỹ Phong	My Phong Ward	my_phong	Phường	84112	phuong my phong my phong my phong dong thap 84112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618178
28285	VN	82	Trung An	Trung An	Phường Trung An	Trung An Ward	trung_an	Phường	84118	phuong trung an trung an trung an dong thap 84118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618263
28297	VN	82	Long Thuận	Long Thuan	Phường Long Thuận	Long Thuan Ward	long_thuan	Phường	84308	phuong long thuan long thuan long thuan dong thap 84308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618345
28306	VN	82	Gò Công	Go Cong	Phường Gò Công	Go Cong Ward	go_cong	Phường	84318	phuong go cong go cong go cong dong thap 84318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618443
28315	VN	82	Bình Xuân	Binh Xuan	Phường Bình Xuân	Binh Xuan Ward	binh_xuan	Phường	84312	phuong binh xuan binh xuan binh xuan dong thap 84312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.61853
28321	VN	82	Tân Phước 1	Tan Phuoc 1	Xã Tân Phước 1	Commune Tan Phuoc 1	tan_phuoc_1	Xã	84719	xa tan phuoc 1 tan phuoc 1 tan phuoc 1 dong thap 84719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618627
28327	VN	82	Tân Phước 2	Tan Phuoc 2	Xã Tân Phước 2	Commune Tan Phuoc 2	tan_phuoc_2	Xã	84720	xa tan phuoc 2 tan phuoc 2 tan phuoc 2 dong thap 84720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618717
28336	VN	82	Hưng Thạnh	Hung Thanh	Xã Hưng Thạnh	Hung Thanh Commune	hung_thanh	Xã	84712	xa hung thanh hung thanh hung thanh dong thap 84712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618804
28345	VN	82	Tân Phước 3	Tan Phuoc 3	Xã Tân Phước 3	Commune Tan Phuoc 3	tan_phuoc_3	Xã	84721	xa tan phuoc 3 tan phuoc 3 tan phuoc 3 dong thap 84721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618885
28360	VN	82	Cái Bè	Cai Be	Xã Cái Bè	Cai Be Commune	cai_be	Xã	84906	xa cai be cai be cai be dong thap 84906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.618967
28366	VN	82	Hậu Mỹ	Hau My	Xã Hậu Mỹ	Hau My Commune	hau_my	Xã	84934	xa hau my hau my hau my dong thap 84934	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619064
28378	VN	82	Mỹ Thiện	My Thien	Xã Mỹ Thiện	My Thien Commune	my_thien	Xã	84933	xa my thien my thien my thien dong thap 84933	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619144
28393	VN	82	Hội Cư	Hoi Cu	Xã Hội Cư	Hoi Cu Commune	hoi_cu	Xã	84935	xa hoi cu hoi cu hoi cu dong thap 84935	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619219
28405	VN	82	Mỹ Đức Tây	My Duc Tay	Xã Mỹ Đức Tây	My Duc Tay Commune	my_duc_tay	Xã	84921	xa my duc tay my duc tay my duc tay dong thap 84921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6193
28414	VN	82	Mỹ Lợi	My Loi	Xã Mỹ Lợi	My Loi Commune	my_loi	Xã	84932	xa my loi my loi my loi dong thap 84932	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619375
28426	VN	82	Thanh Hưng	Thanh Hung	Xã Thanh Hưng	Thanh Hung Commune	thanh_hung	Xã	84931	xa thanh hung thanh hung thanh hung dong thap 84931	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619444
28429	VN	82	An Hữu	An Huu	Xã An Hữu	An Huu Commune	an_huu	Xã	84927	xa an huu an huu an huu dong thap 84927	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619527
28435	VN	82	Mỹ Phước Tây	My Phuoc Tay	Phường Mỹ Phước Tây	My Phuoc Tay Ward	my_phuoc_tay	Phường	84864	phuong my phuoc tay my phuoc tay my phuoc tay dong thap 84864	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619608
28436	VN	82	Thanh Hoà	Thanh Hoa	Phường Thanh Hoà	Thanh Hoa Ward	thanh_hoa	Phường	84867	phuong thanh hoa thanh hoa thanh hoa dong thap 84867	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619688
28439	VN	82	Cai Lậy	Cai Lay	Phường Cai Lậy	Cai Lay Ward	cai_lay	Phường	84872	phuong cai lay cai lay cai lay dong thap 84872	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619765
28444	VN	82	Thạnh Phú	Thanh Phu	Xã Thạnh Phú	Thanh Phu Commune	thanh_phu	Xã	84823	xa thanh phu thanh phu thanh phu dong thap 84823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619837
28456	VN	82	Mỹ Thành	My Thanh	Xã Mỹ Thành	My Thanh Commune	my_thanh	Xã	84822	xa my thanh my thanh my thanh dong thap 84822	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619909
28468	VN	82	Tân Phú	Tan Phu	Xã Tân Phú	Tan Phu Commune	tan_phu	Xã	84861	xa tan phu tan phu tan phu dong thap 84861	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.619979
28471	VN	82	Bình Phú	Binh Phu	Xã Bình Phú	Binh Phu Commune	binh_phu	Xã	84806	xa binh phu binh phu binh phu dong thap 84806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620049
28477	VN	82	Nhị Quý	Nhi Quy	Phường Nhị Quý	Nhi Quy Ward	nhi_quy	Phường	84871	phuong nhi quy nhi quy nhi quy dong thap 84871	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62012
28501	VN	82	Hiệp Đức	Hiep Duc	Xã Hiệp Đức	Hiep Duc Commune	hiep_duc	Xã	84816	xa hiep duc hiep duc hiep duc dong thap 84816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620203
28504	VN	82	Long Tiên	Long Tien	Xã Long Tiên	Long Tien Commune	long_tien	Xã	84815	xa long tien long tien long tien dong thap 84815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620277
28516	VN	82	Ngũ Hiệp	Ngu Hiep	Xã Ngũ Hiệp	Ngu Hiep Commune	ngu_hiep	Xã	84821	xa ngu hiep ngu hiep ngu hiep dong thap 84821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620347
28519	VN	82	Châu Thành	Chau Thanh	Xã Châu Thành	Chau Thanh Commune	chau_thanh	Xã	84629	xa chau thanh chau thanh chau thanh dong thap 84629	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620416
28525	VN	82	Tân Hương	Tan Huong	Xã Tân Hương	Tan Huong Commune	tan_huong	Xã	84608	xa tan huong tan huong tan huong dong thap 84608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620486
28537	VN	82	Long Hưng	Long Hung	Xã Long Hưng	Long Hung Commune	long_hung	Xã	84621	xa long hung long hung long hung dong thap 84621	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620555
28543	VN	82	Long Định	Long Dinh	Xã Long Định	Long Dinh Commune	long_dinh	Xã	84614	xa long dinh long dinh long dinh dong thap 84614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620677
28564	VN	82	Bình Trưng	Binh Trung	Xã Bình Trưng	Binh Trung Commune	binh_trung	Xã	84619	xa binh trung binh trung binh trung dong thap 84619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620813
28576	VN	82	Vĩnh Kim	Vinh Kim	Xã Vĩnh Kim	Vinh Kim Commune	vinh_kim	Xã	84625	xa vinh kim vinh kim vinh kim dong thap 84625	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.620916
28582	VN	82	Kim Sơn	Kim Son	Xã Kim Sơn	Kim Son Commune	kim_son	Xã	84627	xa kim son kim son kim son dong thap 84627	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621004
28594	VN	82	Chợ Gạo	Cho Gao	Xã Chợ Gạo	Cho Gao Commune	cho_gao	Xã	84506	xa cho gao cho gao cho gao dong thap 84506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621075
28603	VN	82	Mỹ Tịnh An	My Tinh An	Xã Mỹ Tịnh An	My Tinh An Commune	my_tinh_an	Xã	84520	xa my tinh an my tinh an my tinh an dong thap 84520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621153
28615	VN	82	Lương Hoà Lạc	Luong Hoa Lac	Xã Lương Hoà Lạc	Luong Hoa Lac Commune	luong_hoa_lac	Xã	84523	xa luong hoa lac luong hoa lac luong hoa lac dong thap 84523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621251
28627	VN	82	Tân Thuận Bình	Tan Thuan Binh	Xã Tân Thuận Bình	Tan Thuan Binh Commune	tan_thuan_binh	Xã	84510	xa tan thuan binh tan thuan binh tan thuan binh dong thap 84510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62135
28633	VN	82	An Thạnh Thuỷ	An Thanh Thuy	Xã An Thạnh Thuỷ	An Thanh Thuy Commune	an_thanh_thuy	Xã	84514	xa an thanh thuy an thanh thuy an thanh thuy dong thap 84514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621436
28648	VN	82	Bình Ninh	Binh Ninh	Xã Bình Ninh	Binh Ninh Commune	binh_ninh	Xã	84515	xa binh ninh binh ninh binh ninh dong thap 84515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621517
28651	VN	82	Vĩnh Bình	Vinh Binh	Xã Vĩnh Bình	Vinh Binh Commune	vinh_binh	Xã	84406	xa vinh binh vinh binh vinh binh dong thap 84406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621591
28660	VN	82	Đồng Sơn	Dong Son	Xã Đồng Sơn	Dong Son Commune	dong_son	Xã	84411	xa dong son dong son dong son dong thap 84411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621667
28663	VN	82	Phú Thành	Phu Thanh	Xã Phú Thành	Phu Thanh Commune	phu_thanh	Xã	84419	xa phu thanh phu thanh phu thanh dong thap 84419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621743
28678	VN	82	Vĩnh Hựu	Vinh Huu	Xã Vĩnh Hựu	Vinh Huu Commune	vinh_huu	Xã	84415	xa vinh huu vinh huu vinh huu dong thap 84415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621825
28687	VN	82	Long Bình	Long Binh	Xã Long Bình	Long Binh Commune	long_binh	Xã	84417	xa long binh long binh long binh dong thap 84417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.621913
28693	VN	82	Tân Thới	Tan Thoi	Xã Tân Thới	Tan Thoi Commune	tan_thoi	Xã	84210	xa tan thoi tan thoi tan thoi dong thap 84210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622015
28696	VN	82	Tân Phú Đông	Tan Phu Dong	Xã Tân Phú Đông	Tan Phu Dong Commune	tan_phu_dong	Xã	84212	xa tan phu dong tan phu dong tan phu dong dong thap 84212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622114
28702	VN	82	Tân Hoà	Tan Hoa	Xã Tân Hoà	Tan Hoa Commune	tan_hoa	Xã	84356	xa tan hoa tan hoa tan hoa dong thap 84356	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622207
28720	VN	82	Gia Thuận	Gia Thuan	Xã Gia Thuận	Gia Thuan Commune	gia_thuan	Xã	84362	xa gia thuan gia thuan gia thuan dong thap 84362	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622284
28723	VN	82	Tân Đông	Tan Dong	Xã Tân Đông	Tan Dong Commune	tan_dong	Xã	84365	xa tan dong tan dong tan dong dong thap 84365	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622368
28729	VN	82	Sơn Qui	Son Qui	Phường Sơn Qui	Son Qui Ward	son_qui	Phường	84319	phuong son qui son qui son qui dong thap 84319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622465
28738	VN	82	Tân Điền	Tan Dien	Xã Tân Điền	Tan Dien Commune	tan_dien	Xã	84359	xa tan dien tan dien tan dien dong thap 84359	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622625
28747	VN	82	Gò Công Đông	Go Cong Dong	Xã Gò Công Đông	Go Cong Dong Commune	go_cong_dong	Xã	84369	xa go cong dong go cong dong go cong dong dong thap 84369	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622726
29869	VN	82	Cao Lãnh	Cao Lanh	Phường Cao Lãnh	Cao Lanh Ward	cao_lanh	Phường	81121	phuong cao lanh cao lanh cao lanh dong thap 81121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622846
29884	VN	82	Mỹ Ngãi	My Ngai	Phường Mỹ Ngãi	My Ngai Ward	my_ngai	Phường	81110	phuong my ngai my ngai my ngai dong thap 81110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.622939
29888	VN	82	Mỹ Trà	My Tra	Phường Mỹ Trà	My Tra Ward	my_tra	Phường	81108	phuong my tra my tra my tra dong thap 81108	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623064
29905	VN	82	Sa Đéc	Sa Dec	Phường Sa Đéc	Sa Dec Ward	sa_dec	Phường	81815	phuong sa dec sa dec sa dec dong thap 81815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623169
29926	VN	82	Tân Hồng	Tan Hong	Xã Tân Hồng	Tan Hong Commune	tan_hong	Xã	81415	xa tan hong tan hong tan hong dong thap 81415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623285
29929	VN	82	Tân Hộ Cơ	Tan Ho Co	Xã Tân Hộ Cơ	Tan Ho Co Commune	tan_ho_co	Xã	81410	xa tan ho co tan ho co tan ho co dong thap 81410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623434
29938	VN	82	Tân Thành	Tan Thanh	Xã Tân Thành	Tan Thanh Commune	tan_thanh	Xã	81416	xa tan thanh tan thanh tan thanh dong thap 81416	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623622
29944	VN	82	An Phước	An Phuoc	Xã An Phước	An Phuoc Commune	an_phuoc	Xã	81413	xa an phuoc an phuoc an phuoc dong thap 81413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623794
29954	VN	82	An Bình	An Binh	Phường An Bình	An Binh Ward	an_binh	Phường	81513	phuong an binh an binh an binh dong thap 81513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.623944
29955	VN	82	Hồng Ngự	Hong Ngu	Phường Hồng Ngự	Hong Ngu Ward	hong_ngu	Phường	81514	phuong hong ngu hong ngu hong ngu dong thap 81514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.624051
29971	VN	82	Thường Phước	Thuong Phuoc	Xã Thường Phước	Thuong Phuoc Commune	thuong_phuoc	Xã	81567	xa thuong phuoc thuong phuoc thuong phuoc dong thap 81567	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.624163
29978	VN	82	Thường Lạc	Thuong Lac	Phường Thường Lạc	Thuong Lac Ward	thuong_lac	Phường	81561	phuong thuong lac thuong lac thuong lac dong thap 81561	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.624386
29983	VN	82	Long Khánh	Long Khanh	Xã Long Khánh	Long Khanh Commune	long_khanh	Xã	81568	xa long khanh long khanh long khanh dong thap 81568	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.624778
29992	VN	82	Long Phú Thuận	Long Phu Thuan	Xã Long Phú Thuận	Long Phu Thuan Commune	long_phu_thuan	Xã	81569	xa long phu thuan long phu thuan long phu thuan dong thap 81569	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.624953
30001	VN	82	Tràm Chim	Tram Chim	Xã Tràm Chim	Tram Chim Commune	tram_chim	Xã	81306	xa tram chim tram chim tram chim dong thap 81306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.625059
30010	VN	82	Tam Nông	Tam Nong	Xã Tam Nông	Tam Nong Commune	tam_nong	Xã	81318	xa tam nong tam nong tam nong dong thap 81318	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62514
30019	VN	82	An Hoà	An Hoa	Xã An Hoà	An Hoa Commune	an_hoa	Xã	81312	xa an hoa an hoa an hoa dong thap 81312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.625228
30025	VN	82	Phú Cường	Phu Cuong	Xã Phú Cường	Phu Cuong Commune	phu_cuong	Xã	81307	xa phu cuong phu cuong phu cuong dong thap 81307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62534
30028	VN	82	An Long	An Long	Xã An Long	An Long Commune	an_long	Xã	81313	xa an long an long an long dong thap 81313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.625483
30034	VN	82	Phú Thọ	Phu Tho	Xã Phú Thọ	Phu Tho Commune	phu_tho	Xã	81316	xa phu tho phu tho phu tho dong thap 81316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.625825
30037	VN	82	Tháp Mười	Thap Muoi	Xã Tháp Mười	Thap Muoi Commune	thap_muoi	Xã	81219	xa thap muoi thap muoi thap muoi dong thap 81219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.625953
30043	VN	82	Phương Thịnh	Phuong Thinh	Xã Phương Thịnh	Phuong Thinh Commune	phuong_thinh	Xã	81161	xa phuong thinh phuong thinh phuong thinh dong thap 81161	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626063
30046	VN	82	Trường Xuân	Truong Xuan	Xã Trường Xuân	Truong Xuan Commune	truong_xuan	Xã	81209	xa truong xuan truong xuan truong xuan dong thap 81209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626172
30055	VN	82	Mỹ Quí	My Qui	Xã Mỹ Quí	My Qui Commune	my_qui	Xã	81212	xa my qui my qui my qui dong thap 81212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626295
30061	VN	82	Đốc Binh Kiều	Doc Binh Kieu	Xã Đốc Binh Kiều	Doc Binh Kieu Commune	doc_binh_kieu	Xã	81217	xa doc binh kieu doc binh kieu doc binh kieu dong thap 81217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62639
30073	VN	82	Thanh Mỹ	Thanh My	Xã Thanh Mỹ	Thanh My Commune	thanh_my	Xã	81215	xa thanh my thanh my thanh my dong thap 81215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626479
30076	VN	82	Mỹ Thọ	My Tho	Xã Mỹ Thọ	My Tho Commune	my_tho	Xã	81157	xa my tho my tho my tho dong thap 81157	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626597
30085	VN	82	Ba Sao	Ba Sao	Xã Ba Sao	Ba Sao Commune	ba_sao	Xã	81160	xa ba sao ba sao ba sao dong thap 81160	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626705
30088	VN	82	Phong Mỹ	Phong My	Xã Phong Mỹ	Phong My Commune	phong_my	Xã	81163	xa phong my phong my phong my dong thap 81163	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626787
30112	VN	82	Mỹ Hiệp	My Hiep	Xã Mỹ Hiệp	My Hiep Commune	my_hiep	Xã	81172	xa my hiep my hiep my hiep dong thap 81172	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626877
30118	VN	82	Bình Hàng Trung	Binh Hang Trung	Xã Bình Hàng Trung	Binh Hang Trung Commune	binh_hang_trung	Xã	81169	xa binh hang trung binh hang trung binh hang trung dong thap 81169	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.626956
30130	VN	82	Thanh Bình	Thanh Binh	Xã Thanh Bình	Thanh Binh Commune	thanh_binh	Xã	81606	xa thanh binh thanh binh thanh binh dong thap 81606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62703
30154	VN	82	Tân Long	Tan Long	Xã Tân Long	Tan Long Commune	tan_long	Xã	81616	xa tan long tan long tan long dong thap 81616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627103
30157	VN	82	Tân Thạnh	Tan Thanh	Xã Tân Thạnh	Tan Thanh Commune	tan_thanh	Xã	81617	xa tan thanh tan thanh tan thanh dong thap 81617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627204
30163	VN	82	Bình Thành	Binh Thanh	Xã Bình Thành	Binh Thanh Commune	binh_thanh	Xã	81607	xa binh thanh binh thanh binh thanh dong thap 81607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627281
30169	VN	82	Lấp Vò	Lap Vo	Xã Lấp Vò	Lap Vo Commune	lap_vo	Xã	81706	xa lap vo lap vo lap vo dong thap 81706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627427
30178	VN	82	Mỹ An Hưng	My An Hung	Xã Mỹ An Hưng	My An Hung Commune	my_an_hung	Xã	81719	xa my an hung my an hung my an hung dong thap 81719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627548
30184	VN	82	Tân Khánh Trung	Tan Khanh Trung	Xã Tân Khánh Trung	Tan Khanh Trung Commune	tan_khanh_trung	Xã	81718	xa tan khanh trung tan khanh trung tan khanh trung dong thap 81718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627631
30208	VN	82	Hoà Long	Hoa Long	Xã Hoà Long	Hoa Long Commune	hoa_long	Xã	81763	xa hoa long hoa long hoa long dong thap 81763	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627703
30214	VN	82	Tân Dương	Tan Duong	Xã Tân Dương	Tan Duong Commune	tan_duong	Xã	81758	xa tan duong tan duong tan duong dong thap 81758	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627774
30226	VN	82	Lai Vung	Lai Vung	Xã Lai Vung	Lai Vung Commune	lai_vung	Xã	81768	xa lai vung lai vung lai vung dong thap 81768	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627845
30235	VN	82	Phong Hoà	Phong Hoa	Xã Phong Hoà	Phong Hoa Commune	phong_hoa	Xã	81767	xa phong hoa phong hoa phong hoa dong thap 81767	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.627935
30244	VN	82	Phú Hựu	Phu Huu	Xã Phú Hựu	Phu Huu Commune	phu_huu	Xã	81914	xa phu huu phu huu phu huu dong thap 81914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628011
30253	VN	82	Tân Nhuận Đông	Tan Nhuan Dong	Xã Tân Nhuận Đông	Tan Nhuan Dong Commune	tan_nhuan_dong	Xã	81909	xa tan nhuan dong tan nhuan dong tan nhuan dong dong thap 81909	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628082
30259	VN	82	Tân Phú Trung	Tan Phu Trung	Xã Tân Phú Trung	Tan Phu Trung Commune	tan_phu_trung	Xã	81911	xa tan phu trung tan phu trung tan phu trung dong thap 81911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628153
28756	VN	86	Phú Khương	Phu Khuong	Phường Phú Khương	Phu Khuong Ward	phu_khuong	Phường	86111	phuong phu khuong phu khuong phu khuong vinh long 86111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628224
28777	VN	86	An Hội	An Hoi	Phường An Hội	An Hoi Ward	an_hoi	Phường	86106	phuong an hoi an hoi an hoi vinh long 86106	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628294
28783	VN	86	Sơn Đông	Son Dong	Phường Sơn Đông	Son Dong Ward	son_dong	Phường	86113	phuong son dong son dong son dong vinh long 86113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628373
28789	VN	86	Bến Tre	Ben Tre	Phường Bến Tre	Ben Tre Ward	ben_tre	Phường	86123	phuong ben tre ben tre ben tre vinh long 86123	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628442
28807	VN	86	Giao Long	Giao Long	Xã Giao Long	Giao Long Commune	giao_long	Xã	86213	xa giao long giao long giao long vinh long 86213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628535
28810	VN	86	Phú Túc	Phu Tuc	Xã Phú Túc	Phu Tuc Commune	phu_tuc	Xã	86222	xa phu tuc phu tuc phu tuc vinh long 86222	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628627
28840	VN	86	Tân Phú	Tan Phu	Xã Tân Phú	Tan Phu Commune	tan_phu	Xã	86227	xa tan phu tan phu tan phu vinh long 86227	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628771
28858	VN	86	Phú Tân	Phu Tan	Phường Phú Tân	Phu Tan Ward	phu_tan	Phường	86112	phuong phu tan phu tan phu tan vinh long 86112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.628892
28861	VN	86	Tiên Thuỷ	Tien Thuy	Xã Tiên Thuỷ	Tien Thuy Commune	tien_thuy	Xã	86225	xa tien thuy tien thuy tien thuy vinh long 86225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629015
28870	VN	86	Chợ Lách	Cho Lach	Xã Chợ Lách	Cho Lach Commune	cho_lach	Xã	86306	xa cho lach cho lach cho lach vinh long 86306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629118
28879	VN	86	Phú Phụng	Phu Phung	Xã Phú Phụng	Phu Phung Commune	phu_phung	Xã	86314	xa phu phung phu phung phu phung vinh long 86314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629208
28894	VN	86	Vĩnh Thành	Vinh Thanh	Xã Vĩnh Thành	Vinh Thanh Commune	vinh_thanh	Xã	86311	xa vinh thanh vinh thanh vinh thanh vinh long 86311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629291
28901	VN	86	Hưng Khánh Trung	Hung Khanh Trung	Xã Hưng Khánh Trung	Hung Khanh Trung Commune	hung_khanh_trung	Xã	86317	xa hung khanh trung hung khanh trung hung khanh trung vinh long 86317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629393
28903	VN	86	Mỏ Cày	Mo Cay	Xã Mỏ Cày	Mo Cay Commune	mo_cay	Xã	86506	xa mo cay mo cay mo cay vinh long 86506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629478
28915	VN	86	Phước Mỹ Trung	Phuoc My Trung	Xã Phước Mỹ Trung	Phuoc My Trung Commune	phuoc_my_trung	Xã	86406	xa phuoc my trung phuoc my trung phuoc my trung vinh long 86406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62956
28921	VN	86	Tân Thành Bình	Tan Thanh Binh	Xã Tân Thành Bình	Tan Thanh Binh Commune	tan_thanh_binh	Xã	86409	xa tan thanh binh tan thanh binh tan thanh binh vinh long 86409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62964
28945	VN	86	Đồng Khởi	Dong Khoi	Xã Đồng Khởi	Dong Khoi Commune	dong_khoi	Xã	86523	xa dong khoi dong khoi dong khoi vinh long 86523	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629744
28948	VN	86	Nhuận Phú Tân	Nhuan Phu Tan	Xã Nhuận Phú Tân	Nhuan Phu Tan Commune	nhuan_phu_tan	Xã	86415	xa nhuan phu tan nhuan phu tan nhuan phu tan vinh long 86415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.62983
28957	VN	86	An Định	An Dinh	Xã An Định	An Dinh Commune	an_dinh	Xã	86514	xa an dinh an dinh an dinh vinh long 86514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629922
28969	VN	86	Thành Thới	Thanh Thoi	Xã Thành Thới	Thanh Thoi Commune	thanh_thoi	Xã	86524	xa thanh thoi thanh thoi thanh thoi vinh long 86524	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.629999
28981	VN	86	Hương Mỹ	Huong My	Xã Hương Mỹ	Huong My Commune	huong_my	Xã	86522	xa huong my huong my huong my vinh long 86522	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630078
28984	VN	86	Giồng Trôm	Giong Trom	Xã Giồng Trôm	Giong Trom Commune	giong_trom	Xã	86606	xa giong trom giong trom giong trom vinh long 86606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630165
28987	VN	86	Lương Hoà	Luong Hoa	Xã Lương Hoà	Luong Hoa Commune	luong_hoa	Xã	86613	xa luong hoa luong hoa luong hoa vinh long 86613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630236
28993	VN	86	Lương Phú	Luong Phu	Xã Lương Phú	Luong Phu Commune	luong_phu	Xã	86615	xa luong phu luong phu luong phu vinh long 86615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630303
28996	VN	86	Châu Hoà	Chau Hoa	Xã Châu Hoà	Chau Hoa Commune	chau_hoa	Xã	86609	xa chau hoa chau hoa chau hoa vinh long 86609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63037
29020	VN	86	Phước Long	Phuoc Long	Xã Phước Long	Phuoc Long Commune	phuoc_long	Xã	86619	xa phuoc long phuoc long phuoc long vinh long 86619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630436
29029	VN	86	Tân Hào	Tan Hao	Xã Tân Hào	Tan Hao Commune	tan_hao	Xã	86623	xa tan hao tan hao tan hao vinh long 86623	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630527
29044	VN	86	Hưng Nhượng	Hung Nhuong	Xã Hưng Nhượng	Hung Nhuong Commune	hung_nhuong	Xã	86626	xa hung nhuong hung nhuong hung nhuong vinh long 86626	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630605
29050	VN	86	Bình Đại	Binh Dai	Xã Bình Đại	Binh Dai Commune	binh_dai	Xã	86706	xa binh dai binh dai binh dai vinh long 86706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630683
29062	VN	86	Phú Thuận	Phu Thuan	Xã Phú Thuận	Phu Thuan Commune	phu_thuan	Xã	86718	xa phu thuan phu thuan phu thuan vinh long 86718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630778
29077	VN	86	Lộc Thuận	Loc Thuan	Xã Lộc Thuận	Loc Thuan Commune	loc_thuan	Xã	86713	xa loc thuan loc thuan loc thuan vinh long 86713	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630873
29083	VN	86	Châu Hưng	Chau Hung	Xã Châu Hưng	Chau Hung Commune	chau_hung	Xã	86719	xa chau hung chau hung chau hung vinh long 86719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.630957
29089	VN	86	Thạnh Trị	Thanh Tri	Xã Thạnh Trị	Thanh Tri Commune	thanh_tri	Xã	86710	xa thanh tri thanh tri thanh tri vinh long 86710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631028
29104	VN	86	Thạnh Phước	Thanh Phuoc	Xã Thạnh Phước	Thanh Phuoc Commune	thanh_phuoc	Xã	86723	xa thanh phuoc thanh phuoc thanh phuoc vinh long 86723	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631096
29107	VN	86	Thới Thuận	Thoi Thuan	Xã Thới Thuận	Thoi Thuan Commune	thoi_thuan	Xã	86725	xa thoi thuan thoi thuan thoi thuan vinh long 86725	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631164
29110	VN	86	Ba Tri	Ba Tri	Xã Ba Tri	Ba Tri Commune	ba_tri	Xã	86806	xa ba tri ba tri ba tri vinh long 86806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631236
29122	VN	86	Mỹ Chánh Hoà	My Chanh Hoa	Xã Mỹ Chánh Hoà	My Chanh Hoa Commune	my_chanh_hoa	Xã	86830	xa my chanh hoa my chanh hoa my chanh hoa vinh long 86830	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631342
29125	VN	86	Bảo Thạnh	Bao Thanh	Xã Bảo Thạnh	Bao Thanh Commune	bao_thanh	Xã	86809	xa bao thanh bao thanh bao thanh vinh long 86809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631424
29137	VN	86	Tân Xuân	Tan Xuan	Xã Tân Xuân	Tan Xuan Commune	tan_xuan	Xã	86811	xa tan xuan tan xuan tan xuan vinh long 86811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631509
29143	VN	86	An Ngãi Trung	An Ngai Trung	Xã An Ngãi Trung	An Ngai Trung Commune	an_ngai_trung	Xã	86819	xa an ngai trung an ngai trung an ngai trung vinh long 86819	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63159
29158	VN	86	An Hiệp	An Hiep	Xã An Hiệp	An Hiep Commune	an_hiep	Xã	86823	xa an hiep an hiep an hiep vinh long 86823	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631674
29167	VN	86	Tân Thuỷ	Tan Thuy	Xã Tân Thuỷ	Tan Thuy Commune	tan_thuy	Xã	86828	xa tan thuy tan thuy tan thuy vinh long 86828	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631788
29182	VN	86	Thạnh Phú	Thanh Phu	Xã Thạnh Phú	Thanh Phu Commune	thanh_phu	Xã	86906	xa thanh phu thanh phu thanh phu vinh long 86906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631866
29191	VN	86	Quới Điền	Quoi Dien	Xã Quới Điền	Quoi Dien Commune	quoi_dien	Xã	86910	xa quoi dien quoi dien quoi dien vinh long 86910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.631946
29194	VN	86	Đại Điền	Dai Dien	Xã Đại Điền	Dai Dien Commune	dai_dien	Xã	86912	xa dai dien dai dien dai dien vinh long 86912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.632028
29221	VN	86	Thạnh Hải	Thanh Hai	Xã Thạnh Hải	Thanh Hai Commune	thanh_hai	Xã	86921	xa thanh hai thanh hai thanh hai vinh long 86921	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.632109
29224	VN	86	An Qui	An Qui	Xã An Qui	An Qui Commune	an_qui	Xã	86923	xa an qui an qui an qui vinh long 86923	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.632196
29227	VN	86	Thạnh Phong	Thanh Phong	Xã Thạnh Phong	Thanh Phong Commune	thanh_phong	Xã	86920	xa thanh phong thanh phong thanh phong vinh long 86920	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.632406
29242	VN	86	Trà Vinh	Tra Vinh	Phường Trà Vinh	Tra Vinh Ward	tra_vinh	Phường	87116	phuong tra vinh tra vinh tra vinh vinh long 87116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63262
29254	VN	86	Nguyệt Hoá	Nguyet Hoa	Phường Nguyệt Hoá	Nguyet Hoa Ward	nguyet_hoa	Phường	87117	phuong nguyet hoa nguyet hoa nguyet hoa vinh long 87117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.632773
29263	VN	86	Long Đức	Long Duc	Phường Long Đức	Long Duc Ward	long_duc	Phường	87115	phuong long duc long duc long duc vinh long 87115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.632954
29266	VN	86	Càng Long	Cang Long	Xã Càng Long	Cang Long Commune	cang_long	Xã	87206	xa cang long cang long cang long vinh long 87206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633122
29275	VN	86	An Trường	An Truong	Xã An Trường	An Truong Commune	an_truong	Xã	87213	xa an truong an truong an truong vinh long 87213	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633247
29278	VN	86	Tân An	Tan An	Xã Tân An	Tan An Commune	tan_an	Xã	87215	xa tan an tan an tan an vinh long 87215	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633361
29287	VN	86	Bình Phú	Binh Phu	Xã Bình Phú	Binh Phu Commune	binh_phu	Xã	87219	xa binh phu binh phu binh phu vinh long 87219	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633468
29302	VN	86	Nhị Long	Nhi Long	Xã Nhị Long	Nhi Long Commune	nhi_long	Xã	87207	xa nhi long nhi long nhi long vinh long 87207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633557
29308	VN	86	Cầu Kè	Cau Ke	Xã Cầu Kè	Cau Ke Commune	cau_ke	Xã	87306	xa cau ke cau ke cau ke vinh long 87306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633632
29317	VN	86	An Phú Tân	An Phu Tan	Xã An Phú Tân	An Phu Tan Commune	an_phu_tan	Xã	87311	xa an phu tan an phu tan an phu tan vinh long 87311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633706
29329	VN	86	Phong Thạnh	Phong Thanh	Xã Phong Thạnh	Phong Thanh Commune	phong_thanh	Xã	87314	xa phong thanh phong thanh phong thanh vinh long 87314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633778
29335	VN	86	Tam Ngãi	Tam Ngai	Xã Tam Ngãi	Tam Ngai Commune	tam_ngai	Xã	87310	xa tam ngai tam ngai tam ngai vinh long 87310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633866
29341	VN	86	Tiểu Cần	Tieu Can	Xã Tiểu Cần	Tieu Can Commune	tieu_can	Xã	87406	xa tieu can tieu can tieu can vinh long 87406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.633948
29362	VN	86	Hùng Hoà	Hung Hoa	Xã Hùng Hoà	Hung Hoa Commune	hung_hoa	Xã	87414	xa hung hoa hung hoa hung hoa vinh long 87414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634038
29365	VN	86	Tập Ngãi	Tap Ngai	Xã Tập Ngãi	Tap Ngai Commune	tap_ngai	Xã	87407	xa tap ngai tap ngai tap ngai vinh long 87407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634125
29371	VN	86	Tân Hoà	Tan Hoa	Xã Tân Hoà	Tan Hoa Commune	tan_hoa	Xã	87413	xa tan hoa tan hoa tan hoa vinh long 87413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6342
29374	VN	86	Châu Thành	Chau Thanh	Xã Châu Thành	Chau Thanh Commune	chau_thanh	Xã	87906	xa chau thanh chau thanh chau thanh vinh long 87906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634274
29386	VN	86	Song Lộc	Song Loc	Xã Song Lộc	Song Loc Commune	song_loc	Xã	87915	xa song loc song loc song loc vinh long 87915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634359
29398	VN	86	Hoà Thuận	Hoa Thuan	Phường Hoà Thuận	Hoa Thuan Ward	hoa_thuan	Phường	87118	phuong hoa thuan hoa thuan hoa thuan vinh long 87118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634446
29407	VN	86	Hưng Mỹ	Hung My	Xã Hưng Mỹ	Hung My Commune	hung_my	Xã	87908	xa hung my hung my hung my vinh long 87908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63453
29410	VN	86	Hoà Minh	Hoa Minh	Xã Hoà Minh	Hoa Minh Commune	hoa_minh	Xã	87918	xa hoa minh hoa minh hoa minh vinh long 87918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63461
29413	VN	86	Long Hoà	Long Hoa	Xã Long Hoà	Long Hoa Commune	long_hoa	Xã	87919	xa long hoa long hoa long hoa vinh long 87919	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634708
29416	VN	86	Cầu Ngang	Cau Ngang	Xã Cầu Ngang	Cau Ngang Commune	cau_ngang	Xã	87806	xa cau ngang cau ngang cau ngang vinh long 87806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634796
29419	VN	86	Mỹ Long	My Long	Xã Mỹ Long	My Long Commune	my_long	Xã	87807	xa my long my long my long vinh long 87807	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634877
29431	VN	86	Vinh Kim	Vinh Kim	Xã Vinh Kim	Vinh Kim Commune	vinh_kim	Xã	87809	xa vinh kim vinh kim vinh kim vinh long 87809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.634954
29446	VN	86	Nhị Trường	Nhi Truong	Xã Nhị Trường	Nhi Truong Commune	nhi_truong	Xã	87815	xa nhi truong nhi truong nhi truong vinh long 87815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635037
29455	VN	86	Hiệp Mỹ	Hiep My	Xã Hiệp Mỹ	Hiep My Commune	hiep_my	Xã	87821	xa hiep my hiep my hiep my vinh long 87821	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635119
29461	VN	86	Trà Cú	Tra Cu	Xã Trà Cú	Tra Cu Commune	tra_cu	Xã	87506	xa tra cu tra cu tra cu vinh long 87506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63519
29467	VN	86	Tập Sơn	Tap Son	Xã Tập Sơn	Tap Son Commune	tap_son	Xã	87511	xa tap son tap son tap son vinh long 87511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635269
29476	VN	86	Lưu Nghiệp Anh	Luu Nghiep Anh	Xã Lưu Nghiệp Anh	Luu Nghiep Anh Commune	luu_nghiep_anh	Xã	87514	xa luu nghiep anh luu nghiep anh luu nghiep anh vinh long 87514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635352
29489	VN	86	Hàm Giang	Ham Giang	Xã Hàm Giang	Ham Giang Commune	ham_giang	Xã	87521	xa ham giang ham giang ham giang vinh long 87521	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635446
29491	VN	86	Đại An	Dai An	Xã Đại An	Dai An Commune	dai_an	Xã	87520	xa dai an dai an dai an vinh long 87520	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635531
29497	VN	86	Đôn Châu	Don Chau	Xã Đôn Châu	Don Chau Commune	don_chau	Xã	87708	xa don chau don chau don chau vinh long 87708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63561
29506	VN	86	Long Hiệp	Long Hiep	Xã Long Hiệp	Long Hiep Commune	long_hiep	Xã	87508	xa long hiep long hiep long hiep vinh long 87508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635689
29512	VN	86	Duyên Hải	Duyen Hai	Phường Duyên Hải	Duyen Hai Ward	duyen_hai	Phường	87613	phuong duyen hai duyen hai duyen hai vinh long 87613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635766
29513	VN	86	Long Thành	Long Thanh	Xã Long Thành	Long Thanh Commune	long_thanh	Xã	87706	xa long thanh long thanh long thanh vinh long 87706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635841
29516	VN	86	Trường Long Hoà	Truong Long Hoa	Phường Trường Long Hoà	Truong Long Hoa Ward	truong_long_hoa	Phường	87612	phuong truong long hoa truong long hoa truong long hoa vinh long 87612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.635952
29518	VN	86	Long Hữu	Long Huu	Xã Long Hữu	Long Huu Commune	long_huu	Xã	87609	xa long huu long huu long huu vinh long 87609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636092
29530	VN	86	Ngũ Lạc	Ngu Lac	Xã Ngũ Lạc	Ngu Lac Commune	ngu_lac	Xã	87710	xa ngu lac ngu lac ngu lac vinh long 87710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636181
29533	VN	86	Long Vĩnh	Long Vinh	Xã Long Vĩnh	Long Vinh Commune	long_vinh	Xã	87711	xa long vinh long vinh long vinh vinh long 87711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636263
29536	VN	86	Đông Hải	Dong Hai	Xã Đông Hải	Dong Hai Commune	dong_hai	Xã	87712	xa dong hai dong hai dong hai vinh long 87712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636345
29551	VN	86	Long Châu	Long Chau	Phường Long Châu	Long Chau Ward	long_chau	Phường	85118	phuong long chau long chau long chau vinh long 85118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636425
29557	VN	86	Phước Hậu	Phuoc Hau	Phường Phước Hậu	Phuoc Hau Ward	phuoc_hau	Phường	85119	phuong phuoc hau phuoc hau phuoc hau vinh long 85119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636504
29566	VN	86	Tân Ngãi	Tan Ngai	Phường Tân Ngãi	Tan Ngai Ward	tan_ngai	Phường	85114	phuong tan ngai tan ngai tan ngai vinh long 85114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636586
29584	VN	86	An Bình	An Binh	Xã An Bình	An Binh Commune	an_binh	Xã	85211	xa an binh an binh an binh vinh long 85211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636659
29590	VN	86	Thanh Đức	Thanh Duc	Phường Thanh Đức	Thanh Duc Ward	thanh_duc	Phường	85117	phuong thanh duc thanh duc thanh duc vinh long 85117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63673
29593	VN	86	Tân Hạnh	Tan Hanh	Phường Tân Hạnh	Tan Hanh Ward	tan_hanh	Phường	85120	phuong tan hanh tan hanh tan hanh vinh long 85120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636802
29602	VN	86	Long Hồ	Long Ho	Xã Long Hồ	Long Ho Commune	long_ho	Xã	85206	xa long ho long ho long ho vinh long 85206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636872
29611	VN	86	Phú Quới	Phu Quoi	Xã Phú Quới	Phu Quoi Commune	phu_quoi	Xã	85216	xa phu quoi phu quoi phu quoi vinh long 85216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.636953
29623	VN	86	Nhơn Phú	Nhon Phu	Xã Nhơn Phú	Nhon Phu Commune	nhon_phu	Xã	85813	xa nhon phu nhon phu nhon phu vinh long 85813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637032
29638	VN	86	Bình Phước	Binh Phuoc	Xã Bình Phước	Binh Phuoc Commune	binh_phuoc	Xã	85815	xa binh phuoc binh phuoc binh phuoc vinh long 85815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637108
29641	VN	86	Cái Nhum	Cai Nhum	Xã Cái Nhum	Cai Nhum Commune	cai_nhum	Xã	85806	xa cai nhum cai nhum cai nhum vinh long 85806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63718
29653	VN	86	Tân Long Hội	Tan Long Hoi	Xã Tân Long Hội	Tan Long Hoi Commune	tan_long_hoi	Xã	85818	xa tan long hoi tan long hoi tan long hoi vinh long 85818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637257
29659	VN	86	Trung Thành	Trung Thanh	Xã Trung Thành	Trung Thanh Commune	trung_thanh	Xã	85714	xa trung thanh trung thanh trung thanh vinh long 85714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637328
29668	VN	86	Quới An	Quoi An	Xã Quới An	Quoi An Commune	quoi_an	Xã	85708	xa quoi an quoi an quoi an vinh long 85708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637401
29677	VN	86	Quới Thiện	Quoi Thien	Xã Quới Thiện	Quoi Thien Commune	quoi_thien	Xã	85722	xa quoi thien quoi thien quoi thien vinh long 85722	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637474
29683	VN	86	Trung Hiệp	Trung Hiep	Xã Trung Hiệp	Trung Hiep Commune	trung_hiep	Xã	85712	xa trung hiep trung hiep trung hiep vinh long 85712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637547
29698	VN	86	Trung Ngãi	Trung Ngai	Xã Trung Ngãi	Trung Ngai Commune	trung_ngai	Xã	85719	xa trung ngai trung ngai trung ngai vinh long 85719	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637618
29701	VN	86	Hiếu Phụng	Hieu Phung	Xã Hiếu Phụng	Hieu Phung Commune	hieu_phung	Xã	85716	xa hieu phung hieu phung hieu phung vinh long 85716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637694
29713	VN	86	Hiếu Thành	Hieu Thanh	Xã Hiếu Thành	Hieu Thanh Commune	hieu_thanh	Xã	85724	xa hieu thanh hieu thanh hieu thanh vinh long 85724	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637764
29719	VN	86	Tam Bình	Tam Binh	Xã Tam Bình	Tam Binh Commune	tam_binh	Xã	85306	xa tam binh tam binh tam binh vinh long 85306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637835
29728	VN	86	Cái Ngang	Cai Ngang	Xã Cái Ngang	Cai Ngang Commune	cai_ngang	Xã	85323	xa cai ngang cai ngang cai ngang vinh long 85323	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63791
29734	VN	86	Hoà Hiệp	Hoa Hiep	Xã Hoà Hiệp	Hoa Hiep Commune	hoa_hiep	Xã	85308	xa hoa hiep hoa hiep hoa hiep vinh long 85308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.637985
29740	VN	86	Song Phú	Song Phu	Xã Song Phú	Song Phu Commune	song_phu	Xã	85314	xa song phu song phu song phu vinh long 85314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638067
29767	VN	86	Ngãi Tứ	Ngai Tu	Xã Ngãi Tứ	Ngai Tu Commune	ngai_tu	Xã	85321	xa ngai tu ngai tu ngai tu vinh long 85321	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63815
29770	VN	86	Cái Vồn	Cai Von	Phường Cái Vồn	Cai Von Ward	cai_von	Phường	85506	phuong cai von cai von cai von vinh long 85506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638233
29771	VN	86	Bình Minh	Binh Minh	Phường Bình Minh	Binh Minh Ward	binh_minh	Phường	85514	phuong binh minh binh minh binh minh vinh long 85514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638313
29785	VN	86	Tân Lược	Tan Luoc	Xã Tân Lược	Tan Luoc Commune	tan_luoc	Xã	85414	xa tan luoc tan luoc tan luoc vinh long 85414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638402
29788	VN	86	Mỹ Thuận	My Thuan	Xã Mỹ Thuận	My Thuan Commune	my_thuan	Xã	85408	xa my thuan my thuan my thuan vinh long 85408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63848
29800	VN	86	Tân Quới	Tan Quoi	Xã Tân Quới	Tan Quoi Commune	tan_quoi	Xã	85406	xa tan quoi tan quoi tan quoi vinh long 85406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63856
29812	VN	86	Đông Thành	Dong Thanh	Phường Đông Thành	Dong Thanh Ward	dong_thanh	Phường	85513	phuong dong thanh dong thanh dong thanh vinh long 85513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.63865
29821	VN	86	Trà Ôn	Tra On	Xã Trà Ôn	Tra On Commune	tra_on	Xã	85606	xa tra on tra on tra on vinh long 85606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638743
29830	VN	86	Hoà Bình	Hoa Binh	Xã Hoà Bình	Hoa Binh Commune	hoa_binh	Xã	85615	xa hoa binh hoa binh hoa binh vinh long 85615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638847
29836	VN	86	Trà Côn	Tra Con	Xã Trà Côn	Tra Con Commune	tra_con	Xã	85611	xa tra con tra con tra con vinh long 85611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.638982
29845	VN	86	Vĩnh Xuân	Vinh Xuan	Xã Vĩnh Xuân	Vinh Xuan Commune	vinh_xuan	Xã	85609	xa vinh xuan vinh xuan vinh xuan vinh long 85609	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639103
29857	VN	86	Lục Sĩ Thành	Luc Si Thanh	Xã Lục Sĩ Thành	Luc Si Thanh Commune	luc_si_thanh	Xã	85618	xa luc si thanh luc si thanh luc si thanh vinh long 85618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639178
30292	VN	91	Bình Đức	Binh Duc	Phường Bình Đức	Binh Duc Ward	binh_duc	Phường	90112	phuong binh duc binh duc binh duc an giang 90112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639259
30301	VN	91	Mỹ Thới	My Thoi	Phường Mỹ Thới	My Thoi Ward	my_thoi	Phường	90117	phuong my thoi my thoi my thoi an giang 90117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639359
30307	VN	91	Long Xuyên	Long Xuyen	Phường Long Xuyên	Long Xuyen Ward	long_xuyen	Phường	90119	phuong long xuyen long xuyen long xuyen an giang 90119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639518
30313	VN	91	Mỹ Hoà Hưng	My Hoa Hung	Xã Mỹ Hoà Hưng	My Hoa Hung Commune	my_hoa_hung	Xã	90111	xa my hoa hung my hoa hung my hoa hung an giang 90111	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639645
30316	VN	91	Châu Đốc	Chau Doc	Phường Châu Đốc	Chau Doc Ward	chau_doc	Phường	90513	phuong chau doc chau doc chau doc an giang 90513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639736
30325	VN	91	Vĩnh Tế	Vinh Te	Phường Vĩnh Tế	Vinh Te Ward	vinh_te	Phường	90509	phuong vinh te vinh te vinh te an giang 90509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639812
30337	VN	91	An Phú	An Phu	Xã An Phú	An Phu Commune	an_phu	Xã	90456	xa an phu an phu an phu an giang 90456	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.639966
30341	VN	91	Khánh Bình	Khanh Binh	Xã Khánh Bình	Khanh Binh Commune	khanh_binh	Xã	90461	xa khanh binh khanh binh khanh binh an giang 90461	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640086
30346	VN	91	Nhơn Hội	Nhon Hoi	Xã Nhơn Hội	Nhon Hoi Commune	nhon_hoi	Xã	90462	xa nhon hoi nhon hoi nhon hoi an giang 90462	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640193
30352	VN	91	Phú Hữu	Phu Huu	Xã Phú Hữu	Phu Huu Commune	phu_huu	Xã	90458	xa phu huu phu huu phu huu an giang 90458	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640284
30367	VN	91	Vĩnh Hậu	Vinh Hau	Xã Vĩnh Hậu	Vinh Hau Commune	vinh_hau	Xã	90469	xa vinh hau vinh hau vinh hau an giang 90469	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640366
30376	VN	91	Tân Châu	Tan Chau	Phường Tân Châu	Tan Chau Ward	tan_chau	Phường	90420	phuong tan chau tan chau tan chau an giang 90420	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640446
30377	VN	91	Long Phú	Long Phu	Phường Long Phú	Long Phu Ward	long_phu	Phường	90418	phuong long phu long phu long phu an giang 90418	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640606
30385	VN	91	Vĩnh Xương	Vinh Xuong	Xã Vĩnh Xương	Vinh Xuong Commune	vinh_xuong	Xã	90410	xa vinh xuong vinh xuong vinh xuong an giang 90410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.640915
30388	VN	91	Tân An	Tan An	Xã Tân An	Tan An Commune	tan_an	Xã	90413	xa tan an tan an tan an an giang 90413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.641157
30403	VN	91	Châu Phong	Chau Phong	Xã Châu Phong	Chau Phong Commune	chau_phong	Xã	90415	xa chau phong chau phong chau phong an giang 90415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.641424
30406	VN	91	Phú Tân	Phu Tan	Xã Phú Tân	Phu Tan Commune	phu_tan	Xã	90324	xa phu tan phu tan phu tan an giang 90324	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.641726
30409	VN	91	Chợ Vàm	Cho Vam	Xã Chợ Vàm	Cho Vam Commune	cho_vam	Xã	90310	xa cho vam cho vam cho vam an giang 90310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6419
30421	VN	91	Phú Lâm	Phu Lam	Xã Phú Lâm	Phu Lam Commune	phu_lam	Xã	90311	xa phu lam phu lam phu lam an giang 90311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.642065
30430	VN	91	Hoà Lạc	Hoa Lac	Xã Hoà Lạc	Hoa Lac Commune	hoa_lac	Xã	90315	xa hoa lac hoa lac hoa lac an giang 90315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.642227
30436	VN	91	Phú An	Phu An	Xã Phú An	Phu An Commune	phu_an	Xã	90308	xa phu an phu an phu an an giang 90308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.642341
30445	VN	91	Bình Thạnh Đông	Binh Thanh Dong	Xã Bình Thạnh Đông	Binh Thanh Dong Commune	binh_thanh_dong	Xã	90320	xa binh thanh dong binh thanh dong binh thanh dong an giang 90320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.642603
30463	VN	91	Châu Phú	Chau Phu	Xã Châu Phú	Chau Phu Commune	chau_phu	Xã	90619	xa chau phu chau phu chau phu an giang 90619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64279
30469	VN	91	Mỹ Đức	My Duc	Xã Mỹ Đức	My Duc Commune	my_duc	Xã	90610	xa my duc my duc my duc an giang 90610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.642887
30478	VN	91	Vĩnh Thạnh Trung	Vinh Thanh Trung	Xã Vĩnh Thạnh Trung	Vinh Thanh Trung Commune	vinh_thanh_trung	Xã	90607	xa vinh thanh trung vinh thanh trung vinh thanh trung an giang 90607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64299
30481	VN	91	Thạnh Mỹ Tây	Thanh My Tay	Xã Thạnh Mỹ Tây	Thanh My Tay Commune	thanh_my_tay	Xã	90613	xa thanh my tay thanh my tay thanh my tay an giang 90613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643092
30487	VN	91	Bình Mỹ	Binh My	Xã Bình Mỹ	Binh My Commune	binh_my	Xã	90617	xa binh my binh my binh my an giang 90617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643176
30502	VN	91	Thới Sơn	Thoi Son	Phường Thới Sơn	Thoi Son Ward	thoi_son	Phường	90712	phuong thoi son thoi son thoi son an giang 90712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643255
30505	VN	91	Chi Lăng	Chi Lang	Phường Chi Lăng	Chi Lang Ward	chi_lang	Phường	90715	phuong chi lang chi lang chi lang an giang 90715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643339
30520	VN	91	Tịnh Biên	Tinh Bien	Phường Tịnh Biên	Tinh Bien Ward	tinh_bien	Phường	90706	phuong tinh bien tinh bien tinh bien an giang 90706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64342
30526	VN	91	An Cư	An Cu	Xã An Cư	An Cu Commune	an_cu	Xã	90708	xa an cu an cu an cu an giang 90708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643503
30538	VN	91	Núi Cấm	Nui Cam	Xã Núi Cấm	Nui Cam Commune	nui_cam	Xã	90720	xa nui cam nui cam nui cam an giang 90720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643588
30544	VN	91	Tri Tôn	Tri Ton	Xã Tri Tôn	Tri Ton Commune	tri_ton	Xã	90806	xa tri ton tri ton tri ton an giang 90806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64367
30547	VN	91	Ba Chúc	Ba Chuc	Xã Ba Chúc	Ba Chuc Commune	ba_chuc	Xã	90809	xa ba chuc ba chuc ba chuc an giang 90809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643755
30568	VN	91	Vĩnh Gia	Vinh Gia	Xã Vĩnh Gia	Vinh Gia Commune	vinh_gia	Xã	90811	xa vinh gia vinh gia vinh gia an giang 90811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643852
30577	VN	91	Ô Lâm	O Lam	Xã Ô Lâm	O Lam Commune	o_lam	Xã	90817	xa o lam o lam o lam an giang 90817	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.643935
30580	VN	91	Cô Tô	Co To	Xã Cô Tô	Co To Commune	co_to	Xã	90818	xa co to co to co to an giang 90818	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644017
30589	VN	91	An Châu	An Chau	Xã An Châu	An Chau Commune	an_chau	Xã	90906	xa an chau an chau an chau an giang 90906	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644127
30595	VN	91	Cần Đăng	Can Dang	Xã Cần Đăng	Can Dang Commune	can_dang	Xã	90910	xa can dang can dang can dang an giang 90910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644208
30604	VN	91	Vĩnh An	Vinh An	Xã Vĩnh An	Vinh An Commune	vinh_an	Xã	90913	xa vinh an vinh an vinh an an giang 90913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644292
30607	VN	91	Bình Hoà	Binh Hoa	Xã Bình Hoà	Binh Hoa Commune	binh_hoa	Xã	90908	xa binh hoa binh hoa binh hoa an giang 90908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644374
30619	VN	91	Vĩnh Hanh	Vinh Hanh	Xã Vĩnh Hanh	Vinh Hanh Commune	vinh_hanh	Xã	90911	xa vinh hanh vinh hanh vinh hanh an giang 90911	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644489
30628	VN	91	Chợ Mới	Cho Moi	Xã Chợ Mới	Cho Moi Commune	cho_moi	Xã	90206	xa cho moi cho moi cho moi an giang 90206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6446
30631	VN	91	Long Điền	Long Dien	Xã Long Điền	Long Dien Commune	long_dien	Xã	90225	xa long dien long dien long dien an giang 90225	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644731
30643	VN	91	Cù Lao Giêng	Cu Lao Gieng	Xã Cù Lao Giêng	Cu Lao Gieng Commune	cu_lao_gieng	Xã	90224	xa cu lao gieng cu lao gieng cu lao gieng an giang 90224	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644809
30658	VN	91	Nhơn Mỹ	Nhon My	Xã Nhơn Mỹ	Nhon My Commune	nhon_my	Xã	90209	xa nhon my nhon my nhon my an giang 90209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.644926
30664	VN	91	Long Kiến	Long Kien	Xã Long Kiến	Long Kien Commune	long_kien	Xã	90217	xa long kien long kien long kien an giang 90217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645043
30673	VN	91	Hội An	Hoi An	Xã Hội An	Hoi An Commune	hoi_an	Xã	90221	xa hoi an hoi an hoi an an giang 90221	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645128
30682	VN	91	Thoại Sơn	Thoai Son	Xã Thoại Sơn	Thoai Son Commune	thoai_son	Xã	90973	xa thoai son thoai son thoai son an giang 90973	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645249
30685	VN	91	Phú Hoà	Phu Hoa	Xã Phú Hoà	Phu Hoa Commune	phu_hoa	Xã	90961	xa phu hoa phu hoa phu hoa an giang 90961	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645348
30688	VN	91	Óc Eo	Oc Eo	Xã Óc Eo	Oc Eo Commune	oc_eo	Xã	90969	xa oc eo oc eo oc eo an giang 90969	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645453
30691	VN	91	Tây Phú	Tay Phu	Xã Tây Phú	Tay Phu Commune	tay_phu	Xã	90966	xa tay phu tay phu tay phu an giang 90966	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645545
30697	VN	91	Vĩnh Trạch	Vinh Trach	Xã Vĩnh Trạch	Vinh Trach Commune	vinh_trach	Xã	90962	xa vinh trach vinh trach vinh trach an giang 90962	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645632
30709	VN	91	Định Mỹ	Dinh My	Xã Định Mỹ	Dinh My Commune	dinh_my	Xã	90963	xa dinh my dinh my dinh my an giang 90963	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645714
30742	VN	91	Rạch Giá	Rach Gia	Phường Rạch Giá	Rach Gia Ward	rach_gia	Phường	91118	phuong rach gia rach gia rach gia an giang 91118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645797
30760	VN	91	Vĩnh Thông	Vinh Thong	Phường Vĩnh Thông	Vinh Thong Ward	vinh_thong	Phường	91110	phuong vinh thong vinh thong vinh thong an giang 91110	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645874
30766	VN	91	Tô Châu	To Chau	Phường Tô Châu	To Chau Ward	to_chau	Phường	91510	phuong to chau to chau to chau an giang 91510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.645945
30769	VN	91	Hà Tiên	Ha Tien	Phường Hà Tiên	Ha Tien Ward	ha_tien	Phường	91513	phuong ha tien ha tien ha tien an giang 91513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646015
30781	VN	91	Tiên Hải	Tien Hai	Xã Tiên Hải	Tien Hai Commune	tien_hai	Xã	91511	xa tien hai tien hai tien hai an giang 91511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646095
30787	VN	91	Kiên Lương	Kien Luong	Xã Kiên Lương	Kien Luong Commune	kien_luong	Xã	91606	xa kien luong kien luong kien luong an giang 91606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646191
30790	VN	91	Hoà Điền	Hoa Dien	Xã Hoà Điền	Hoa Dien Commune	hoa_dien	Xã	91608	xa hoa dien hoa dien hoa dien an giang 91608	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646292
30793	VN	91	Vĩnh Điều	Vinh Dieu	Xã Vĩnh Điều	Vinh Dieu Commune	vinh_dieu	Xã	91408	xa vinh dieu vinh dieu vinh dieu an giang 91408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646376
30796	VN	91	Giang Thành	Giang Thanh	Xã Giang Thành	Giang Thanh Commune	giang_thanh	Xã	91411	xa giang thanh giang thanh giang thanh an giang 91411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646448
30811	VN	91	Sơn Hải	Son Hai	Xã Sơn Hải	Son Hai Commune	son_hai	Xã	91612	xa son hai son hai son hai an giang 91612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646517
30814	VN	91	Hòn Nghệ	Hon Nghe	Xã Hòn Nghệ	Hon Nghe Commune	hon_nghe	Xã	91613	xa hon nghe hon nghe hon nghe an giang 91613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646585
30817	VN	91	Hòn Đất	Hon Dat	Xã Hòn Đất	Hon Dat Commune	hon_dat	Xã	91306	xa hon dat hon dat hon dat an giang 91306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64666
30823	VN	91	Bình Sơn	Binh Son	Xã Bình Sơn	Binh Son Commune	binh_son	Xã	91309	xa binh son binh son binh son an giang 91309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646749
30826	VN	91	Bình Giang	Binh Giang	Xã Bình Giang	Binh Giang Commune	binh_giang	Xã	91310	xa binh giang binh giang binh giang an giang 91310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646825
30835	VN	91	Sơn Kiên	Son Kien	Xã Sơn Kiên	Son Kien Commune	son_kien	Xã	91313	xa son kien son kien son kien an giang 91313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.646931
30838	VN	91	Mỹ Thuận	My Thuan	Xã Mỹ Thuận	My Thuan Commune	my_thuan	Xã	91319	xa my thuan my thuan my thuan an giang 91319	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647047
30850	VN	91	Tân Hiệp	Tan Hiep	Xã Tân Hiệp	Tan Hiep Commune	tan_hiep	Xã	91206	xa tan hiep tan hiep tan hiep an giang 91206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647157
30856	VN	91	Tân Hội	Tan Hoi	Xã Tân Hội	Tan Hoi Commune	tan_hoi	Xã	91210	xa tan hoi tan hoi tan hoi an giang 91210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647265
30874	VN	91	Thạnh Đông	Thanh Dong	Xã Thạnh Đông	Thanh Dong Commune	thanh_dong	Xã	91217	xa thanh dong thanh dong thanh dong an giang 91217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64735
30880	VN	91	Châu Thành	Chau Thanh	Xã Châu Thành	Chau Thanh Commune	chau_thanh	Xã	91717	xa chau thanh chau thanh chau thanh an giang 91717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647426
30886	VN	91	Thạnh Lộc	Thanh Loc	Xã Thạnh Lộc	Thanh Loc Commune	thanh_loc	Xã	91711	xa thanh loc thanh loc thanh loc an giang 91711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647516
30898	VN	91	Bình An	Binh An	Xã Bình An	Binh An Commune	binh_an	Xã	91714	xa binh an binh an binh an an giang 91714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647589
30904	VN	91	Giồng Riềng	Giong Rieng	Xã Giồng Riềng	Giong Rieng Commune	giong_rieng	Xã	92306	xa giong rieng giong rieng giong rieng an giang 92306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647661
30910	VN	91	Thạnh Hưng	Thanh Hung	Xã Thạnh Hưng	Thanh Hung Commune	thanh_hung	Xã	92308	xa thanh hung thanh hung thanh hung an giang 92308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647744
30928	VN	91	Ngọc Chúc	Ngoc Chuc	Xã Ngọc Chúc	Ngoc Chuc Commune	ngoc_chuc	Xã	92317	xa ngoc chuc ngoc chuc ngoc chuc an giang 92317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647817
30934	VN	91	Hoà Hưng	Hoa Hung	Xã Hoà Hưng	Hoa Hung Commune	hoa_hung	Xã	92320	xa hoa hung hoa hung hoa hung an giang 92320	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6479
30943	VN	91	Long Thạnh	Long Thanh	Xã Long Thạnh	Long Thanh Commune	long_thanh	Xã	92313	xa long thanh long thanh long thanh an giang 92313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.647999
30949	VN	91	Hoà Thuận	Hoa Thuan	Xã Hoà Thuận	Hoa Thuan Commune	hoa_thuan	Xã	92316	xa hoa thuan hoa thuan hoa thuan an giang 92316	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648107
30952	VN	91	Gò Quao	Go Quao	Xã Gò Quao	Go Quao Commune	go_quao	Xã	92206	xa go quao go quao go quao an giang 92206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648191
30958	VN	91	Định Hoà	Dinh Hoa	Xã Định Hoà	Dinh Hoa Commune	dinh_hoa	Xã	92210	xa dinh hoa dinh hoa dinh hoa an giang 92210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6483
30970	VN	91	Vĩnh Hoà Hưng	Vinh Hoa Hung	Xã Vĩnh Hoà Hưng	Vinh Hoa Hung Commune	vinh_hoa_hung	Xã	92217	xa vinh hoa hung vinh hoa hung vinh hoa hung an giang 92217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648404
30982	VN	91	Vĩnh Tuy	Vinh Tuy	Xã Vĩnh Tuy	Vinh Tuy Commune	vinh_tuy	Xã	92216	xa vinh tuy vinh tuy vinh tuy an giang 92216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648505
30985	VN	91	An Biên	An Bien	Xã An Biên	An Bien Commune	an_bien	Xã	91815	xa an bien an bien an bien an giang 91815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.64861
30988	VN	91	Tây Yên	Tay Yen	Xã Tây Yên	Tay Yen Commune	tay_yen	Xã	91809	xa tay yen tay yen tay yen an giang 91809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648711
31006	VN	91	Đông Thái	Dong Thai	Xã Đông Thái	Dong Thai Commune	dong_thai	Xã	91813	xa dong thai dong thai dong thai an giang 91813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648812
31012	VN	91	Vĩnh Hoà	Vinh Hoa	Xã Vĩnh Hoà	Vinh Hoa Commune	vinh_hoa	Xã	92008	xa vinh hoa vinh hoa vinh hoa an giang 92008	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.6489
31018	VN	91	An Minh	An Minh	Xã An Minh	An Minh Commune	an_minh	Xã	91917	xa an minh an minh an minh an giang 91917	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.648982
31024	VN	91	Đông Hoà	Dong Hoa	Xã Đông Hoà	Dong Hoa Commune	dong_hoa	Xã	91908	xa dong hoa dong hoa dong hoa an giang 91908	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649082
31027	VN	91	U Minh Thượng	U Minh Thuong	Xã U Minh Thượng	U Minh Thuong Commune	u_minh_thuong	Xã	92012	xa u minh thuong u minh thuong u minh thuong an giang 92012	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649185
31031	VN	91	Tân Thạnh	Tan Thanh	Xã Tân Thạnh	Tan Thanh Commune	tan_thanh	Xã	91910	xa tan thanh tan thanh tan thanh an giang 91910	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649261
31036	VN	91	Đông Hưng	Dong Hung	Xã Đông Hưng	Dong Hung Commune	dong_hung	Xã	91918	xa dong hung dong hung dong hung an giang 91918	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649335
31042	VN	91	Vân Khánh	Van Khanh	Xã Vân Khánh	Van Khanh Commune	van_khanh	Xã	91913	xa van khanh van khanh van khanh an giang 91913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649421
31051	VN	91	Vĩnh Phong	Vinh Phong	Xã Vĩnh Phong	Vinh Phong Commune	vinh_phong	Xã	92113	xa vinh phong vinh phong vinh phong an giang 92113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649502
31064	VN	91	Vĩnh Bình	Vinh Binh	Xã Vĩnh Bình	Vinh Binh Commune	vinh_binh	Xã	92114	xa vinh binh vinh binh vinh binh an giang 92114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649582
31069	VN	91	Vĩnh Thuận	Vinh Thuan	Xã Vĩnh Thuận	Vinh Thuan Commune	vinh_thuan	Xã	92112	xa vinh thuan vinh thuan vinh thuan an giang 92112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649676
31078	VN	91	Phú Quốc	Phu Quoc	Đặc khu Phú Quốc	Phu Quoc Special administrative region	phu_quoc	Đặc khu	92516	dac khu phu quoc phu quoc phu quoc an giang 92516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649779
31105	VN	91	Thổ Châu	Tho Chau	Đặc khu Thổ Châu	Tho Chau Special administrative region	tho_chau	Đặc khu	92515	dac khu tho chau tho chau tho chau an giang 92515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649879
31108	VN	91	Kiên Hải	Kien Hai	Đặc khu Kiên Hải	Kien Hai Special administrative region	kien_hai	Đặc khu	92410	dac khu kien hai kien hai kien hai an giang 92410	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.649961
31120	VN	92	Cái Khế	Cai Khe	Phường Cái Khế	Cai Khe Ward	cai_khe	Phường	94107	phuong cai khe cai khe cai khe can tho 94107	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65004
31135	VN	92	Ninh Kiều	Ninh Kieu	Phường Ninh Kiều	Ninh Kieu Ward	ninh_kieu	Phường	94119	phuong ninh kieu ninh kieu ninh kieu can tho 94119	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650113
31147	VN	92	Tân An	Tan An	Phường Tân An	Tan An Ward	tan_an	Phường	94120	phuong tan an tan an tan an can tho 94120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650193
31150	VN	92	An Bình	An Binh	Phường An Bình	An Binh Ward	an_binh	Phường	94118	phuong an binh an binh an binh can tho 94118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650271
31153	VN	92	Ô Môn	O Mon	Phường Ô Môn	O Mon Ward	o_mon	Phường	94313	phuong o mon o mon o mon can tho 94313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65035
31157	VN	92	Thới Long	Thoi Long	Phường Thới Long	Thoi Long Ward	thoi_long	Phường	94310	phuong thoi long thoi long thoi long can tho 94310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650422
31162	VN	92	Phước Thới	Phuoc Thoi	Phường Phước Thới	Phuoc Thoi Ward	phuoc_thoi	Phường	94308	phuong phuoc thoi phuoc thoi phuoc thoi can tho 94308	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650493
31168	VN	92	Bình Thuỷ	Binh Thuy	Phường Bình Thuỷ	Binh Thuy Ward	binh_thuy	Phường	94206	phuong binh thuy binh thuy binh thuy can tho 94206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650572
31174	VN	92	Thới An Đông	Thoi An Dong	Phường Thới An Đông	Thoi An Dong Ward	thoi_an_dong	Phường	94210	phuong thoi an dong thoi an dong thoi an dong can tho 94210	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650652
31183	VN	92	Long Tuyền	Long Tuyen	Phường Long Tuyền	Long Tuyen Ward	long_tuyen	Phường	94211	phuong long tuyen long tuyen long tuyen can tho 94211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65073
31186	VN	92	Cái Răng	Cai Rang	Phường Cái Răng	Cai Rang Ward	cai_rang	Phường	94913	phuong cai rang cai rang cai rang can tho 94913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650808
31201	VN	92	Hưng Phú	Hung Phu	Phường Hưng Phú	Hung Phu Ward	hung_phu	Phường	94912	phuong hung phu hung phu hung phu can tho 94912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.650891
31207	VN	92	Thốt Nốt	Thot Not	Phường Thốt Nốt	Thot Not Ward	thot_not	Phường	94406	phuong thot not thot not thot not can tho 94406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65097
31213	VN	92	Tân Lộc	Tan Loc	Phường Tân Lộc	Tan Loc Ward	tan_loc	Phường	94412	phuong tan loc tan loc tan loc can tho 94412	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651054
31217	VN	92	Trung Nhứt	Trung Nhut	Phường Trung Nhứt	Trung Nhut Ward	trung_nhut	Phường	94409	phuong trung nhut trung nhut trung nhut can tho 94409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651128
31228	VN	92	Thuận Hưng	Thuan Hung	Phường Thuận Hưng	Thuan Hung Ward	thuan_hung	Phường	94413	phuong thuan hung thuan hung thuan hung can tho 94413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651199
31231	VN	92	Thạnh An	Thanh An	Xã Thạnh An	Thanh An Commune	thanh_an	Xã	94512	xa thanh an thanh an thanh an can tho 94512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651269
31232	VN	92	Vĩnh Thạnh	Vinh Thanh	Xã Vĩnh Thạnh	Vinh Thanh Commune	vinh_thanh	Xã	94506	xa vinh thanh vinh thanh vinh thanh can tho 94506	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65134
31237	VN	92	Vĩnh Trinh	Vinh Trinh	Xã Vĩnh Trinh	Vinh Trinh Commune	vinh_trinh	Xã	94516	xa vinh trinh vinh trinh vinh trinh can tho 94516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651413
31246	VN	92	Thạnh Quới	Thanh Quoi	Xã Thạnh Quới	Thanh Quoi Commune	thanh_quoi	Xã	94508	xa thanh quoi thanh quoi thanh quoi can tho 94508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651482
31249	VN	92	Thạnh Phú	Thanh Phu	Xã Thạnh Phú	Thanh Phu Commune	thanh_phu	Xã	94611	xa thanh phu thanh phu thanh phu can tho 94611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651568
31255	VN	92	Trung Hưng	Trung Hung	Xã Trung Hưng	Trung Hung Commune	trung_hung	Xã	94610	xa trung hung trung hung trung hung can tho 94610	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651659
31258	VN	92	Thới Lai	Thoi Lai	Xã Thới Lai	Thoi Lai Commune	thoi_lai	Xã	94706	xa thoi lai thoi lai thoi lai can tho 94706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651742
31261	VN	92	Cờ Đỏ	Co Do	Xã Cờ Đỏ	Co Do Commune	co_do	Xã	94606	xa co do co do co do can tho 94606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651848
31264	VN	92	Thới Hưng	Thoi Hung	Xã Thới Hưng	Thoi Hung Commune	thoi_hung	Xã	94607	xa thoi hung thoi hung thoi hung can tho 94607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.651925
31273	VN	92	Đông Hiệp	Dong Hiep	Xã Đông Hiệp	Dong Hiep Commune	dong_hiep	Xã	94615	xa dong hiep dong hiep dong hiep can tho 94615	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652013
31282	VN	92	Đông Thuận	Dong Thuan	Xã Đông Thuận	Dong Thuan Commune	dong_thuan	Xã	94712	xa dong thuan dong thuan dong thuan can tho 94712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652105
31288	VN	92	Trường Thành	Truong Thanh	Xã Trường Thành	Truong Thanh Commune	truong_thanh	Xã	94718	xa truong thanh truong thanh truong thanh can tho 94718	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65218
31294	VN	92	Trường Xuân	Truong Xuan	Xã Trường Xuân	Truong Xuan Commune	truong_xuan	Xã	94716	xa truong xuan truong xuan truong xuan can tho 94716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652261
31299	VN	92	Phong Điền	Phong Dien	Xã Phong Điền	Phong Dien Commune	phong_dien	Xã	94806	xa phong dien phong dien phong dien can tho 94806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652343
31309	VN	92	Trường Long	Truong Long	Xã Trường Long	Truong Long Commune	truong_long	Xã	94810	xa truong long truong long truong long can tho 94810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652423
31315	VN	92	Nhơn Ái	Nhon Ai	Xã Nhơn Ái	Nhon Ai Commune	nhon_ai	Xã	94811	xa nhon ai nhon ai nhon ai can tho 94811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652501
31321	VN	92	Vị Thanh	Vi Thanh	Phường Vị Thanh	Vi Thanh Ward	vi_thanh	Phường	95115	phuong vi thanh vi thanh vi thanh can tho 95115	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652594
31333	VN	92	Vị Tân	Vi Tan	Phường Vị Tân	Vi Tan Ward	vi_tan	Phường	95109	phuong vi tan vi tan vi tan can tho 95109	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652676
31338	VN	92	Hoả Lựu	Hoa Luu	Xã Hoả Lựu	Hoa Luu Commune	hoa_luu	Xã	95112	xa hoa luu hoa luu hoa luu can tho 95112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652749
31340	VN	92	Ngã Bảy	Nga Bay	Phường Ngã Bảy	Nga Bay Ward	nga_bay	Phường	95606	phuong nga bay nga bay nga bay can tho 95606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652822
31342	VN	92	Tân Hoà	Tan Hoa	Xã Tân Hoà	Tan Hoa Commune	tan_hoa	Xã	95811	xa tan hoa tan hoa tan hoa can tho 95811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.652901
31348	VN	92	Trường Long Tây	Truong Long Tay	Xã Trường Long Tây	Truong Long Tay Commune	truong_long_tay	Xã	95810	xa truong long tay truong long tay truong long tay can tho 95810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65298
31360	VN	92	Thạnh Xuân	Thanh Xuan	Xã Thạnh Xuân	Thanh Xuan Commune	thanh_xuan	Xã	95813	xa thanh xuan thanh xuan thanh xuan can tho 95813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653059
31366	VN	92	Châu Thành	Chau Thanh	Xã Châu Thành	Chau Thanh Commune	chau_thanh	Xã	95715	xa chau thanh chau thanh chau thanh can tho 95715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653139
31369	VN	92	Đông Phước	Dong Phuoc	Xã Đông Phước	Dong Phuoc Commune	dong_phuoc	Xã	95716	xa dong phuoc dong phuoc dong phuoc can tho 95716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653217
31378	VN	92	Phú Hữu	Phu Huu	Xã Phú Hữu	Phu Huu Commune	phu_huu	Xã	95707	xa phu huu phu huu phu huu can tho 95707	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653288
31393	VN	92	Hoà An	Hoa An	Xã Hoà An	Hoa An Commune	hoa_an	Xã	95518	xa hoa an hoa an hoa an can tho 95518	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653357
31396	VN	92	Hiệp Hưng	Hiep Hung	Xã Hiệp Hưng	Hiep Hung Commune	hiep_hung	Xã	95509	xa hiep hung hiep hung hiep hung can tho 95509	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653433
31399	VN	92	Tân Bình	Tan Binh	Xã Tân Bình	Tan Binh Commune	tan_binh	Xã	95516	xa tan binh tan binh tan binh can tho 95516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653511
31408	VN	92	Thạnh Hoà	Thanh Hoa	Xã Thạnh Hoà	Thanh Hoa Commune	thanh_hoa	Xã	95514	xa thanh hoa thanh hoa thanh hoa can tho 95514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653583
31411	VN	92	Đại Thành	Dai Thanh	Phường Đại Thành	Dai Thanh Ward	dai_thanh	Phường	95607	phuong dai thanh dai thanh dai thanh can tho 95607	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653651
31420	VN	92	Phụng Hiệp	Phung Hiep	Xã Phụng Hiệp	Phung Hiep Commune	phung_hiep	Xã	95507	xa phung hiep phung hiep phung hiep can tho 95507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653726
31426	VN	92	Phương Bình	Phuong Binh	Xã Phương Bình	Phuong Binh Commune	phuong_binh	Xã	95519	xa phuong binh phuong binh phuong binh can tho 95519	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653809
31432	VN	92	Tân Phước Hưng	Tan Phuoc Hung	Xã Tân Phước Hưng	Tan Phuoc Hung Commune	tan_phuoc_hung	Xã	95511	xa tan phuoc hung tan phuoc hung tan phuoc hung can tho 95511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653891
31441	VN	92	Vị Thuỷ	Vi Thuy	Xã Vị Thuỷ	Vi Thuy Commune	vi_thuy	Xã	95216	xa vi thuy vi thuy vi thuy can tho 95216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.653973
31453	VN	92	Vĩnh Thuận Đông	Vinh Thuan Dong	Xã Vĩnh Thuận Đông	Vinh Thuan Dong Commune	vinh_thuan_dong	Xã	95313	xa vinh thuan dong vinh thuan dong vinh thuan dong can tho 95313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654055
31459	VN	92	Vĩnh Tường	Vinh Tuong	Xã Vĩnh Tường	Vinh Tuong Commune	vinh_tuong	Xã	95209	xa vinh tuong vinh tuong vinh tuong can tho 95209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654132
31465	VN	92	Vị Thanh 1	Vi Thanh 1	Xã Vị Thanh 1	Commune Vi Thanh 1	vi_thanh_1	Xã	95212	xa vi thanh 1 vi thanh 1 vi thanh 1 can tho 95212	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654211
31471	VN	92	Long Mỹ	Long My	Phường Long Mỹ	Long My Ward	long_my	Phường	95415	phuong long my long my long my can tho 95415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654292
31473	VN	92	Long Bình	Long Binh	Phường Long Bình	Long Binh Ward	long_binh	Phường	95411	phuong long binh long binh long binh can tho 95411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654371
31480	VN	92	Long Phú 1	Long Phu 1	Phường Long Phú 1	Ward Long Phu 1	long_phu_1	Phường	95409	phuong long phu 1 long phu 1 long phu 1 can tho 95409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654443
31489	VN	92	Vĩnh Viễn	Vinh Vien	Xã Vĩnh Viễn	Vinh Vien Commune	vinh_vien	Xã	95306	xa vinh vien vinh vien vinh vien can tho 95306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654518
31492	VN	92	Lương Tâm	Luong Tam	Xã Lương Tâm	Luong Tam Commune	luong_tam	Xã	95309	xa luong tam luong tam luong tam can tho 95309	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654586
31495	VN	92	Xà Phiên	Xa Phien	Xã Xà Phiên	Xa Phien Commune	xa_phien	Xã	95310	xa xa phien xa phien xa phien can tho 95310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654653
31507	VN	92	Sóc Trăng	Soc Trang	Phường Sóc Trăng	Soc Trang Ward	soc_trang	Phường	96117	phuong soc trang soc trang soc trang can tho 96117	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654721
31510	VN	92	Phú Lợi	Phu Loi	Phường Phú Lợi	Phu Loi Ward	phu_loi	Phường	96116	phuong phu loi phu loi phu loi can tho 96116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654788
31528	VN	92	Kế Sách	Ke Sach	Xã Kế Sách	Ke Sach Commune	ke_sach	Xã	96306	xa ke sach ke sach ke sach can tho 96306	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654854
31531	VN	92	An Lạc Thôn	An Lac Thon	Xã An Lạc Thôn	An Lac Thon Commune	an_lac_thon	Xã	96313	xa an lac thon an lac thon an lac thon can tho 96313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654922
31537	VN	92	Phong Nẫm	Phong Nam	Xã Phong Nẫm	Phong Nam Commune	phong_nam	Xã	96312	xa phong nam phong nam phong nam can tho 96312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.654988
31540	VN	92	Thới An Hội	Thoi An Hoi	Xã Thới An Hội	Thoi An Hoi Commune	thoi_an_hoi	Xã	96307	xa thoi an hoi thoi an hoi thoi an hoi can tho 96307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655053
31552	VN	92	Nhơn Mỹ	Nhon My	Xã Nhơn Mỹ	Nhon My Commune	nhon_my	Xã	96310	xa nhon my nhon my nhon my can tho 96310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655121
31561	VN	92	Đại Hải	Dai Hai	Xã Đại Hải	Dai Hai Commune	dai_hai	Xã	96317	xa dai hai dai hai dai hai can tho 96317	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655187
31567	VN	92	Mỹ Tú	My Tu	Xã Mỹ Tú	My Tu Commune	my_tu	Xã	96460	xa my tu my tu my tu can tho 96460	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655252
31569	VN	92	Phú Tâm	Phu Tam	Xã Phú Tâm	Phu Tam Commune	phu_tam	Xã	96407	xa phu tam phu tam phu tam can tho 96407	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655358
31570	VN	92	Hồ Đắc Kiện	Ho Dac Kien	Xã Hồ Đắc Kiện	Ho Dac Kien Commune	ho_dac_kien	Xã	96408	xa ho dac kien ho dac kien ho dac kien can tho 96408	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655437
31579	VN	92	Long Hưng	Long Hung	Xã Long Hưng	Long Hung Commune	long_hung	Xã	96457	xa long hung long hung long hung can tho 96457	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655518
31582	VN	92	Thuận Hoà	Thuan Hoa	Xã Thuận Hoà	Thuan Hoa Commune	thuan_hoa	Xã	96409	xa thuan hoa thuan hoa thuan hoa can tho 96409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655589
31591	VN	92	Mỹ Hương	My Huong	Xã Mỹ Hương	My Huong Commune	my_huong	Xã	96459	xa my huong my huong my huong can tho 96459	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655664
31594	VN	92	An Ninh	An Ninh	Xã An Ninh	An Ninh Commune	an_ninh	Xã	96411	xa an ninh an ninh an ninh can tho 96411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655743
31603	VN	92	Mỹ Phước	My Phuoc	Xã Mỹ Phước	My Phuoc Commune	my_phuoc	Xã	96461	xa my phuoc my phuoc my phuoc can tho 96461	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655824
31615	VN	92	An Thạnh	An Thanh	Xã An Thạnh	An Thanh Commune	an_thanh	Xã	96914	xa an thanh an thanh an thanh can tho 96914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655901
31633	VN	92	Cù Lao Dung	Cu Lao Dung	Xã Cù Lao Dung	Cu Lao Dung Commune	cu_lao_dung	Xã	96915	xa cu lao dung cu lao dung cu lao dung can tho 96915	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.655969
31639	VN	92	Long Phú	Long Phu	Xã Long Phú	Long Phu Commune	long_phu	Xã	96216	xa long phu long phu long phu can tho 96216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656038
31645	VN	92	Đại Ngãi	Dai Ngai	Xã Đại Ngãi	Dai Ngai Commune	dai_ngai	Xã	96209	xa dai ngai dai ngai dai ngai can tho 96209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656159
31654	VN	92	Trường Khánh	Truong Khanh	Xã Trường Khánh	Truong Khanh Commune	truong_khanh	Xã	96211	xa truong khanh truong khanh truong khanh can tho 96211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656291
31666	VN	92	Tân Thạnh	Tan Thanh	Xã Tân Thạnh	Tan Thanh Commune	tan_thanh	Xã	96214	xa tan thanh tan thanh tan thanh can tho 96214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656399
31673	VN	92	Trần Đề	Tran De	Xã Trần Đề	Tran De Commune	tran_de	Xã	96706	xa tran de tran de tran de can tho 96706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656488
31675	VN	92	Liêu Tú	Lieu Tu	Xã Liêu Tú	Lieu Tu Commune	lieu_tu	Xã	96711	xa lieu tu lieu tu lieu tu can tho 96711	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656591
31679	VN	92	Lịch Hội Thượng	Lich Hoi Thuong	Xã Lịch Hội Thượng	Lich Hoi Thuong Commune	lich_hoi_thuong	Xã	96709	xa lich hoi thuong lich hoi thuong lich hoi thuong can tho 96709	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656667
31684	VN	92	Mỹ Xuyên	My Xuyen	Phường Mỹ Xuyên	My Xuyen Ward	my_xuyen	Phường	96118	phuong my xuyen my xuyen my xuyen can tho 96118	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656743
31687	VN	92	Tài Văn	Tai Van	Xã Tài Văn	Tai Van Commune	tai_van	Xã	96714	xa tai van tai van tai van can tho 96714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.656817
31699	VN	92	Thạnh Thới An	Thanh Thoi An	Xã Thạnh Thới An	Thanh Thoi An Commune	thanh_thoi_an	Xã	96715	xa thanh thoi an thanh thoi an thanh thoi an can tho 96715	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65696
31708	VN	92	Nhu Gia	Nhu Gia	Xã Nhu Gia	Nhu Gia Commune	nhu_gia	Xã	96619	xa nhu gia nhu gia nhu gia can tho 96619	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.657099
31717	VN	92	Hoà Tú	Hoa Tu	Xã Hoà Tú	Hoa Tu Commune	hoa_tu	Xã	96617	xa hoa tu hoa tu hoa tu can tho 96617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.657185
31723	VN	92	Ngọc Tố	Ngoc To	Xã Ngọc Tố	Ngoc To Commune	ngoc_to	Xã	96612	xa ngoc to ngoc to ngoc to can tho 96612	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.657272
31726	VN	92	Gia Hoà	Gia Hoa	Xã Gia Hoà	Gia Hoa Commune	gia_hoa	Xã	96618	xa gia hoa gia hoa gia hoa can tho 96618	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.657404
31732	VN	92	Ngã Năm	Nga Nam	Phường Ngã Năm	Nga Nam Ward	nga_nam	Phường	96514	phuong nga nam nga nam nga nam can tho 96514	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.657557
31741	VN	92	Tân Long	Tan Long	Xã Tân Long	Tan Long Commune	tan_long	Xã	96513	xa tan long tan long tan long can tho 96513	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.657731
31753	VN	92	Mỹ Quới	My Quoi	Phường Mỹ Quới	My Quoi Ward	my_quoi	Phường	96510	phuong my quoi my quoi my quoi can tho 96510	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65785
31756	VN	92	Phú Lộc	Phu Loc	Xã Phú Lộc	Phu Loc Commune	phu_loc	Xã	96556	xa phu loc phu loc phu loc can tho 96556	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65796
31759	VN	92	Lâm Tân	Lam Tan	Xã Lâm Tân	Lam Tan Commune	lam_tan	Xã	96560	xa lam tan lam tan lam tan can tho 96560	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658105
31777	VN	92	Vĩnh Lợi	Vinh Loi	Xã Vĩnh Lợi	Vinh Loi Commune	vinh_loi	Xã	96564	xa vinh loi vinh loi vinh loi can tho 96564	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658213
31783	VN	92	Vĩnh Châu	Vinh Chau	Phường Vĩnh Châu	Vinh Chau Ward	vinh_chau	Phường	96816	phuong vinh chau vinh chau vinh chau can tho 96816	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658305
31789	VN	92	Khánh Hoà	Khanh Hoa	Phường Khánh Hoà	Khanh Hoa Ward	khanh_hoa	Phường	96811	phuong khanh hoa khanh hoa khanh hoa can tho 96811	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658392
31795	VN	92	Vĩnh Hải	Vinh Hai	Xã Vĩnh Hải	Vinh Hai Commune	vinh_hai	Xã	96809	xa vinh hai vinh hai vinh hai can tho 96809	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658598
31804	VN	92	Vĩnh Phước	Vinh Phuoc	Phường Vĩnh Phước	Vinh Phuoc Ward	vinh_phuoc	Phường	96813	phuong vinh phuoc vinh phuoc vinh phuoc can tho 96813	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.65871
31810	VN	92	Lai Hoà	Lai Hoa	Xã Lai Hoà	Lai Hoa Commune	lai_hoa	Xã	96815	xa lai hoa lai hoa lai hoa can tho 96815	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658793
31825	VN	96	Bạc Liêu	Bac Lieu	Phường Bạc Liêu	Bac Lieu Ward	bac_lieu	Phường	97116	phuong bac lieu bac lieu bac lieu ca mau 97116	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658874
31834	VN	96	Vĩnh Trạch	Vinh Trach	Phường Vĩnh Trạch	Vinh Trach Ward	vinh_trach	Phường	97112	phuong vinh trach vinh trach vinh trach ca mau 97112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.658978
31840	VN	96	Hiệp Thành	Hiep Thanh	Phường Hiệp Thành	Hiep Thanh Ward	hiep_thanh	Phường	97114	phuong hiep thanh hiep thanh hiep thanh ca mau 97114	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659075
31843	VN	96	Hồng Dân	Hong Dan	Xã Hồng Dân	Hong Dan Commune	hong_dan	Xã	97315	xa hong dan hong dan hong dan ca mau 97315	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659163
31849	VN	96	Ninh Quới	Ninh Quoi	Xã Ninh Quới	Ninh Quoi Commune	ninh_quoi	Xã	97313	xa ninh quoi ninh quoi ninh quoi ca mau 97313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659246
31858	VN	96	Vĩnh Lộc	Vinh Loc	Xã Vĩnh Lộc	Vinh Loc Commune	vinh_loc	Xã	97307	xa vinh loc vinh loc vinh loc ca mau 97307	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659325
31864	VN	96	Ninh Thạnh Lợi	Ninh Thanh Loi	Xã Ninh Thạnh Lợi	Ninh Thanh Loi Commune	ninh_thanh_loi	Xã	97310	xa ninh thanh loi ninh thanh loi ninh thanh loi ca mau 97310	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659397
31867	VN	96	Phước Long	Phuoc Long	Xã Phước Long	Phuoc Long Commune	phuoc_long	Xã	97406	xa phuoc long phuoc long phuoc long ca mau 97406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659465
31876	VN	96	Vĩnh Phước	Vinh Phuoc	Xã Vĩnh Phước	Vinh Phuoc Commune	vinh_phuoc	Xã	97414	xa vinh phuoc vinh phuoc vinh phuoc ca mau 97414	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659549
31882	VN	96	Vĩnh Thanh	Vinh Thanh	Xã Vĩnh Thanh	Vinh Thanh Commune	vinh_thanh	Xã	97411	xa vinh thanh vinh thanh vinh thanh ca mau 97411	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659639
31885	VN	96	Phong Hiệp	Phong Hiep	Xã Phong Hiệp	Phong Hiep Commune	phong_hiep	Xã	97415	xa phong hiep phong hiep phong hiep ca mau 97415	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659715
31891	VN	96	Hoà Bình	Hoa Binh	Xã Hoà Bình	Hoa Binh Commune	hoa_binh	Xã	97706	xa hoa binh hoa binh hoa binh ca mau 97706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659789
31894	VN	96	Châu Thới	Chau Thoi	Xã Châu Thới	Chau Thoi Commune	chau_thoi	Xã	97206	xa chau thoi chau thoi chau thoi ca mau 97206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659871
31900	VN	96	Vĩnh Lợi	Vinh Loi	Xã Vĩnh Lợi	Vinh Loi Commune	vinh_loi	Xã	97214	xa vinh loi vinh loi vinh loi ca mau 97214	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.659948
31906	VN	96	Hưng Hội	Hung Hoi	Xã Hưng Hội	Hung Hoi Commune	hung_hoi	Xã	97209	xa hung hoi hung hoi hung hoi ca mau 97209	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660026
31918	VN	96	Vĩnh Mỹ	Vinh My	Xã Vĩnh Mỹ	Vinh My Commune	vinh_my	Xã	97714	xa vinh my vinh my vinh my ca mau 97714	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660105
31927	VN	96	Vĩnh Hậu	Vinh Hau	Xã Vĩnh Hậu	Vinh Hau Commune	vinh_hau	Xã	97712	xa vinh hau vinh hau vinh hau ca mau 97712	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660182
31942	VN	96	Giá Rai	Gia Rai	Phường Giá Rai	Gia Rai Ward	gia_rai	Phường	97516	phuong gia rai gia rai gia rai ca mau 97516	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660266
31951	VN	96	Láng Tròn	Lang Tron	Phường Láng Tròn	Lang Tron Ward	lang_tron	Phường	97508	phuong lang tron lang tron lang tron ca mau 97508	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660351
31957	VN	96	Phong Thạnh	Phong Thanh	Xã Phong Thạnh	Phong Thanh Commune	phong_thanh	Xã	97517	xa phong thanh phong thanh phong thanh ca mau 97517	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660429
31972	VN	96	Gành Hào	Ganh Hao	Xã Gành Hào	Ganh Hao Commune	ganh_hao	Xã	97606	xa ganh hao ganh hao ganh hao ca mau 97606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660501
31975	VN	96	Đông Hải	Dong Hai	Xã Đông Hải	Dong Hai Commune	dong_hai	Xã	97617	xa dong hai dong hai dong hai ca mau 97617	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.66059
31985	VN	96	Long Điền	Long Dien	Xã Long Điền	Long Dien Commune	long_dien	Xã	97611	xa long dien long dien long dien ca mau 97611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660677
31988	VN	96	An Trạch	An Trach	Xã An Trạch	An Trach Commune	an_trach	Xã	97613	xa an trach an trach an trach ca mau 97613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660775
31993	VN	96	Định Thành	Dinh Thanh	Xã Định Thành	Dinh Thanh Commune	dinh_thanh	Xã	97614	xa dinh thanh dinh thanh dinh thanh ca mau 97614	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660857
32002	VN	96	An Xuyên	An Xuyen	Phường An Xuyên	An Xuyen Ward	an_xuyen	Phường	98113	phuong an xuyen an xuyen an xuyen ca mau 98113	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.660937
32014	VN	96	Lý Văn Lâm	Ly Van Lam	Phường Lý Văn Lâm	Ly Van Lam Ward	ly_van_lam	Phường	98121	phuong ly van lam ly van lam ly van lam ca mau 98121	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661014
32025	VN	96	Tân Thành	Tan Thanh	Phường Tân Thành	Tan Thanh Ward	tan_thanh	Phường	98112	phuong tan thanh tan thanh tan thanh ca mau 98112	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661096
32041	VN	96	Hoà Thành	Hoa Thanh	Phường Hoà Thành	Hoa Thanh Ward	hoa_thanh	Phường	98120	phuong hoa thanh hoa thanh hoa thanh ca mau 98120	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661173
32044	VN	96	Nguyễn Phích	Nguyen Phich	Xã Nguyễn Phích	Nguyen Phich Commune	nguyen_phich	Xã	98312	xa nguyen phich nguyen phich nguyen phich ca mau 98312	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661251
32047	VN	96	U Minh	U Minh	Xã U Minh	U Minh Commune	u_minh	Xã	98314	xa u minh u minh u minh ca mau 98314	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.66133
32059	VN	96	Khánh An	Khanh An	Xã Khánh An	Khanh An Commune	khanh_an	Xã	98313	xa khanh an khanh an khanh an ca mau 98313	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661398
32062	VN	96	Khánh Lâm	Khanh Lam	Xã Khánh Lâm	Khanh Lam Commune	khanh_lam	Xã	98311	xa khanh lam khanh lam khanh lam ca mau 98311	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661464
32065	VN	96	Thới Bình	Thoi Binh	Xã Thới Bình	Thoi Binh Commune	thoi_binh	Xã	98206	xa thoi binh thoi binh thoi binh ca mau 98206	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661531
32069	VN	96	Biển Bạch	Bien Bach	Xã Biển Bạch	Bien Bach Commune	bien_bach	Xã	98211	xa bien bach bien bach bien bach ca mau 98211	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661596
32071	VN	96	Trí Phải	Tri Phai	Xã Trí Phải	Tri Phai Commune	tri_phai	Xã	98207	xa tri phai tri phai tri phai ca mau 98207	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661679
32083	VN	96	Tân Lộc	Tan Loc	Xã Tân Lộc	Tan Loc Commune	tan_loc	Xã	98216	xa tan loc tan loc tan loc ca mau 98216	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661757
32092	VN	96	Hồ Thị Kỷ	Ho Thi Ky	Xã Hồ Thị Kỷ	Ho Thi Ky Commune	ho_thi_ky	Xã	98217	xa ho thi ky ho thi ky ho thi ky ca mau 98217	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.661892
32095	VN	96	Trần Văn Thời	Tran Van Thoi	Xã Trần Văn Thời	Tran Van Thoi Commune	tran_van_thoi	Xã	98406	xa tran van thoi tran van thoi tran van thoi ca mau 98406	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662028
32098	VN	96	Sông Đốc	Song Doc	Xã Sông Đốc	Song Doc Commune	song_doc	Xã	98417	xa song doc song doc song doc ca mau 98417	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662116
32104	VN	96	Đá Bạc	Da Bac	Xã Đá Bạc	Da Bac Commune	da_bac	Xã	98419	xa da bac da bac da bac ca mau 98419	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662184
32110	VN	96	Khánh Bình	Khanh Binh	Xã Khánh Bình	Khanh Binh Commune	khanh_binh	Xã	98413	xa khanh binh khanh binh khanh binh ca mau 98413	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662252
32119	VN	96	Khánh Hưng	Khanh Hung	Xã Khánh Hưng	Khanh Hung Commune	khanh_hung	Xã	98409	xa khanh hung khanh hung khanh hung ca mau 98409	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662319
32128	VN	96	Cái Nước	Cai Nuoc	Xã Cái Nước	Cai Nuoc Commune	cai_nuoc	Xã	98606	xa cai nuoc cai nuoc cai nuoc ca mau 98606	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.66239
32134	VN	96	Lương Thế Trân	Luong The Tran	Xã Lương Thế Trân	Luong The Tran Commune	luong_the_tran	Xã	98616	xa luong the tran luong the tran luong the tran ca mau 98616	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662466
32137	VN	96	Tân Hưng	Tan Hung	Xã Tân Hưng	Tan Hung Commune	tan_hung	Xã	98611	xa tan hung tan hung tan hung ca mau 98611	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662541
32140	VN	96	Hưng Mỹ	Hung My	Xã Hưng Mỹ	Hung My Commune	hung_my	Xã	98613	xa hung my hung my hung my ca mau 98613	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.66261
32152	VN	96	Đầm Dơi	Dam Doi	Xã Đầm Dơi	Dam Doi Commune	dam_doi	Xã	98706	xa dam doi dam doi dam doi ca mau 98706	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662676
32155	VN	96	Tạ An Khương	Ta An Khuong	Xã Tạ An Khương	Ta An Khuong Commune	ta_an_khuong	Xã	98708	xa ta an khuong ta an khuong ta an khuong ca mau 98708	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662742
32161	VN	96	Trần Phán	Tran Phan	Xã Trần Phán	Tran Phan Commune	tran_phan	Xã	98710	xa tran phan tran phan tran phan ca mau 98710	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662806
32167	VN	96	Tân Thuận	Tan Thuan	Xã Tân Thuận	Tan Thuan Commune	tan_thuan	Xã	98721	xa tan thuan tan thuan tan thuan ca mau 98721	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662873
32182	VN	96	Quách Phẩm	Quach Pham	Xã Quách Phẩm	Quach Pham Commune	quach_pham	Xã	98716	xa quach pham quach pham quach pham ca mau 98716	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.662937
32185	VN	96	Thanh Tùng	Thanh Tung	Xã Thanh Tùng	Thanh Tung Commune	thanh_tung	Xã	98717	xa thanh tung thanh tung thanh tung ca mau 98717	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663008
32188	VN	96	Tân Tiến	Tan Tien	Xã Tân Tiến	Tan Tien Commune	tan_tien	Xã	98720	xa tan tien tan tien tan tien ca mau 98720	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663085
32191	VN	96	Năm Căn	Nam Can	Xã Năm Căn	Nam Can Commune	nam_can	Xã	98806	xa nam can nam can nam can ca mau 98806	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663152
32201	VN	96	Đất Mới	Dat Moi	Xã Đất Mới	Dat Moi Commune	dat_moi	Xã	98810	xa dat moi dat moi dat moi ca mau 98810	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663225
32206	VN	96	Tam Giang	Tam Giang	Xã Tam Giang	Tam Giang Commune	tam_giang	Xã	98812	xa tam giang tam giang tam giang ca mau 98812	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663303
32212	VN	96	Cái Đôi Vàm	Cai Doi Vam	Xã Cái Đôi Vàm	Cai Doi Vam Commune	cai_doi_vam	Xã	98507	xa cai doi vam cai doi vam cai doi vam ca mau 98507	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663378
32214	VN	96	Phú Mỹ	Phu My	Xã Phú Mỹ	Phu My Commune	phu_my	Xã	98512	xa phu my phu my phu my ca mau 98512	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663452
32218	VN	96	Phú Tân	Phu Tan	Xã Phú Tân	Phu Tan Commune	phu_tan	Xã	98511	xa phu tan phu tan phu tan ca mau 98511	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.66352
32227	VN	96	Nguyễn Việt Khái	Nguyen Viet Khai	Xã Nguyễn Việt Khái	Nguyen Viet Khai Commune	nguyen_viet_khai	Xã	98515	xa nguyen viet khai nguyen viet khai nguyen viet khai ca mau 98515	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663586
32236	VN	96	Tân Ân	Tan An	Xã Tân Ân	Tan An Commune	tan_an	Xã	98914	xa tan an tan an tan an ca mau 98914	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663652
32244	VN	96	Phan Ngọc Hiển	Phan Ngoc Hien	Xã Phan Ngọc Hiển	Phan Ngoc Hien Commune	phan_ngoc_hien	Xã	98913	xa phan ngoc hien phan ngoc hien phan ngoc hien ca mau 98913	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663718
32248	VN	96	Đất Mũi	Dat Mui	Xã Đất Mũi	Dat Mui Commune	dat_mui	Xã	98912	xa dat mui dat mui dat mui ca mau 98912	t	2026-11-24 12:00:59.81611	2026-11-24 12:01:00.663795
\.


--
-- Name: hamlets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hamlets_id_seq', 31, true);


--
-- Name: location_sync_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.location_sync_logs_id_seq', 1, true);


--
-- Name: hamlets hamlets_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hamlets
    ADD CONSTRAINT hamlets_code_key UNIQUE (code);


--
-- Name: hamlets hamlets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hamlets
    ADD CONSTRAINT hamlets_pkey PRIMARY KEY (id);


--
-- Name: location_sync_logs location_sync_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.location_sync_logs
    ADD CONSTRAINT location_sync_logs_pkey PRIMARY KEY (id);


--
-- Name: provinces provinces_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.provinces
    ADD CONSTRAINT provinces_pkey PRIMARY KEY (code);


--
-- Name: wards wards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wards
    ADD CONSTRAINT wards_pkey PRIMARY KEY (code);


--
-- Name: idx_hamlets_postcode; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hamlets_postcode ON public.hamlets USING btree (postcode);


--
-- Name: idx_hamlets_province; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hamlets_province ON public.hamlets USING btree (province_code);


--
-- Name: idx_hamlets_search; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hamlets_search ON public.hamlets USING btree (search_text);


--
-- Name: idx_hamlets_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hamlets_ward ON public.hamlets USING btree (ward_code);


--
-- Name: idx_provinces_country; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_provinces_country ON public.provinces USING btree (country_code);


--
-- Name: idx_provinces_search; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_provinces_search ON public.provinces USING btree (search_text);


--
-- Name: idx_wards_postcode; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wards_postcode ON public.wards USING btree (postcode);


--
-- Name: idx_wards_province; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wards_province ON public.wards USING btree (province_code);


--
-- Name: idx_wards_search; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wards_search ON public.wards USING btree (search_text);


--
-- Name: uq_hamlets_ward_fullname; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_hamlets_ward_fullname ON public.hamlets USING btree (ward_code, lower((full_name)::text));


--
-- Name: hamlets hamlets_province_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hamlets
    ADD CONSTRAINT hamlets_province_code_fkey FOREIGN KEY (province_code) REFERENCES public.provinces(code) ON DELETE CASCADE;


--
-- Name: hamlets hamlets_ward_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hamlets
    ADD CONSTRAINT hamlets_ward_code_fkey FOREIGN KEY (ward_code) REFERENCES public.wards(code) ON DELETE CASCADE;


--
-- Name: wards wards_province_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wards
    ADD CONSTRAINT wards_province_code_fkey FOREIGN KEY (province_code) REFERENCES public.provinces(code) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict VUrrwRImVQwyxcxQ2sxZdwwdJKxis1bzGy6dltJYzKschgB96mTgIRZB5MhdEfD

