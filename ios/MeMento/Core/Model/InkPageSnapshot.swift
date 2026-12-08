import Foundation

/// 한 페이지의 저장 단위. V0는 PencilKit Drawing 바이트(`PKDrawing.dataRepresentation()`)만 담는다.
/// M3에서 텍스트 메모를 추가할 때는 필드만 늘리고 `InkPageStoring` 계약은 그대로 둔다.
nonisolated struct InkPageSnapshot: Equatable, Sendable {
    var drawingData: Data
}
