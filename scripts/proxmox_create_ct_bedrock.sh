#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
: "${CTID:?Choose an unused numeric CTID}"
[[ $CTID =~ ^[1-9][0-9]{2,8}$ ]] || exit 1
store=${STORE:-local}
pveam update
tpl=$(pveam available --section system | awk '/ubuntu-24.04-standard_.*_amd64\.tar\.zst$/ {tpl=$2} END {print tpl}')
[[ -n $tpl ]] || { echo "Ubuntu 24.04 template unavailable" >&2; exit 1; }
pveam download "$store" "$tpl"
pct create "$CTID" "$store:vztmpl/$tpl" \
  --hostname mc-bedrock --cores 2 --memory "${MEM:-4096}" --swap 512 \
  --rootfs local-lvm:12 --net0 name=eth0,bridge=vmbr0,ip=dhcp --unprivileged 1
pct start "$CTID"
pct exec "$CTID" -- mkdir -p /root/scripts
for file in setup_bedrock.sh scripts/guest.sh; do
  pct push "$CTID" "$repo/$file" "/root/$file"
done
pct exec "$CTID" -- bash /root/setup_bedrock.sh
echo "Enter with pct enter $CTID to configure and start Bedrock."
