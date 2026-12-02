#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="${ROOT}/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing ${ENV_FILE}. Run: cp .env.example .env" >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

: "${POSTGRES_EXPORTER_USER:=postgres_exporter}"
: "${POSTGRES_EXPORTER_PASSWORD:?set POSTGRES_EXPORTER_PASSWORD in .env}"

export POSTGRES_EXPORTER_USER POSTGRES_EXPORTER_PASSWORD

SQL="$(envsubst '${POSTGRES_EXPORTER_USER} ${POSTGRES_EXPORTER_PASSWORD}' < "${ROOT}/postgres/setup-monitoring.sql")"

if [[ "${1:-}" == "--print" ]]; then
  printf '%s\n' "$SQL"
  exit 0
fi

if [[ -n "${POSTGRES_CONTAINER:-}" ]]; then
  printf '%s\n' "$SQL" | docker exec -i "$POSTGRES_CONTAINER" psql -U "${POSTGRES_ADMIN_USER:-postgres}" -d "${POSTGRES_DB:-postgres}"
elif command -v psql >/dev/null 2>&1; then
  printf '%s\n' "$SQL" | psql -U "${POSTGRES_ADMIN_USER:-postgres}" -d "${POSTGRES_DB:-postgres}" -h "${POSTGRES_ADMIN_HOST:-127.0.0.1}" -p "${POSTGRES_PORT:-5432}"
else
  echo "psql not found. Either install it, or run with POSTGRES_CONTAINER=<name>:" >&2
  echo "  POSTGRES_CONTAINER=my-postgres ./postgres/setup-monitoring.sh" >&2
  exit 1
fi
