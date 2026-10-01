#!/usr/bin/env bash
# Starts a local Supabase-compatible stack (Postgres + GoTrue + PostgREST +
# gateway) and applies supabase/migrations and supabase/seed.sql.
#
#   tool/local_stack/start.sh          # fresh database, start services
#   tool/local_stack/start.sh stop     # stop services
#
# Requires: Postgres 16 server on :5432 (superuser postgres/postgres), node,
# and the GoTrue + PostgREST binaries in $STACK_BIN (default /opt/stack).
set -euo pipefail
shopt -s nullglob
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HERE="$ROOT/tool/local_stack"
STATE="$ROOT/tool/.stack"
STACK_BIN="${STACK_BIN:-/opt/stack}"
DB=atcha
JWT_SECRET="local-only-jwt-secret-with-at-least-32-characters"
export PGPASSWORD=postgres
PSQL="psql -h 127.0.0.1 -U postgres -v ON_ERROR_STOP=1 -q"

stop() {
  for p in gotrue postgrest gateway; do
    if [[ -f "$STATE/$p.pid" ]]; then kill "$(cat "$STATE/$p.pid")" 2>/dev/null || true; rm -f "$STATE/$p.pid"; fi
  done
  pkill -x postgrest 2>/dev/null || true
  pkill -x auth 2>/dev/null || true
  fuser -k -n tcp 54321 >/dev/null 2>&1 || true
  sleep 0.5
}
if [[ "${1:-}" == "stop" ]]; then stop; exit 0; fi

stop
mkdir -p "$STATE"
$PSQL -d postgres -c "drop database if exists $DB with (force)" -c "create database $DB"
$PSQL -d $DB -f "$HERE/bootstrap.sql" 2>&1 | grep -v NOTICE || true

export GOTRUE_DB_DRIVER=postgres
export DATABASE_URL="postgres://supabase_auth_admin:auth_admin@127.0.0.1:5432/$DB?sslmode=disable"
export GOTRUE_DB_MIGRATIONS_PATH="$STACK_BIN"
export API_EXTERNAL_URL="http://127.0.0.1:54321/auth/v1"
export GOTRUE_SITE_URL="atcha://auth"
export GOTRUE_JWT_SECRET="$JWT_SECRET"
export GOTRUE_JWT_EXP=3600
export GOTRUE_JWT_AUD=authenticated
export GOTRUE_JWT_DEFAULT_GROUP_NAME=authenticated
export GOTRUE_JWT_ADMIN_ROLES=service_role
export GOTRUE_API_HOST=127.0.0.1
export PORT=9999
export GOTRUE_DISABLE_SIGNUP=false
export GOTRUE_EXTERNAL_EMAIL_ENABLED=true
export GOTRUE_MAILER_AUTOCONFIRM=true
export GOTRUE_RATE_LIMIT_EMAIL_SENT=1000
export GOTRUE_LOG_LEVEL=warn
(cd "$STACK_BIN" && ./auth migrate >"$STATE/gotrue-migrate.log" 2>&1)
$PSQL -d $DB -f "$HERE/post_auth.sql"

for f in "$ROOT"/supabase/migrations/*.sql; do $PSQL -d $DB -f "$f"; done
# ATCHA_SKIP_SEED=1 skips seed.sql (backend_test brings its own fixtures).
if [[ -f "$ROOT/supabase/seed.sql" && "${ATCHA_SKIP_SEED:-0}" != "1" ]]; then $PSQL -d $DB -f "$ROOT/supabase/seed.sql"; fi
$PSQL -d $DB -c "notify pgrst, 'reload schema'"

# exec + redirect so no subshell keeps the caller's stdout open (piping
# start.sh into another command would otherwise never see EOF).
(cd "$STACK_BIN" && exec nohup ./auth serve </dev/null >"$STATE/gotrue.log" 2>&1) </dev/null >/dev/null 2>&1 &
echo $! >"$STATE/gotrue.pid"

export PGRST_DB_URI="postgres://authenticator:authenticator@127.0.0.1:5432/$DB"
export PGRST_DB_SCHEMAS=public
export PGRST_DB_ANON_ROLE=anon
export PGRST_JWT_SECRET="$JWT_SECRET"
export PGRST_SERVER_PORT=3000
export PGRST_SERVER_HOST=127.0.0.1
export PGRST_DB_EXTRA_SEARCH_PATH=public,extensions
nohup "$STACK_BIN/postgrest" </dev/null >"$STATE/postgrest.log" 2>&1 &
echo $! >"$STATE/postgrest.pid"
nohup node "$HERE/gateway.mjs" </dev/null >"$STATE/gateway.log" 2>&1 &
echo $! >"$STATE/gateway.pid"

ANON_KEY="$(node "$HERE/jwt.mjs" "$JWT_SECRET" anon)"
SERVICE_KEY="$(node "$HERE/jwt.mjs" "$JWT_SECRET" service_role)"
cat >"$STATE/env" <<ENV
SUPABASE_URL=http://127.0.0.1:54321
SUPABASE_ANON_KEY=$ANON_KEY
SUPABASE_SERVICE_ROLE_KEY=$SERVICE_KEY
DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/$DB
ENV
for i in $(seq 1 50); do
  if curl -sf --max-time 2 http://127.0.0.1:54321/auth/v1/health >/dev/null && curl -sf --max-time 2 -o /dev/null http://127.0.0.1:54321/rest/v1/ -H "apikey: $ANON_KEY" -H "Authorization: Bearer $ANON_KEY"; then
    echo "Local stack ready. Environment written to tool/.stack/env"; exit 0
  fi
  sleep 0.3
done
echo "Stack failed to start; see $STATE/*.log" >&2; exit 1
