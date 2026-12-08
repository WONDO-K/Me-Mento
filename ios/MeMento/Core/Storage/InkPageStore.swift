import Foundation

/// 한 페이지를 파일 하나에 저장한다 (INK-02, 테스트 S-01~S-04).
/// 형식 버전과 Drawing을 검증하고, 쓰기는 원자적으로 교체해 이전 정상 저장본을 보존한다.
nonisolated struct InkPageStore: InkPageStoring {
    typealias AtomicWrite = @Sendable (Data, URL) throws -> Void
    typealias DrawingValidation = @Sendable (Data) throws -> Void

    static let defaultAtomicWrite: AtomicWrite = { data, url in
        try data.write(to: url, options: .atomic)
    }

    let fileURL: URL
    private let validateDrawing: DrawingValidation
    private let writeAtomically: AtomicWrite

    init(
        fileURL: URL,
        validateDrawing: @escaping DrawingValidation,
        writeAtomically: @escaping AtomicWrite = InkPageStore.defaultAtomicWrite
    ) {
        self.fileURL = fileURL
        self.validateDrawing = validateDrawing
        self.writeAtomically = writeAtomically
    }

    // 파일 I/O를 메인 스레드 밖에서 실행할 방법(@concurrent 또는 actor)은 A-03에서 정한다.

    func load() async throws -> InkPageSnapshot? {
        // 파일 없음 → nil. 디코딩 실패·모르는 버전·Drawing 복원 실패 → InkPageStoreError. 파일은 건드리지 않는다.
        fatalError("TODO(A-03): load")
    }

    func save(_ snapshot: InkPageSnapshot) async throws {
        // 상위 폴더를 준비하고 InkPageEnvelope를 writeAtomically로 기록한다.
        fatalError("TODO(A-03): save")
    }
}
