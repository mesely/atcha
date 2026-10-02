#!/usr/bin/env bash
# Starts a local Supabase-compatible stack (Postgres + GoTrue + PostgREST +
# gateway) and applies supabase/migrations and supabase/seed.sql.
#
#   tool/local_stack/start.sh          # fresh database, start services
#   tool/local_stack/start.sh stop     # stop services
#
# Email: GoTrue delivers through SMTP to tool/local_stack/mail.mjs, a mail
# catcher on 127.0.0.1:54325 (SMTP) / :54324 (HTTP). It serves the real
# supabase/templates/*.html to GoTrue and keeps every message under
# tool/.stack/mail/. The latest sign-in code for an address:
#   tool/local_stack/latest_code.sh someone@example.com
#
# Requires: Postgres 16 server on :5432 (superuser postgres/postgres), node,
# and the GoTrue + PostgREST binaries in $STACK_BIN (default /opt/stack).
# Optional: the Supabase Storage API (supabase/storage-api, a Node app) in
# $STACK_BIN/storage. With it, /storage/v1 serves real uploads, signed URLs
# and the storage RLS policies; without it, a SQL stub of the storage schema
# keeps the migrations applicable (policies then checked in SQL only).
# Optional: Deno. With it, the real verify-purchase edge function serves
# /functions/v1/verify-purchase (no store credentials: it must refuse with
# 503 store_not_configured, which the E2E suite checks).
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
  for p in gotrue postgrest gateway mail storage functions; do
    if [[ -f "$STATE/$p.pid" ]]; then kill "$(cat "$STATE/$p.pid")" 2>/dev/null || true; rm -f "$STATE/$p.pid"; fi
  done
  pkill -x postgrest 2>/dev/null || true
  pkill -x auth 2>/dev/null || true
  fuser -k -n tcp 54321 >/dev/null 2>&1 || true
  fuser -k -n tcp 54324 >/dev/null 2>&1 || true
  fuser -k -n tcp 54325 >/dev/null 2>&1 || true
  fuser -k -n tcp "${STORAGE_PORT:-5000}" >/dev/null 2>&1 || true
  fuser -k -n tcp 8000 >/dev/null 2>&1 || true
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
# Email codes (signInWithOtp + verifyOTP) go to the local mail catcher,
# rendered from the same templates supabase/config.toml points at.
MAIL_HTTP="http://127.0.0.1:${MAIL_HTTP_PORT:-54324}"
export GOTRUE_SMTP_HOST=127.0.0.1
export GOTRUE_SMTP_PORT="${MAIL_SMTP_PORT:-54325}"
export GOTRUE_SMTP_USER=""
export GOTRUE_SMTP_PASS=""
export GOTRUE_SMTP_ADMIN_EMAIL="no-reply@atcha.local"
export GOTRUE_SMTP_SENDER_NAME="ATCHA"
# Production waits 60 s between emails to one address; tests resend sooner.
export GOTRUE_SMTP_MAX_FREQUENCY="${ATCHA_SMTP_MAX_FREQUENCY:-1s}"
export GOTRUE_MAILER_OTP_LENGTH=6
export GOTRUE_MAILER_OTP_EXP=3600
export GOTRUE_MAILER_TEMPLATES_MAGIC_LINK="$MAIL_HTTP/templates/magic_link.html"
export GOTRUE_MAILER_TEMPLATES_CONFIRMATION="$MAIL_HTTP/templates/confirmation.html"
export GOTRUE_MAILER_SUBJECTS_MAGIC_LINK="ATCHA giriş kodun"
export GOTRUE_MAILER_SUBJECTS_CONFIRMATION="ATCHA doğrulama kodun"
(cd "$STACK_BIN" && ./auth migrate >"$STATE/gotrue-migrate.log" 2>&1)
$PSQL -d $DB -f "$HERE/post_auth.sql"

ANON_KEY="$(node "$HERE/jwt.mjs" "$JWT_SECRET" anon)"
SERVICE_KEY="$(node "$HERE/jwt.mjs" "$JWT_SECRET" service_role)"
STORAGE_PORT="${STORAGE_PORT:-5000}"
if [[ -f "$STACK_BIN/storage/dist/start/server.js" ]]; then
  # The real Storage API runs its own migrations (storage schema, RLS on
  # storage.objects) on boot; ours (buckets + policies) need them first.
  rm -rf "$STATE/storage" && mkdir -p "$STATE/storage"
  (cd "$STACK_BIN/storage" && exec env -i PATH="$PATH" HOME="$HOME" NODE_ENV=production \
    ANON_KEY="$ANON_KEY" SERVICE_KEY="$SERVICE_KEY" AUTH_JWT_SECRET="$JWT_SECRET" PGRST_JWT_SECRET="$JWT_SECRET" \
    DATABASE_URL="postgres://supabase_storage_admin:storage_admin@127.0.0.1:5432/$DB" DB_INSTALL_ROLES=false \
    DATABASE_SEARCH_PATH=storage,public,extensions DB_SEARCH_PATH=storage,public,extensions \
    STORAGE_BACKEND=file FILE_STORAGE_BACKEND_PATH="$STATE/storage" STORAGE_FILE_BACKEND_PATH="$STATE/storage" \
    TENANT_ID=stub REGION=local GLOBAL_S3_BUCKET=stub FILE_SIZE_LIMIT=52428800 \
    SERVER_PORT="$STORAGE_PORT" PORT="$STORAGE_PORT" SERVER_HOST=127.0.0.1 \
    nohup node dist/start/server.js </dev/null >"$STATE/storage.log" 2>&1) </dev/null >/dev/null 2>&1 &
  echo $! >"$STATE/storage.pid"
  for i in $(seq 1 100); do
    curl -sf --max-time 2 -o /dev/null "http://127.0.0.1:$STORAGE_PORT/status" && break
    sleep 0.3
  done
  curl -sf --max-time 2 -o /dev/null "http://127.0.0.1:$STORAGE_PORT/status" || { echo "Storage API failed to start; see $STATE/storage.log" >&2; exit 1; }
  $PSQL -d $DB -f "$HERE/storage_grants.sql"
  STORAGE_MODE=api
else
  $PSQL -d $DB -f "$HERE/storage_stub.sql"
  STORAGE_MODE=stub
fi

for f in "$ROOT"/supabase/migrations/*.sql; do $PSQL -d $DB -f "$f"; done
# ATCHA_SKIP_SEED=1 skips seed.sql (backend_test brings its own fixtures).
if [[ -f "$ROOT/supabase/seed.sql" && "${ATCHA_SKIP_SEED:-0}" != "1" ]]; then $PSQL -d $DB -f "$ROOT/supabase/seed.sql"; fi
$PSQL -d $DB -c "notify pgrst, 'reload schema'"

rm -rf "$STATE/mail" && mkdir -p "$STATE/mail"
nohup node "$HERE/mail.mjs" </dev/null >"$STATE/mail.log" 2>&1 &
echo $! >"$STATE/mail.pid"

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
FUNCTIONS_MODE=none
if command -v deno >/dev/null 2>&1; then
  # Deno.serve listens on :8000. Same env the hosted function gets.
  (cd "$ROOT/supabase/functions" && exec env SUPABASE_URL=http://127.0.0.1:54321 \
    SUPABASE_ANON_KEY="$ANON_KEY" SUPABASE_SERVICE_ROLE_KEY="$SERVICE_KEY" \
    nohup deno run --allow-net --allow-env --allow-read verify-purchase/index.ts \
    </dev/null >"$STATE/functions.log" 2>&1) </dev/null >/dev/null 2>&1 &
  echo $! >"$STATE/functions.pid"
  FUNCTIONS_MODE=deno
fi
STORAGE_PORT="$STORAGE_PORT" nohup node "$HERE/gateway.mjs" </dev/null >"$STATE/gateway.log" 2>&1 &
echo $! >"$STATE/gateway.pid"

cat >"$STATE/env" <<ENV
SUPABASE_URL=http://127.0.0.1:54321
SUPABASE_ANON_KEY=$ANON_KEY
SUPABASE_SERVICE_ROLE_KEY=$SERVICE_KEY
DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/$DB
MAIL_URL=$MAIL_HTTP
MAIL_DIR=$STATE/mail
STORAGE_MODE=$STORAGE_MODE
FUNCTIONS_MODE=$FUNCTIONS_MODE
ENV
for i in $(seq 1 50); do
  if curl -sf --max-time 2 http://127.0.0.1:54321/auth/v1/health >/dev/null && curl -sf --max-time 2 -o /dev/null http://127.0.0.1:54321/rest/v1/ -H "apikey: $ANON_KEY" -H "Authorization: Bearer $ANON_KEY" && curl -sf --max-time 2 -o /dev/null "$MAIL_HTTP/health"; then
    if [[ "$FUNCTIONS_MODE" == deno ]]; then
      for j in $(seq 1 100); do
        curl -s --max-time 2 -o /dev/null http://127.0.0.1:8000/ && break
        sleep 0.3
      done
    fi
    echo "Local stack ready. Environment written to tool/.stack/env"; exit 0
  fi
  sleep 0.3
done
echo "Stack failed to start; see $STATE/*.log" >&2; exit 1
