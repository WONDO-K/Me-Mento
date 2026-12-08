import Foundation

/// 앱에서 쓰는 실제 구현을 한곳에서 만든다. 테스트는 이 타입을 거치지 않고 가짜를 직접 넘긴다.
struct AppDependencies {
    let pageStore: any InkPageStoring

    static func live(fileManager: FileManager = .default) throws -> AppDependencies {
        let directory = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        .appending(path: "MeMento", directoryHint: .isDirectory)

        // TODO(A-05): Debug 빌드에서만 --ink-test-store, --ink-fail-next-write, --ink-seed-corrupt를 해석해
        // 시험용 경로와 쓰기 실패 주입을 고른다. 실제 저장 경로에는 적용하지 않는다.
        let store = InkPageStore(
            fileURL: directory.appending(path: "page.ink"),
            validateDrawing: { try InkDrawingValidator.validate($0) }
        )
        return AppDependencies(pageStore: store)
    }
}
