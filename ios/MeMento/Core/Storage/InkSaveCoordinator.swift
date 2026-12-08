import Foundation
import Observation

/// 저장 상태 (V0 계획 작업 3). 화면 문구는 `EditorModel`이 정한다.
enum SavePhase: Equatable, Sendable {
    case loading
    case ready
    case saving
    case saved
    case loadFailed
    case saveFailed
}

/// 초기 로드, 저장 순서, 최신 변경 우선, 실패·재시도를 맡는다 (INK-02, 테스트 C-01~C-03).
///
/// 지켜야 할 규칙
/// - 초기 로드가 끝나기 전과 `.loadFailed` 상태에서는 쓰지 않는다.
/// - 동시에 쓰기 하나만 실행하고, 그 사이 들어온 변경은 가장 최신 값만 이어서 기록한다.
/// - 오래된 쓰기의 성공으로 최신 변경을 `.saved`로 표시하지 않는다.
@Observable
final class InkSaveCoordinator {
    private(set) var phase: SavePhase = .loading
    private(set) var snapshot: InkPageSnapshot?

    @ObservationIgnored private let store: any InkPageStoring

    init(store: any InkPageStoring) {
        self.store = store
    }

    func load() async {
        fatalError("TODO(A-04): 저장소에서 읽어 .ready 또는 .loadFailed로 전이한다.")
    }

    func pageDidChange(_ snapshot: InkPageSnapshot) {
        fatalError("TODO(A-04): 최신 변경을 기록하고 저장을 예약한다.")
    }

    func retrySave() {
        fatalError("TODO(A-04): .saveFailed에서 최신 값을 다시 저장한다.")
    }

    func flushPending() {
        // 진행 중이거나 대기 중인 저장을 이어 처리한다. 실패 상태에서는 자동 반복하지 않는다.
        fatalError("TODO(A-04): flushPending")
    }
}
