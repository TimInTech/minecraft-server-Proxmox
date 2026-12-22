#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
export PATH="$tmp:$PATH" MINECRAFT_DIR="$tmp/server"
mkdir server
printf 'original\n' >server/server.jar
printf 'world\n' >server/world
printf 'config\n' >server/server.properties
mkdir server/previous.saved
echo preserve >server/previous.saved/server.jar
truncate -s 6000000 payload
sha=$(sha256sum payload | cut -d' ' -f1)
cat > java <<'MOCK'
#!/bin/bash
echo "openjdk version \"${JAVA_MAJOR:-25}.0.1\""
MOCK
cat > curl <<'MOCK'
#!/bin/bash
set -eu
case ${!#} in
  */26.3/builds)
    printf '[{"id":99,"channel":"ALPHA"},{"id":1,"channel":"%s","downloads":{"server:default":{"url":"https://fill-data.papermc.io/file","checksums":{"sha256":"%s"}}}}]' "${CHANNEL:-STABLE}" "$SHA" ;;
  https://fill-data.papermc.io/file)
    while [[ $1 != -o ]]; do shift; done
    cp ../payload "$2"
    exit "${FAIL:-0}" ;;
  *) exit 22 ;;
esac
MOCK
chmod +x curl java
update() { bash "$repo/update.sh" 26.3 "$@"; }
reject() {
  if update "$@"; then echo "Unexpected success"; exit 1; fi
  [[ $(cat server/server.jar) == original ]]
  [[ -z $(find server -name 'server.jar.*') ]]
}
export SHA="$sha"
SHA='' reject
SHA=$(printf '%064d' 0) reject
CHANNEL=ALPHA reject
JAVA_MAJOR=21 reject
FAIL=22 reject
reject --install
( flock -n 8; reject ) 8<server
update
cmp payload server/server.jar
update
[[ $(cat server/previous.????????/server.jar) == original ]]
[[ $(cat server/previous.saved/server.jar) == preserve ]]
[[ $(cat server/world) == world && $(cat server/server.properties) == config ]]
echo "Update protection cases passed"
