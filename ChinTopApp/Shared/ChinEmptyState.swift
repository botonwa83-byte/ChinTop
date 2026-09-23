import SwiftUI

/// 空状态组件：作品库、错题本、筛选无结果共用。
/// iOS 16 没有原生 `ContentUnavailableView`，所以自建一个，避免真机崩溃。
struct ChinEmptyState: View {
    let title: String
    let systemImage: String
    let message: String

    var body: some View {
        VStack(spacing: ChinSpacing.md) {
            Image(systemName: systemImage)
                .font(.system(size: 44))
                .foregroundStyle(Color.chinDaiQing)
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.chinInk)
            Text(message)
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 42)
    }
}
