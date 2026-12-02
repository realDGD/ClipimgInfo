#!/bin/zsh
set -euo pipefail

clipimginfo_output="${1:-${0:A:h:h}/.build}"
clipimginfo_output="${clipimginfo_output:A}"
cd -- "${0:A:h:h}"
swift build --configuration release --product ClipimgInfo
clipimginfo_bin="$(swift build --configuration release --show-bin-path)"
clipimginfo_app="$clipimginfo_output/ClipimgInfo.app"
mkdir -p -- "$clipimginfo_app/Contents/MacOS"
install -m 755 -- "$clipimginfo_bin/ClipimgInfo" "$clipimginfo_app/Contents/MacOS/ClipimgInfo"
install -m 644 -- Resources/Info.plist "$clipimginfo_app/Contents/Info.plist"
codesign --force --sign - "$clipimginfo_app"
codesign --verify --strict "$clipimginfo_app"
printf '%s\n' "$clipimginfo_app"
