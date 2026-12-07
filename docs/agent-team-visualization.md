# Me-mento 에이전트 팀 시각화 검토

현재 작업본 · 2026-12-07 · Kim·Choi의 개인 개발 보조 도구

[Hermes Agent 설정 및 운영 가이드](hermes-agent-guide.md) · [오케스트레이션 운영안](ai-orchestration.md) · [V0 필기 구현 계획](superpowers/plans/2026-11-25-ipad-ink-prototype.md)

## 1. Xcode를 쓰면서 시각화 도구를 열 수 있는가

**가능하다. Xcode는 앱 개발, 서명, 빌드, 디버깅, 실제 iPad 검증에 계속 사용한다.** VS Code 확장이 필요한 시각화 도구를 쓰고 싶다면 같은 Mac에서 VS Code를 보조 창으로 열 수 있다. Xcode 프로젝트를 옮기거나 Swift 코드를 VS Code에서 편집해야 할 필요는 없다. VS Code를 아예 열지 않는 구성을 원하면 로컬 브라우저나 독립 앱으로 실행되는 후보를 고른다. [Apple Xcode](https://developer.apple.com/xcode/)

| 확인할 내용 | 기준 |
|---|---|
| 개인의 코딩 세션이 지금 파일을 읽는지, 수정하는지, 응답을 기다리는지 | 로컬에서 실행 중인 Claude Code·Codex 세션을 지원하는 시각화 도구 |
| Hermes가 어떤 하위 작업을 진행하고 어떤 선행 작업에서 멈췄는지 | Orca의 Hermes 채팅에서 호출·결과 확인. 개별 작업과 선행 관계는 OMH 작업 그래프나 실행 기록 확인. [Orca 연동 안내](https://orca.dev/docs/agents/hermes) |
| Kim과 Choi가 함께 확인할 작업 상태 | GitHub PR의 기준 커밋·테스트 결과와 Discord 알림 |
| 실제 완료 여부 | Xcode와 XCTest 결과, 사람이 기록한 iPad 실기기 결과 |

시각화 도구는 주로 실행한 기기의 세션 이벤트나 로그를 읽는다. 예를 들어 Mac에서 연 뷰어가 Codex Cloud의 세션을 자동으로 발견한다고 가정하지 않는다. Hermes가 자체 모델·도구로 실행한 작업도 Codex CLI 세션과 별개다.

## 2. 바로 쓸 수 있는 후보 비교

| 후보 | 실행 환경과 확인 가능한 범위 | Me-mento에서 쓰는 경우 |
|---|---|---|
| **Pixel Agents 원본** | VS Code 확장 또는 **독립 브라우저 모드**. 현재 문서는 Claude Code를 지원하고 Codex는 로드맵에 둔다. | Claude 설계·리뷰가 작업 중인지, 응답을 기다리는지 픽셀 화면으로 먼저 체험한다. [원본 저장소](https://github.com/pixel-agents-hq/pixel-agents) |
| **Pixel Office** | Node 서버와 로컬 브라우저로 실행한다. 프로젝트 문서상 **Claude Code와 Codex CLI 로컬 세션**을 함께 읽는다. | 두 도구를 픽셀 화면에 함께 표시하는 후보. 확인한 서버 코드는 수신 주소를 지정하지 않으므로 사내망에 열리지 않도록 로컬 전용 설정을 확인한 뒤 시험한다. [Pixel Office](https://github.com/bignutchanon/pixel-office) |
| **Office for Claude Agents** | 독립 브라우저 앱. Claude CLI와 Claude macOS 앱을 중심으로 지원하고, Codex는 문서상 초기 단계의 기본 지원이다. | **VS Code 없이 둘을 가볍게 보는 첫 실험 후보.** 기본 수신 주소가 루프백이며, Codex의 상세 상태가 필요한 경우 실제 세션으로 확인한다. [Office for Claude Agents](https://github.com/percheniy/office-for-claude-agents) |
| **Pixel Agents Multi** | VS Code 기반 커뮤니티 포크. 로컬 Claude Code와 Codex CLI를 함께 표시하며, 저장소에서 VSIX 설치 경로를 안내한다. | VS Code를 보조 창으로 열어도 괜찮고, 픽셀 화면과 로컬 타임라인을 같이 보고 싶을 때 쓴다. [Pixel Agents Multi](https://github.com/ray24724919/pixel-agents-multi) |
| **OMH 작업 그래프 / omher Desktop** | OMH의 TUI는 `/dag-ulw` 실행에서 작업 그래프와 진행 중인 작업을 보여준다. 별도 omher Desktop도 제공된다. | 픽셀 캐릭터보다 **A-02와 A-04가 끝났는지, A-05가 왜 대기 중인지**가 중요할 때 사용한다. [Oh My Hermes](https://github.com/rlaope/oh-my-hermes) |

프로젝트의 README와 배포 안내에서 지원 범위를 확인했다. 실제 Kim·Choi의 Mac에서 세션 관찰이나 설치 검증은 아직 이루어지지 않았다.

## 3. 한 사람의 Mac에서 시험하는 방법

1. **Xcode는 기존대로 열어둔다.** 두 종류의 세션을 VS Code 없이 먼저 보고 싶으면 Node.js 20.19 이상에서 아래처럼 Office for Claude Agents를 실행한다. 확인한 배포 버전은 0.2.6이며 문서상 기본 수신 주소는 루프백이다. Hermes가 위임한 작업을 보려면 해당 Mac에 실제 Codex나 Claude Code CLI 세션이 열렸는지 확인한다. [Office for Claude Agents 실행 안내](https://github.com/percheniy/office-for-claude-agents)

```sh
npx office-for-claude-agents@0.2.6
```

Pixel Office도 Node.js 18 이상에서 독립 브라우저를 열 수 있다. 다만 확인한 코드의 `server.listen(PORT, ...)`는 로컬 전용 수신 주소를 명시하지 않는다. 세션 로그를 읽는 서버이므로 실행 전에 루프백에만 바인딩되도록 확인한다. [Pixel Office 실행 안내](https://github.com/bignutchanon/pixel-office) · [서버 코드](https://github.com/bignutchanon/pixel-office/blob/HEAD/server/index.js)
2. **가볍게 Claude만 체험하려면 Pixel Agents 원본을 쓴다.** Node.js 20 이상에서 아래 명령을 실행한다. 로컬 주소에 연결하고 터미널 기능 없이 상태를 보는 설정이다. 공식 안내에서 시작 옵션을 확인한다. [Pixel Agents 실행 안내](https://github.com/pixel-agents-hq/pixel-agents#standalone-cli)

```sh
npx pixel-agents --host 127.0.0.1 --no-terminal
```

3. 작은 Codex 구현 작업 하나와 Claude 리뷰 하나를 실행하고 뷰어가 각 상태를 잡는지 확인한다. 테스트를 끝낸 세션과 응답이 필요한 세션이 구별되는지 본다. 함께 일하는 사람에게는 설치 방식과 확인한 지원 범위만 공유하고, 로컬 세션 로그나 실행 토큰이 포함된 뷰어 URL은 공유하지 않는다.
4. 한 사람이 먼저 써보고 실용적인 경우 상대도 자신의 Mac에서 같은 방법으로 설정한다. 팀 진행 상태는 먼저 합의했던 GitHub와 Discord에 남기고, 실제 검증 결과는 PR의 명령·테스트 출력과 iPad 검증표를 기준으로 확인한다.

## 4. 직접 만들 경우 쓸 라이브러리

아래는 **화면을 그리는 라이브러리**다. Claude Code, Codex, Hermes에서 실제 상태를 얻는 수집 기능은 별도로 필요하다. 먼저 기존 도구에서 어떤 정보가 부족한지 확인한 뒤 제작 범위를 정한다.

| 라이브러리 | 잘 맞는 화면 | 필요한 데이터 |
|---|---|---|
| **React Flow** | 태스크의 선행 관계, 검증 대기, 실패 위치를 보여주는 웹 그래프 | 태스크 ID, 선행 태스크, 상태, 검증 근거와 갱신 시각. [React Flow](https://reactflow.dev/) |
| **PixiJS** | 에이전트가 읽기·쓰기·대기 상태에 따라 움직이는 2D 픽셀 사무실 | 세션 ID, 에이전트 종류, 상태 이벤트와 갱신 시각. [PixiJS](https://pixijs.com/) |

팀이 공용으로 보는 화면을 만든다면, 서로의 로컬 채팅 전문을 합치기 전에 **태스크 ID, 담당자, 상태, PR 링크, 실기기 검증 대기 여부**로 표시할 수 있는지 먼저 검토한다. V0의 첫 적용은 기존 뷰어를 개인 Mac에서 시험하는 범위다.
