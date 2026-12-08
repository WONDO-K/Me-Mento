import PencilKit
import UIKit

/// 편집기에서 고를 수 있는 필기 도구 (INK-01). 형광펜은 M3에서 추가한다.
enum InkTool: CaseIterable, Sendable {
    case pen
    case eraser

    var pkTool: any PKTool {
        switch self {
        case .pen:
            return PKInkingTool(.pen, color: .label, width: 5)
        case .eraser:
            return PKEraserTool(.vector)
        }
    }
}
