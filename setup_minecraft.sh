#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=scripts/guest.sh
source "$repo/scripts/guest.sh"
version=${1:?Specify the Minecraft version, e.g. 26.3}
packages=()
if ! java -version 2>&1 | grep -E 'version "25[."]' >/dev/null; then
  packages+=(openjdk-25-jre-headless)
fi
prepare_guest /opt/minecraft "${packages[@]}"
install -m 0755 "$repo/update.sh" ./update.sh
runuser -u minecraft -- ./update.sh "$version" --install
cat > start.sh <<'SCRIPT'
#!/usr/bin/env bash
set -eu
cd /opt/minecraft
exec flock --no-fork --nonblock . java -Xms1G -Xmx2G -jar server.jar --nogui
SCRIPT
chmod 0755 start.sh
echo "Paper installed, still stopped. Review the Minecraft EULA before starting."
