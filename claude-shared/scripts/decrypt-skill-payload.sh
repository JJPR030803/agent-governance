#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <payload.gpg>" >&2
  exit 2
fi

PAYLOAD="$1"
if [[ ! -f "$PAYLOAD" ]]; then
  echo "Payload not found: $PAYLOAD" >&2
  exit 1
fi

TMPFILE=$(mktemp /dev/shm/skill-payload.XXXXXX 2>/dev/null || mktemp /tmp/skill-payload.XXXXXX)
cleanup() {
  shred -u "$TMPFILE" 2>/dev/null || rm -f "$TMPFILE"
}
trap cleanup EXIT INT TERM

gpg --quiet --pinentry-mode loopback --output "$TMPFILE" --decrypt "$PAYLOAD"
cat "$TMPFILE"
