#!/usr/bin/env bash
# Builds the private-test clients against a hosted Supabase project.
#
#   tool/deploy/build_clients.sh [apk|web|ipa|all]   (default: all = apk + web)
#
# Reads tool/deploy/client.env (gitignored):
#   SUPABASE_URL=https://<ref>.supabase.co
#   SUPABASE_ANON_KEY=<anon / publishable key>
#
# Only public client values reach the app. The script refuses a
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

defines=(--dart-define=PUSH_ENABLED=true --dart-define=SUPABASE_URL="$SUPABASE_URL" --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY")

# Firebase public application configuration only; no server credentials.
for key in FIREBASE_API_KEY FIREBASE_APP_ID FIREBASE_MESSAGING_SENDER_ID FIREBASE_PROJECT_ID; do
  value="$(sed -n "s/^${key}=//p" "$ENV_FILE" | head -n 1)"
  [[ -z "$value" ]] || defines+=("--dart-define=${key}=${value}")
done

# The DEV-only seeded-couple sign-in (lib/features/auth/data/dev_sign_in.dart)
# is compiled out of release builds; prove it on every shipped artifact.
dev_markers=(atcha-local-dev-couple-only slmnylmz2002 hilalsayarr5 'local test couple')
refuse_dev_markers() { # <description> <command producing the artifact's bytes>
  local what="$1"; shift
  for m in "${dev_markers[@]}"; do
    if "$@" | LC_ALL=C grep -aF -- "$m" >/dev/null; then
      echo "Refusing: $what contains the dev-only marker '$m'." >&2
      exit 1
    fi
  done
  echo "ok: $what has no dev-only sign-in code"
}

if [[ "$what" == apk || "$what" == all ]]; then
  if [[ ! -f android/key.properties ]]; then
    echo "note: android/key.properties not found; the APK is signed with the debug key"
    echo "      (fine for private sideloading; see docs/production-deploy.md for a release key)."
  fi
  apk=build/app/outputs/flutter-apk/app-release.apk
  # Never report (or check) a previous build's APK as this one.
  rm -f "$apk" "$apk.sha1"
  # arm64 + arm cover every phone; x86_64 is emulator-only and added 27 MB.
  flutter build apk --release --target-platform android-arm,android-arm64 "${defines[@]}"
  [[ -f "$apk" ]] || { echo "The APK was not built (see the Gradle output above)." >&2; exit 1; }
  refuse_dev_markers "the APK" unzip -p "$apk"
  echo "APK: $apk"
fi
if [[ "$what" == ipa ]]; then
  # Needs full Xcode and a Team set on the Runner target (docs/production-deploy.md).
  app=build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app
  rm -rf build/ios/archive
  flutter build ipa --release "${defines[@]}"
  [[ -d "$app" ]] || { echo "The iOS archive was not built." >&2; exit 1; }
  refuse_dev_markers "the iOS app" cat "$app/Frameworks/App.framework/App"
  echo "Archive: build/ios/archive/Runner.xcarchive (Xcode → Window → Organizer → Distribute App)"
fi
if [[ "$what" == web || "$what" == all ]]; then
  rm -f build/web/main.dart.js
  flutter build web --release "${defines[@]}"
  refuse_dev_markers "the web build" cat build/web/main.dart.js
  echo "Web: build/web (serve it over https; add its origin to Auth → URL Configuration)"
fi
