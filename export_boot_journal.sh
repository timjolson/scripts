#!/bin/sh
set -eu

OUT=${1:-/mnt/dietpi_userdata/journald.log}
DIR=$(dirname "$OUT")

mkdir -p "$DIR"

BOOT_ID=$(cat /proc/sys/kernel/random/boot_id)
STAMP=$(date -Is)
HOST=$(hostname)

TMP=$(mktemp "$DIR/.journald.${BOOT_ID}.XXXXXX")

{
  echo "===== boot_id=$BOOT_ID host=$HOST exported_at=$STAMP ====="
  journalctl -b --no-pager -o short-iso
  echo
} > "$TMP"

cat "$TMP" >> "$OUT"
rm -f "$TMP"
