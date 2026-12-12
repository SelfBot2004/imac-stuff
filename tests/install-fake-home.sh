#!/bin/bash
set -euo pipefail
[[ "$(uname -s)" = Darwin ]] || { echo 'Installer fixture needs macOS plutil; skipping on this host.'; exit 0; }
helper="$(cd "$(dirname "$0")/.." && pwd -P)/imac-helper"
box="$(mktemp -d)"
trap 'rm -rf "$box"' EXIT
# Purposefully exercise installer file handling with a fake home, not the real
# caller's account or LaunchAgents. This never calls launchctl or opens a URL.
export HOME="$box/home with spaces & punctuation"
mkdir "$HOME"
source "$helper"
work="$box/workspace with spaces & <angle>"
mkdir "$work"
install_agent "$work" no "$helper"
[[ -x "$state/imac-helper" && -f "$agent" ]]
/usr/bin/plutil -lint "$agent"
/usr/libexec/PlistBuddy -c 'Print :ProgramArguments:0' "$agent" | grep -Fx "$state/imac-helper"
/usr/libexec/PlistBuddy -c 'Print :ProgramArguments:2' "$agent" | grep -Fx "$work"
/usr/libexec/PlistBuddy -c 'Print :ProgramArguments:3' "$agent" | grep -Fx no
stored="$(shasum -a 256 "$agent" "$state/imac-helper")"
install_agent "$work" no "$helper" | grep -F 'Already configured'
if ( install_agent "$work" yes "$helper" ); then echo 'Changed install should be refused'; exit 1; fi
[[ "$(shasum -a 256 "$agent" "$state/imac-helper")" = "$stored" ]]
rm -f "$agent" "$state/imac-helper"
# Deliberate failure at agent commit, after helper publish.
publish_file() { [[ "$2" != "$agent" ]] || return 1; /bin/mv -n "$1" "$2" && [[ ! -e "$1" ]]; }
if ( install_agent "$work" no "$helper" ); then echo 'Injected failure should be refused'; exit 1; fi
[[ ! -e "$state/imac-helper" && ! -e "$agent" && ! -e "$state/.install-lock" ]]
[[ -z "$(find "$HOME" -type f -print)" ]]
echo 'macOS fake-home plist, idempotence, option conflict and rollback passed. No LaunchAgent registered.'
