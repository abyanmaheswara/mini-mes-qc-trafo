--
-- PostgreSQL database dump
--


-- Dumped from database version 18.2
-- Dumped by pg_dump version 18.2

-- Started on 2026-12-21 18:11:06

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 16475)
-- Name: hasil_uji; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hasil_uji (
    id bigint NOT NULL,
    trafo_id bigint NOT NULL,
    waktu_uji timestamp with time zone DEFAULT now() NOT NULL,
    jenis_uji text NOT NULL,
    satuan text NOT NULL,
    nilai_ukur numeric NOT NULL,
    batas_min numeric NOT NULL,
    batas_max numeric NOT NULL,
    status text GENERATED ALWAYS AS (
CASE
    WHEN ((nilai_ukur >= batas_min) AND (nilai_ukur <= batas_max)) THEN 'LULUS'::text
    ELSE 'GAGAL'::text
END) STORED,
    CONSTRAINT hasil_uji_check CHECK ((batas_min <= batas_max))
);


--
-- TOC entry 221 (class 1259 OID 16474)
-- Name: hasil_uji_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hasil_uji ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hasil_uji_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 16463)
-- Name: trafo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trafo (
    id bigint NOT NULL,
    nomor_seri text NOT NULL
);


--
-- TOC entry 223 (class 1259 OID 16498)
-- Name: riwayat_qc; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.riwayat_qc AS
 SELECT h.id AS id_uji,
    t.nomor_seri,
    h.waktu_uji,
    h.jenis_uji,
    h.nilai_ukur,
    h.satuan,
    h.batas_min,
    h.batas_max,
    h.status
   FROM (public.hasil_uji h
     JOIN public.trafo t ON ((t.id = h.trafo_id)));


--
-- TOC entry 219 (class 1259 OID 16462)
-- Name: trafo_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trafo ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trafo_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 4873 (class 2606 OID 16492)
-- Name: hasil_uji hasil_uji_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_uji
    ADD CONSTRAINT hasil_uji_pkey PRIMARY KEY (id);


--
-- TOC entry 4869 (class 2606 OID 16473)
-- Name: trafo trafo_nomor_seri_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trafo
    ADD CONSTRAINT trafo_nomor_seri_key UNIQUE (nomor_seri);


--
-- TOC entry 4871 (class 2606 OID 16471)
-- Name: trafo trafo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trafo
    ADD CONSTRAINT trafo_pkey PRIMARY KEY (id);


--
-- TOC entry 4874 (class 2606 OID 16493)
-- Name: hasil_uji hasil_uji_trafo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_uji
    ADD CONSTRAINT hasil_uji_trafo_id_fkey FOREIGN KEY (trafo_id) REFERENCES public.trafo(id);


-- Completed on 2026-12-21 18:11:07

--
-- PostgreSQL database dump complete
--


