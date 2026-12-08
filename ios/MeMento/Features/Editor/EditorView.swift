import SwiftUI

/// 한 페이지 편집기 (UX-01). 배치만 하고, 상태와 동작은 `EditorModel`에 둔다.
struct EditorView: View {
    @Bindable var model: EditorModel

    var body: some View {
        VStack(spacing: 0) {
            EditorToolbar(model: model)
            SaveStatusView()
            Divider()
            PencilCanvasView(
                tool: model.tool,
                allowsFingerDrawing: model.allowsFingerDrawing,
                initialDrawingData: nil,
                onDrawingChanged: { model.drawingDidChange($0) },
                onUndoManagerChanged: { model.canvasUndoManagerDidChange($0) }
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    EditorView(model: EditorModel())
}
