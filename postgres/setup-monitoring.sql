-- One-time setup on the target Postgres (any host / container).
-- Prefer: ./postgres/setup-monitoring.sh  (подставит пароль из .env)
--
-- Prerequisites:
-- 1. postgresql.conf:
--      shared_preload_libraries = 'pg_stat_statements'
--      pg_stat_statements.track = all
--      pg_stat_statements.max = 10000
-- 2. Restart Postgres after changing shared_preload_libraries
-- 3. pg_hba.conf: allow connections from Docker to role postgres_exporter, e.g.
--      host  all  postgres_exporter  172.16.0.0/12  scram-sha-256
--      host  all  postgres_exporter  127.0.0.1/32   scram-sha-256

CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '${POSTGRES_EXPORTER_USER}') THEN
    CREATE ROLE ${POSTGRES_EXPORTER_USER} LOGIN PASSWORD '${POSTGRES_EXPORTER_PASSWORD}';
  END IF;
END
$$;

GRANT pg_monitor TO ${POSTGRES_EXPORTER_USER};
GRANT SELECT ON pg_stat_statements TO ${POSTGRES_EXPORTER_USER};
