#!/usr/bin/env bash
set -euo pipefail

target="${1:-apk}"
gemini_api_key="${GEMINI_API_KEY:-}"

if [[ -z "$gemini_api_key" ]]; then
  echo "GEMINI_API_KEY is required as an environment variable." >&2
  echo "Example: GEMINI_API_KEY='your-key' ./tool/build_release.sh apk" >&2
  exit 1
fi

case "$target" in
  apk|appbundle|ipa) ;;
  *)
    echo "Usage: GEMINI_API_KEY='...' $0 {apk|appbundle|ipa}" >&2
    exit 1
    ;;
esac

flutter build "$target" --release \
  --dart-define="GEMINI_API_KEY=$gemini_api_key"
