#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT
mkdir -p "$test_dir/bin" "$test_dir/server"

printf 'original jar\n' > "$test_dir/server/server.jar"
head -c 6000000 /dev/zero > "$test_dir/payload.jar"
payload_sha=$(sha256sum "$test_dir/payload.jar" | awk '{print $1}')

cat > "$test_dir/bin/curl" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
url=${!#}
if [[ "$url" == */projects/paper ]]; then
  printf '{"versions":{"1.21":["1.21.1"]}}\n'
elif [[ "$url" == */builds ]]; then
  printf '[{"id":1,"channel":"STABLE","downloads":{"server:default":{"url":"https://example.test/server.jar","checksums":{"sha256":"%s"}}}}]\n' "$TEST_SHA"
else
  while (($#)); do
    if [[ "$1" == -o ]]; then
      cp "$TEST_PAYLOAD" "$2"
      [[ "${TEST_FAIL_DOWNLOAD:-no}" == no ]] || exit 22
      exit 0
    fi
    shift
  done
  exit 1
fi
MOCK
chmod +x "$test_dir/bin/curl"

run_case() {
  local script=$1 expected_sha=$2 should_succeed=$3 fail_download=${4:-no}
  printf 'original jar\n' > "$test_dir/server/server.jar"
  if PATH="$test_dir/bin:$PATH" MINECRAFT_DIR="$test_dir/server" \
      TEST_PAYLOAD="$test_dir/payload.jar" TEST_SHA="$expected_sha" \
      TEST_FAIL_DOWNLOAD="$fail_download" \
      bash "$script" > "$test_dir/output" 2>&1; then
    [[ "$should_succeed" == yes ]] || { cat "$test_dir/output"; return 1; }
    cmp "$test_dir/payload.jar" "$test_dir/server/server.jar"
    [[ $(stat -c '%a' "$test_dir/server/server.jar") == 644 ]]
  else
    [[ "$should_succeed" == no ]] || { cat "$test_dir/output"; return 1; }
    [[ $(cat "$test_dir/server/server.jar") == 'original jar' ]]
  fi
  [[ $(find "$test_dir/server" -name 'server.jar.*' | wc -l) == 0 ]]
}

for script in "$repo_dir/update.sh" "$repo_dir/setup_minecraft.sh" "$repo_dir/setup_minecraft_lxc.sh"; do
  if [[ "$script" != "$repo_dir/update.sh" ]]; then
    awk 'index($0, "cat > update.sh <<") == 1 {copy=1; next} copy && /^E2$/ {exit} copy {print}' \
      "$script" > "$test_dir/generated-update.sh"
    script="$test_dir/generated-update.sh"
  fi
  run_case "$script" "$(printf '0%.0s' {1..64})" no
  run_case "$script" "$payload_sha" no yes
  run_case "$script" "$payload_sha" yes
done

echo '9 update cases passed (bad SHA and failed download preserve JAR; valid JAR replaces it)'
