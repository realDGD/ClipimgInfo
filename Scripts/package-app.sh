#!/bin/zsh
set -euo pipefail

clipimginfo_output="${1:-${0:A:h:h}/.build}"
clipimginfo_output="${clipimginfo_output:A}"
"${0:A:h}/build-app.sh" "$clipimginfo_output"

clipimginfo_app="$clipimginfo_output/ClipimgInfo.app"
clipimginfo_version="$(plutil -extract CFBundleShortVersionString raw "$clipimginfo_app/Contents/Info.plist")"
clipimginfo_zip="$clipimginfo_output/ClipimgInfo-$clipimginfo_version.zip"
clipimginfo_staging="$(mktemp -d "$clipimginfo_output/.package.XXXXXXXX")"
trap 'rm -r -- "$clipimginfo_staging"' EXIT

ditto -c -k --keepParent "$clipimginfo_app" "$clipimginfo_staging/ClipimgInfo.zip"
ditto -x -k "$clipimginfo_staging/ClipimgInfo.zip" "$clipimginfo_staging/unpacked"
codesign --verify --strict "$clipimginfo_staging/unpacked/ClipimgInfo.app"
mv -f -- "$clipimginfo_staging/ClipimgInfo.zip" "$clipimginfo_zip"
printf '%s\n' "$clipimginfo_zip"
