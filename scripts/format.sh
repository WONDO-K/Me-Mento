#!/bin/bash
# Swift 파일을 .swift-format 규칙으로 정리하거나 검사한다.
#   ./scripts/format.sh          파일을 고친다
#   ./scripts/format.sh --check  고치지 않고 위반만 보고한다
set -euo pipefail
cd "$(dirname "$0")/.."

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

if ! xcrun --find swift-format >/dev/null 2>&1; then
    echo "swift-format을 찾지 못했습니다. 전체 Xcode가 설치됐는지 확인하세요." >&2
    exit 1
fi

if [[ ! -d ios ]]; then
    echo "ios 폴더가 없어 검사할 Swift 파일이 없습니다."
    exit 0
fi

files=()
while IFS= read -r -d '' file; do
    files+=("$file")
done < <(find ios -name '*.swift' -not -path '*/DerivedData/*' -not -path '*/.build/*' -print0)

if (( ${#files[@]} == 0 )); then
    echo "Swift 파일이 없습니다."
    exit 0
fi

case ${1:-} in
    "")
        xcrun swift-format format --in-place --parallel "${files[@]}"
        echo "Swift 파일 ${#files[@]}개를 정리했습니다."
        ;;
    --check)
        xcrun swift-format lint --strict --parallel "${files[@]}"
        echo "포맷·린트 검사 통과 (${#files[@]}개 파일)"
        ;;
    *)
        echo "사용법: ./scripts/format.sh [--check]" >&2
        exit 2
        ;;
esac
