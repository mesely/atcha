#!/usr/bin/env bash
# Prints the newest 6-digit sign-in code the local mail catcher received for
# an address, waiting up to ${2:-10} seconds for it to arrive.
#   tool/local_stack/latest_code.sh someone@example.com
set -euo pipefail
email="${1:?usage: latest_code.sh <email> [timeout-seconds]}"
deadline=$(( $(date +%s) + ${2:-10} ))
url="${MAIL_URL:-http://127.0.0.1:${MAIL_HTTP_PORT:-54324}}/code"
while (( $(date +%s) <= deadline )); do
  if code="$(curl -sf --get --data-urlencode "to=$email" "$url")"; then echo "$code"; exit 0; fi
  sleep 0.3
done
echo "No code for $email" >&2; exit 1
