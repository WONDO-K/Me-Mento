import Foundation

/// 한 페이지 저장소의 계약 (INK-02). 테스트에서는 완료 시점과 실패를 제어하는 가짜로 바꿔 끼운다.
nonisolated protocol InkPageStoring: Sendable {
    /// 저장된 페이지를 읽는다. 파일이 없을 때만 `nil`을 돌려주고, 손상·모르는 버전은 오류로 알린다.
    func load() async throws -> InkPageSnapshot?

    /// 페이지를 저장한다. 실패하면 이전 정상 저장본이 그대로 남아야 한다.
    func save(_ snapshot: InkPageSnapshot) async throws
}
