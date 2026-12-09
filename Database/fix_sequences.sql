-- =============================================================================
-- Синхронизация SERIAL-последовательностей с реальными id в таблицах.
-- Нужно после ручного импорта данных с явными id, иначе INSERT через
-- приложение может получить duplicate key value violates unique constraint.
--
-- Запуск:
--   psql -d hr-agency -f Database/fix_sequences.sql
-- =============================================================================
DO $$
DECLARE
    r record;
    seq text;
    maxid bigint;
BEGIN
    FOR r IN
        SELECT c.relname AS tab
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public' AND c.relkind = 'r'
          AND EXISTS (
              SELECT 1 FROM information_schema.columns col
              WHERE col.table_schema = 'public'
                AND col.table_name = c.relname
                AND col.column_name = 'id'
          )
    LOOP
        seq := pg_get_serial_sequence(quote_ident(r.tab), 'id');
        IF seq IS NOT NULL THEN
            EXECUTE format('SELECT COALESCE(MAX(id), 0) FROM %I', r.tab) INTO maxid;
            IF maxid > 0 THEN
                PERFORM setval(seq, maxid, true);
            ELSE
                PERFORM setval(seq, 1, false);
            END IF;
        END IF;
    END LOOP;
END $$;
