# Me-mento 코드 컨벤션

현재 작업본 · 2026-12-08 · Kim 초안, Choi 검토 전

[Git 컨벤션](git-convention.md) · [구현 명세서](implementation-spec.md) · [V0 필기 구현 계획](superpowers/plans/2026-11-25-ipad-ink-prototype.md)

**원칙** · 튼튼하게 만들되 과하게 만들지 않는다. 추상화는 경계(저장소·시스템·시간)와 실제로 반복되는 곳에만 둔다. `prototype` 브랜치는 PencilKit 동작을 확인할 때 참고하고, 구조는 이 문서대로 새로 만든다.

## 1. 도구

| 대상 | 도구 | 설정 파일 |
|---|---|---|
| Swift 포맷·린트 | **swift-format** (Xcode에 포함, 별도 설치 없음) | `.swift-format` |
| Kotlin | Kotlin 공식 스타일 + IntelliJ/VS Code 기본 포맷터 | `.editorconfig` |
| 공통 (들여쓰기·줄끝·인코딩) | EditorConfig | `.editorconfig` |

```sh
./scripts/format.sh          # Swift 파일을 규칙대로 고친다
./scripts/format.sh --check  # 고치지 않고 위반만 보고한다 (PR 전에)
```

Xcode에서는 **Editor → Structure → Format File with 'swift-format'**으로 지금 파일만 정리할 수 있다. 포맷은 도구에 맡기고, 리뷰에서는 모양 이야기를 하지 않는다.

린트 규칙이 부족하다고 느껴지면 SwiftLint를 나중에 추가한다. swift-format과 함께 쓸 수 있다.

## 2. Swift 언어 설정

- **Swift 6 언어 모드**와 엄격한 동시성 검사를 켠다. 데이터 경쟁을 컴파일 단계에서 잡는다.
- 앱 대상은 **기본 격리를 `MainActor`로** 둔다. UI 코드에 `@MainActor`를 매번 붙이지 않아도 된다. 파일 I/O처럼 메인 스레드 밖에서 할 일만 `nonisolated`나 별도 `actor`로 뺀다.
- 배포 대상은 iPadOS 17.0이다(제품 최소 버전은 M3 전에 확정). 그래서 상태 관리는 `ObservableObject` 대신 **`@Observable`**(Observation 프레임워크)을 쓴다.
- 외부 패키지는 쓰지 않고 시작한다. 추가할 때는 Kim·Choi가 합의한다.

## 3. 폴더 구조

한 앱 대상 안에서 폴더로 경계를 나눈다. Swift 패키지로 모듈을 쪼개는 일은 빌드 시간이나 경계 위반이 실제 문제가 될 때(M3 이후) 다시 본다.

```
ios/
├── MeMento/
│   ├── App/                  앱 진입점, 의존성 조립
│   ├── Features/             화면 단위 기능
│   │   └── Editor/           EditorView, EditorModel, 하위 뷰
│   ├── Core/                 화면과 무관한 기능
│   │   ├── Ink/              PencilKit 래퍼, 도구·입력 모드
│   │   ├── Storage/          파일 저장, 저장 조정자, 형식 버전
│   │   └── Model/            InkPageSnapshot, ID 타입 등 값 타입
│   ├── Shared/               여러 기능이 쓰는 UI 컴포넌트, 확장
│   └── Resources/            Assets, Localizable.xcstrings
├── MeMentoTests/             Core·Features 구조를 그대로 따라간다
└── MeMento.xcodeproj
```

**의존 방향** · `Features → Core → (Foundation, PencilKit)`. `Core`는 `Features`를 모른다. `Core/Model`은 아무것도 import하지 않는 순수 값 타입으로 둔다(PencilKit 타입 대신 `Data`를 쓴다). `App`만 모든 것을 알고 조립한다.

M3에서 `Features/Home`, `Features/NoteList`, M4에서 `Features/MindMap`이 같은 방식으로 추가된다.

## 4. 이름

[Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/)를 따른다.

| 대상 | 규칙 | 예 |
|---|---|---|
| 타입, 프로토콜 | UpperCamelCase | `InkPageStore`, `SaveCoordinator` |
| 함수, 변수, enum case | lowerCamelCase | `loadPage()`, `isSaving`, `.saveFailed` |
| 능력을 나타내는 프로토콜 | `-ing` / `-able` | `InkPageStoring` |
| Bool | `is`, `has`, `can`, `should`로 시작 | `canUndo`, `hasUnsavedChanges` |
| 파일 | 주요 타입 이름과 같게, 파일 하나에 주요 타입 하나 | `InkPageStore.swift` |
| 테스트 | 대상 이름 + `Tests` | `InkPageStoreTests.swift` |

- 식별자는 영어로 쓰고, 화면 문구·주석·문서는 한국어로 쓴다.
- 약어는 한 단어처럼 다룬다: `noteID`, `pageURL`, `jsonData`.
- 길어도 뜻이 분명한 이름을 고른다. `mgr`, `tmp`, `data2` 같은 이름은 쓰지 않는다.

## 5. 타입과 추상화 기준

**값 타입을 기본으로 한다.** 모델은 `struct`, 상태 묶음은 `enum`을 쓴다. 정체성이나 공유 상태가 필요할 때만 `class`(`final`)나 `actor`를 쓴다.

**ID는 전용 타입으로 감싼다.** 노트 ID와 페이지 ID를 실수로 바꿔 넘기는 일을 컴파일러가 막는다. 비용이 거의 없고 명세의 "페이지가 섞이지 않는다" 요구와 바로 연결된다.

```swift
struct NoteID: Hashable, Codable, Sendable {
    let rawValue: UUID
}
```

**프로토콜은 경계에만 둔다.** 테스트에서 바꿔 끼워야 하는 것(파일 시스템, 저장소, 시계, 시스템 이벤트)에만 프로토콜을 만든다. 구현이 하나뿐이고 바꿀 일도 없는 타입에 프로토콜을 미리 만들지 않는다.

```swift
// ✅ 저장소는 테스트에서 실패를 주입해야 하므로 프로토콜
protocol InkPageStoring: Sendable {
    func load() async throws -> InkPageSnapshot?
    func save(_ snapshot: InkPageSnapshot) async throws
}

// ❌ 화면 모델마다 프로토콜을 만들지 않는다
protocol EditorModeling { ... }
```

**공통화는 두 번째 사용처가 생길 때 한다.** 처음에는 구체 타입으로 만든다. 같은 코드가 두 곳에 생기면 공통점을 비교하고, 세 번째가 보이면 확실히 묶는다. 예: 저장 조정자는 V0에서 페이지 전용으로 만들고, M4 마인드맵 저장에서 같은 순서 보장이 필요해지면 제네릭으로 일반화한다.

**의존성은 생성자로 받는다.** 싱글턴과 전역 상태를 쓰지 않는다. `App`에서 실제 구현을 만들어 넘기고, 테스트에서는 가짜를 넘긴다. 의존성이 3~4개를 넘으면 `AppDependencies` 같은 묶음 구조체를 만든다.

```swift
@Observable
final class EditorModel {
    private let coordinator: SaveCoordinator
    init(coordinator: SaveCoordinator) { self.coordinator = coordinator }
}
```

**접근 수준** · 기본은 `internal`(생략)이다. 파일 안에서만 쓰는 것은 `private`으로 둔다. 상속하지 않을 클래스는 `final`을 붙인다. 앱 대상 하나이므로 `public`은 쓰지 않는다.

## 6. SwiftUI

- **View는 그리기만 한다.** 저장, 파일 접근, 상태 전이 같은 로직은 `@Observable` 모델(`EditorModel`)에 둔다. View에는 화면 상태를 읽고 사용자 동작을 모델 메서드로 넘기는 코드만 남긴다.
- `body`가 한 화면을 넘어가면 하위 View로 나눈다. 재사용하지 않더라도 이름이 붙은 하위 View가 읽기 쉽다.
- `UIViewRepresentable`(PencilKit 캔버스 등)은 `Core/Ink`에 두고, `updateUIView`에서 값이 바뀌었을 때만 UIKit 쪽을 갱신한다. 기존 Drawing을 다시 넣지 않는다.
- 화면 문구는 `Text("저장 중…")`처럼 그대로 쓴다. `Localizable.xcstrings`(String Catalog)가 있으면 Xcode가 자동으로 모아 준다. 문구를 코드 여러 곳에 복사하지 않는다.
- 접근성: 아이콘만 있는 버튼에는 `accessibilityLabel`을 붙인다. 터치 영역은 44pt 이상으로 둔다.

## 7. 동시성

- `async`/`await`를 쓴다. 완료 핸들러(콜백)와 `DispatchQueue`는 새로 쓰지 않는다. 시스템 API가 콜백만 줄 때는 `withCheckedContinuation`으로 감싼다.
- 여러 곳에서 동시에 접근하는 가변 상태는 `actor`로 보호한다.
- 모델 간에 오가는 값은 `Sendable`이어야 한다. 값 타입은 대부분 자동으로 만족한다.
- `Task { }`로 띄운 작업은 화면이 사라질 때 취소되는지 확인한다. SwiftUI에서는 `.task { }` 수정자를 먼저 고려한다.
- 테스트에서 `sleep`이나 실제 시간 지연에 기대지 않는다. 완료 시점을 테스트가 제어하는 가짜 객체를 쓴다(V0 계획 작업 3).

## 8. 에러 처리

- 강제 언래핑(`!`), `try!`, 암묵적 언래핑 옵셔널(`String!`)은 쓰지 않는다. `.swift-format`이 잡아낸다. 테스트 코드에서는 `try #require(...)`나 `XCTUnwrap`을 쓴다.
- 영역별로 에러 enum을 둔다. 원인을 구분할 수 있게 case를 나눈다.

```swift
enum InkPageStoreError: Error, Equatable {
    case unsupportedFormatVersion(Int)
    case corruptedPayload
    case writeFailed
}
```

- 사용자에게 보여 줄 문구는 UI 계층(모델)에서 에러를 해석해 만든다. `Core`는 한국어 문구를 모른다.
- 에러를 삼키지 않는다. `try?`는 실패해도 정말 괜찮은 곳에만 쓰고, 이유를 한 줄 주석으로 남긴다.

## 9. 로그와 주석

- `print` 대신 `os.Logger`를 쓴다. `subsystem`은 번들 ID, `category`는 영역(`storage`, `ink`)으로 둔다.
- 필기 내용, 노트 제목, 사용자 텍스트는 로그에 남기지 않는다. 개수·크기·상태만 남긴다.
- 주석은 **왜**를 쓴다. 코드가 무엇을 하는지는 이름으로 드러낸다. 명세와 연결된 규칙은 ID를 남긴다.

```swift
// 로드 실패 상태에서는 쓰지 않는다. 빈 페이지가 정상 저장본을 덮지 않게 한다 (C-03, INK-02).
```

- `TODO`에는 태스크 ID나 이름을 붙인다: `// TODO(A-05): 백그라운드 진입 시 flush`.

## 10. 테스트

- 새 단위 테스트는 **Swift Testing**(`import Testing`, `@Test`, `#expect`)으로 쓴다. Xcode에 포함돼 있고 `xcodebuild test`로 함께 실행된다. UI 테스트가 필요해지면 XCTest를 쓴다.
- 계획 문서의 테스트 ID를 표시 이름에 넣어 추적한다.

```swift
@Test("S-01 페이지 파일이 없으면 nil을 반환한다")
func missingFileReturnsNil() async throws { ... }
```

- 테스트 파일 위치는 대상 코드와 같은 폴더 구조를 따른다(`MeMentoTests/Core/Storage/InkPageStoreTests.swift`).
- 파일을 다루는 테스트는 임시 디렉터리를 쓰고, 실제 앱 저장 경로를 건드리지 않는다.
- `Core`의 저장·상태 전이 로직은 테스트를 먼저 쓴다(계획 작업 2·3). 화면은 실기기·시뮬레이터 확인과 검증표로 확인한다.

## 11. Kotlin 백엔드

V1 M5 전까지는 `/health` 정도라 최소한만 정한다.

- [Kotlin 공식 코딩 컨벤션](https://kotlinlang.org/docs/coding-conventions.html)을 따르고, 들여쓰기 4칸이다.
- 패키지는 `com.memento.backend.<영역>`(`auth`, `share`, `note`)으로 나눈다.
- 컨트롤러는 요청·응답 변환만 하고, 규칙은 서비스에 둔다. 권한 판정은 서버에서 매번 한다(명세 §5.1).
- 본격적으로 개발할 때(M5) ktlint를 Gradle에 붙일지 정한다.

## 12. 리뷰 체크리스트

PR 템플릿의 "확인한 것"과 함께 본다.

- [ ] `./scripts/format.sh --check` 통과
- [ ] 강제 언래핑·`try!`·`print` 없음
- [ ] View에 저장·파일 로직이 섞이지 않음
- [ ] 새 프로토콜·제네릭이 있다면, 실제로 두 번째 구현이나 테스트 대역이 있음
- [ ] 저장 관련 변경은 불변식(이전 정상 저장본 보존, 로드 실패 시 쓰지 않음)을 지킴
- [ ] 명세 ID·태스크 ID가 커밋 또는 주석에 연결됨
