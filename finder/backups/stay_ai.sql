--
-- PostgreSQL database dump
--

\restrict Mwkyw7G0XOEEwkgdNjcUUXCJk3syGstgRc3m4rZTaTwsepiJ8fJg5b08mYJKUwJ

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

ALTER TABLE IF EXISTS ONLY public.ai_engine_configs DROP CONSTRAINT IF EXISTS ai_engine_configs_pkey;
DROP TABLE IF EXISTS public.ai_engine_configs;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_engine_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_engine_configs (
    id bigint NOT NULL,
    active_provider character varying(32) NOT NULL,
    ai_enabled boolean NOT NULL,
    fallback_enabled boolean NOT NULL,
    gemini_api_key character varying(512),
    gemini_model character varying(100) NOT NULL,
    max_tokens integer NOT NULL,
    ollama_keep_alive character varying(24) NOT NULL,
    ollama_model character varying(100) NOT NULL,
    ollama_url character varying(255) NOT NULL,
    temperature double precision NOT NULL,
    updated_at timestamp(6) without time zone,
    updated_by character varying(100)
);


--
-- Data for Name: ai_engine_configs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ai_engine_configs (id, active_provider, ai_enabled, fallback_enabled, gemini_api_key, gemini_model, max_tokens, ollama_keep_alive, ollama_model, ollama_url, temperature, updated_at, updated_by) FROM stdin;
1	GEMINI	t	t	YOUR_GEMINI_API_KEY	gemini-3.5-flash-lite	420	5m	qwen3:8b	http://127.0.0.1:11434	0.6	2026-12-19 11:52:34.618975	admin
\.


--
-- Name: ai_engine_configs ai_engine_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_engine_configs
    ADD CONSTRAINT ai_engine_configs_pkey PRIMARY KEY (id);


--
-- PostgreSQL database dump complete
--

\unrestrict Mwkyw7G0XOEEwkgdNjcUUXCJk3syGstgRc3m4rZTaTwsepiJ8fJg5b08mYJKUwJ

