import Testing

@testable import MeMento

struct MeMentoTests {
    @Test("앱 모듈을 테스트에서 불러올 수 있다")
    func moduleLoads() {
        #expect(Bool(true))
    }
}
