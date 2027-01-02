--
-- PostgreSQL database dump
--

\restrict tUw3eWlMT9Lt2kwncaLuCzbGtEBUxyf2kHP3y7061ePYxiXLmxxS4YlKHutZYY5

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

ALTER TABLE IF EXISTS ONLY public.support_tickets DROP CONSTRAINT IF EXISTS uk_f48ag9wii7c3owsemq5mqxerk;
ALTER TABLE IF EXISTS ONLY public.support_canned_responses DROP CONSTRAINT IF EXISTS uk_dkb3x3ey4i5j5t270du54x0s8;
ALTER TABLE IF EXISTS ONLY public.support_tickets DROP CONSTRAINT IF EXISTS support_tickets_pkey;
ALTER TABLE IF EXISTS ONLY public.support_messages DROP CONSTRAINT IF EXISTS support_messages_pkey;
ALTER TABLE IF EXISTS ONLY public.support_canned_responses DROP CONSTRAINT IF EXISTS support_canned_responses_pkey;
ALTER TABLE IF EXISTS public.support_tickets ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.support_messages ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.support_canned_responses ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.support_tickets_id_seq;
DROP TABLE IF EXISTS public.support_tickets;
DROP SEQUENCE IF EXISTS public.support_messages_id_seq;
DROP TABLE IF EXISTS public.support_messages;
DROP SEQUENCE IF EXISTS public.support_canned_responses_id_seq;
DROP TABLE IF EXISTS public.support_canned_responses;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: support_canned_responses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_canned_responses (
    id bigint NOT NULL,
    category character varying(40) NOT NULL,
    code character varying(48) NOT NULL,
    content text NOT NULL,
    created_at timestamp(6) without time zone,
    shortcut character varying(40),
    title character varying(160) NOT NULL,
    usage_count integer,
    valid_flag integer DEFAULT 1
);


--
-- Name: support_canned_responses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.support_canned_responses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: support_canned_responses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.support_canned_responses_id_seq OWNED BY public.support_canned_responses.id;


--
-- Name: support_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_messages (
    id bigint NOT NULL,
    attachment_url character varying(512),
    content text NOT NULL,
    created_at timestamp(6) without time zone,
    is_internal_note boolean,
    sender_name character varying(160),
    sender_role character varying(24) NOT NULL,
    sender_username character varying(100) NOT NULL,
    ticket_id bigint NOT NULL
);


--
-- Name: support_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.support_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: support_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.support_messages_id_seq OWNED BY public.support_messages.id;


--
-- Name: support_tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_tickets (
    id bigint NOT NULL,
    assigned_admin character varying(100),
    booking_ref character varying(64),
    category character varying(40) NOT NULL,
    created_at timestamp(6) without time zone,
    csat_comment character varying(600),
    csat_rating integer,
    first_response_at timestamp(6) without time zone,
    last_message_at timestamp(6) without time zone,
    last_message_preview character varying(300),
    priority character varying(20) NOT NULL,
    resolved_at timestamp(6) without time zone,
    sentiment character varying(24),
    sla_due_at timestamp(6) without time zone,
    smart_summary character varying(500),
    status character varying(32) NOT NULL,
    subject character varying(255) NOT NULL,
    ticket_code character varying(32) NOT NULL,
    unread_by_admin integer,
    unread_by_user integer,
    updated_at timestamp(6) without time zone,
    user_email character varying(160),
    user_full_name character varying(160),
    user_id bigint,
    user_phone character varying(32),
    user_role character varying(32),
    username character varying(100) NOT NULL,
    valid_flag integer DEFAULT 1,
    booking_id bigint,
    dispute_reason character varying(64),
    paid_amount numeric(15,2),
    payment_method character varying(40),
    property_name character varying(200),
    refund_amount_approved numeric(15,2),
    refund_amount_requested numeric(15,2),
    refund_destination character varying(255),
    refund_processed_at timestamp(6) without time zone,
    refund_requested boolean,
    refund_status character varying(32),
    refund_transaction_ref character varying(80),
    resolution_summary text,
    resolved_by_admin character varying(100),
    room_info character varying(255),
    ticket_type character varying(24)
);


--
-- Name: support_tickets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.support_tickets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: support_tickets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.support_tickets_id_seq OWNED BY public.support_tickets.id;


--
-- Name: support_canned_responses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_canned_responses ALTER COLUMN id SET DEFAULT nextval('public.support_canned_responses_id_seq'::regclass);


--
-- Name: support_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_messages ALTER COLUMN id SET DEFAULT nextval('public.support_messages_id_seq'::regclass);


--
-- Name: support_tickets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets ALTER COLUMN id SET DEFAULT nextval('public.support_tickets_id_seq'::regclass);


--
-- Data for Name: support_canned_responses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_canned_responses (id, category, code, content, created_at, shortcut, title, usage_count, valid_flag) FROM stdin;
1	PAYMENT_REFUND	ONLINE_PAYMENT_VERIFY	Chào bạn, bộ phận Tài chính Sàn SmartStay đã tiếp nhận thông tin giao dịch thanh toán trực tuyến (VNPAY / MoMo / VietQR / Thẻ). Chúng tôi đang đối soát với cổng thanh toán và sẽ cập nhật trạng thái đơn trong vòng 15 phút.	2026-12-25 13:56:18.222023	/onlinepay	Xác nhận đối soát thanh toán trực tuyến	12	1
2	PAYMENT_REFUND	ONLINE_REFUND_APPROVED	Chào bạn, yêu cầu hoàn tiền của bạn đã được Ban Quản trị Sàn phê duyệt. Tiền hoàn sẽ được chuyển tự động về đúng tài khoản ngân hàng / ví điện tử đã thanh toán online trong 1–3 ngày làm việc.	2026-12-25 13:56:18.255492	/refund	Xác nhận duyệt hoàn tiền trực tuyến	9	1
3	BOOKING	BOOKING_DATE_CHANGE	Chào bạn, CSKH SmartStay đã liên hệ cơ sở lưu trú để kiểm tra phòng trống cho ngày mới bạn yêu cầu. Vui lòng xác nhận lại chính xác ngày nhận phòng & ngày trả phòng mong muốn để chúng tôi cập nhật ngay trên hệ thống.	2026-12-25 13:56:18.258493	/changedate	Hỗ trợ đổi ngày nhận/trả phòng	15	1
4	HOST_DISPUTE	HOST_QUALITY_PROTECT	SmartStay thành thật xin lỗi về trải nghiệm chưa đạt chuẩn của bạn. Chúng tôi đã mở hồ sơ làm việc trực tiếp với đối tác lưu trú và ưu tiên hỗ trợ chuyển phòng tương đương hoặc hoàn tiền online 100% theo chính sách bảo vệ khách hàng.	2026-12-25 13:56:18.261485	/protect	Cam kết bảo vệ khách hàng khiếu nại cơ sở	6	1
5	ACCOUNT_VIP	VIP_BENEFIT_GUIDE	Chào bạn, ưu đãi giảm giá VIP Club được áp dụng tự động tại bước thanh toán trực tuyến cho các đơn đủ điều kiện. Điểm thưởng sẽ tự động cộng sau khi đơn đặt phòng hoàn tất trả phòng (CHECKED_OUT).	2026-12-25 13:56:18.264572	/vip	Hướng dẫn quyền lợi & tích điểm VIP Club	7	1
6	OTHER	CLOSE_INVITE_CSAT	Yêu cầu của bạn đã được xử lý hoàn tất. Nếu cần hỗ trợ thêm bất kỳ vấn đề nào trong chuyến đi, bạn cứ mở yêu cầu mới bất cứ lúc nào. Rất mong nhận được đánh giá trải nghiệm CSKH (1–5 sao) từ bạn!	2026-12-25 13:56:18.26697	/done	Đóng phiếu & Mời khách đánh giá 5 sao	18	1
7	PAYMENT_REFUND	CANCELLED_AFTER_PAY_REFUND	SmartStay thành thật xin lỗi vì đơn phòng của bạn bị hủy sau khi đã thanh toán trực tuyến. Qua kiểm tra nhật ký hệ thống, lỗi xuất phát từ phía cập nhật tồn phòng đột xuất của cơ sở lưu trú. Ban Quản trị Sàn đã duyệt hoàn tiền 100% trực tuyến về tài khoản/ví gốc của bạn và gửi kèm mã tham chiếu giao dịch hoàn ngay trong khung chat này.	2026-12-26 11:19:38.174737	/cancelrefund	Giải trình sàn hủy phòng & Hoàn tiền 100% Online	14	1
\.


--
-- Data for Name: support_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_messages (id, attachment_url, content, created_at, is_internal_note, sender_name, sender_role, sender_username, ticket_id) FROM stdin;
19		Phòng bẩn vcl	2026-12-26 11:50:44.983588	f	nhật nguyễn	CUSTOMER	nguyenvietnhat557	6
20	\N	Xin chào nhật nguyễn, yêu cầu hỗ trợ [CSKH-2026-0001] của bạn đã được hệ thống CSKH thông minh SmartStay tiếp nhận.\n• Phân loại: Khiếu nại Cơ sở lưu trú · Mức ưu tiên: Cao\n• Cam kết phản hồi: trong vòng 1–4 giờ (Ưu tiên Cao)\n\nSàn SmartStay cam kết bảo vệ quyền lợi khách hàng minh bạch. Chúng tôi đã gắn cờ ưu tiên để rà soát hồ sơ đối tác lưu trú liên quan.	2026-12-26 11:50:45.983588	f	Trợ lý CSKH Thông Minh SmartStay	SYSTEM	smartstay-cskh	6
21		bạn. có thể cho mình xin hình ảnh được ko	2026-12-26 11:51:57.32123	f	Ban Quản Trị Sàn SmartStay	ADMIN	admin	6
22		chờ mình chút nha	2026-12-26 11:52:34.445682	f	nhật nguyễn	CUSTOMER	nguyenvietnhat557	6
23		hello , tôi có câu hỏi	2026-12-26 13:32:41.097918	f	nhật nguyễn	CUSTOMER	nguyenvietnhat557	7
24	\N	Xin chào nhật nguyễn, yêu cầu hỗ trợ [CSKH-2026-0002] của bạn đã được hệ thống CSKH thông minh SmartStay tiếp nhận.\n• Phân loại: Hỗ trợ chung · Mức ưu tiên: Thấp\n• Cam kết phản hồi: trong vòng 24 giờ làm việc\n\nChuyên viên Chăm sóc Khách hàng của sàn SmartStay đã tiếp nhận yêu cầu và sẽ phản hồi trực tiếp ngay tại khung hội thoại này.	2026-12-26 13:32:42.097918	f	Trợ lý CSKH Thông Minh SmartStay	SYSTEM	smartstay-cskh	7
25		Hi bạn muốn hỏi gì vậy	2026-12-26 13:33:25.465398	f	Ban Quản Trị Sàn SmartStay	ADMIN	admin	7
26		Chào nhật nguyễn,\n\nYêu cầu hỗ trợ [CSKH-2026-0002] của bạn đã được đội ngũ CSKH sàn SmartStay xử lý hoàn tất.\nTóm tắt nội dung vừa trao đổi: "hello , tôi có câu hỏi".\n\nNếu mọi thứ đã ổn thỏa, bạn vui lòng dành 5 giây đánh giá chất lượng phục vụ (1–5 sao) ngay bên dưới để SmartStay ngày càng hoàn thiện hơn nhé. Trân trọng cảm ơn!	2027-01-02 11:09:08.555194	f	Ban Quản Trị Sàn SmartStay	ADMIN	admin	7
27		oki la	2027-01-02 11:09:43.874366	f	Ban Quản Trị Sàn SmartStay	ADMIN	admin	6
\.


--
-- Data for Name: support_tickets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_tickets (id, assigned_admin, booking_ref, category, created_at, csat_comment, csat_rating, first_response_at, last_message_at, last_message_preview, priority, resolved_at, sentiment, sla_due_at, smart_summary, status, subject, ticket_code, unread_by_admin, unread_by_user, updated_at, user_email, user_full_name, user_id, user_phone, user_role, username, valid_flag, booking_id, dispute_reason, paid_amount, payment_method, property_name, refund_amount_approved, refund_amount_requested, refund_destination, refund_processed_at, refund_requested, refund_status, refund_transaction_ref, resolution_summary, resolved_by_admin, room_info, ticket_type) FROM stdin;
7	admin		AUTO	2026-12-26 13:32:41.098245	\N	\N	2026-12-26 13:33:25.465398	2027-01-02 11:09:08.555194	Chào nhật nguyễn, Yêu cầu hỗ trợ [CSKH-2026-0002] của bạn đã được đội ngũ CSKH sàn SmartStay xử lý hoàn tất. Tóm tắt nội dung vừa trao đổi: "hello , tôi có câu hỏi". Nếu mọi thứ đ…	LOW	\N	NEUTRAL	2026-12-27 13:32:41.095303	Hỗ trợ CSKH · Yêu cầu tiêu chuẩn · hello , tôi có câu hỏi	IN_PROGRESS	hello , tôi có câu hỏi	CSKH-2026-0002	0	1	2027-01-02 11:09:08.596687	nguyenvietnhat557@gmail.com	nhật nguyễn	86		USER	nguyenvietnhat557	1	\N	\N	\N	VNPAY		\N	\N		\N	f	NONE	\N	\N	\N		GENERAL
6	admin	#BK-43	HOST_DISPUTE	2026-12-26 11:50:44.984813	\N	\N	2026-12-26 11:51:57.32123	2027-01-02 11:09:43.874366	oki la	HIGH	\N	FRUSTRATED	2026-12-26 15:50:44.975879	Khiếu nại Phòng / Cơ sở · Phòng thực tế không đúng mô tả · Khách đang không hài lòng · Khiếu nại chất lượng phòng thực tế không đúng niêm yết trên sàn	IN_PROGRESS	Khiếu nại chất lượng phòng thực tế không đúng niêm yết trên sàn	CSKH-2026-0001	0	1	2027-01-02 11:09:43.884958	nguyenvietnhat557@gmail.com	nhật nguyễn	86		USER	nguyenvietnhat557	1	43	ROOM_NOT_AS_DESCRIBED	2376500.00	VNPAY	Hà Thành Grand Hotel	\N	2376500.00	Hoàn trực tuyến về tài khoản / ví thanh toán gốc (VNPAY)	\N	t	PENDING_REVIEW	\N	\N	\N	Phòng 301 (2026-12-26 → 2026-12-27)	COMPLAINT
\.


--
-- Name: support_canned_responses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.support_canned_responses_id_seq', 7, true);


--
-- Name: support_messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.support_messages_id_seq', 27, true);


--
-- Name: support_tickets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.support_tickets_id_seq', 7, true);


--
-- Name: support_canned_responses support_canned_responses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_canned_responses
    ADD CONSTRAINT support_canned_responses_pkey PRIMARY KEY (id);


--
-- Name: support_messages support_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_messages
    ADD CONSTRAINT support_messages_pkey PRIMARY KEY (id);


--
-- Name: support_tickets support_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id);


--
-- Name: support_canned_responses uk_dkb3x3ey4i5j5t270du54x0s8; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_canned_responses
    ADD CONSTRAINT uk_dkb3x3ey4i5j5t270du54x0s8 UNIQUE (code);


--
-- Name: support_tickets uk_f48ag9wii7c3owsemq5mqxerk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT uk_f48ag9wii7c3owsemq5mqxerk UNIQUE (ticket_code);


--
-- PostgreSQL database dump complete
--

\unrestrict tUw3eWlMT9Lt2kwncaLuCzbGtEBUxyf2kHP3y7061ePYxiXLmxxS4YlKHutZYY5

