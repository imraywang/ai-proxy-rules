#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "Scanning $ROOT for accidental private data..."
if grep -rnEI --exclude-dir=.git --exclude=check-secrets.sh \
  'oaker|raywang|imraywang|upthos|panstar|dmit|hnl-vds|szx-po0|oasis\.|taile6e2e2|RW_Global|W&W_Global|steve@|38\.244\.|38\.189\.|69\.63\.|179\.255\.|23\.165\.|72\.234\.|38\.175\.|104\.251\.|111\.230\.|217\.116\.|18\.179\.85\.|35\.80\.241\.|/sub/|polymarket|javdb|surgee\.me|check-cc' \
  "$ROOT"; then
  echo "FAIL: potential private string found!"
  exit 1
fi

if grep -rnE --exclude-dir=.git --exclude=check-secrets.sh 'psk=' "$ROOT" | grep -v 'REPLACE_WITH_YOUR_PSK'; then
  echo "FAIL: real PSK found!"
  exit 1
fi

if grep -rnE --exclude-dir=.git --exclude=check-secrets.sh 'uuid:' "$ROOT" | grep -v '00000000-0000-0000-0000-000000000000'; then
  echo "FAIL: real UUID found!"
  exit 1
fi

echo "PASS: no private data, PSKs, UUIDs, or personal domains found."
