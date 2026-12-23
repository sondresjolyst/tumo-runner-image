#!/usr/bin/env bash
# Checks that an image has a working C toolchain, the GitHub CLI and zstd, and keeps the runtime settings of the stock image.
set -euo pipefail

image="$1"

check() {
  local field="$1" expected="$2" actual
  actual="$(docker image inspect "${image}" --format "{{json ${field}}}")"
  if [[ "${actual}" != "${expected}" ]]; then
    echo "${field} is ${actual}, expected ${expected}" >&2
    exit 1
  fi
}

check .Config.User '"runner"'
check .Config.WorkingDir '"/home/runner"'
check .Config.Entrypoint 'null'

docker run --rm --user 1001:1001 --cap-drop ALL --security-opt no-new-privileges \
  --entrypoint bash "${image}" -euo pipefail -c '
  gcc --version | sed -n 1p
  make --version | sed -n 1p
  pkg-config --version
  gh --version | sed -n 1p
  zstd --version
  test "$(id -u)" = 1001
  test "$(id -g)" = 1001
  test -x /home/runner/run.sh
  dir="$(mktemp -d)"
  printf "#include <stdio.h>\nint main(void) { puts(\"hello from gcc\"); return 0; }\n" > "${dir}/hello.c"
  gcc -o "${dir}/hello" "${dir}/hello.c"
  "${dir}/hello"
  test "$(printf "hello from zstd" | zstd -q | zstd -dq)" = "hello from zstd"
'

echo "Smoke test passed"
