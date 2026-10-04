#!/usr/bin/env bash
# Builds the private-test clients against a hosted Supabase project.
#
#   tool/deploy/build_clients.sh [apk|web|all]     (default: all)
#
# Reads tool/deploy/client.env (gitignored):
#   SUPABASE_URL=https://<ref>.supabase.co
#   SUPABASE_ANON_KEY=<anon / publishable key>
#
# Only these two public client values reach the app. The script refuses a
# service-role / secret key, and an http:// URL (release builds need TLS).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
ENV_FILE="${ATCHA_CLIENT_ENV:-tool/deploy/client.env}"
what="${1:-all}"

[[ -f "$ENV_FILE" ]] || { echo "Missing $ENV_FILE (see tool/deploy/client.env.example)" >&2; exit 1; }
SUPABASE_URL="$(grep -E '^SUPABASE_URL=' "$ENV_FILE" | cut -d= -f2-)"
SUPABASE_ANON_KEY="$(grep -E '^SUPABASE_ANON_KEY=' "$ENV_FILE" | cut -d= -f2-)"
[[ "$SUPABASE_URL" == https://* ]] || { echo "SUPABASE_URL must be https://…" >&2; exit 1; }
[[ -n "$SUPABASE_ANON_KEY" ]] || { echo "SUPABASE_ANON_KEY is empty" >&2; exit 1; }

# Never ship a server key: new-style secret keys, or a JWT whose role is
# service_role.
if [[ "$SUPABASE_ANON_KEY" == sb_secret_* ]]; then
  echo "Refusing: that is a secret key. Use the anon / publishable key." >&2
  exit 1
fi
role="$(python3 - "$SUPABASE_ANON_KEY" <<'PY'
import base64, json, sys
parts = sys.argv[1].split('.')
if len(parts) != 3:
    print('opaque'); sys.exit()
pad = parts[1] + '=' * (-len(parts[1]) % 4)
print(json.loads(base64.urlsafe_b64decode(pad)).get('role', ''))
PY
)"
if [[ "$role" == service_role ]]; then
  echo "Refusing: that key has role service_role. Use the anon key." >&2
  exit 1
fi

defines=(--dart-define=SUPABASE_URL="$SUPABASE_URL" --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY")

if [[ "$what" == apk || "$what" == all ]]; then
  if [[ ! -f android/key.properties ]]; then
    echo "note: android/key.properties not found; the APK is signed with the debug key"
    echo "      (fine for private sideloading; see docs/production-deploy.md for a release key)."
  fi
  flutter build apk --release "${defines[@]}"
  echo "APK: build/app/outputs/flutter-apk/app-release.apk"
fi
if [[ "$what" == web || "$what" == all ]]; then
  flutter build web --release "${defines[@]}"
  echo "Web: build/web (serve it over https; add its origin to Auth → URL Configuration)"
fi
