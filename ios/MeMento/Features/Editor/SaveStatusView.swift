import SwiftUI

/// 저장 중… / 저장됨 / 실패와 다시 시도 (UX-01). 캔버스를 가리지 않는 한 줄로 둔다.
struct SaveStatusView: View {
    // TODO(A-05): EditorModel이 SavePhase를 바꾼 문구와 재시도 동작을 넘긴다.
    var message: String?
    var showsRetry = false
    var onRetry: () -> Void = {}

    var body: some View {
        HStack {
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if showsRetry {
                Button("다시 시도", action: onRetry)
                    .font(.footnote)
            }
        }
        .padding(.horizontal)
        .frame(minHeight: 28)
    }
}
