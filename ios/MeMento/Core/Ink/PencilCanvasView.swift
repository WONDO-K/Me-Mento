import PencilKit
import SwiftUI

/// `PKCanvasView`를 SwiftUI에 연결한다.
/// 캔버스는 화면 갱신 사이에 유지하고, 입력 정책과 도구는 바뀌었을 때만 다시 설정한다.
struct PencilCanvasView: UIViewRepresentable {
    static let pageSize = CGSize(width: 1600, height: 2000)

    var tool: InkTool
    var allowsFingerDrawing: Bool
    /// 페이지를 준비할 때 한 번만 반영하는 초기 Drawing. 이후 바뀌어도 다시 넣지 않는다 (A-05).
    var initialDrawingData: Data?
    var onDrawingChanged: (Data) -> Void
    var onUndoManagerChanged: (UndoManager?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onDrawingChanged: onDrawingChanged, onUndoManagerChanged: onUndoManagerChanged)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .systemBackground
        canvas.contentSize = Self.pageSize
        canvas.minimumZoomScale = 0.5
        canvas.maximumZoomScale = 3

        // 저장소가 이미 검증한 데이터만 들어온다. 그래도 실패하면 빈 캔버스로 두고 저장 쪽 오류 표시에 맡긴다.
        if let initialDrawingData, let drawing = try? PKDrawing(data: initialDrawingData) {
            canvas.drawing = drawing
        }
        // 초기 Drawing을 넣은 뒤에 delegate를 연결해야 복원이 새 편집으로 저장되지 않는다.
        canvas.delegate = context.coordinator
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        context.coordinator.onDrawingChanged = onDrawingChanged
        context.coordinator.onUndoManagerChanged = onUndoManagerChanged

        let policy: PKCanvasViewDrawingPolicy = allowsFingerDrawing ? .anyInput : .pencilOnly
        if canvas.drawingPolicy != policy {
            canvas.drawingPolicy = policy
        }
        if context.coordinator.appliedTool != tool {
            canvas.tool = tool.pkTool
            context.coordinator.appliedTool = tool
        }
    }

    static func dismantleUIView(_ canvas: PKCanvasView, coordinator: Coordinator) {
        coordinator.onUndoManagerChanged(nil)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var onDrawingChanged: (Data) -> Void
        var onUndoManagerChanged: (UndoManager?) -> Void
        var appliedTool: InkTool?

        init(
            onDrawingChanged: @escaping (Data) -> Void,
            onUndoManagerChanged: @escaping (UndoManager?) -> Void
        ) {
            self.onDrawingChanged = onDrawingChanged
            self.onUndoManagerChanged = onUndoManagerChanged
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            onUndoManagerChanged(canvasView.undoManager)
            onDrawingChanged(canvasView.drawing.dataRepresentation())
        }
    }
}
