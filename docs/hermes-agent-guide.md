# Me-mento Hermes Agent 설정 및 운영 가이드

검토 자료 · 2026-12-08 · Kim·Choi

**도입 보류.** 아래는 Orca·Hermes 검토를 재개할 때 참고할 구성이다. 현재 팀 작업은 [Codex·Claude 운영안](ai-orchestration.md)을 따른다.

[태스크 분담안](implementation-task-allocation.md) · [기존 오케스트레이션 운영안](ai-orchestration.md) · [구독 예산과 사용량](ai-usage-estimate.md) · [V0 구현 및 실기기 체크리스트](superpowers/plans/2026-11-25-ipad-ink-prototype.md)

## 1. 채택한 이유

**Orca를 공통 작업 화면으로 사용하고, 그 안에서 Hermes Agent를 작업 분배와 후속 검증의 총괄로 실행한다.** Kim과 Choi는 각자 담당 기능의 범위와 완료 기준을 정한다. Hermes는 작업을 실행 가능한 단위로 나누고, 필요할 때 코딩 도구에 위임하고, 테스트와 수정 결과를 정리한다.

Kim과 Choi는 각자의 Mac에서 Orca로 세션과 작업 폴더를 관리하고, Hermes에 목표와 완료 조건을 전달한다. Hermes가 계획과 후속 작업을 이어가면 두 사람이 세션마다 지시와 결과를 복사하는 수고를 줄일 수 있다. V0 실험에서는 자동 테스트 결과, 사람의 개입 횟수, iPad 검증 결과를 확인한다. [Hermes Agent](https://github.com/NousResearch/hermes-agent) · [Orca의 Hermes 연동](https://orca.dev/docs/agents/hermes)

| 주체 | 맡는 일 |
|---|---|
| Kim·Choi | 태스크 범위와 승인, 권한·요금 확인, 상호 코드 검토, iPad 실기기 판정 |
| Orca | Mac에서 Hermes·Codex·Claude Code 세션과 작업 폴더·diff를 관리한다. |
| Hermes Agent | 작업 분해, 실행·위임, 테스트와 실패 정리, 사람이 확인할 지점에 상태 남기기 |
| Codex | 필요할 때 별도 Codex CLI 작업자로 구현·테스트. 작은 작업은 Hermes의 기본 모델과 도구로 진행할 수 있다. 같은 변경에는 한 번에 구현 주체 하나를 둔다. |
| Claude Code | Pro로 별도 로그인해 필요한 기능의 사용자 흐름·설계·실패 사례를 함께 정리하고, 구현 후에는 중요한 변경과 테스트를 교차 검토한다. |
| Oh My Hermes(OMH) | 여러 작업의 선행 조건과 병행 실행을 반복하게 될 때 추가한다. |

## 2. 처음 연결할 계정과 실행 환경

각자 Mac에서 자신의 계정으로 시작한다. 실제 Xcode 프로젝트와 iPad가 준비된 Mac에서 빌드와 기기 검증을 한다. Codex Cloud처럼 Xcode가 없는 환경의 결과는 문서·코드 검토에 사용하고, 기기 결과는 미실행으로 기록한다.

| 경로 | 초기 설정과 과금 |
|---|---|
| Hermes의 기본 모델 | `hermes model`에서 **ChatGPT or Codex Subscription**을 선택해 본인의 계정으로 로그인한다. 장치 코드 인증 옵션이 문서에 안내돼 있다. |
| 별도 Codex CLI 위임 | 작업을 맡는 Mac에서 공식 Codex CLI를 별도로 로그인한다. Hermes가 사용하는 모델 로그인과 CLI의 로그인 상태는 각각 확인한다. |
| Claude Pro 교차 검토 | 공식 Claude Code CLI에서 본인의 Pro 계정에 로그인한다. 검토자는 고정된 커밋과 재현 절차를 자기 세션에서 확인한다. |
| Hermes의 Anthropic 직접 연결 | 공급자 문서의 Hermes용 Anthropic OAuth는 Claude Pro를 지원하지 않는다. Max와 추가 사용 크레딧 또는 별도 API 경로에 해당한다. 초기 구성에서는 Claude Code 세션으로 검토한다. |

구독 예산은 각자 Codex USD 20 + Claude USD 20, **팀 월 USD 80**을 계획값으로 둔다. 별도 API, Nous Portal 유료 설정, 추가 크레딧은 사용 여부와 청구 주체를 결정한 뒤 도입한다. Hermes의 기본 호출과 Codex CLI 위임이 같은 개인 계정의 사용량에 영향을 줄 수 있으므로 처음에는 태스크 한 건에서 확인한다. [Hermes 빠른 시작](https://hermes-agent.nousresearch.com/docs/getting-started/quickstart) · [공급자별 인증·과금](https://hermes-agent.nousresearch.com/docs/integrations/providers)

## 3. Mac 설치와 첫 확인

### 3.1 Hermes 설치와 모델 선택

1. Xcode가 있는지, Mac에 Me-Mento 저장소를 내려받았는지 확인한다. 공식 설치 안내의 macOS 조건을 확인해 Desktop 설치판 또는 CLI를 선택한다. 아래는 CLI 방법이다. [Hermes 설치 문서](https://hermes-agent.nousresearch.com/docs/getting-started/installation)
2. 공식 설치 스크립트를 내려받아 확인한 뒤 실행한다. 설치 후 터미널을 다시 열어 `hermes` 명령이 잡히는지 확인한다.

```sh
curl -fsSL https://hermes-agent.nousresearch.com/install.sh -o /tmp/hermes-install.sh
less /tmp/hermes-install.sh
bash /tmp/hermes-install.sh
```

3. 최초 설정에서 기존 구독을 쓰는 선택으로 들어가 **ChatGPT or Codex Subscription**을 고른다. 설정을 이미 끝냈다면 `hermes model`로 모델과 인증을 확인한다. `hermes doctor`에서 설치와 의존성을 점검한다.

```sh
hermes setup
hermes doctor
xcodebuild -version
```

4. Me-Mento 저장소 루트에서 `hermes`를 연다. 첫 요청은 파일 수정 없이 `docs/implementation-task-allocation.md`에서 A-04의 담당자와 완료 기준을 찾아 설명하는 것으로 시작한다. 사용한 공급자가 의도한 구독 경로인지 확인한다. 첫 로컬 실행에서는 자동 승인 없이 시작한다. 로컬 실행을 확인한 뒤 아래의 Discord 연동을 검토한다.

### 3.2 Orca에서 Hermes 채팅 열기

1. Hermes와 Orca를 작업을 실행하는 Mac에 설치한다. Orca의 기본 제공 채팅 연동에는 **Hermes 0.23.0 이상**이 필요하다. 아래 명령으로 ACP 연결 상태를 확인한다. ACP는 Orca 채팅이 Hermes에 요청을 보내는 연결 방식이다.

```sh
hermes acp --version
hermes acp --check
```

2. Orca에서 Me-Mento 작업 폴더를 열고 **Settings → Agents → Hermes → Chat**을 고른다. 새 탭 메뉴에서 **Hermes → Launch chat**으로 한 번만 열 수도 있다. 처음에는 **Ask for approval**로 시작하고, 로컬에서 했던 읽기 전용 요청을 한 번 더 실행해 연결을 확인한다.
3. Orca 채팅에는 Hermes의 하위 작업 호출이 표시되지만 개별 하위 작업 상태 카드는 제공되지 않는다고 공식 문서에 안내돼 있다. 세부 진행 상황은 Hermes의 결과나 OMH 작업 그래프에서 확인한다. 평소 쓰는 Hermes 터미널 화면이 필요하면 Orca의 터미널에서 `hermes`를 실행할 수도 있다. [Orca의 Hermes 설정 문서](https://orca.dev/docs/agents/hermes)

### 3.3 공식 코딩 CLI에 별도 로그인

Codex 위임과 Claude 검토를 사용할 경우 각자의 Mac에서 두 CLI를 공식 경로로 설치한다. 아래 명령은 이미 설치된 CLI의 상태를 확인한다.

```sh
codex --version
codex login status
claude --version
claude auth status --text
```

로그인이 필요하면 각 CLI를 열어 본인의 계정으로 로그인한다. 기존 구독을 쓰려는 작업에서 API 기반 청구가 표시되면 실행을 멈추고 설정을 확인한다. 계정의 인증 파일이나 키를 다른 사람이나 Hermes 채팅에 복사하지 않는다. [Codex CLI](https://github.com/openai/codex) · [Claude Code 설정](https://code.claude.com/docs/en/setup) · [Hermes의 Codex 위임 안내](https://hermes-agent.nousresearch.com/docs/user-guide/skills/bundled/autonomous-ai-agents/autonomous-ai-agents-codex)

## 4. 기능 요청에서 설계로

기능 요청을 받으면 Hermes가 관련 명세와 기존 구현을 확인한다. 제품 동작이나 구현 경계가 열려 있으면 주담당자가 Claude Code와 논의해 아래 내용을 먼저 정한다.

1. **문제와 사용자 흐름** · 누가 어떤 상황에서 불편을 겪고, 기능이 들어가면 무엇이 달라지는가.
2. **기능 동작과 범위** · 정상 흐름에서 무엇을 보여주고, 실패하거나 기존 데이터가 있을 때 어떻게 처리하는가.
3. **구현 선택** · 기존 코드에서 재사용할 부분, 영향을 받는 화면·저장소·서버, 여러 영역이 주고받을 계약을 적는다. 선택에 따라 결과나 비용이 크게 달라질 때 대안을 비교한다.
4. **완료 기준** · 사람에게 보이는 결과와 그 결과를 확인할 테스트를 적는다. 실기기 확인이 필요한지 표시한다.

사용자에게 보이는 정책, 데이터 유실 가능성, 권한과 같이 중요한 선택은 주담당자가 확인한다. 문구 수정이나 이미 계약이 명확한 작은 변경은 작업 설명에 이 내용을 짧게 적고 시작한다. 합의된 태스크는 기존 명세와 계획을 사용하고 아직 정해지지 않은 부분만 추가로 검토한다.

**설계 확인 → 구현 → 리뷰** 순서로 진행한다. Hermes는 합의한 범위·계약·완료 기준을 Codex에 넘긴다. Codex는 구현과 테스트를 수행한다. Claude Code의 사후 리뷰에는 같은 기준과 실제 diff·테스트 결과를 전달한다. 설계와 코드가 어긋나면 주담당자가 의도를 확인한 뒤 수정과 재검증을 진행한다.

### 첫 태스크 실행

A-04는 **A-03의 저장 인터페이스와 XCTest 대상이 준비된 뒤** 시작한다. Choi가 소유한 작업 브랜치를 Orca로 열고 Hermes 채팅에서 시작한다. 한 건을 끝까지 검증해 본 뒤 다른 태스크로 넓힌다.

```text
Me-mento A-04 자동 저장 작업을 진행해 주세요.
관련 문서: docs/implementation-task-allocation.md,
docs/superpowers/plans/2026-11-25-ipad-ink-prototype.md의 작업 3.
먼저 A-03의 저장 계약과 테스트 대상이 있는지 확인하고,
없으면 막힌 조건을 기록한 뒤 멈춰 주세요.

쓰기 범위: 작업 3의 저장 조정자와 해당 XCTest.
할 일: 저장 중 추가 변경, 실패 후 재시도, 로드 실패를 검증하세요.
테스트가 실패하면 원인과 재현 명령을 기록하고 같은 범위에서 수정 후 재실행하세요.
Codex CLI에 넘기면 어떤 계정 경로에서 실행하는지 먼저 알려주세요.
다른 에이전트가 같은 파일을 동시에 수정하지 않게 하세요.

결과: 기준 커밋, 변경 파일, 실행한 테스트와 실제 결과, 미실행 항목.
파일 검증은 작업 브랜치에서 수행하세요. PR 반영이나 main 푸시는 사람이 결정합니다.
```

Mac에서 XCTest 명령은 V0 계획의 공유 스킴과 사용 가능한 실제 시뮬레이터 UUID를 사용한다. Kim은 Claude Code에 해당 커밋의 diff와 C-01~C-03 결과를 읽기 전용 검토로 넘기고, “이전 저장이 끝나도 최신 결과를 완료로 표시하지 않는가?”라는 질문을 검토한다. 채택된 지적은 PR에 남기고, 기준 커밋·지적·재현 결과를 Hermes에 전달한다. 주담당 작업 브랜치에서 수정하고 해당 테스트를 다시 실행한다. Orca에 함께 띄운 별도 CLI의 대화나 교훈은 별도 인계 없이 Hermes에 들어간다고 가정하지 않는다.

### iPad 검증과 단계 판정

| 상태 | 기록할 근거와 다음 행동 |
|---|---|
| 자동 검증 실패 | 실행 명령, 종료 결과, 실패 항목, 수정 범위를 기록한다. 관련 작업으로 돌아간다. |
| 자동 검증 통과 · iPad 검증 대기 | 통합 빌드의 커밋, 실기기에서 할 D-01~D-07, 예상 결과를 전달한다. |
| iPad 검증 실패 | 빌드·기기·iPadOS·Pencil 정보, 재현 동작과 실제 결과를 기록하고 해당 태스크를 다시 연다. |
| iPad 검증 완료 | Kim·Choi가 D-01~D-07 기록을 보고 V0 완료와 다음 단계 진행 여부를 판단한다. |

손바닥을 댄 필기, 두 손가락 이동, 강제 종료 후 필기·지운 결과 복원은 실제 iPad에서 확인한다. **A-04 단위 테스트 통과는 A-04의 결과다. V0 전체의 실기기 판정은 A-05 통합 후 A-06에서 한다.**

## 5. OMH로 반복할 작업 흐름 확장

Orca에서 Hermes로 A-04 한 건을 실행하고 계정 사용량까지 확인한 뒤, 반복하는 의존 관계가 있으면 **rlaope의 Oh My Hermes**를 검토한다. 설치가 필요하면 공식 문서의 버전별 절차에 따른다. 다음은 프로젝트 문서에 안내된 설치 경로다. 스크립트를 확인하고 설치한다. [OMH 설치 문서](https://github.com/rlaope/oh-my-hermes/blob/HEAD/docs/INSTALLATION.md) · [OMH 워크플로 문서](https://github.com/rlaope/oh-my-hermes/blob/HEAD/docs/WORKFLOWS.md)

```sh
curl -fsSL https://omher.app/install -o /tmp/omh-install.sh
less /tmp/omh-install.sh
sh /tmp/omh-install.sh
omh setup
```

설치한 버전에서 `dag-ulw`를 선택할 수 있으면 A-01 이후 A-02와 A-03을 병행한다. **A-04는 A-03이 완료되면 시작하고, A-05는 A-02와 A-04가 모두 끝난 뒤 시작한다.** 통합 후 Mac 테스트를 실행하고 iPad 검증 대기를 기록한다. 이전에 검증한 변경을 재사용할 수 있으면 그 커밋을 선행 작업 결과로 제공한다. 각 작업에 담당, 쓰기 범위, 선행 조건, 실제 검증 명령, 중단 조건을 지정한다.

- 두 병행 작업의 소스 범위는 분리한다. 공통 Xcode 프로젝트 파일과 인터페이스는 주담당이 먼저 고정한다.
- 외부 Codex 또는 Claude Code 위임이 준비된 인계인지 실제 실행인지 결과에서 구분한다. 구독 잔여 사용량과 별도 과금 여부를 확인한다.
- Mac 자동 테스트가 통과하면 실기기 체크리스트와 대상 커밋을 넘긴다. 사람의 회신과 단계를 연결할 수 없는 구성에서는 PR 확인란에 기록하고 다음 Hermes 세션에 결과를 전달한다.

첫 2주 동안 사람이 다시 지시한 횟수, 실패 후 재작업 시간, 채택한 검토 의견, 실제 추가 과금을 기록한다. OMH를 더 붙일지는 이 기록으로 판단한다.


## 6. Discord 알림과 Hermes 작업 요청

팀 메신저는 **Discord**를 사용한다. GitHub 이벤트 알림과 Hermes 작업 요청은 다음 채널을 기본으로 한다. 채널 이름은 제안이다.

| 채널 | 발신자 | 용도 |
|---|---|---|
| `#git-updates` | GitHub 웹훅 | 원격 푸시와 PR 이벤트를 즉시 알린다. 작업 인계에 필요한 PR 상태와 `main` 반영을 우선한다. |
| `#hermes` | Hermes Discord 봇 | Kim·Choi가 태스크 진행 상황, 테스트 실패 요약, 다음 작업의 선행 조건을 요청한다. |

### GitHub 알림 연결

1. Discord에서 알림 채널에 웹훅을 만들고 GitHub 호환 엔드포인트를 사용한다. GitHub 저장소의 **Settings → Webhooks**에서 Discord 웹훅 URL 끝에 `/github`를 붙이고 콘텐츠 유형을 `application/json`으로 설정한다. [Discord 웹훅 문서](https://docs.discord.com/developers/resources/webhook#execute-githubcompatible-webhook) · [GitHub 웹훅 설정](https://docs.github.com/en/webhooks/using-webhooks/creating-webhooks)
2. 처음에는 **Pull requests** 이벤트를 켜고 시험 PR로 전달을 확인한다. 푸시도 보고 싶으면 **Pushes**를 추가한다. 작업 브랜치까지 알림이 많아지면 GitHub Actions에서 `main`이나 인계 대상 브랜치만 필터링하는 방법을 검토한다. 동료 PC에서 커밋만 한 상태는 GitHub 이벤트가 발생하지 않는다.
3. GitHub의 최근 전송 결과와 Discord 메시지를 확인한다. 이 경로는 AI를 호출하지 않으며 Hermes가 꺼져 있어도 작동한다. 웹훅 URL은 자격 증명처럼 관리하고 저장소나 채팅에 붙여 넣지 않는다.

### Hermes 봇 연결

로컬 Hermes 실행을 확인한 뒤 Discord 앱과 봇을 만들고 `hermes gateway setup`으로 연결한다. 처음에는 Kim·Choi와 작업 요청 채널로 범위를 제한하고, 상태 조회 요청부터 확인한다. Xcode 실행이 필요하면 Gateway가 동작하는 환경에서 Mac의 Xcode에 접근할 수 있어야 한다. [Hermes Discord 설정](https://github.com/NousResearch/hermes-agent/blob/HEAD/website/docs/user-guide/messaging/discord.md)

예를 들어 Choi의 A-04 PR 알림을 본 Kim은 `#hermes`에서 “A-04의 변경이 A-05 통합에 미치는 영향과 아직 실행하지 않은 테스트를 정리해줘”라고 요청할 수 있다. 자동 검증을 요청해도 iPad 실기기 결과는 사람이 확인하는 기존 절차를 따른다.
