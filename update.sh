#!/usr/bin/env bash
set -euo pipefail

fail() { echo "$*" >&2; exit 1; }
version=${1:?Specify the Minecraft version, e.g. 26.3}
[[ $version =~ ^26\.[1-9][0-9]*(\.[0-9]+)?$ ]] || fail "Expected a 26.x release"
(( EUID != 0 )) || fail "Run as minecraft, never as root"
cd "${MINECRAFT_DIR:-/opt/minecraft}"
exec 9<.
flock -n 9 || fail "Server or update already running"
case ${2:-} in
  --install) [[ ! -e server.jar && ! -L server.jar ]] || fail "JAR already exists" ;;
  '') [[ -f server.jar && ! -L server.jar ]] || fail "Expected an existing regular server.jar" ;;
  *) fail "Unknown option" ;;
esac
java -version 2>&1 | grep -E 'version "25[."]' >/dev/null || fail "Select Java 25 first"
fetch() {
  curl -fsSL --proto '=https' --retry 2 --connect-timeout 15 --max-time 300 \
    -A 'minecraft-server-Proxmox/4 (https://github.com/TimInTech/minecraft-server-Proxmox)' "$@"
}
build=$(fetch "https://fill.papermc.io/v3/projects/paper/versions/$version/builds" |
  jq -ec '[.[] | select(.channel == "STABLE")] | max_by(.id) // empty') ||
  fail "No stable build available or Fill request failed for $version"
url=$(jq -er '.downloads."server:default".url' <<<"$build")
sha=$(jq -er '.downloads."server:default".checksums.sha256' <<<"$build")
[[ $url == https://fill-data.papermc.io/* && $sha =~ ^[0-9a-f]{64}$ ]] || fail "Invalid Fill metadata"
tmp=$(mktemp ./server.jar.XXXXXXXX)
trap 'rm -f -- "$tmp"' EXIT
fetch -o "$tmp" "$url"
(( $(stat -c %s "$tmp") >= 5242880 )) || fail "JAR too small"
printf '%s  %s\n' "$sha" "$tmp" | sha256sum --check -
chmod 0644 "$tmp"
if [[ ${2:-} != --install ]]; then
  if cmp -s server.jar "$tmp"; then echo "Already up to date"; exit 0; fi
  backup=$(mktemp -d ./previous.XXXXXXXX)
  cp -- server.jar "$backup/server.jar"
  echo "Previous JAR saved in $backup"
fi
mv -T -- "$tmp" server.jar
trap - EXIT
echo "Paper $version build $(jq -r .id <<<"$build") installed (SHA-256 verified)"
