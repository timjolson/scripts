#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 DESTINATION_FILE" >&2
  exit 2
fi
OUT=$1
DIR=$(dirname "$OUT")

validate_ip() {
  cand=${1:-}
  [ -n "$cand" ] || { echo ""; return 0; }

  v4=$(printf '%s' "$cand" | grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' | head -n1 || true)
  if [ -n "$v4" ]; then
    valid_v4=$(printf '%s' "$v4" | awk -F. 'NF==4 && $1<=255 && $2<=255 && $3<=255 && $4<=255 {print $0}')
    if [ -n "$valid_v4" ]; then
      echo "$valid_v4"
      return 0
    fi
  fi

  v6=$(printf '%s' "$cand" | grep -Eo '([0-9a-fA-F]{1,4}:){2,7}[0-9a-fA-F]{1,4}' | head -n1 || true)
  if [ -n "$v6" ]; then
    echo "$v6"
    return 0
  fi

  echo ""
}

detect_wan_ip() {
  ip_raw=""
  if command -v curl >/dev/null 2>&1; then
    ip_raw=$(curl -sSf --max-time 6 ipinfo.io/ip 2>/dev/null || true)
    if [ -z "$ip_raw" ]; then
      ip_raw=$(curl -sSf --max-time 6 'https://dietpi.com/geoip' 2>/dev/null || true)
    fi
  fi
  validate_ip "$ip_raw"
}

LAN_IP=$(ip -4 route get 1.1.1.1 2>/dev/null |
  awk '{for (i=1; i<=NF; i++) if ($i=="src") {print $(i+1); exit}}')
LAN_IP=${LAN_IP:-unavailable}

WAN_IP=$(detect_wan_ip)
WAN_IP=${WAN_IP:-unavailable}

mkdir -p "$DIR"
TMP=$(mktemp "$DIR/.ips.XXXXXX")
printf 'LAN=%s\nWAN=%s\n' "$LAN_IP" "$WAN_IP" > "$TMP"
mv "$TMP" "$OUT"
