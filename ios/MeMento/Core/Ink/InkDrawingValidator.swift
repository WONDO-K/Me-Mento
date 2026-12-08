import Foundation
import PencilKit

/// 저장 파일 안의 Drawing 바이트가 PencilKit으로 복원되는지 확인한다.
/// `Core/Storage`가 PencilKit을 import하지 않도록 이쪽에 둔다 (S-02의 "유효한 봉투 안의 잘못된 Drawing").
nonisolated enum InkDrawingValidator {
    static func validate(_ data: Data) throws {
        _ = try PKDrawing(data: data)
    }
}
