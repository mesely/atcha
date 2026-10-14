#!/usr/bin/env bash
# An isolated, fresh Supabase CLI stack. Never stops the user's atcha project.
set -euo pipefail
umask 077
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HERE="$ROOT/tool/local_stack"
STATE="$ROOT/tool/.stack/docker"
PROJECT="$STATE/project"
CLI="${SUPABASE_BIN:-supabase}"
mkdir -p "$STATE"

stop_mail() {
  if [[ -f "$STATE/mail.pid" ]]; then
    kill "$(cat "$STATE/mail.pid")" 2>/dev/null || true
    rm -f "$STATE/mail.pid"
  fi
}
if [[ "${1:-start}" == stop ]]; then
  "$CLI" stop --workdir "$PROJECT" --no-backup >"$STATE/stop.log" 2>&1
  stop_mail
  exit 0
fi
if [[ "${1:-start}" != start ]]; then
  echo "Usage: tool/local_stack/docker.sh [start|stop]" >&2
  exit 2
fi
command -v node >/dev/null
command -v "$CLI" >/dev/null
docker info >/dev/null
if [[ -f "$PROJECT/supabase/config.toml" ]]; then
  "$CLI" stop --workdir "$PROJECT" --no-backup >"$STATE/stop.log" 2>&1
fi
stop_mail
mkdir -p "$PROJECT/supabase"
rm -rf "$PROJECT/supabase/migrations" "$PROJECT/supabase/functions" "$PROJECT/supabase/templates" "$STATE/mail"
mkdir -p "$STATE/mail"
cp -R "$ROOT/supabase/migrations" "$ROOT/supabase/functions" "$ROOT/supabase/templates" "$PROJECT/supabase/"
# Local/hosted credentials must never be inherited by verification functions.
rm -f "$PROJECT/supabase/functions"/.env*
# The catalog seed (packs, game types) must exist before the 1.0.5 content
# migrations insert questions that reference it (questions_pack_id_fkey), as
# in production and in the PGlite chain: ship it as an early migration and
# keep an empty seed.sql.
cp "$ROOT/supabase/seed.sql" "$PROJECT/supabase/migrations/20261012003000_catalog_seed.sql"
: >"$PROJECT/supabase/seed.sql"
node "$HERE/docker_config.mjs" "$ROOT/supabase/config.toml" "$PROJECT/supabase/config.toml"

node --input-type=module - "$HERE" "$STATE" <<'JS'
import fs from 'node:fs';
import path from 'node:path';
import { spawn } from 'node:child_process';
const [here, state] = process.argv.slice(2);
const log = fs.openSync(path.join(state, 'mail.log'), 'a');
const mail = spawn(process.execPath, [path.join(here, 'mail.mjs')], {
  detached: true,
  stdio: ['ignore', log, log],
  env: { ...process.env, MAIL_DIR: path.join(state, 'mail'),
    MAIL_HTTP_PORT: '55324', MAIL_SMTP_PORT: '55325', MAIL_BIND_HOST: '0.0.0.0' },
});
fs.writeFileSync(path.join(state, 'mail.pid'), String(mail.pid));
mail.unref();
JS
echo "Starting isolated verification services (logs: tool/.stack/docker/start.log)."
if ! "$CLI" start --workdir "$PROJECT" >"$STATE/start.log" 2>&1; then
  echo "Supabase startup failed; see $STATE/start.log" >&2
  exit 1
fi
"$CLI" status --workdir "$PROJECT" -o json >"$STATE/status.json" 2>"$STATE/status.log"
node --input-type=module - "$STATE" <<'JS'
import fs from 'node:fs';
import path from 'node:path';
const state = process.argv[2];
const status = JSON.parse(fs.readFileSync(path.join(state, 'status.json'), 'utf8'));
for (const key of ['API_URL', 'ANON_KEY', 'SERVICE_ROLE_KEY', 'DB_URL']) {
  if (!status[key]) throw new Error(`Missing Supabase status field ${key}`);
}
fs.writeFileSync(path.join(state, 'env'), [
  `SUPABASE_URL=${status.API_URL}`,
  `SUPABASE_ANON_KEY=${status.ANON_KEY}`,
  `SUPABASE_SERVICE_ROLE_KEY=${status.SERVICE_ROLE_KEY}`,
  `DATABASE_URL=${status.DB_URL}`,
  'MAIL_URL=http://127.0.0.1:55324',
  `MAIL_DIR=${path.join(state, 'mail')}`,
  'STORAGE_MODE=api',
  'FUNCTIONS_MODE=deno',
  '',
].join('\n'), { mode: 0o600 });
JS
curl -fsS --max-time 5 http://127.0.0.1:55324/health >/dev/null
# Cold Auth template loads and edge-runtime compilation may exceed one request
# during startup. Every retry repeats the complete real-service proof.
for attempt in 1 2 3; do
  if node "$HERE/verify.mjs" "$STATE/env"; then
    echo "Fresh stack ready. Use ATCHA_STACK_ENV=$STATE/env for backend and Flutter E2E tests."
    # DEV ONLY: the local test couple (docs/dev-test-couple.md).
    if [[ "${ATCHA_SKIP_DEV_COUPLE:-}" != 1 ]]; then
      node "$HERE/seed_dev_couple.mjs" "$STATE/env" ||
        echo "Dev couple seed failed (the stack itself is fine); rerun: node tool/local_stack/seed_dev_couple.mjs" >&2
    fi
    exit 0
  fi
  echo "Live readiness attempt $attempt failed; services may still be warming."
  sleep 1
done
echo 'Live service verification failed after three attempts.' >&2
exit 1
