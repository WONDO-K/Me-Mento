import SwiftUI

@main
struct MeMentoApp: App {
    @State private var editorModel = EditorModel()

    // TODO(A-05): AppDependencies.live()로 InkSaveCoordinator를 만들어 EditorModel에 연결하고,
    // scenePhase가 비활성·백그라운드가 되면 flushPending()을 한 번 호출한다.

    var body: some Scene {
        WindowGroup {
            EditorView(model: editorModel)
        }
    }
}
