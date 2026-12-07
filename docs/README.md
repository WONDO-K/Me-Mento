# Me-mento 프로젝트 문서

현재 작업본은 아래 경로에서 편집한다. **최근에 확정해 보관한 문서 묶음은 [v0.2](versions/v0.2/README.md)**다. 이전 버전과 변경 이유는 [문서 변경 이력](CHANGELOG.md)에서 확인한다.

## 현재 문서

| 문서 | 판단할 때 사용할 내용 |
|---|---|
| [개발 로드맵 및 우선순위표](development-roadmap.md) | 제품 V0~V4, P0~P3, 후속 후보의 의존성과 착수 조건 |
| [제품 기획서](product-plan.md) | 사용자와 사용 흐름, 제품 정책, 출시 요구사항 |
| [구현 명세서](implementation-spec.md) | 상태, 데이터, 권한, 실패·재시도, 인수 시나리오 |
| [프로젝트 출범 계획서](project-kickoff.md) | M0~M6 검증 순서, 파일럿, 출시 판단 기준 |
| [UX 스토리보드](ux-storyboard.md) | 사용자 행동, 화면 상태, 사용성 검토 과제 |
| [iPad 필기 프로토타입 구현 계획](superpowers/plans/2026-11-25-ipad-ink-prototype.md) | 제품 V0의 작업 순서, 빌드 명령, 실기기 검증표 |
| [개인정보처리방침 초안](privacy-policy.md) | V1의 데이터 처리와 공개·삭제 안내, 출시 전 확정 항목 |
| [구현 태스크 1차 분담안](implementation-task-allocation.md) | Kim·Choi의 V0~V1 임시 담당, 인수 기준, 재분담 조건 |
| [Codex·Claude 사용량과 비용 추정](ai-usage-estimate.md) | Kim·Choi 2인 예상 토큰, 구독 비용과 역할 분담, 실측 기준 |
| [Codex·Claude 오케스트레이션 운영안](ai-orchestration.md) | V0 작업 순서, 구현·검토 인계, 사람의 반영 승인과 자동화 범위 |
| [Hermes Agent 설정 및 운영 가이드](hermes-agent-guide.md) | 채택 이유, Mac 설치, 계정·과금 경로, V0 작업과 iPad 검증 인계 |
| [에이전트 팀 시각화 검토](agent-team-visualization.md) | Xcode·VS Code 병행, 브라우저와 독립 앱 후보, 자체 시각화 라이브러리 |

## 보관 버전

| 문서 묶음 | 내용 | 기준 커밋 |
|---|---|---|
| [v0.2](versions/v0.2/README.md) | 로드맵과 기존 문서의 범위·정책을 통일한 판 | `049a773` |
| [v0.1](versions/v0.1/README.md) | 개발 로드맵과 기능 우선순위표가 처음 갖춰진 판 | `7760d9d` |

[최초 통합 명세](superpowers/specs/2026-11-24-me-mento-product-design.md)는 2026-11-24 당시의 합의를 담은 별도 원본이다.

## 문서 버전 관리

1. 평소 수정은 현재 문서에서 진행한다. 같은 정책을 여러 문서가 다루면 관련 요구사항 ID, 로드맵 후보, 검증 절차를 함께 확인한다.
2. 합의나 단계 검토를 마쳐 문서 묶음을 확정하면, 그 시점에 확정된 문서를 다음 버전 폴더에 보관한다. 폴더 안의 문서 링크가 같은 버전을 가리키는지 확인한다. 예를 들어 다음 묶음은 `versions/v0.3/`에 둔다.
3. [문서 변경 이력](CHANGELOG.md)에 확정 날짜, 기준 커밋, 변경 이유와 영향을 받은 문서를 기록하고 이 목록의 최신 버전을 갱신한다. 확정된 폴더의 본문은 그대로 보존한다.

문서 묶음의 **v0.1·v0.2**는 제품 로드맵의 **V0~V4** 및 개발 단계 **M0~M6**과 독립이다. 오탈자나 초안 수정은 현재 문서의 Git 이력으로 추적한다.
