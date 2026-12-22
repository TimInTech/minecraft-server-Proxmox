#!/usr/bin/env bash
# Shared by the two guest installers. Reserve a fresh directory before any
# download. Never adopt an existing service account with unknown privileges.
set -euo pipefail

prepare_guest() {
  local dir=$1
  shift
  (( EUID == 0 )) || { echo "Run as root inside a fresh guest." >&2; exit 1; }
  if [[ -e "$dir" || -L "$dir" ]] || id minecraft &>/dev/null || getent group minecraft >/dev/null; then
    echo "Target or minecraft account already exists. Use a fresh guest." >&2
    exit 1
  fi
  if command -v pveversion >/dev/null || [[ -d /etc/pve ]]; then
    echo "Refusing installation on Proxmox VE." >&2
    exit 1
  fi
  # shellcheck source=/dev/null
  . /etc/os-release
  case "$ID:$VERSION_ID:$(uname -m)" in
    ubuntu:24.04:x86_64|ubuntu:26.04:x86_64) ;;
    debian:12:*|debian:13:*) [[ "$dir" == /opt/minecraft ]] || exit 1 ;;
    *) echo "Unsupported guest OS or architecture." >&2; exit 1 ;;
  esac
  apt-get update
  apt-get install -y --no-install-recommends ca-certificates curl jq util-linux "$@"
  mkdir -m 0750 "$dir"
  useradd --system --user-group --home-dir "$dir" --no-create-home --shell /usr/sbin/nologin minecraft
  chown minecraft:minecraft "$dir"
  cd "$dir"
  umask 027
}
