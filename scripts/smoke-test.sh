#!/usr/bin/env bash
# Checks that an image has a working C toolchain and still runs as the runner user.
set -euo pipefail

image="$1"

docker run --rm --user 1001:1001 --entrypoint bash "${image}" -euo pipefail -c '
  gcc --version | head -n 1
  make --version | head -n 1
  pkg-config --version
  test "$(id -u)" = 1001
  test "$(id -g)" = 1001
  test -x /home/runner/run.sh
  dir="$(mktemp -d)"
  printf "#include <stdio.h>\nint main(void) { puts(\"hello from gcc\"); return 0; }\n" > "${dir}/hello.c"
  gcc -o "${dir}/hello" "${dir}/hello.c"
  "${dir}/hello"
'

test "$(docker image inspect "${image}" --format '{{.Config.User}}')" = runner
echo "Smoke test passed"
