#!/usr/bin/env bash
set -euo pipefail
exec bash "$(dirname "$0")/setup_minecraft.sh" "$@"
