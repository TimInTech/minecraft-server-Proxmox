#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/guest.sh
source "$(dirname "$0")/scripts/guest.sh"
if [[ ${REQUIRE_BEDROCK_SHA:-0} == 1 ]]; then
  : "${REQUIRED_BEDROCK_SHA256:?Missing trusted Bedrock SHA-256}"
fi
prepare_guest /opt/minecraft-bedrock unzip libcurl4 screen
url=$(curl -fsSL --proto '=https' --retry 2 https://net-secondary.web.minecraft-services.net/api/v1.0/download/links |
  jq -er 'first(.result.links[] | select(.downloadType=="serverBedrockLinux") | .downloadUrl)')
[[ $url =~ ^https://www\.minecraft\.net/bedrockdedicatedserver/bin-linux/bedrock-server-[0-9.]+\.zip$ ]] ||
  { echo "Unexpected Bedrock download URL" >&2; exit 1; }
echo "Downloading $url"
runuser -u minecraft -- curl -fsSL --proto '=https' --retry 2 --max-time 300 --http1.1 \
  -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36" \
  -o server.zip "$url"
sha256sum server.zip
if [[ -n ${REQUIRED_BEDROCK_SHA256:-} ]]; then
  [[ $REQUIRED_BEDROCK_SHA256 =~ ^[0-9a-f]{64}$ ]]
  printf '%s  server.zip\n' "$REQUIRED_BEDROCK_SHA256" | sha256sum --check -
fi
runuser -u minecraft -- unzip -tq server.zip
runuser -u minecraft -- unzip -nq server.zip
[[ -f bedrock_server && ! -L bedrock_server ]]
runuser -u minecraft -- chmod u+x bedrock_server
rm -- server.zip
runuser -u minecraft -- tee start.sh >/dev/null <<'SCRIPT'
#!/usr/bin/env bash
set -eu
cd /opt/minecraft-bedrock
exec env LD_LIBRARY_PATH=. ./bedrock_server
SCRIPT
runuser -u minecraft -- chmod 0750 start.sh
echo "Bedrock installed, still stopped. Review server.properties before starting."
