-- =============================================================================
-- ЛР7. Безопасное дополнение существующей БД "hr-agency"
-- =============================================================================
-- Этот скрипт НЕ удаляет и НЕ изменяет таблицы предметной области.
-- Он только добавляет служебные таблицы авторизации и аудита.
--
-- Запуск:
--   psql -d hr-agency -f Database/hr_agency_auth.sql
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS app_role (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(30) NOT NULL UNIQUE,
    title       VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS app_user (
    id            SERIAL PRIMARY KEY,
    username      VARCHAR(50) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name     VARCHAR(150) NOT NULL,
    role_id       INTEGER NOT NULL REFERENCES app_role(id),
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    last_login    TIMESTAMP
);

CREATE TABLE IF NOT EXISTS audit_log (
    id          BIGSERIAL PRIMARY KEY,
    user_id     INTEGER,
    action      VARCHAR(50) NOT NULL,
    details     TEXT,
    created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

INSERT INTO app_role (name, title) VALUES
    ('admin',   'Администратор'),
    ('manager', 'Менеджер по персоналу'),
    ('viewer',  'Наблюдатель')
ON CONFLICT (name) DO NOTHING;

-- Тестовые пользователи. Пароль у всех: password123
-- Хэш вычисляется pgcrypto (bcrypt), в открытом виде пароль не хранится.
INSERT INTO app_user (username, password_hash, full_name, role_id)
SELECT v.username, crypt(v.password, gen_salt('bf')), v.full_name, r.id
FROM (VALUES
    ('admin',   'password123', 'Администратор системы'),
    ('manager', 'password123', 'Менеджер по персоналу'),
    ('viewer',  'password123', 'Наблюдатель')
) AS v(username, password, full_name)
JOIN app_role r ON r.name = v.username
ON CONFLICT (username) DO NOTHING;

-- Если пользователи уже были созданы ранее, пароли не перезаписываются.
