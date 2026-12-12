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
