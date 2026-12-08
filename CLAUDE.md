# Me-mento · 에이전트 작업 안내

iPad 암기노트 앱(SwiftUI + PencilKit)과 Kotlin API를 한 저장소에서 관리한다. 팀은 2인이다. **Kim**은 이용자가 직접 만나는 흐름(필기·편집기·홈·마인드맵·공개 화면)을, **Choi**는 그 흐름을 받치는 데이터와 권한(저장·복원·인증·공개본·백업)을 주로 맡는다(`docs/implementation-task-allocation.md`).

## 1. 현재 상태 (2026-12-09)

- 앱 코드는 `main`에서 **새로 시작**했다. 현재 V0 M0 단계다.
  - `ios/`: Xcode 프로젝트와 V0 구조의 뼈대. 편집기·캔버스는 최소 구현이 있고, 저장 쪽(`InkPageStore`, `InkSaveCoordinator`)은 계약만 있고 본문은 `fatalError("TODO(A-0x)")`다.
  - `backend/`: Spring Boot 초기 구성과 `/health`, 테스트 하나. DB는 M5에서 추가한다.
- 구조는 `docs/superpowers/plans/2026-12-09-v0-structure-and-steps-1-3.md` §2를, 규칙은 `docs/code-convention.md`와 `docs/git-convention.md`를, 실행 방법은 `docs/development-setup.md`를 따른다.
- `prototype` 브랜치(`ffcbbd0`)는 PencilKit 체험용이며 **동결된 참고 자료**다. 커밋하지 않고, 합치지 않고, 앱 코드를 그대로 옮기지 않는다. 참고할 때는 `git show origin/prototype:<경로>`로 읽는다. 개발 환경 파일(Gradle Wrapper, `scripts/setup-mac.sh`, `ios/run-ipad-simulator.sh`, `.vscode/`)은 그 브랜치에서 가져와 `main`에 두었다.

## 2. 먼저 읽을 문서

1. `docs/superpowers/plans/2026-12-09-v0-structure-and-steps-1-3.md`: V0 구조, 주요 타입, 저장 형식, Xcode 설정, M3 설계, 주차 계획
   - 실행 방법: `docs/development-setup.md`
2. `docs/code-convention.md`: 폴더·의존 방향, 추상화 기준, SwiftUI·동시성·에러·테스트 규칙
3. `docs/git-convention.md`: 브랜치·커밋·PR 규칙
4. `docs/superpowers/plans/2026-11-25-ipad-ink-prototype.md`: V0 작업 1~4, 테스트 S-01~S-04·C-01~C-03, 실기기 D-01~D-07
5. `docs/implementation-task-allocation.md`: 태스크 ID A-01~A-18과 담당
6. `docs/implementation-spec.md` §1·§3: 데이터 모델, 입력·저장 전이 계약 (INK-01/02)
7. `docs/project-kickoff.md` §3: M0~M6 전환 조건
8. `docs/ux-storyboard.md` UX-01: 편집기의 저장 중·실패·다시 열림 상태와 문구 초안
9. `docs/ai-orchestration.md`: Codex·Claude 역할과 검토 요청 형식

제품 범위와 정책은 `docs/product-plan.md`(요구사항 ID 목록 §4)와 `docs/development-roadmap.md`(V0~V4, P0 범위, R-01~R-23 후속 후보)에서 확인한다. 로드맵의 후속 기능(예: 답 가리기 R-03, CSV R-08, 랭킹·보상 R-19~R-22)은 착수 신호 없이 앞당기지 않는다. `docs/versions/`는 보관본이라 수정하지 않는다.

## 3. 빌드와 확인 (macOS)

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project ios/MeMento.xcodeproj -scheme MeMento -showdestinations
xcodebuild -project ios/MeMento.xcodeproj -scheme MeMento \
  -destination "platform=iOS Simulator,id=${SIM_ID:?iPad 시뮬레이터 UUID}" build
xcodebuild -project ios/MeMento.xcodeproj -scheme MeMento \
  -destination "platform=iOS Simulator,id=${SIM_ID:?iPad 시뮬레이터 UUID}" test
./scripts/format.sh --check

# 백엔드
cd backend && JAVA_HOME=$(/usr/libexec/java_home -F -v 21) ./gradlew test
```

- 빌드 통과 기준은 `BUILD SUCCEEDED`다. 테스트는 한 개 이상 실행되고, 실패가 0개이며 `TEST SUCCEEDED`가 나와야 한다.
- 환경: Xcode 27.2, 배포 대상 iPadOS 17.0, Swift 6 언어 모드, 앱 대상 기본 격리 `MainActor`, 테스트는 Swift Testing.
- Xcode 프로젝트는 폴더를 그대로 따라가는 그룹을 쓴다. `ios/MeMento/` 아래에 파일을 만들면 자동으로 포함되므로 `project.pbxproj`를 손으로 고치지 않는다. 대상·빌드 설정 변경은 Xcode에서 하도록 사람에게 요청한다.

## 4. 에이전트 환경의 제약

- 에이전트 터미널에서 `CoreSimulatorService` 연결 거부나 권한 오류가 나면 우회하지 않는다. 로컬 Xcode나 터미널에서 실행해 달라고 요청하고, 빌드·실행·테스트 중 실제로 확인한 범위만 기록한다.
- Pencil·손바닥·멀티터치 항목(D-01~D-07)은 실제 iPad에서만 판정한다. 실행하지 않은 항목은 **미실행**으로 남기고, 기기 없이 세운 분석은 "검토 가설"로 표시한다.

## 5. 작업 규칙

- **역할**: 기능 동작이나 계약에 결정이 필요하면 주담당이 Claude와 설계를 먼저 정리한다. Codex가 구현하고, 저장·삭제·권한·복원 같은 중요한 변경은 교차 검토자가 Claude로 검토한다. 한 태스크에서는 한 도구만 코드를 쓴다. 최종 반영과 단계 판정은 사람이 한다.
- **도구 도입**: Orca·Hermes·OMH는 도입 보류 상태다(`docs/hermes-agent-guide.md`). 앱에는 외부 패키지 없이 시작한다. 광고·분석 SDK는 V1 범위에 없다. 의존성은 Kim·Choi와 합의한 뒤 추가한다.
- **Git**: 작업 브랜치 `<type>/<태스크 ID>-<영문-설명>`, 커밋 `<type>(<scope>): <한국어 요약>` + `Refs: A-03, INK-02`, PR은 Squash merge. `main`에 직접 push하지 않는다. 스테이징은 파일을 지정해서 한다(`git add .` 금지).
- **추상화**: 프로토콜은 테스트에서 바꿔 끼워야 하는 경계(저장소·시스템·시계)에만 둔다. 공통화는 두 번째 사용처가 생길 때 한다. View에는 저장·파일 로직을 두지 않는다.
- **저장 불변식**: 이전 정상 저장본을 보존하고 원자적으로 교체한다. 로드 실패 상태에서는 쓰지 않는다(빈 페이지로 덮어쓰기 금지). 오래된 저장 완료가 최신 변경을 "저장됨"으로 표시하지 않게 한다. 모르는 형식 버전을 만나면 파일을 유지하고 오류를 표시한다.
- **문서**: 평소에는 `docs/`의 현재 작업본을 고친다. 문서 묶음을 확정할 때 `docs/versions/vX.Y/`에 보관하고 `docs/CHANGELOG.md`를 갱신한다.
- **검토 요청 형식** (`docs/ai-orchestration.md` §3, PR 템플릿과 같다):

```text
태스크 / 주담당 / 검토자:
검토 커밋 또는 PR:
관련 명세 절 / 인수 기준:
변경 파일과 핵심 diff:
실행한 명령 및 결과 / 미실행:
검토 질문:
```

## 6. 지금 할 일

1. A-01 마무리: 초기 구성(컨벤션·설정·Xcode 프로젝트·백엔드)을 PR로 머지하고, 빈 앱을 실제 iPad에서 실행해 기기 정보를 기록한다.
2. 머지되면 Kim은 A-02(캔버스·편집기 실기기 검증), Choi는 A-03(저장소, 테스트부터)을 병행한다.

아직 정하지 않은 사항은 구조 문서 §8에 있다. 임의로 확정하지 말고 Kim·Choi에게 확인한다.
