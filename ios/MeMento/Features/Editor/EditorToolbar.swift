import SwiftUI

/// 펜·지우개, 손가락 필기, 실행 취소·다시 실행.
struct EditorToolbar: View {
    @Bindable var model: EditorModel

    var body: some View {
        HStack(spacing: 16) {
            Picker("도구", selection: $model.tool) {
                Text("펜").tag(InkTool.pen)
                Text("지우개").tag(InkTool.eraser)
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 220)

            Toggle("손가락 필기", isOn: $model.allowsFingerDrawing)
                .fixedSize()

            Spacer()

            Button("실행 취소", systemImage: "arrow.uturn.backward") { model.undo() }
                .disabled(!model.canUndo)
            Button("다시 실행", systemImage: "arrow.uturn.forward") { model.redo() }
                .disabled(!model.canRedo)
        }
        .labelStyle(.iconOnly)
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}
