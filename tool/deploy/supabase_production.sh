#!/usr/bin/env bash
# Deploys the Atcha backend (supabase/) to a hosted Supabase project.
#
#   tool/deploy/supabase_production.sh <project-ref>
#
# Run it yourself, in your own terminal: it uses your `supabase login`
# session and asks for the database password interactively. Nothing it asks
# for is written to the repository.
#
# Steps (each one asks before it changes the hosted project):
#   1. link the project
#   2. show pending migrations (dry run), then apply them with the content
#      seed (game types, packs, questions: the app needs them)
#   3. deploy the four edge functions (verify_jwt per supabase/config.toml)
#   4. optionally set CRON_SECRET (push-dispatch / media-janitor jobs)
#
# Auth (SMTP, email templates, redirect URLs) is configured in the
# dashboard: see docs/production-deploy.md. This script never runs
# `supabase config push` (the local config enables test-only settings).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

REF="${1:-}"
if [[ ! "$REF" =~ ^[a-z]{20}$ ]]; then
  echo "Usage: $0 <project-ref>   (20 lowercase letters, from the project URL)" >&2
  exit 2
fi

ask() {
  local reply
  read -r -p "$1 [y/N] " reply
  [[ "$reply" == y || "$reply" == Y ]]
}

command -v supabase >/dev/null || { echo "Install the Supabase CLI first." >&2; exit 1; }
if ! supabase projects list >/dev/null 2>&1; then
  echo "Not logged in. Run: supabase login" >&2
  exit 1
fi

echo "== 1/4 Link $REF"
supabase link --project-ref "$REF"

echo "== 2/4 Database"
supabase db push --linked --include-seed --dry-run
if ask "Apply these migrations and the content seed to $REF?"; then
  supabase db push --linked --include-seed
fi

echo "== 3/4 Edge functions"
for fn in verify-purchase store-notifications push-dispatch media-janitor; do
  if ask "Deploy $fn?"; then
    supabase functions deploy "$fn" --project-ref "$REF" --use-api
  fi
done

echo "== 4/4 Secrets"
echo "Store, FCM and Apple/Google credentials are post-MVP: without them"
echo "verify-purchase refuses (503) and no premium is ever granted."
if ask "Generate and set CRON_SECRET now (needed only for scheduled push / media cleanup)?"; then
  secret="$(openssl rand -hex 32)"
  supabase secrets set --project-ref "$REF" CRON_SECRET="$secret" >/dev/null
  echo "CRON_SECRET set. Also store the same value in Vault (SQL editor):"
  echo "  select vault.create_secret('<the value>', 'atcha_cron_secret');"
  echo "  select vault.create_secret('https://$REF.supabase.co/functions/v1', 'atcha_functions_url');"
  echo "The value is shown once here; it is not saved anywhere by this script:"
  echo "  $secret"
fi

cat <<EOF

Done. Next:
  * Dashboard → Authentication: SMTP, templates, URLs (docs/production-deploy.md)
  * Client values (safe for the app): Project Settings → API →
      SUPABASE_URL=https://$REF.supabase.co
      SUPABASE_ANON_KEY=<anon / publishable key>
    into tool/deploy/client.env (gitignored)
  * Smoke test:  SUPABASE_SERVICE_ROLE_KEY=... node tool/deploy/hosted_smoke.mjs tool/deploy/client.env
  * App:         tool/deploy/build_clients.sh
EOF
