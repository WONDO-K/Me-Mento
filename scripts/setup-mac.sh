#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

case ${1:-} in
    "") check_only=0 ;;
    --check) check_only=1 ;;
    *) echo "사용법: ./scripts/setup-mac.sh [--check]" >&2; exit 2 ;;
esac

if [[ "$(uname -s)" != Darwin ]]; then
    echo "이 스크립트는 macOS에서 실행하세요." >&2
    exit 1
fi

status=0

report_issue() {
    printf '확인 필요: %s\n' "$1" >&2
    status=1
}

install_cask() {
    local brew_path
    brew_path=$(command -v brew || true)
    if [[ -z "$brew_path" && -x /opt/homebrew/bin/brew ]]; then
        brew_path=/opt/homebrew/bin/brew
    fi
    if [[ -z "$brew_path" ]]; then
        report_issue "Homebrew 설치 후 다시 실행하세요. https://brew.sh/"
        return 1
    fi
    if ! "$brew_path" install --cask "$1"; then
        report_issue "Homebrew에서 $1 설치에 실패했습니다. 위 오류를 확인하세요."
        return 1
    fi
}

jdk21() {
    local java_home
    if java_home=$(/usr/libexec/java_home -F -v 21 2>/dev/null); then
        printf '%s\n' "$java_home"
    elif [[ -x /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home/bin/javac ]]; then
        printf '%s\n' /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home
    else
        return 1
    fi
}

if ! java_home=$(jdk21); then
    if (( ! check_only )) && install_cask corretto@21; then
        java_home=$(jdk21 || true)
    fi
fi

if [[ -n "$java_home" ]]; then
    printf 'JDK 21: %s\n' "$java_home"
    if (( ! check_only )); then
        if ! (cd backend && JAVA_HOME="$java_home" ./gradlew bootJar); then
            report_issue "백엔드 빌드에 실패했습니다. Gradle 오류를 확인하세요."
        fi
    fi
else
    report_issue "JDK 21을 찾을 수 없습니다."
fi

code_cli="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
if [[ ! -x "$code_cli" ]]; then
    code_cli=$(command -v code || true)
    if [[ -z "$code_cli" ]] && (( ! check_only )) && install_cask visual-studio-code; then
        code_cli="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
    fi
fi

if [[ -n "$code_cli" && -x "$code_cli" ]]; then
    if installed=$("$code_cli" --list-extensions); then
        index=0
        while extension=$(/usr/bin/plutil -extract "recommendations.$index" raw -o - .vscode/extensions.json 2>/dev/null); do
            if ! /usr/bin/grep -Fxiq "$extension" <<< "$installed"; then
                if (( check_only )); then
                    report_issue "VS Code 확장 미설치 ($extension)"
                elif ! "$code_cli" --install-extension "$extension"; then
                    report_issue "VS Code 확장 설치 실패 ($extension)"
                fi
            fi
            index=$((index + 1))
        done
    else
        report_issue "VS Code 확장 목록을 읽지 못했습니다."
    fi
else
    report_issue "VS Code를 찾을 수 없습니다."
fi

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
if [[ ! -x "$DEVELOPER_DIR/usr/bin/xcodebuild" ]]; then
    report_issue "전체 Xcode를 설치하세요. https://developer.apple.com/xcode/resources/"
elif ! xcodebuild -checkFirstLaunchStatus; then
    report_issue "Xcode를 열어 라이선스를 검토하고 초기 설정을 마친 뒤 다시 실행하세요."
elif ! devices=$(xcrun simctl list devices available); then
    report_issue "시뮬레이터에 연결하지 못했습니다. 맥의 로컬 터미널에서 다시 실행하세요."
elif /usr/bin/grep -Eq '^[[:space:]]+iPad ' <<< "$devices"; then
    echo "iPad 시뮬레이터: 사용 가능"
elif (( check_only )); then
    report_issue "사용 가능한 iPad 시뮬레이터가 없습니다."
elif xcodebuild -downloadPlatform iOS &&
    devices=$(xcrun simctl list devices available) &&
    /usr/bin/grep -Eq '^[[:space:]]+iPad ' <<< "$devices"; then
    echo "iPad 시뮬레이터: 사용 가능"
else
    report_issue "Xcode 설정의 Components에서 런타임을 확인하고 iPad 시뮬레이터를 추가하세요."
fi

if (( status == 0 )); then
    echo "개발 환경 확인 완료"
fi
exit "$status"
