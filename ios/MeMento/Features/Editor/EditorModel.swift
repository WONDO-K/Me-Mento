import Foundation
import Observation

/// 편집기 화면의 상태와 동작. 파일 I/O는 하지 않고, 저장은 `InkSaveCoordinator`에 맡긴다.
@Observable
final class EditorModel {
    static let fingerDrawingKey = "ink.allowsFingerDrawing"

    var tool: InkTool = .pen

    /// 손가락 필기. 기본값은 꺼짐이고 재실행 후에도 유지한다 (INK-01, D-03).
    var allowsFingerDrawing: Bool {
        didSet { defaults.set(allowsFingerDrawing, forKey: Self.fingerDrawingKey) }
    }

    private(set) var canUndo = false
    private(set) var canRedo = false

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private weak var undoManager: UndoManager?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        allowsFingerDrawing = defaults.bool(forKey: Self.fingerDrawingKey)
    }

    func canvasUndoManagerDidChange(_ manager: UndoManager?) {
        undoManager = manager
        refreshUndoState()
    }

    func drawingDidChange(_ drawingData: Data) {
        refreshUndoState()
        // TODO(A-05): coordinator.pageDidChange(InkPageSnapshot(drawingData: drawingData))로 넘긴다.
    }

    func undo() {
        undoManager?.undo()
        refreshUndoState()
    }

    func redo() {
        undoManager?.redo()
        refreshUndoState()
    }

    private func refreshUndoState() {
        canUndo = undoManager?.canUndo ?? false
        canRedo = undoManager?.canRedo ?? false
    }
}
