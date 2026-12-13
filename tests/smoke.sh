#!/bin/bash
set -euo pipefail
helper="$(cd "$(dirname "$0")/.." && pwd -P)/imac-helper"
sandbox="$(mktemp -d)"
trap 'rm -rf "$sandbox"' EXIT
mkdir "$sandbox/fake-home" "$sandbox/work"
export HOME="$sandbox/fake-home"
export GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL=/dev/null
cd "$sandbox/work"
git init -q
git -c user.name=Smoke -c user.email=smoke@invalid.example -c commit.gpgSign=false commit -q --allow-empty -m Fixture
head="$(git rev-parse HEAD)"
expect() {
  output="$(/bin/bash "$helper" check)"
  printf '%s\n' "$output" | grep -Fx "Local build receipt: $1"
  printf '%s\n' "$output" | grep -Fx "Commit: $head" >/dev/null
}
bash -n "$helper"
expect missing
printf 'passed %s\n' "$head" > .build-result
expect passed
printf 'failed %s' "$head" > .build-result
expect failed
printf 'passed %s\n' 0000000000000000000000000000000000000000 > .build-result
expect invalid-or-stale
printf 'passed %s\nextra\n' "$head" > .build-result
expect invalid-or-stale
printf 'invalid\n' > .build-result
expect invalid-or-stale
mv .build-result receipt-target
printf 'passed %s\n' "$head" > receipt-target
ln -s receipt-target .build-result
expect missing
rm .build-result
printf '%081d\n' 0 > .build-result
expect invalid-or-stale
rm .build-result
mkfifo .build-result
# A non-regular receipt must be rejected before any read that could block.
# Bash 3.2-compatible watchdog for both Linux and macOS smoke runs.
fifo_out="$sandbox/fifo-result"
(/bin/bash "$helper" check > "$fifo_out") &
fifo_pid=$!
for _ in {1..50}; do
  if ! kill -0 "$fifo_pid" 2>/dev/null; then break; fi
  sleep 0.1
done
if kill -0 "$fifo_pid" 2>/dev/null; then
  kill "$fifo_pid"
  wait "$fifo_pid" || true
  echo 'The check unexpectedly blocked on a FIFO receipt.'
  exit 1
fi
wait "$fifo_pid"
grep -Fx 'Local build receipt: missing' "$fifo_out"
rm .build-result
printf 'passed %s\n' "$head" > .build-result
git -c user.name=Smoke -c user.email=smoke@invalid.example -c commit.gpgSign=false commit -q --allow-empty -m New
head="$(git rev-parse HEAD)"
expect invalid-or-stale
rm .build-result
(
  cd "$sandbox"
  no_repo="$(/bin/bash "$helper" check)"
  printf '%s\n' "$no_repo" | grep -Fx 'Commit: unavailable'
  printf '%s\n' "$no_repo" | grep -Fx 'Local build receipt: not-a-git-checkout'
)
if [[ "$(uname -s)" != Darwin ]]; then
  if /bin/bash "$helper" install; then echo 'unexpected non-macOS install'; exit 1; fi
fi
if /bin/bash "$helper" check unexpected; then echo 'unexpected CLI acceptance'; exit 1; fi
[[ -z "$(find "$HOME" -mindepth 1 -print)" ]]
ready="$(/bin/bash "$helper" readiness)"
printf '%s\n' "$ready" | grep -Fx "Platform: $(uname -s)"
printf '%s\n' "$ready" | grep -Fx 'Local build receipt: missing'
printf '%s\n' "$ready" | grep -Fx 'Local agent file: absent'
printf '%s\n' "$ready" | grep -Fx 'Remote build access and wake/reconnect: not tested by this command.'
if /bin/bash "$helper" readiness unexpected; then echo 'unexpected readiness argument'; exit 1; fi
[[ -z "$(find "$HOME" -mindepth 1 -print)" ]]
echo 'Dry-run fixture/safety tests passed; native installation was not called.'
