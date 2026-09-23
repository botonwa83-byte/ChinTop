import SwiftUI

/// 四个主入口：今日学习（每天从这里开始）→ 学习路径（按顺序练）→ 题型场（按文体找题）→ 宝藏（能力与记录）。
/// 每个 Tab 根页自带 NavigationStack，子页由各自的导航栈托管。
struct ChinTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ChinHomeView()
                .tabItem { Label("今日学习", systemImage: "sun.max.fill") }
                .tag(0)

            ChinLearningPathView()
                .tabItem { Label("学习路径", systemImage: "list.number") }
                .tag(1)

            ChinPracticeHubView()
                .tabItem { Label("题型场", systemImage: "square.and.pencil") }
                .tag(2)

            ChinFeatureView()
                .tabItem { Label("宝藏", systemImage: "sparkles") }
                .tag(3)
        }
        .tint(Color.chinCinnabar)
    }
}
