#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 DESTINATION_FILE" >&2
  exit 2
fi
OUT=$1
DIR=$(dirname "$OUT")

LAN_IP=$(ip -4 route get 1.1.1.1 2>/dev/null |
  awk '{for (i=1; i<=NF; i++) if ($i=="src") {print $(i+1); exit}}')
LAN_IP=${LAN_IP:-unavailable}

WAN_IP=$(curl -4fsS --max-time 10 https://api.ipify.org 2>/dev/null || true)
WAN_IP=${WAN_IP:-unavailable}

mkdir -p "$DIR"
TMP=$(mktemp "$DIR/.ips.XXXXXX")
printf 'LAN=%s\nWAN=%s\n' "$LAN_IP" "$WAN_IP" > "$TMP"
mv "$TMP" "$OUT"
