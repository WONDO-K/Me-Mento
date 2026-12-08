# V0 앱 구조와 1~3단계 기술 설계

현재 작업본 · 2026-12-09 · 제품 V0(M0~M2)와 V1의 M3 개인 노트 · Kim 초안, Choi 검토 전

[V0 필기 구현 계획](2026-11-25-ipad-ink-prototype.md) · [코드 컨벤션](../../code-convention.md) · [Git 컨벤션](../../git-convention.md) · [구현 명세 §1·§3](../../implementation-spec.md) · [출범 계획 §3](../../project-kickoff.md#3-개발-단계와-전환-조건) · [태스크 분담안](../../implementation-task-allocation.md)

**대응 관계** · Notion "Me-mento 구현 순서"의 1단계 필기 실험 = M1(A-02), 2단계 한 페이지 저장 = M2(A-03~A-06), 3단계 개인 노트 = M3의 개인 노트 부분(A-07·A-08)이다. 저장소의 M3에는 PDF·워드 가져오기(DOC-01)도 들어 있다(§8-2).

## 1. 출발점

- 앱은 `main`에서 **새 Xcode 프로젝트로 시작**한다. 구조는 이 문서와 [코드 컨벤션](../../code-convention.md)을 따른다.
- `prototype` 브랜치(`ffcbbd0`)는 PencilKit을 맛보려고 만든 코드다. **동결된 참고 자료**로만 쓰고, 합치거나 그대로 옮기지 않는다. 확인할 때는 `git show origin/prototype:ios/MeMento/MeMentoApp.swift`를 쓴다.

prototype에서 참고할 만한 부분은 다음과 같다.

| 참고할 부분 | 이 문서에서 쓰는 곳 |
|---|---|
| `drawingPolicy`를 `.pencilOnly`/`.anyInput`으로 전환하고 `@AppStorage("ink.allowsFingerDrawing")`에 저장 | `EditorModel`, `PencilCanvasView` |
| `PKCanvasView`를 화면 갱신 사이에 유지하고, 도구가 바뀔 때만 `tool`을 다시 설정 | `PencilCanvasView` |
| 고정 페이지 크기(1600×2000)와 확대 0.5~3배 | `PencilCanvasView` |
| `canvas.undoManager`로 실행 취소·다시 실행 | `EditorModel` |
| 로드 실패 시 편집을 막고 기존 파일을 보존 | `InkSaveCoordinator` (`.loadFailed`) |
| 텍스트 상자 배치·서식 | V0에서는 쓰지 않는다. M3 텍스트 메모 설계 때 다시 본다. |

## 2. V0 구조

```
ios/
├── MeMento.xcodeproj
├── MeMento/
│   ├── App/
│   │   ├── MeMentoApp.swift
│   │   └── AppDependencies.swift
│   ├── Features/
│   │   └── Editor/
│   │       ├── EditorView.swift
│   │       ├── EditorModel.swift
│   │       ├── EditorToolbar.swift
│   │       └── SaveStatusView.swift
│   ├── Core/
│   │   ├── Model/
│   │   │   └── InkPageSnapshot.swift
│   │   ├── Ink/
│   │   │   ├── PencilCanvasView.swift
│   │   │   ├── InkTool.swift
│   │   │   └── InkDrawingValidator.swift
│   │   └── Storage/
│   │       ├── InkPageStoring.swift
│   │       ├── InkPageStore.swift
│   │       ├── InkPageEnvelope.swift
│   │       └── InkSaveCoordinator.swift
│   └── Resources/
│       ├── Assets.xcassets
│       └── Localizable.xcstrings
└── MeMentoTests/
    ├── Core/Storage/
    │   ├── InkPageStoreTests.swift
    │   └── InkSaveCoordinatorTests.swift
    └── Support/
        └── ControllableInkPageStore.swift
```

| 파일 | 책임 | 하지 않는 것 | 태스크 |
|---|---|---|---|
| `MeMentoApp` | `@main`. `AppDependencies`로 조립하고 `scenePhase`가 비활성·백그라운드가 될 때 `flushPending()`을 한 번 호출 | 저장·화면 로직 | A-05 |
| `AppDependencies` | 실제 저장 경로, `InkPageStore`, `InkSaveCoordinator` 생성. Debug에서만 `--ink-test-store`, `--ink-fail-next-write`, `--ink-seed-corrupt` 해석 | 상태 보관 | A-01, A-05 |
| `EditorView` | 도구 막대 + 상태 + 캔버스 배치 | 저장 호출, 파일 접근 | A-02 |
| `EditorModel` | 선택 도구, 손가락 필기 설정, 실행 취소 가능 여부, 저장 상태 문구. 캔버스 변경을 스냅샷으로 만들어 조정자에 전달 | 파일 I/O | A-02, A-05 |
| `EditorToolbar` | 펜·지우개, 손가락 필기 토글, 실행 취소·다시 실행 버튼 | 상태 판단 | A-02 |
| `SaveStatusView` | `저장 중…` / `저장됨` / 실패 안내 + `다시 시도` (UX-01) | — | A-05 |
| `InkPageSnapshot` | 저장 단위 값 타입 | PencilKit import | A-03 |
| `PencilCanvasView` | `PKCanvasView` 래퍼. 입력 정책, 도구, 초기 Drawing 1회 반영, 변경·UndoManager 전달 | 저장 판단 | A-02, A-05 |
| `InkTool` | 펜·지우개 → `PKTool` 변환 | — | A-02 |
| `InkDrawingValidator` | Drawing 바이트가 `PKDrawing`으로 복원되는지 검사. `InkPageStore`에 주입한다 | 파일 접근 | A-03 |
| `InkPageStoring` | 저장소 프로토콜 (테스트 대역 경계) | — | A-03 |
| `InkPageStore` | 파일 읽기·형식 검증·원자적 교체 | 상태 표시 | A-03 |
| `InkPageEnvelope` | 형식 버전 1 인코딩·디코딩과 버전 검사 | 파일 접근 | A-03 |
| `InkSaveCoordinator` | 초기 로드, 저장 순서, 최신 변경 우선, 실패·재시도, `SavePhase` | 화면 문구 | A-04 |
| `ControllableInkPageStore` | 테스트에서 저장 완료 시점과 실패를 지정하는 가짜 저장소 | — | A-04 |

**의존 방향** · `App → Features → Core`. `Core/Model`은 Foundation만 쓴다. `Core/Storage`는 `Core/Model`만 안다. `Core/Ink`만 PencilKit을 import한다.

**데이터 흐름**

```mermaid
flowchart LR
    C["PencilCanvasView"] -- "Drawing 변경 (Data)" --> M["EditorModel"]
    M -- "InkPageSnapshot" --> S["InkSaveCoordinator"]
    S -- "save / load" --> P["InkPageStore"]
    P -- "파일" --> F[("Application Support/MeMento/page.ink")]
    S -- "SavePhase" --> M
    M --> V["SaveStatusView"]
```

**현재 상태 (2026-12-09)** · 위 구조의 앱 쪽 파일은 모두 만들어져 있고 빌드된다. 편집기·캔버스·도구는 동작하는 최소 구현이며, 저장 쪽(`InkPageStore`의 `load`·`save`, `InkSaveCoordinator`의 메서드)은 계약만 있고 본문은 `fatalError("TODO(A-0x)")`다. 아직 어디서도 호출하지 않는다. 테스트 쪽 파일(`InkPageStoreTests`, `InkSaveCoordinatorTests`, `ControllableInkPageStore`)은 A-03·A-04에서 테스트부터 작성한다.

## 3. 주요 타입의 모양

계획 문서 작업 2~4의 인터페이스를 따르되, 저장 단위를 `Data` 대신 `InkPageSnapshot`으로 감쌌다. V0에는 필드가 하나뿐이지만, M3에서 텍스트 메모를 추가할 때 프로토콜을 바꾸지 않아도 된다.

```swift
// Core/Model
nonisolated struct InkPageSnapshot: Equatable, Sendable {
    var drawingData: Data          // PKDrawing.dataRepresentation()
}

// Core/Storage
nonisolated protocol InkPageStoring: Sendable {
    func load() async throws -> InkPageSnapshot?   // 파일이 없을 때만 nil
    func save(_ snapshot: InkPageSnapshot) async throws
}

nonisolated struct InkPageStore: InkPageStoring {
    typealias AtomicWrite = @Sendable (Data, URL) throws -> Void
    init(fileURL: URL, writeAtomically: @escaping AtomicWrite = { try $0.write(to: $1, options: .atomic) })
}

enum SavePhase: Equatable { case loading, ready, saving, saved, loadFailed, saveFailed }

@Observable
final class InkSaveCoordinator {        // 앱 대상 기본 격리: MainActor
    private(set) var phase: SavePhase
    private(set) var snapshot: InkPageSnapshot?
    init(store: any InkPageStoring)
    func load() async
    func pageDidChange(_ snapshot: InkPageSnapshot)
    func retrySave()
    func flushPending()
}
```

- 앱 대상의 기본 격리를 `MainActor`로 두므로, 메인 스레드와 무관한 값 타입·저장소에는 `nonisolated`를 붙인다. Approachable Concurrency에서는 `nonisolated async` 함수가 호출한 쪽(메인)에서 실행되므로, 파일 I/O를 메인 밖으로 보낼 방법(`@concurrent` 또는 `actor`)은 A-03에서 테스트와 함께 정한다.
- `InkSaveCoordinator`의 상태 규칙과 테스트 C-01~C-03은 계획 작업 3을 그대로 따른다. 계획의 `drawingDidChange(Data)`가 `pageDidChange(InkPageSnapshot)`로 바뀌었다는 점만 다르다.
- `EditorModel`은 `phase`를 화면 문구로 바꾼다. `Core`는 한국어 문구를 모른다.

## 4. 저장 형식 (버전 1)

| 항목 | 값 |
|---|---|
| 경로 | Application Support `MeMento/page.ink`. 테스트는 임시 디렉터리, Debug의 `--ink-test-store`는 별도 경로 |
| 내용 | JSON `{ "formatVersion": 1, "drawingData": "<base64>" }` |
| 읽기 | 파일 없음 → `nil`. 디코딩 실패, 모르는 버전, Drawing 복원 실패 → 오류. 어느 경우든 파일을 건드리지 않는다. |
| 쓰기 | 상위 폴더를 준비하고 원자적으로 교체한다. 실패하면 이전 파일이 남는다. |

Drawing 자체의 유효성(PKDrawing으로 복원되는지)은 PencilKit을 아는 쪽에서 확인해야 한다. `InkPageStore`에 `validate: @Sendable (Data) throws -> Void`를 주입하고, 앱에서는 `PKDrawing(data:)`로 검사한다. 이렇게 하면 `Core/Storage`가 PencilKit에 의존하지 않는다(S-02의 "유효한 봉투 안의 잘못된 Drawing").

## 5. Xcode 프로젝트 만들기 (A-01, 맥에서 직접)

1. 이전 빌드에서 남은 폴더를 지운다: `rm -rf ios/MeMento.xcodeproj ios/DerivedData ios/.DS_Store`
2. Xcode → **File → New → Project → iOS → App**
   - Product Name `MeMento`, Organization Identifier `com.wondok` (번들 ID `com.wondok.memento`)
   - Interface **SwiftUI**, Language **Swift**, Testing System **Swift Testing**, Storage **None**
   - 저장 위치는 저장소의 `ios` 폴더. **Create Git repository는 끈다** (이미 저장소다).
   - UI 테스트 대상이 같이 생기면 지운다(필요해질 때 추가).
3. 앱 대상 **General**
   - Supported Destinations: **iPad만** 남긴다.
   - Minimum Deployments: **iPadOS 17.0** (제품 최소 버전은 M3 전에 확정, §8-1)
4. 앱 대상 **Build Settings**
   - Swift Language Version: **Swift 6**
   - Default Actor Isolation: **MainActor**
   - Approachable Concurrency: **Yes**
   - 테스트 대상도 Swift 6으로 맞춘다.
5. **Product → Scheme → Manage Schemes**에서 `MeMento`의 **Shared**를 켠다. `xcshareddata`는 커밋한다.
6. 기본 생성 파일(`ContentView.swift`)은 지우고, `MeMentoApp.swift`는 `App/` 폴더로 옮긴다.
7. iPad 시뮬레이터에서 한 번 실행해 빈 화면을 확인하고, 실제 iPad에서도 실행해 기기 모델·iPadOS·Pencil·Xcode 버전을 기록한다(M0).

새 프로젝트는 폴더를 그대로 따라가는 그룹(folder-synchronized group)을 쓴다. `ios/MeMento/` 아래에 파일을 만들면 Xcode가 자동으로 포함하므로 `project.pbxproj`를 손으로 고치지 않는다.

## 6. 3단계 · 개인 노트 (M3, A-07·A-08)

M2 판정 뒤 착수한다. 아래는 M3 설계 회의의 초안이다.

### 6.1 저장 방식

| 데이터 | 저장 | 이유 |
|---|---|---|
| 노트·페이지 목록, 제목, 태그, 순서, 마지막 위치 | **SwiftData** | 목록·검색·정렬을 쿼리로 처리한다. Apple 기본 제공이라 설치가 없다. |
| 페이지 필기 내용 | **페이지별 파일** `Notes/<noteID>/<pageID>.ink` (형식 버전 2) | 크고 자주 바뀌는 데이터다. V0에서 검증한 원자적 파일 저장을 그대로 재사용한다. |
| 서버 (M5) | **PostgreSQL** | Spring Boot와 가장 무난한 조합. 호스팅은 M5 설계 때 정한다. |

- 화면과 조정자는 `NoteRepository` 프로토콜만 안다. SwiftData에 문제가 생기면 GRDB(SQLite) 등으로 바꿔도 `Core/Storage` 안에서 끝난다.
- V0의 `page.ink`는 M3 첫 실행 때 노트 하나·페이지 하나로 옮긴다. 원본 파일은 이전 성공을 확인한 뒤에도 한동안 보존한다.
- 로컬 스키마를 바꿀 때는 기존 데이터로 이전·재실행 테스트를 한다(명세 §3.2).

### 6.2 데이터 모델 초안

| 엔터티 | 필드 |
|---|---|
| `Note` | `id: NoteID`, `title`, `tags`, `sourceKind`(빈 필기·마인드맵·가져온 문서), `pageOrder: [PageID]`, `lastTab`, `lastPageID`, `createdAt`, `modifiedAt`. 자리만 잡아 두는 필드: `mindMapID`(M4), `provenance`(M5 사본 출처·재공개 근거), `publishRestricted`(가져온 문서의 공개 제한) |
| `Page` | `id: PageID`, `noteID`, `size`, `background`(빈 종이·줄노트·문서 페이지 참조), `modifiedAt` |
| 페이지 내용 파일 | Drawing 데이터, 텍스트 메모 목록(각각 `id`, 페이지 좌표의 원점·크기, 본문) |

- 노트 ID는 제목·순서·계정이 바뀌어도 유지한다. M6 백업 복원이 "같은 원본 ID + 내용 비교"로 판정하므로(명세 §7) ID 안정성이 이후 단계의 전제다.
- 저장 작업은 `(NoteID, PageID)`를 함께 넘긴다. 페이지를 바꾼 뒤 도착한 이전 페이지의 저장 결과가 새 페이지 화면을 바꾸지 않아야 한다(명세 §3.1).
- 단순 열람으로 `modifiedAt`을 갱신하지 않는다. 마지막으로 보던 페이지가 사라졌으면 남은 첫 페이지를 연다(명세 §2).
- 여기서 저장 조정자의 두 번째 사용처(페이지별)가 생긴다. 이때 V0의 `InkSaveCoordinator`를 일반화할지 판단한다.

### 6.3 화면

| 화면 | 범위 | 요구사항 | 담당 |
|---|---|---|---|
| 홈 | 최근 수정 노트, 새 노트 진입 | NAV-01 | Kim |
| 새 노트 | 빈 필기로 시작. 취소하면 노트를 만들지 않는다. | NOTE-01 | Kim |
| 내 노트 | 개인 태그 필터, 제목 검색, 최근 수정순 | NOTE-01 | Kim |
| 편집기 | 페이지 추가·전환, 형광펜·줄노트·텍스트 메모, 마지막 페이지 복원 | INK-01 | Kim |
| 라이브러리 저장 | 노트·페이지 영속화, 페이지별 저장, 이전 테스트 | INK-02·DATA-01 | Choi |

**완료 기준** · 노트 두 개에 각각 페이지 세 개를 만들어 번갈아 편집하고 재실행해도 섞이지 않는다. 첫 사용자 테스트에서 테스터가 설명 없이 빈 노트를 만들고, 두 페이지에 쓰고, 재실행 후 원하는 페이지에서 이어 쓸 수 있으면 M4로 넘어간다.

## 7. 진행 순서

각자 주 8~10시간을 가정한 **계획용 추정**이다.

| 주차 | Kim | Choi | 끝났다고 볼 기준 |
|---|---|---|---|
| 1 | §5 프로젝트 생성, 빈 앱 실기기 실행, 폴더 뼈대 (A-01) | `InkPageSnapshot`·`InkPageStoring` 확정, `InkPageStore`와 S-01~S-04 (A-03) | 빈 앱이 iPad에서 실행된다. S 테스트가 통과한다. |
| 2 | `PencilCanvasView`·`EditorView`, 실제 iPad에서 D-01~D-03 (A-02 → **M1 판정**) | `InkSaveCoordinator`와 C-01~C-03 (A-04) | M1 판정 기록, C 테스트 통과 |
| 3 | 편집기와 조정자 연결: 저장 상태, 실행 취소 버튼 상태, `scenePhase`, Debug 인자 (A-05) | A-05 검토: 실패 주입, 최신 편집 보존 | 통합 빌드에서 자동 저장과 재시도가 동작한다. |
| 4 | 함께 실제 iPad에서 D-01~D-07과 전체 테스트 (A-06) | 결과 정리 | **M2 판정**, 미실행 항목 명시 |
| 5 | M3 설계 회의: §6 확정, §8 결정 | 같이 | 확정한 M3 계약을 구현 명세에 반영 |
| 6~ | 홈·내 노트·페이지 전환 (A-07) | 라이브러리 저장과 이전 (A-08) | §6.3 완료 기준 |

1주차는 Kim이 `Features`·`App`, Choi가 `Core/Storage`를 맡아 같은 파일을 건드리지 않는다. Xcode 프로젝트 설정(§5)이 먼저 머지된 뒤 두 브랜치를 시작한다.

## 8. 정해야 할 것

| # | 항목 | 선택지 | 결정 시점 |
|---|---|---|---|
| 1 | 제품 최소 iPadOS | 17.0 유지 / 18.0 (SwiftData 안정성이 나아진 버전) | M3 전 (출범 계획 §2) |
| 2 | 3단계에 문서 가져오기 포함 | 저장소 M3대로 포함 / M3를 개인 노트와 문서 가져오기로 나누기 | 5주차 |
| 3 | M3 기기 내 저장 | SwiftData + 페이지 파일(제안) / GRDB + 파일 / 모두 파일 | 5주차 |
| 4 | 도구 범위 | INK-01대로 펜·지우개(M1), 형광펜(M3) / prototype처럼 연필·색·굵기도 제공 | A-02 착수 전 |
| 5 | 회전 검증 | 명세 §3.1은 회전 후에도 같은 위치를 요구하지만 D-01~D-07에는 회전 항목이 없다. 검증표에 추가할지 | A-06 전 |
