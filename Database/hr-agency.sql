--
-- PostgreSQL database dump
--

\restrict dd7VCm2Apnp2FVnXqUShkjx5I33mHdP8DFd0jMR825i2oRVoJj6JFxfPoR5BaGW

-- Dumped from database version 16.15 (Homebrew)
-- Dumped by pg_dump version 16.15 (Homebrew)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Архив; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Архив" (
    id integer NOT NULL,
    "Дата перевода" date DEFAULT CURRENT_DATE NOT NULL,
    "Фамилия" character varying(100) NOT NULL,
    "Имя" character varying(100) NOT NULL,
    "Отчество" character varying(100),
    "Операция" text NOT NULL,
    "id_Кандидат" integer NOT NULL
);


ALTER TABLE public."Архив" OWNER TO postgres;

--
-- Name: Архив_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Архив_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Архив_id_seq" OWNER TO postgres;

--
-- Name: Архив_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Архив_id_seq" OWNED BY public."Архив".id;


--
-- Name: ВАКАНСИЯТИПВАКАНСИИ; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ВАКАНСИЯТИПВАКАНСИИ" (
    id integer NOT NULL,
    "int_вакансия" integer NOT NULL,
    "int_тип_вакансии" integer NOT NULL
);


ALTER TABLE public."ВАКАНСИЯТИПВАКАНСИИ" OWNER TO postgres;

--
-- Name: ВАКАНСИЯТИПВАКАНСИИ_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."ВАКАНСИЯТИПВАКАНСИИ_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."ВАКАНСИЯТИПВАКАНСИИ_id_seq" OWNER TO postgres;

--
-- Name: ВАКАНСИЯТИПВАКАНСИИ_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."ВАКАНСИЯТИПВАКАНСИИ_id_seq" OWNED BY public."ВАКАНСИЯТИПВАКАНСИИ".id;


--
-- Name: Вакансии; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Вакансии" (
    id integer NOT NULL,
    "Количество рабочих мест" integer DEFAULT 1 NOT NULL,
    "Ограничения по полу" character varying(50),
    "Ограничения по возрасту" character varying(50),
    "Ограничения по образованию" character varying(100),
    "Опыт работы требования" text,
    "Условие труда" text,
    "Уровень зарплаты" numeric(12,2) NOT NULL,
    "id_Работодатель" integer NOT NULL,
    "id_Тип_вакансии" integer NOT NULL,
    CONSTRAINT "Вакансии_Количество рабочих ме_check" CHECK (("Количество рабочих мест" > 0)),
    CONSTRAINT "Вакансии_Уровень зарплаты_check" CHECK (("Уровень зарплаты" >= (0)::numeric))
);


ALTER TABLE public."Вакансии" OWNER TO postgres;

--
-- Name: Вакансии_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Вакансии_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Вакансии_id_seq" OWNER TO postgres;

--
-- Name: Вакансии_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Вакансии_id_seq" OWNED BY public."Вакансии".id;


--
-- Name: Вид мероприятия; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Вид мероприятия" (
    id integer NOT NULL,
    "Наименование мероприятия" character varying(100) NOT NULL
);


ALTER TABLE public."Вид мероприятия" OWNER TO postgres;

--
-- Name: Вид мероприятия_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Вид мероприятия_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Вид мероприятия_id_seq" OWNER TO postgres;

--
-- Name: Вид мероприятия_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Вид мероприятия_id_seq" OWNED BY public."Вид мероприятия".id;


--
-- Name: Город; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Город" (
    id integer NOT NULL,
    "Название города" character varying(100) NOT NULL
);


ALTER TABLE public."Город" OWNER TO postgres;

--
-- Name: Город_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Город_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Город_id_seq" OWNER TO postgres;

--
-- Name: Город_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Город_id_seq" OWNED BY public."Город".id;


--
-- Name: Договор; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Договор" (
    id integer NOT NULL,
    "id_работодатель" integer NOT NULL,
    "дата назначения" date DEFAULT CURRENT_DATE NOT NULL,
    "номер договора" character varying(100) NOT NULL
);


ALTER TABLE public."Договор" OWNER TO postgres;

--
-- Name: Договор_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Договор_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Договор_id_seq" OWNER TO postgres;

--
-- Name: Договор_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Договор_id_seq" OWNED BY public."Договор".id;


--
-- Name: Должность; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Должность" (
    id integer NOT NULL,
    "Наименование должности" character varying(100) NOT NULL
);


ALTER TABLE public."Должность" OWNER TO postgres;

--
-- Name: Должность_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Должность_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Должность_id_seq" OWNER TO postgres;

--
-- Name: Должность_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Должность_id_seq" OWNED BY public."Должность".id;


--
-- Name: Запись в трудовой книжке; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Запись в трудовой книжке" (
    id integer NOT NULL,
    "Номер документа основания" character varying(100) NOT NULL,
    "Номер договора" character varying(100),
    "Год договора" integer,
    "Дата документа основания" date NOT NULL,
    "Вид документа основания" character varying(100) NOT NULL,
    "id_Кандидат" integer NOT NULL,
    "id_Должность" integer NOT NULL,
    "id_Профессия" integer NOT NULL,
    "id_Специальность" integer,
    "id_Квалификация" integer,
    "id_Структурное_подразделение" integer,
    "id_Вид_мероприятия" integer NOT NULL,
    "id_Причина_увольнения" integer,
    CONSTRAINT "Запись в трудовой _Год договора_check" CHECK ((("Год договора" >= 2000) AND ("Год договора" <= 2100)))
);


ALTER TABLE public."Запись в трудовой книжке" OWNER TO postgres;

--
-- Name: Запись в трудовой книжке_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Запись в трудовой книжке_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Запись в трудовой книжке_id_seq" OWNER TO postgres;

--
-- Name: Запись в трудовой книжке_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Запись в трудовой книжке_id_seq" OWNED BY public."Запись в трудовой книжке".id;


--
-- Name: КАНДИДАТ_ПОСОБИЕ; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."КАНДИДАТ_ПОСОБИЕ" (
    id integer NOT NULL,
    "int_кандидат" integer NOT NULL,
    "id_пособие" integer NOT NULL,
    "дата_назначения" date DEFAULT CURRENT_DATE NOT NULL
);


ALTER TABLE public."КАНДИДАТ_ПОСОБИЕ" OWNER TO postgres;

--
-- Name: КАНДИДАТ_ПОСОБИЕ_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."КАНДИДАТ_ПОСОБИЕ_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."КАНДИДАТ_ПОСОБИЕ_id_seq" OWNER TO postgres;

--
-- Name: КАНДИДАТ_ПОСОБИЕ_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."КАНДИДАТ_ПОСОБИЕ_id_seq" OWNED BY public."КАНДИДАТ_ПОСОБИЕ".id;


--
-- Name: Кандидат; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Кандидат" (
    id integer NOT NULL,
    "Фамилия" character varying(100) NOT NULL,
    "Имя" character varying(100) NOT NULL,
    "Отчество" character varying(100),
    "Дата рождения" date NOT NULL,
    "Пол" character varying(10) NOT NULL,
    "Телефон" character varying(20) NOT NULL,
    "E-mail" character varying(100) NOT NULL,
    "Опыт работы" text,
    "Минимальная зарплата" numeric(12,2) NOT NULL,
    "Статус" character varying(20) DEFAULT 'основной'::character varying NOT NULL,
    "Дата регистрации" date DEFAULT CURRENT_DATE NOT NULL,
    "Номер дома" character varying(10) NOT NULL,
    "id_Город" integer NOT NULL,
    "id_Улица" integer NOT NULL,
    "id_Специализация" integer,
    CONSTRAINT "Кандидат_E-mail_check" CHECK ((("E-mail")::text ~~ '%@%.%'::text)),
    CONSTRAINT "Кандидат_Дата рождения_check" CHECK (("Дата рождения" <= (CURRENT_DATE - '14 years'::interval))),
    CONSTRAINT "Кандидат_Минимальная зарплата_check" CHECK (("Минимальная зарплата" >= (0)::numeric)),
    CONSTRAINT "Кандидат_Пол_check" CHECK ((("Пол")::text = ANY ((ARRAY['Мужской'::character varying, 'Женский'::character varying])::text[]))),
    CONSTRAINT "Кандидат_Статус_check" CHECK ((("Статус")::text = ANY ((ARRAY['основной'::character varying, 'устроенный'::character varying, 'удаленный'::character varying])::text[]))),
    CONSTRAINT "Кандидат_Телефон_check" CHECK ((("Телефон")::text ~ '^\+?[0-9\s\-\(\)]+$'::text))
);


ALTER TABLE public."Кандидат" OWNER TO postgres;

--
-- Name: Кандидат_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Кандидат_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Кандидат_id_seq" OWNER TO postgres;

--
-- Name: Кандидат_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Кандидат_id_seq" OWNED BY public."Кандидат".id;


--
-- Name: Квалификация; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Квалификация" (
    id integer NOT NULL,
    "Уровень квалификации" character varying(100) NOT NULL
);


ALTER TABLE public."Квалификация" OWNER TO postgres;

--
-- Name: Квалификация_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Квалификация_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Квалификация_id_seq" OWNER TO postgres;

--
-- Name: Квалификация_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Квалификация_id_seq" OWNED BY public."Квалификация".id;


--
-- Name: Квитанция об оплате; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Квитанция об оплате" (
    id integer NOT NULL,
    "Номер квитанции" character varying(100) NOT NULL,
    "Год квитанции" integer NOT NULL,
    "id_Кандидат" integer NOT NULL,
    CONSTRAINT "Квитанция об опл_Год квитанции_check" CHECK ((("Год квитанции" >= 2000) AND ("Год квитанции" <= 2100)))
);


ALTER TABLE public."Квитанция об оплате" OWNER TO postgres;

--
-- Name: Квитанция об оплате_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Квитанция об оплате_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Квитанция об оплате_id_seq" OWNER TO postgres;

--
-- Name: Квитанция об оплате_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Квитанция об оплате_id_seq" OWNED BY public."Квитанция об оплате".id;


--
-- Name: Отклик на вакансию; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Отклик на вакансию" (
    id integer NOT NULL,
    "FK1_вакансия" integer NOT NULL,
    "FK2_id_Кандидат" integer NOT NULL
);


ALTER TABLE public."Отклик на вакансию" OWNER TO postgres;

--
-- Name: Отклик на вакансию_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Отклик на вакансию_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Отклик на вакансию_id_seq" OWNER TO postgres;

--
-- Name: Отклик на вакансию_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Отклик на вакансию_id_seq" OWNED BY public."Отклик на вакансию".id;


--
-- Name: Пособие; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Пособие" (
    id integer NOT NULL,
    "Величина пособия" numeric(10,2) NOT NULL,
    CONSTRAINT "Пособие_Величина пособия_check" CHECK (("Величина пособия" >= (0)::numeric))
);


ALTER TABLE public."Пособие" OWNER TO postgres;

--
-- Name: Пособие_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Пособие_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Пособие_id_seq" OWNER TO postgres;

--
-- Name: Пособие_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Пособие_id_seq" OWNED BY public."Пособие".id;


--
-- Name: Причина увольнения; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Причина увольнения" (
    id integer NOT NULL,
    "Описание причины увольнения" text NOT NULL
);


ALTER TABLE public."Причина увольнения" OWNER TO postgres;

--
-- Name: Причина увольнения_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Причина увольнения_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Причина увольнения_id_seq" OWNER TO postgres;

--
-- Name: Причина увольнения_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Причина увольнения_id_seq" OWNED BY public."Причина увольнения".id;


--
-- Name: Профессия; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Профессия" (
    id integer NOT NULL,
    "Наименование профессии" character varying(100) NOT NULL
);


ALTER TABLE public."Профессия" OWNER TO postgres;

--
-- Name: Профессия_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Профессия_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Профессия_id_seq" OWNER TO postgres;

--
-- Name: Профессия_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Профессия_id_seq" OWNED BY public."Профессия".id;


--
-- Name: Работодатель; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Работодатель" (
    id integer NOT NULL,
    "Название компании" character varying(100) NOT NULL,
    "ИНН" character varying(12) NOT NULL,
    "Аббревиатура" character varying(50) NOT NULL,
    "Номер дома" character varying(10) NOT NULL,
    "Телефон отдела кадров" character varying(20) NOT NULL,
    "E-mail компании" character varying(100) NOT NULL,
    "Фамилия инспектора по кадрам" character varying(100) NOT NULL,
    "Имя инспектора по кадрам" character varying(100) NOT NULL,
    "Отчество инспектора по кадрам" character varying(100),
    "Код_по_ОК_028-2012" character varying(20) NOT NULL,
    "id_Город" integer NOT NULL,
    "id_Улица" integer NOT NULL,
    CONSTRAINT "Работодатель_E-mail компании_check" CHECK ((("E-mail компании")::text ~~ '%@%.%'::text)),
    CONSTRAINT "Работодатель_ИНН_check" CHECK ((("ИНН")::text ~ '^[0-9]{10,12}$'::text)),
    CONSTRAINT "Работодатель_Телефон отдела ка_check" CHECK ((("Телефон отдела кадров")::text ~ '^\+?[0-9\s\-\(\)]+$'::text))
);


ALTER TABLE public."Работодатель" OWNER TO postgres;

--
-- Name: Работодатель_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Работодатель_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Работодатель_id_seq" OWNER TO postgres;

--
-- Name: Работодатель_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Работодатель_id_seq" OWNED BY public."Работодатель".id;


--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА" (
    id integer NOT NULL,
    "int_кандидат" integer NOT NULL,
    "int_специальность" integer NOT NULL
);


ALTER TABLE public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА" OWNER TO postgres;

--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq" OWNER TO postgres;

--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq" OWNED BY public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА".id;


--
-- Name: Специализация; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Специализация" (
    id integer NOT NULL,
    "Название специализации" character varying(100) NOT NULL
);


ALTER TABLE public."Специализация" OWNER TO postgres;

--
-- Name: Специализация_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Специализация_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Специализация_id_seq" OWNER TO postgres;

--
-- Name: Специализация_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Специализация_id_seq" OWNED BY public."Специализация".id;


--
-- Name: Специальность; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Специальность" (
    id integer NOT NULL,
    "Название специальности" character varying(100) NOT NULL,
    "id_Факультет" integer NOT NULL
);


ALTER TABLE public."Специальность" OWNER TO postgres;

--
-- Name: Специальность_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Специальность_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Специальность_id_seq" OWNER TO postgres;

--
-- Name: Специальность_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Специальность_id_seq" OWNED BY public."Специальность".id;


--
-- Name: Структурное подразделение; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Структурное подразделение" (
    id integer NOT NULL,
    "Название подразделения" character varying(100) NOT NULL
);


ALTER TABLE public."Структурное подразделение" OWNER TO postgres;

--
-- Name: Структурное подразделение_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Структурное подразделение_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Структурное подразделение_id_seq" OWNER TO postgres;

--
-- Name: Структурное подразделение_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Структурное подразделение_id_seq" OWNED BY public."Структурное подразделение".id;


--
-- Name: Тип вакансии; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Тип вакансии" (
    id integer NOT NULL,
    "Наименование типа" character varying(200) NOT NULL
);


ALTER TABLE public."Тип вакансии" OWNER TO postgres;

--
-- Name: Тип вакансии_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Тип вакансии_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Тип вакансии_id_seq" OWNER TO postgres;

--
-- Name: Тип вакансии_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Тип вакансии_id_seq" OWNED BY public."Тип вакансии".id;


--
-- Name: Трудоустройство; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Трудоустройство" (
    id integer NOT NULL,
    "id_договор" integer NOT NULL,
    "id_кандидат" integer NOT NULL,
    "дата трудоустройства" date DEFAULT CURRENT_DATE NOT NULL,
    "статус" character varying(50) DEFAULT 'активен'::character varying NOT NULL
);


ALTER TABLE public."Трудоустройство" OWNER TO postgres;

--
-- Name: Трудоустройство_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Трудоустройство_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Трудоустройство_id_seq" OWNER TO postgres;

--
-- Name: Трудоустройство_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Трудоустройство_id_seq" OWNED BY public."Трудоустройство".id;


--
-- Name: Улица; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Улица" (
    id integer NOT NULL,
    "Название улицы" character varying(100) NOT NULL
);


ALTER TABLE public."Улица" OWNER TO postgres;

--
-- Name: Улица_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Улица_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Улица_id_seq" OWNER TO postgres;

--
-- Name: Улица_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Улица_id_seq" OWNED BY public."Улица".id;


--
-- Name: Университет; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Университет" (
    id integer NOT NULL,
    "Название университета" character varying(100) NOT NULL
);


ALTER TABLE public."Университет" OWNER TO postgres;

--
-- Name: Университет_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Университет_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Университет_id_seq" OWNER TO postgres;

--
-- Name: Университет_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Университет_id_seq" OWNED BY public."Университет".id;


--
-- Name: Университет_Кандидат; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Университет_Кандидат" (
    id integer NOT NULL,
    "id_Универ" integer NOT NULL,
    "id_Кандидат" integer NOT NULL,
    "год_окончания" integer,
    CONSTRAINT "Университет_Канд_год_окончания_check" CHECK ((("год_окончания" >= 1950) AND ("год_окончания" <= 2100)))
);


ALTER TABLE public."Университет_Кандидат" OWNER TO postgres;

--
-- Name: Университет_Кандидат_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Университет_Кандидат_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Университет_Кандидат_id_seq" OWNER TO postgres;

--
-- Name: Университет_Кандидат_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Университет_Кандидат_id_seq" OWNED BY public."Университет_Кандидат".id;


--
-- Name: Факультет; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Факультет" (
    id integer NOT NULL,
    "Название Факультета" character varying(100) NOT NULL,
    "id_Университет" integer NOT NULL
);


ALTER TABLE public."Факультет" OWNER TO postgres;

--
-- Name: Факультет_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Факультет_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Факультет_id_seq" OWNER TO postgres;

--
-- Name: Факультет_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Факультет_id_seq" OWNED BY public."Факультет".id;


--
-- Name: Архив id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Архив" ALTER COLUMN id SET DEFAULT nextval('public."Архив_id_seq"'::regclass);


--
-- Name: ВАКАНСИЯТИПВАКАНСИИ id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ВАКАНСИЯТИПВАКАНСИИ" ALTER COLUMN id SET DEFAULT nextval('public."ВАКАНСИЯТИПВАКАНСИИ_id_seq"'::regclass);


--
-- Name: Вакансии id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вакансии" ALTER COLUMN id SET DEFAULT nextval('public."Вакансии_id_seq"'::regclass);


--
-- Name: Вид мероприятия id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вид мероприятия" ALTER COLUMN id SET DEFAULT nextval('public."Вид мероприятия_id_seq"'::regclass);


--
-- Name: Город id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Город" ALTER COLUMN id SET DEFAULT nextval('public."Город_id_seq"'::regclass);


--
-- Name: Договор id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Договор" ALTER COLUMN id SET DEFAULT nextval('public."Договор_id_seq"'::regclass);


--
-- Name: Должность id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Должность" ALTER COLUMN id SET DEFAULT nextval('public."Должность_id_seq"'::regclass);


--
-- Name: Запись в трудовой книжке id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке" ALTER COLUMN id SET DEFAULT nextval('public."Запись в трудовой книжке_id_seq"'::regclass);


--
-- Name: КАНДИДАТ_ПОСОБИЕ id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."КАНДИДАТ_ПОСОБИЕ" ALTER COLUMN id SET DEFAULT nextval('public."КАНДИДАТ_ПОСОБИЕ_id_seq"'::regclass);


--
-- Name: Кандидат id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Кандидат" ALTER COLUMN id SET DEFAULT nextval('public."Кандидат_id_seq"'::regclass);


--
-- Name: Квалификация id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Квалификация" ALTER COLUMN id SET DEFAULT nextval('public."Квалификация_id_seq"'::regclass);


--
-- Name: Квитанция об оплате id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Квитанция об оплате" ALTER COLUMN id SET DEFAULT nextval('public."Квитанция об оплате_id_seq"'::regclass);


--
-- Name: Отклик на вакансию id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Отклик на вакансию" ALTER COLUMN id SET DEFAULT nextval('public."Отклик на вакансию_id_seq"'::regclass);


--
-- Name: Пособие id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Пособие" ALTER COLUMN id SET DEFAULT nextval('public."Пособие_id_seq"'::regclass);


--
-- Name: Причина увольнения id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Причина увольнения" ALTER COLUMN id SET DEFAULT nextval('public."Причина увольнения_id_seq"'::regclass);


--
-- Name: Профессия id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Профессия" ALTER COLUMN id SET DEFAULT nextval('public."Профессия_id_seq"'::regclass);


--
-- Name: Работодатель id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Работодатель" ALTER COLUMN id SET DEFAULT nextval('public."Работодатель_id_seq"'::regclass);


--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА" ALTER COLUMN id SET DEFAULT nextval('public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq"'::regclass);


--
-- Name: Специализация id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Специализация" ALTER COLUMN id SET DEFAULT nextval('public."Специализация_id_seq"'::regclass);


--
-- Name: Специальность id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Специальность" ALTER COLUMN id SET DEFAULT nextval('public."Специальность_id_seq"'::regclass);


--
-- Name: Структурное подразделение id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Структурное подразделение" ALTER COLUMN id SET DEFAULT nextval('public."Структурное подразделение_id_seq"'::regclass);


--
-- Name: Тип вакансии id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Тип вакансии" ALTER COLUMN id SET DEFAULT nextval('public."Тип вакансии_id_seq"'::regclass);


--
-- Name: Трудоустройство id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Трудоустройство" ALTER COLUMN id SET DEFAULT nextval('public."Трудоустройство_id_seq"'::regclass);


--
-- Name: Улица id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Улица" ALTER COLUMN id SET DEFAULT nextval('public."Улица_id_seq"'::regclass);


--
-- Name: Университет id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет" ALTER COLUMN id SET DEFAULT nextval('public."Университет_id_seq"'::regclass);


--
-- Name: Университет_Кандидат id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет_Кандидат" ALTER COLUMN id SET DEFAULT nextval('public."Университет_Кандидат_id_seq"'::regclass);


--
-- Name: Факультет id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Факультет" ALTER COLUMN id SET DEFAULT nextval('public."Факультет_id_seq"'::regclass);


--
-- Data for Name: Архив; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Архив" (id, "Дата перевода", "Фамилия", "Имя", "Отчество", "Операция", "id_Кандидат") FROM stdin;
\.


--
-- Data for Name: ВАКАНСИЯТИПВАКАНСИИ; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ВАКАНСИЯТИПВАКАНСИИ" (id, "int_вакансия", "int_тип_вакансии") FROM stdin;
\.


--
-- Data for Name: Вакансии; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Вакансии" (id, "Количество рабочих мест", "Ограничения по полу", "Ограничения по возрасту", "Ограничения по образованию", "Опыт работы требования", "Условие труда", "Уровень зарплаты", "id_Работодатель", "id_Тип_вакансии") FROM stdin;
\.


--
-- Data for Name: Вид мероприятия; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Вид мероприятия" (id, "Наименование мероприятия") FROM stdin;
\.


--
-- Data for Name: Город; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Город" (id, "Название города") FROM stdin;
\.


--
-- Data for Name: Договор; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Договор" (id, "id_работодатель", "дата назначения", "номер договора") FROM stdin;
\.


--
-- Data for Name: Должность; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Должность" (id, "Наименование должности") FROM stdin;
\.


--
-- Data for Name: Запись в трудовой книжке; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Запись в трудовой книжке" (id, "Номер документа основания", "Номер договора", "Год договора", "Дата документа основания", "Вид документа основания", "id_Кандидат", "id_Должность", "id_Профессия", "id_Специальность", "id_Квалификация", "id_Структурное_подразделение", "id_Вид_мероприятия", "id_Причина_увольнения") FROM stdin;
\.


--
-- Data for Name: КАНДИДАТ_ПОСОБИЕ; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."КАНДИДАТ_ПОСОБИЕ" (id, "int_кандидат", "id_пособие", "дата_назначения") FROM stdin;
\.


--
-- Data for Name: Кандидат; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Кандидат" (id, "Фамилия", "Имя", "Отчество", "Дата рождения", "Пол", "Телефон", "E-mail", "Опыт работы", "Минимальная зарплата", "Статус", "Дата регистрации", "Номер дома", "id_Город", "id_Улица", "id_Специализация") FROM stdin;
\.


--
-- Data for Name: Квалификация; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Квалификация" (id, "Уровень квалификации") FROM stdin;
\.


--
-- Data for Name: Квитанция об оплате; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Квитанция об оплате" (id, "Номер квитанции", "Год квитанции", "id_Кандидат") FROM stdin;
\.


--
-- Data for Name: Отклик на вакансию; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Отклик на вакансию" (id, "FK1_вакансия", "FK2_id_Кандидат") FROM stdin;
\.


--
-- Data for Name: Пособие; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Пособие" (id, "Величина пособия") FROM stdin;
\.


--
-- Data for Name: Причина увольнения; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Причина увольнения" (id, "Описание причины увольнения") FROM stdin;
\.


--
-- Data for Name: Профессия; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Профессия" (id, "Наименование профессии") FROM stdin;
\.


--
-- Data for Name: Работодатель; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Работодатель" (id, "Название компании", "ИНН", "Аббревиатура", "Номер дома", "Телефон отдела кадров", "E-mail компании", "Фамилия инспектора по кадрам", "Имя инспектора по кадрам", "Отчество инспектора по кадрам", "Код_по_ОК_028-2012", "id_Город", "id_Улица") FROM stdin;
\.


--
-- Data for Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА" (id, "int_кандидат", "int_специальность") FROM stdin;
\.


--
-- Data for Name: Специализация; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Специализация" (id, "Название специализации") FROM stdin;
\.


--
-- Data for Name: Специальность; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Специальность" (id, "Название специальности", "id_Факультет") FROM stdin;
\.


--
-- Data for Name: Структурное подразделение; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Структурное подразделение" (id, "Название подразделения") FROM stdin;
\.


--
-- Data for Name: Тип вакансии; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Тип вакансии" (id, "Наименование типа") FROM stdin;
\.


--
-- Data for Name: Трудоустройство; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Трудоустройство" (id, "id_договор", "id_кандидат", "дата трудоустройства", "статус") FROM stdin;
\.


--
-- Data for Name: Улица; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Улица" (id, "Название улицы") FROM stdin;
\.


--
-- Data for Name: Университет; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Университет" (id, "Название университета") FROM stdin;
\.


--
-- Data for Name: Университет_Кандидат; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Университет_Кандидат" (id, "id_Универ", "id_Кандидат", "год_окончания") FROM stdin;
\.


--
-- Data for Name: Факультет; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Факультет" (id, "Название Факультета", "id_Университет") FROM stdin;
\.


--
-- Name: Архив_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Архив_id_seq"', 1, false);


--
-- Name: ВАКАНСИЯТИПВАКАНСИИ_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."ВАКАНСИЯТИПВАКАНСИИ_id_seq"', 1, false);


--
-- Name: Вакансии_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Вакансии_id_seq"', 1, false);


--
-- Name: Вид мероприятия_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Вид мероприятия_id_seq"', 1, false);


--
-- Name: Город_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Город_id_seq"', 1, false);


--
-- Name: Договор_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Договор_id_seq"', 1, false);


--
-- Name: Должность_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Должность_id_seq"', 1, false);


--
-- Name: Запись в трудовой книжке_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Запись в трудовой книжке_id_seq"', 1, false);


--
-- Name: КАНДИДАТ_ПОСОБИЕ_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."КАНДИДАТ_ПОСОБИЕ_id_seq"', 1, false);


--
-- Name: Кандидат_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Кандидат_id_seq"', 1, false);


--
-- Name: Квалификация_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Квалификация_id_seq"', 1, false);


--
-- Name: Квитанция об оплате_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Квитанция об оплате_id_seq"', 1, false);


--
-- Name: Отклик на вакансию_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Отклик на вакансию_id_seq"', 1, false);


--
-- Name: Пособие_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Пособие_id_seq"', 1, false);


--
-- Name: Причина увольнения_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Причина увольнения_id_seq"', 1, false);


--
-- Name: Профессия_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Профессия_id_seq"', 1, false);


--
-- Name: Работодатель_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Работодатель_id_seq"', 1, false);


--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_id_seq"', 1, false);


--
-- Name: Специализация_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Специализация_id_seq"', 1, false);


--
-- Name: Специальность_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Специальность_id_seq"', 1, false);


--
-- Name: Структурное подразделение_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Структурное подразделение_id_seq"', 1, false);


--
-- Name: Тип вакансии_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Тип вакансии_id_seq"', 1, false);


--
-- Name: Трудоустройство_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Трудоустройство_id_seq"', 1, false);


--
-- Name: Улица_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Улица_id_seq"', 1, false);


--
-- Name: Университет_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Университет_id_seq"', 1, false);


--
-- Name: Университет_Кандидат_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Университет_Кандидат_id_seq"', 1, false);


--
-- Name: Факультет_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Факультет_id_seq"', 1, false);


--
-- Name: Архив Архив_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Архив"
    ADD CONSTRAINT "Архив_pkey" PRIMARY KEY (id);


--
-- Name: ВАКАНСИЯТИПВАКАНСИИ ВАКАНСИЯТИПВАКАНСИИ_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ВАКАНСИЯТИПВАКАНСИИ"
    ADD CONSTRAINT "ВАКАНСИЯТИПВАКАНСИИ_pkey" PRIMARY KEY (id);


--
-- Name: Вакансии Вакансии_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вакансии"
    ADD CONSTRAINT "Вакансии_pkey" PRIMARY KEY (id);


--
-- Name: Вид мероприятия Вид мероприятия_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вид мероприятия"
    ADD CONSTRAINT "Вид мероприятия_pkey" PRIMARY KEY (id);


--
-- Name: Вид мероприятия Вид мероприятия_Наименование ме_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вид мероприятия"
    ADD CONSTRAINT "Вид мероприятия_Наименование ме_key" UNIQUE ("Наименование мероприятия");


--
-- Name: Город Город_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Город"
    ADD CONSTRAINT "Город_pkey" PRIMARY KEY (id);


--
-- Name: Город Город_Название города_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Город"
    ADD CONSTRAINT "Город_Название города_key" UNIQUE ("Название города");


--
-- Name: Договор Договор_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Договор"
    ADD CONSTRAINT "Договор_pkey" PRIMARY KEY (id);


--
-- Name: Договор Договор_номер договора_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Договор"
    ADD CONSTRAINT "Договор_номер договора_key" UNIQUE ("номер договора");


--
-- Name: Должность Должность_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Должность"
    ADD CONSTRAINT "Должность_pkey" PRIMARY KEY (id);


--
-- Name: Должность Должность_Наименование должнос_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Должность"
    ADD CONSTRAINT "Должность_Наименование должнос_key" UNIQUE ("Наименование должности");


--
-- Name: Запись в трудовой книжке Запись в трудовой книжке_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT "Запись в трудовой книжке_pkey" PRIMARY KEY (id);


--
-- Name: КАНДИДАТ_ПОСОБИЕ КАНДИДАТ_ПОСОБИЕ_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."КАНДИДАТ_ПОСОБИЕ"
    ADD CONSTRAINT "КАНДИДАТ_ПОСОБИЕ_pkey" PRIMARY KEY (id);


--
-- Name: Кандидат Кандидат_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Кандидат"
    ADD CONSTRAINT "Кандидат_pkey" PRIMARY KEY (id);


--
-- Name: Квалификация Квалификация_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Квалификация"
    ADD CONSTRAINT "Квалификация_pkey" PRIMARY KEY (id);


--
-- Name: Квалификация Квалификация_Уровень квалифика_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Квалификация"
    ADD CONSTRAINT "Квалификация_Уровень квалифика_key" UNIQUE ("Уровень квалификации");


--
-- Name: Квитанция об оплате Квитанция об оплате_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Квитанция об оплате"
    ADD CONSTRAINT "Квитанция об оплате_pkey" PRIMARY KEY (id);


--
-- Name: Отклик на вакансию Отклик на вакансию_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Отклик на вакансию"
    ADD CONSTRAINT "Отклик на вакансию_pkey" PRIMARY KEY (id);


--
-- Name: Пособие Пособие_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Пособие"
    ADD CONSTRAINT "Пособие_pkey" PRIMARY KEY (id);


--
-- Name: Причина увольнения Причина увольнения_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Причина увольнения"
    ADD CONSTRAINT "Причина увольнения_pkey" PRIMARY KEY (id);


--
-- Name: Профессия Профессия_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Профессия"
    ADD CONSTRAINT "Профессия_pkey" PRIMARY KEY (id);


--
-- Name: Профессия Профессия_Наименование професс_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Профессия"
    ADD CONSTRAINT "Профессия_Наименование професс_key" UNIQUE ("Наименование профессии");


--
-- Name: Работодатель Работодатель_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Работодатель"
    ADD CONSTRAINT "Работодатель_pkey" PRIMARY KEY (id);


--
-- Name: Работодатель Работодатель_ИНН_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Работодатель"
    ADD CONSTRAINT "Работодатель_ИНН_key" UNIQUE ("ИНН");


--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА"
    ADD CONSTRAINT "СПЕЦИАЛЬНОСТЬ_КАНДИДАТА_pkey" PRIMARY KEY (id);


--
-- Name: Специализация Специализация_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Специализация"
    ADD CONSTRAINT "Специализация_pkey" PRIMARY KEY (id);


--
-- Name: Специализация Специализация_Название специал_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Специализация"
    ADD CONSTRAINT "Специализация_Название специал_key" UNIQUE ("Название специализации");


--
-- Name: Специальность Специальность_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Специальность"
    ADD CONSTRAINT "Специальность_pkey" PRIMARY KEY (id);


--
-- Name: Структурное подразделение Структурное под_Название подраз_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Структурное подразделение"
    ADD CONSTRAINT "Структурное под_Название подраз_key" UNIQUE ("Название подразделения");


--
-- Name: Структурное подразделение Структурное подразделение_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Структурное подразделение"
    ADD CONSTRAINT "Структурное подразделение_pkey" PRIMARY KEY (id);


--
-- Name: Тип вакансии Тип вакансии_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Тип вакансии"
    ADD CONSTRAINT "Тип вакансии_pkey" PRIMARY KEY (id);


--
-- Name: Тип вакансии Тип вакансии_Наименование типа_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Тип вакансии"
    ADD CONSTRAINT "Тип вакансии_Наименование типа_key" UNIQUE ("Наименование типа");


--
-- Name: Трудоустройство Трудоустройство_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Трудоустройство"
    ADD CONSTRAINT "Трудоустройство_pkey" PRIMARY KEY (id);


--
-- Name: Улица Улица_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Улица"
    ADD CONSTRAINT "Улица_pkey" PRIMARY KEY (id);


--
-- Name: Улица Улица_Название улицы_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Улица"
    ADD CONSTRAINT "Улица_Название улицы_key" UNIQUE ("Название улицы");


--
-- Name: Университет Университет_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет"
    ADD CONSTRAINT "Университет_pkey" PRIMARY KEY (id);


--
-- Name: Университет_Кандидат Университет_Кандидат_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет_Кандидат"
    ADD CONSTRAINT "Университет_Кандидат_pkey" PRIMARY KEY (id);


--
-- Name: Университет Университет_Название университ_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет"
    ADD CONSTRAINT "Университет_Название университ_key" UNIQUE ("Название университета");


--
-- Name: Факультет Факультет_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Факультет"
    ADD CONSTRAINT "Факультет_pkey" PRIMARY KEY (id);


--
-- Name: Отклик на вакансию fk_app_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Отклик на вакансию"
    ADD CONSTRAINT fk_app_cand FOREIGN KEY ("FK2_id_Кандидат") REFERENCES public."Кандидат"(id) ON DELETE CASCADE;


--
-- Name: Отклик на вакансию fk_app_vac; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Отклик на вакансию"
    ADD CONSTRAINT fk_app_vac FOREIGN KEY ("FK1_вакансия") REFERENCES public."Вакансии"(id) ON DELETE CASCADE;


--
-- Name: Архив fk_arch_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Архив"
    ADD CONSTRAINT fk_arch_cand FOREIGN KEY ("id_Кандидат") REFERENCES public."Кандидат"(id);


--
-- Name: Кандидат fk_cand_city; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Кандидат"
    ADD CONSTRAINT fk_cand_city FOREIGN KEY ("id_Город") REFERENCES public."Город"(id);


--
-- Name: Кандидат fk_cand_spec; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Кандидат"
    ADD CONSTRAINT fk_cand_spec FOREIGN KEY ("id_Специализация") REFERENCES public."Специализация"(id);


--
-- Name: Кандидат fk_cand_street; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Кандидат"
    ADD CONSTRAINT fk_cand_street FOREIGN KEY ("id_Улица") REFERENCES public."Улица"(id);


--
-- Name: КАНДИДАТ_ПОСОБИЕ fk_cp_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."КАНДИДАТ_ПОСОБИЕ"
    ADD CONSTRAINT fk_cp_cand FOREIGN KEY ("int_кандидат") REFERENCES public."Кандидат"(id) ON DELETE CASCADE;


--
-- Name: КАНДИДАТ_ПОСОБИЕ fk_cp_pos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."КАНДИДАТ_ПОСОБИЕ"
    ADD CONSTRAINT fk_cp_pos FOREIGN KEY ("id_пособие") REFERENCES public."Пособие"(id);


--
-- Name: Договор fk_doc_emp; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Договор"
    ADD CONSTRAINT fk_doc_emp FOREIGN KEY ("id_работодатель") REFERENCES public."Работодатель"(id);


--
-- Name: Трудоустройство fk_emp_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Трудоустройство"
    ADD CONSTRAINT fk_emp_cand FOREIGN KEY ("id_кандидат") REFERENCES public."Кандидат"(id);


--
-- Name: Работодатель fk_emp_city; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Работодатель"
    ADD CONSTRAINT fk_emp_city FOREIGN KEY ("id_Город") REFERENCES public."Город"(id);


--
-- Name: Трудоустройство fk_emp_doc; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Трудоустройство"
    ADD CONSTRAINT fk_emp_doc FOREIGN KEY ("id_договор") REFERENCES public."Договор"(id);


--
-- Name: Работодатель fk_emp_street; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Работодатель"
    ADD CONSTRAINT fk_emp_street FOREIGN KEY ("id_Улица") REFERENCES public."Улица"(id);


--
-- Name: Факультет fk_fac_univ; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Факультет"
    ADD CONSTRAINT fk_fac_univ FOREIGN KEY ("id_Университет") REFERENCES public."Университет"(id) ON DELETE CASCADE;


--
-- Name: Квитанция об оплате fk_rcp_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Квитанция об оплате"
    ADD CONSTRAINT fk_rcp_cand FOREIGN KEY ("id_Кандидат") REFERENCES public."Кандидат"(id) ON DELETE CASCADE;


--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА fk_sc_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА"
    ADD CONSTRAINT fk_sc_cand FOREIGN KEY ("int_кандидат") REFERENCES public."Кандидат"(id) ON DELETE CASCADE;


--
-- Name: СПЕЦИАЛЬНОСТЬ_КАНДИДАТА fk_sc_spec; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."СПЕЦИАЛЬНОСТЬ_КАНДИДАТА"
    ADD CONSTRAINT fk_sc_spec FOREIGN KEY ("int_специальность") REFERENCES public."Специализация"(id);


--
-- Name: Специальность fk_spec_fac; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Специальность"
    ADD CONSTRAINT fk_spec_fac FOREIGN KEY ("id_Факультет") REFERENCES public."Факультет"(id) ON DELETE CASCADE;


--
-- Name: Запись в трудовой книжке fk_tk_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_cand FOREIGN KEY ("id_Кандидат") REFERENCES public."Кандидат"(id);


--
-- Name: Запись в трудовой книжке fk_tk_dep; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_dep FOREIGN KEY ("id_Структурное_подразделение") REFERENCES public."Структурное подразделение"(id);


--
-- Name: Запись в трудовой книжке fk_tk_event; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_event FOREIGN KEY ("id_Вид_мероприятия") REFERENCES public."Вид мероприятия"(id);


--
-- Name: Запись в трудовой книжке fk_tk_pos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_pos FOREIGN KEY ("id_Должность") REFERENCES public."Должность"(id);


--
-- Name: Запись в трудовой книжке fk_tk_prof; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_prof FOREIGN KEY ("id_Профессия") REFERENCES public."Профессия"(id);


--
-- Name: Запись в трудовой книжке fk_tk_qual; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_qual FOREIGN KEY ("id_Квалификация") REFERENCES public."Квалификация"(id);


--
-- Name: Запись в трудовой книжке fk_tk_reason; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_reason FOREIGN KEY ("id_Причина_увольнения") REFERENCES public."Причина увольнения"(id);


--
-- Name: Запись в трудовой книжке fk_tk_spec; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Запись в трудовой книжке"
    ADD CONSTRAINT fk_tk_spec FOREIGN KEY ("id_Специальность") REFERENCES public."Специальность"(id);


--
-- Name: Университет_Кандидат fk_uc_cand; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет_Кандидат"
    ADD CONSTRAINT fk_uc_cand FOREIGN KEY ("id_Кандидат") REFERENCES public."Кандидат"(id) ON DELETE CASCADE;


--
-- Name: Университет_Кандидат fk_uc_univ; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Университет_Кандидат"
    ADD CONSTRAINT fk_uc_univ FOREIGN KEY ("id_Универ") REFERENCES public."Университет"(id);


--
-- Name: Вакансии fk_vac_emp; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вакансии"
    ADD CONSTRAINT fk_vac_emp FOREIGN KEY ("id_Работодатель") REFERENCES public."Работодатель"(id) ON DELETE CASCADE;


--
-- Name: Вакансии fk_vac_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Вакансии"
    ADD CONSTRAINT fk_vac_type FOREIGN KEY ("id_Тип_вакансии") REFERENCES public."Тип вакансии"(id);


--
-- Name: ВАКАНСИЯТИПВАКАНСИИ fk_vt_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ВАКАНСИЯТИПВАКАНСИИ"
    ADD CONSTRAINT fk_vt_type FOREIGN KEY ("int_тип_вакансии") REFERENCES public."Тип вакансии"(id);


--
-- Name: ВАКАНСИЯТИПВАКАНСИИ fk_vt_vac; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ВАКАНСИЯТИПВАКАНСИИ"
    ADD CONSTRAINT fk_vt_vac FOREIGN KEY ("int_вакансия") REFERENCES public."Вакансии"(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict dd7VCm2Apnp2FVnXqUShkjx5I33mHdP8DFd0jMR825i2oRVoJj6JFxfPoR5BaGW

