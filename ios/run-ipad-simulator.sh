#!/bin/bash
set -euo pipefail

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

devices=$(xcrun simctl list devices available)
ipad=$(/usr/bin/perl -ne '
    if (/^\s*iPad.*\(([0-9A-Fa-f-]{36})\)\s+\((Booted|Shutdown)\)/) {
        if ($2 eq "Booted") { print "$1\n"; $booted = 1; exit }
        $first //= $1;
    }
    END { print "$first\n" if !$booted && defined $first }
' <<< "$devices")

if [[ -z "$ipad" ]]; then
    echo "사용 가능한 iPad 시뮬레이터가 없습니다. Xcode에서 iOS 시뮬레이터 런타임을 확인하세요." >&2
    exit 1
fi

xcrun simctl bootstatus "$ipad" -b
app="ios/DerivedData/Build/Products/Debug-iphonesimulator/MeMento.app"
if [[ ! -x "$app/MeMento" ]]; then
    echo "MeMento 앱을 찾지 못했습니다. VS Code의 iPad 앱 빌드 작업을 먼저 실행하세요." >&2
    exit 1
fi

viewer="$DEVELOPER_DIR/../Applications/DeviceHub.app"
if [[ ! -d "$viewer" ]]; then
    viewer="$DEVELOPER_DIR/Applications/Simulator.app"
fi
if ! /usr/bin/open "$viewer"; then
    echo "시뮬레이터 창을 열지 못했습니다. Xcode에서 해당 iPad 시뮬레이터를 열어주세요." >&2
fi

xcrun simctl install "$ipad" "$app"
bundle_id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")
xcrun simctl launch --terminate-running-process "$ipad" "$bundle_id"
