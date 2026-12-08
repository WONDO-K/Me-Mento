# Me-mento 개발 환경 설정

현재 작업본 · 2026-12-09

[코드 컨벤션](code-convention.md) · [Git 컨벤션](git-convention.md) · [V0 구조](superpowers/plans/2026-12-09-v0-structure-and-steps-1-3.md)

iPad 앱(`ios/`)과 Kotlin API(`backend/`)를 한 저장소에서 관리한다. 두 프로젝트는 따로 실행된다. V0~M4의 iPad 작업에는 백엔드가 필요 없고, M5(공유)부터 앱이 API를 쓴다.

## 1. 준비물

| 대상 | 필요한 것 | 확인한 버전 |
|---|---|---|
| iPad 앱 | macOS, 전체 Xcode(처음 한 번 열어 라이선스·초기 구성 완료), iOS 시뮬레이터 런타임 | Xcode 27.2, 배포 대상 iPadOS 17.0 |
| 백엔드 | JDK 21 (Apple Silicon은 Amazon Corretto 21 aarch64 권장) | Kotlin 2.2.21, Spring Boot 3.5.16, Gradle Wrapper 8.8 (저장소에 포함) |
| 편집기 | iOS는 Xcode. 백엔드는 IntelliJ IDEA(`backend` 폴더를 Gradle 프로젝트로 열기) 또는 VS Code | VS Code 추천 확장: Swift, Kotlin, Gradle (`.vscode/extensions.json`) |
| 공통 | Homebrew, Git | — |

## 2. 처음 한 번

```sh
git clone https://github.com/WONDO-K/Me-Mento.git
cd Me-Mento
./scripts/setup-mac.sh          # 없는 도구 설치, 백엔드 의존성 준비, iPad 시뮬레이터 확인
./scripts/setup-mac.sh --check  # 설치 없이 상태만 확인
```

- JDK 21과 VS Code가 없으면 Homebrew로 설치하고, VS Code 추천 확장 중 빠진 것을 설치한다. Gradle Wrapper로 백엔드를 한 번 빌드해 의존성을 받는다.
- Xcode 설치와 첫 라이선스 동의는 직접 한다. 관리자 인증이 필요할 수 있으니 맥의 로컬 터미널에서 실행한다.
- 실기기에서 실행하려면 Xcode의 **Signing & Capabilities**에서 각자 개발 팀을 고른다. 팀 설정은 개인 설정이라 커밋하지 않는다.

## 3. iPad 앱

| 방법 | 실행 |
|---|---|
| Xcode | `ios/MeMento.xcodeproj`를 열고 iPad 시뮬레이터나 연결한 iPad를 고른 뒤 ⌘R. 테스트는 ⌘U |
| VS Code | ⌘⇧P → **작업 실행** → **iPad 시뮬레이터에서 앱 실행**. ⌘⇧B는 빌드만 한다 |
| 터미널 | 아래 명령 |

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project ios/MeMento.xcodeproj -scheme MeMento \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$PWD/ios/DerivedData" CODE_SIGNING_ALLOWED=NO build &&
  /bin/bash ios/run-ipad-simulator.sh

# 테스트: iPad 시뮬레이터 UUID는 `xcrun simctl list devices available`로 확인
xcodebuild -project ios/MeMento.xcodeproj -scheme MeMento \
  -destination "platform=iOS Simulator,id=$SIM_ID" test

./scripts/format.sh --check   # 포맷·린트 검사 (고치려면 인자 없이)
```

- 시뮬레이터에서는 **손가락 필기**를 켜야 마우스로 그릴 수 있다. Pencil·손바닥·멀티터치는 실기기에서만 확인한다.
- 새 Swift 파일은 `ios/MeMento/` 아래 알맞은 폴더에 만들면 Xcode가 자동으로 포함한다. `project.pbxproj`를 손으로 고치지 않는다.

## 4. 백엔드

```sh
cd backend
export JAVA_HOME=$(/usr/libexec/java_home -F -v 21)
./gradlew bootRun     # 서버 실행. "Tomcat started on port 8080"이 나오면 준비 완료
./gradlew test        # 테스트
./gradlew build       # 빌드 + 테스트
```

다른 터미널에서 확인한다. 성공 기준은 `{"status":"ok"}`다.

```sh
curl --fail --show-error http://localhost:8080/health
```

- VS Code에서는 **작업 실행 → Kotlin 백엔드 실행**, **백엔드 응답 확인**을 쓸 수 있다.
- `bootRun`은 서버가 켜져 있는 동안 진행률이 100%가 되지 않아도 정상이다. 종료는 `Ctrl+C`.
- 패키지는 `com.memento.backend.<영역>`으로 나눈다(`health`, M5부터 `auth`, `share` 등). 데이터베이스(PostgreSQL)는 M5 설계 때 추가한다. 지금은 DB 없이 실행된다.

## 5. 문제 해결

| 증상 | 확인할 것 |
|---|---|
| 빌드는 성공했는데 화면이 안 뜸 | VS Code의 **iPad 시뮬레이터에서 앱 실행**이나 Xcode의 ⌘R로 실행한다. |
| iPad가 실행 대상에 없음 | Xcode 설정 → **Components**에서 iOS 시뮬레이터 런타임을 설치한다. |
| `JDK 21이 필요합니다` | `./scripts/setup-mac.sh`를 실행하거나 `brew install --cask corretto@21` |
| `/health` 연결 실패 | 서버 로그에서 시작 여부와 포트를 확인한다. Gradle이 종료됐다면 `What went wrong` 아래 오류를 본다. |
| 에이전트 터미널에서 `CoreSimulatorService` 연결 거부나 Gradle 소켓 오류 | 맥의 로컬 Xcode·터미널에서 같은 작업을 실행한다. 에이전트는 실제로 확인한 범위만 기록한다. |
| git 명령이 `index.lock: File exists`로 실패 | 다른 git 작업이 돌고 있지 않은지 확인한 뒤 `.git/index.lock`을 지운다. |
