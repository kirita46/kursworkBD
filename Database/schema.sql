-- LR7: Cadet Agency database schema (PostgreSQL)
-- Requires PostgreSQL 14+
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Drop in dependency order
DROP TABLE IF EXISTS audit_log CASCADE;
DROP TABLE IF EXISTS app_user CASCADE;
DROP TABLE IF EXISTS app_role CASCADE;
DROP TABLE IF EXISTS employment CASCADE;
DROP TABLE IF EXISTS job_application CASCADE;
DROP TABLE IF EXISTS contract CASCADE;
DROP TABLE IF EXISTS vacancy CASCADE;
DROP TABLE IF EXISTS receipt CASCADE;
DROP TABLE IF EXISTS benefit_payment CASCADE;
DROP TABLE IF EXISTS work_record CASCADE;
DROP TABLE IF EXISTS archive_record CASCADE;
DROP TABLE IF EXISTS candidate CASCADE;
DROP TABLE IF EXISTS employer CASCADE;
DROP TABLE IF EXISTS specialty CASCADE;
DROP TABLE IF EXISTS faculty CASCADE;
DROP TABLE IF EXISTS university CASCADE;
DROP TABLE IF EXISTS city CASCADE;
DROP TABLE IF EXISTS street CASCADE;
DROP TABLE IF EXISTS specialization CASCADE;
DROP TABLE IF EXISTS vacancy_type CASCADE;
DROP TABLE IF EXISTS profession CASCADE;
DROP TABLE IF EXISTS position_ref CASCADE;
DROP TABLE IF EXISTS qualification CASCADE;
DROP TABLE IF EXISTS department CASCADE;
DROP TABLE IF EXISTS event_type CASCADE;
DROP TABLE IF EXISTS dismissal_reason CASCADE;

-- Reference tables
CREATE TABLE city (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE street (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE specialization (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE vacancy_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE
);
CREATE TABLE profession (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE position_ref (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE qualification (
    id SERIAL PRIMARY KEY,
    level VARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE department (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE event_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE dismissal_reason (
    id SERIAL PRIMARY KEY,
    description TEXT NOT NULL
);
CREATE TABLE university (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE
);
CREATE TABLE faculty (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    university_id INT NOT NULL REFERENCES university(id) ON DELETE CASCADE,
    UNIQUE(name, university_id)
);
CREATE TABLE specialty (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    faculty_id INT NOT NULL REFERENCES faculty(id) ON DELETE CASCADE,
    UNIQUE(name, faculty_id)
);

-- Main entities
CREATE TABLE employer (
    id SERIAL PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    inn VARCHAR(12) NOT NULL UNIQUE CHECK (inn ~ '^[0-9]{10,12}$'),
    abbreviation VARCHAR(30) NOT NULL,
    house_number VARCHAR(20) NOT NULL,
    hr_phone VARCHAR(30) NOT NULL,
    company_email VARCHAR(150) NOT NULL CHECK (company_email LIKE '%@%.%'),
    inspector_last_name VARCHAR(100) NOT NULL,
    inspector_first_name VARCHAR(100) NOT NULL,
    inspector_middle_name VARCHAR(100),
    ok_code VARCHAR(30) NOT NULL,
    city_id INT NOT NULL REFERENCES city(id),
    street_id INT NOT NULL REFERENCES street(id)
);

CREATE TABLE candidate (
    id SERIAL PRIMARY KEY,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    birth_date DATE NOT NULL CHECK (birth_date <= CURRENT_DATE - INTERVAL '14 years'),
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('Мужской','Женский')),
    phone VARCHAR(30) NOT NULL,
    email VARCHAR(150) NOT NULL CHECK (email LIKE '%@%.%'),
    work_experience TEXT,
    min_salary NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (min_salary >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'основной' CHECK (status IN ('основной','устроенный','удаленный')),
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    house_number VARCHAR(20) NOT NULL,
    city_id INT NOT NULL REFERENCES city(id),
    street_id INT NOT NULL REFERENCES street(id),
    specialization_id INT REFERENCES specialization(id)
);

CREATE TABLE contract (
    id SERIAL PRIMARY KEY,
    contract_number VARCHAR(30) NOT NULL,
    contract_year INT NOT NULL CHECK (contract_year BETWEEN 2000 AND 2100),
    contract_date DATE NOT NULL DEFAULT CURRENT_DATE,
    employer_id INT NOT NULL REFERENCES employer(id) ON DELETE CASCADE,
    fee_amount NUMERIC(12,2) CHECK (fee_amount IS NULL OR fee_amount >= 0),
    UNIQUE(contract_number, contract_year)
);

CREATE TABLE vacancy (
    id SERIAL PRIMARY KEY,
    employer_id INT NOT NULL REFERENCES employer(id) ON DELETE CASCADE,
    contract_id INT REFERENCES contract(id) ON DELETE SET NULL,
    vacancy_type_id INT REFERENCES vacancy_type(id),
    profession_id INT REFERENCES profession(id),
    position_id INT REFERENCES position_ref(id),
    workplaces_count INT NOT NULL DEFAULT 1 CHECK (workplaces_count > 0),
    gender_restriction VARCHAR(20) NOT NULL DEFAULT 'Нет',
    age_restriction VARCHAR(100),
    education_restriction VARCHAR(200),
    experience_requirement TEXT,
    work_conditions TEXT,
    salary_level NUMERIC(12,2) CHECK (salary_level IS NULL OR salary_level >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE job_application (
    id SERIAL PRIMARY KEY,
    candidate_id INT NOT NULL REFERENCES candidate(id) ON DELETE CASCADE,
    vacancy_id INT REFERENCES vacancy(id) ON DELETE SET NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    desired_position VARCHAR(150),
    desired_salary NUMERIC(12,2) CHECK (desired_salary IS NULL OR desired_salary >= 0),
    status VARCHAR(30) NOT NULL DEFAULT 'на рассмотрении'
);

CREATE TABLE receipt (
    id SERIAL PRIMARY KEY,
    receipt_number VARCHAR(30) NOT NULL,
    receipt_year INT NOT NULL CHECK (receipt_year BETWEEN 2000 AND 2100),
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
    candidate_id INT NOT NULL REFERENCES candidate(id) ON DELETE CASCADE,
    UNIQUE(receipt_number, receipt_year)
);

CREATE TABLE benefit_payment (
    id SERIAL PRIMARY KEY,
    candidate_id INT NOT NULL REFERENCES candidate(id) ON DELETE CASCADE,
    amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
    assigned_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE employment (
    id SERIAL PRIMARY KEY,
    candidate_id INT NOT NULL REFERENCES candidate(id),
    vacancy_id INT REFERENCES vacancy(id) ON DELETE SET NULL,
    contract_id INT REFERENCES contract(id) ON DELETE SET NULL,
    employment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    dismissal_date DATE,
    fee_paid BOOLEAN NOT NULL DEFAULT FALSE,
    note TEXT
);

CREATE TABLE work_record (
    id SERIAL PRIMARY KEY,
    candidate_id INT NOT NULL REFERENCES candidate(id) ON DELETE CASCADE,
    employer_id INT REFERENCES employer(id) ON DELETE SET NULL,
    position_id INT REFERENCES position_ref(id),
    profession_id INT REFERENCES profession(id),
    qualification_id INT REFERENCES qualification(id),
    department_id INT REFERENCES department(id),
    event_type_id INT REFERENCES event_type(id),
    dismissal_reason_id INT REFERENCES dismissal_reason(id),
    document_number VARCHAR(50),
    document_date DATE,
    document_type VARCHAR(100),
    hire_date DATE,
    dismissal_date DATE,
    transfer_date DATE,
    work_place VARCHAR(200)
);

CREATE TABLE archive_record (
    id SERIAL PRIMARY KEY,
    candidate_id INT REFERENCES candidate(id) ON DELETE SET NULL,
    candidate_fio VARCHAR(300) NOT NULL,
    transfer_date DATE NOT NULL DEFAULT CURRENT_DATE,
    transferred_by VARCHAR(150) NOT NULL,
    reason TEXT
);

-- Auth / RBAC
CREATE TABLE app_role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE app_user (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(200) NOT NULL,
    role_id INT NOT NULL REFERENCES app_role(id),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP
);

CREATE TABLE audit_log (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES app_user(id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    details TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_candidate_fio ON candidate(last_name, first_name, middle_name);
CREATE INDEX idx_candidate_status ON candidate(status);
CREATE INDEX idx_vacancy_employer ON vacancy(employer_id);
CREATE INDEX idx_contract_employer ON contract(employer_id);
CREATE INDEX idx_employment_candidate ON employment(candidate_id);
CREATE INDEX idx_receipt_candidate ON receipt(candidate_id);
CREATE INDEX idx_audit_created ON audit_log(created_at DESC);
