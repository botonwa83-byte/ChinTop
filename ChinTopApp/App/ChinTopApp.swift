import SwiftUI

@main
struct ChinTopApp: App {
    @StateObject private var purchase = ChinPurchaseManager.shared
    @StateObject private var learning = ChinLearningStore()
    @StateObject private var appearance = ChinAppearanceManager.shared

    var body: some Scene {
        WindowGroup {
            ChinRootView()
                .environmentObject(purchase)
                .environmentObject(learning)
                .preferredColorScheme(appearance.colorScheme)
        }
    }
}

/// 启动先展示品牌广告页（软件介绍 + 同门软件 + 是否解锁），点击进入主界面。
/// 启动参数 `-skipPromo` / `-demo*` 跳过广告页（截图与自动化用，与 ChinApex 同约定）。
struct ChinRootView: View {
    @State private var passedPromo: Bool = {
        let args = ProcessInfo.processInfo.arguments
        return args.contains("-skipPromo") || args.contains { $0.hasPrefix("-demo") }
    }()

    var body: some View {
        ZStack {
            if passedPromo {
                ChinTabView().transition(.opacity)
            } else {
                ChinPromoView {
                    withAnimation(.easeInOut(duration: 0.4)) { passedPromo = true }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: passedPromo)
    }
}
