# Me-mento

iPad 앱과 Kotlin API를 한 저장소에서 관리합니다.

## 개발 환경 설정

Swift/PencilKit 프로토타입은 `prototype` 브랜치에 있습니다. iPad 앱과 Kotlin API는 각각 실행할 수 있습니다. 필기·텍스트 상자 검증에는 백엔드나 데이터베이스가 필요하지 않습니다.

### 저장소와 도구 준비

```sh
git clone --branch prototype https://github.com/WONDO-K/Me-Mento.git
cd Me-Mento
git branch --show-current
```

이미 복제한 저장소에서는 `git status --short`로 로컬 변경을 확인한 뒤 `git fetch origin`과 `git switch prototype`을 실행합니다. GitHub에 접근할 수 있는 계정이 필요합니다.

### 한 번에 설치하기

Xcode 라이선스나 관리자 인증이 필요할 때 안내가 표시되므로, 저장소 루트에서 맥의 로컬 터미널로 실행합니다.

```sh
./scripts/setup-mac.sh
```

기존 JDK 21과 VS Code를 사용하며, 없는 경우 Homebrew로 Corretto 21과 VS Code를 설치합니다. [작업 영역 추천 확장](.vscode/extensions.json) 중 빠진 항목을 설치하고, Gradle Wrapper로 백엔드를 빌드해 의존성을 준비합니다. 전체 Xcode의 초기 설정이 끝났다면 iPad 시뮬레이터를 확인하고, 사용 가능한 기기가 없을 때 iOS 런타임 설치를 시도합니다.

Xcode 앱 설치와 최초 라이선스 동의는 직접 진행합니다. Homebrew가 없으면 [공식 설치 안내](https://brew.sh/)를 따릅니다. 이미 설정한 맥에서는 아래 명령으로 설치나 빌드 없이 상태를 확인할 수 있습니다.

```sh
./scripts/setup-mac.sh --check
```

### 도구 및 버전

| 대상 | 필요한 도구 |
| --- | --- |
| iPad 앱 | macOS, 전체 Xcode 앱, iOS 시뮬레이터 런타임. Xcode를 처음 열어 라이선스와 초기 구성을 완료합니다. 확인한 Xcode 버전은 27.2이며 앱의 배포 대상은 iPadOS 17 이상입니다. |
| 백엔드 | JDK 21. Apple Silicon 맥에서는 Amazon Corretto 21 macOS aarch64 JDK를 사용할 수 있습니다. Kotlin 2.2.21, Spring Boot 3.5.16, Gradle Wrapper 8.8은 저장소에 지정돼 있습니다. |
| 편집기 | VS Code는 저장소 루트를 엽니다. Apple Silicon 맥에서는 ARM64 버전을 사용합니다. **작업 영역 추천**에 Swift, Kotlin by JetBrains, Gradle 확장이 있습니다. 백엔드는 IntelliJ IDEA에서 `backend`를 Gradle 프로젝트로 열 수도 있습니다. |

맥 터미널에서 아래 명령으로 환경을 확인합니다. Xcode를 다른 위치에 설치했다면 `DEVELOPER_DIR`에 그 경로를 지정합니다.

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -version
xcodebuild -checkFirstLaunchStatus
xcrun simctl list devices available
/usr/libexec/java_home -F -v 21
```

### iPad 앱 실행

- **VS Code**에서 `⌘⇧P` → **작업 실행** → **iPad 시뮬레이터에서 앱 실행**을 선택합니다. `⌘⇧B`는 빌드만 실행합니다.
- **Xcode**에서 `ios/MeMento.xcodeproj`를 열어 iPad 시뮬레이터를 선택하고 `⌘R`을 누릅니다. 실기기를 쓰려면 **Signing & Capabilities**에서 개발 팀을 선택한 뒤 연결한 iPad를 실행 대상으로 고릅니다.
- **터미널**에서는 저장소 루트에서 아래 명령을 실행합니다.

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project ios/MeMento.xcodeproj -scheme MeMento \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$PWD/ios/DerivedData" CODE_SIGNING_ALLOWED=NO build &&
  /bin/bash ios/run-ipad-simulator.sh
```

### Kotlin 백엔드 실행

VS Code에서 **작업 실행 → Kotlin 백엔드 실행**을 선택하거나, 저장소 루트에서 아래 명령을 실행합니다. 첫 빌드에서는 의존성을 내려받을 인터넷 연결이 필요합니다.

```sh
cd backend
JAVA_HOME=$(/usr/libexec/java_home -F -v 21) && export JAVA_HOME && ./gradlew bootRun
```

서버 터미널에 `Tomcat started on port 8080`이 나오면, 별도 터미널에서 아래 명령을 실행하거나 VS Code의 **백엔드 응답 확인** 작업을 선택합니다.

```sh
curl --fail --show-error http://localhost:8080/health
```

성공 기준은 `{"status":"ok"}`입니다. `bootRun`은 서버가 켜져 있는 동안 진행률이 100%가 되지 않아도 정상입니다. 종료는 서버 터미널에서 `Ctrl+C`를 누릅니다.

## 설정 문제 확인

| 증상 | 확인할 내용 |
| --- | --- |
| 빌드 성공 후 화면이 안 뜸 | VS Code의 **iPad 시뮬레이터에서 앱 실행** 작업이나 Xcode의 `⌘R`로 앱을 실행합니다. |
| iPad가 실행 대상에 없음 | Xcode 설정의 **Components**에서 iOS 시뮬레이터 런타임을 확인합니다. |
| `/health` 연결 실패 | 서버 시작 로그와 포트를 확인합니다. Gradle이 종료됐다면 `What went wrong` 아래 오류를 확인합니다. |
| 에이전트 터미널에서 `CoreSimulatorService` 연결 거부 또는 Gradle 소켓 권한 오류 | 로컬 Xcode나 VS Code 터미널에서 같은 작업을 실행합니다. 에이전트는 빌드 성공, 앱 실행, HTTP 응답을 각각 확인한 범위만 기록합니다. |

## PencilKit 검증

1. **손가락 필기**를 끈 상태에서 Apple Pencil로 쓰고, 손가락으로 이동·확대를 시도합니다. 획이 생기는지와 스크롤·확대가 가능한지 확인합니다.
2. **손가락 필기**를 켜고 손가락과 Pencil로 각각 씁니다. 도구 모음의 아이콘으로 도구를 바꾸고, 색상 원과 선 아이콘으로 색상과 굵기를 고릅니다. 펜·연필·형광펜을 바꿔 쓰고 색상과 굵기를 바꿔 봅니다. 기존 획이 그대로인지 확인한 뒤 지우개와 실행 취소·다시 실행을 확인합니다.
3. **텍스트 추가**를 누르고 페이지를 탭해 상자를 놓습니다. 키보드로 입력하고 **저장**을 누릅니다. **텍스트 위치 변경**으로 상자를 다른 곳에 놓을 수 있습니다. 앱 전환기에서 앱을 종료하고 다시 열었을 때 텍스트 상자의 위치와 필기가 함께 복원되는지 확인합니다. 상자 오른쪽 아래 손잡이로 크기를 바꾸고, 손잡이 왼쪽의 **텍스트 상자 서식** 버튼에서 배경·테두리·글꼴·글자 크기·글자색을 바꾼 후 저장·복원을 확인합니다.
4. 텍스트와 남은 획을 모두 지우고 다시 저장합니다. 앱을 재실행했을 때 입력 내용과 획이 비어 있는지 확인합니다.

시뮬레이터에서는 **손가락 필기**를 켜서 기본 필기와 저장·복원을 확인할 수 있습니다. Pencil과 손바닥 입력, 멀티터치 동작은 실기기에서 검증합니다. 이 임시 화면은 저장 버튼을 눌렀을 때 한 페이지를 기기에 기록합니다.
