import Foundation

/// 저장 파일 형식 버전 1: `{ "formatVersion": 1, "drawingData": "<base64>" }`.
nonisolated struct InkPageEnvelope: Codable, Equatable, Sendable {
    static let currentFormatVersion = 1

    var formatVersion: Int
    var drawingData: Data

    init(snapshot: InkPageSnapshot) {
        formatVersion = Self.currentFormatVersion
        drawingData = snapshot.drawingData
    }

    var snapshot: InkPageSnapshot {
        InkPageSnapshot(drawingData: drawingData)
    }
}

/// 저장소가 구분해서 알려 주는 실패. 화면 문구는 `EditorModel`이 정한다.
nonisolated enum InkPageStoreError: Error, Equatable {
    case unsupportedFormatVersion(Int)
    case corruptedPayload
    case invalidDrawing
    case writeFailed
}
