import SwiftUI

/// 宝藏（Tab）：把所有「不常用但很重要」的入口收在这里——
/// 解锁 → 学习记录 → 能力方法 → 五大专题 → 外观 → 关于与协议。
struct ChinFeatureView: View {
    @EnvironmentObject private var purchase: ChinPurchaseManager
    @EnvironmentObject private var learning: ChinLearningStore
    @ObservedObject private var appearance = ChinAppearanceManager.shared
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                    if !purchase.isUnlocked { unlockCard }

                    treasureSection("本设备的学习记录", icon: "chart.bar.doc.horizontal", token: .celadon) {
                        treasureLink("chart.bar.doc.horizontal", .celadon, "成长报告", "只根据真实学习记录给出下一步") { ChinLearningReportView() }
                        treasureLink("calendar", .daiQing, "本周计划", "\(learning.weeklyPlan.completedCount)/7 天 · 每天一个短任务") { ChinWeeklyPlanView() }
                        treasureLink("arrow.triangle.2.circlepath", .cinnabar, "错题复盘", "\(learning.snapshot.unresolvedMistakes.count) 道待复盘 · 看清依据再翻篇") { ChinReviewView() }
                        treasureLink("folder.fill", .ochre, "我的作品", "\(learning.snapshot.portfolio.count) 份存档 · 看到自己的变化") { ChinPortfolioView() }
                    }

                    treasureSection("能力与方法", icon: "brain.head.profile", token: .daiQing) {
                        treasureLink("point.3.connected.trianglepath.dotted", .violet, "能力地图", "五项能力，从证据到表达逐步练") { ChinCapabilityMapView() }
                        treasureLink("books.vertical.fill", .ochre, "方法工具箱", "\(ChinMethodCardCatalog.all.count) 张方法卡 · 搜索后立即练") { ChinToolboxView() }
                    }

                    treasureSection("五大专题", icon: "square.and.pencil", token: .cinnabar) {
                        ForEach(ChinModule.all) { module in
                            treasureLink(module.icon, module.colorToken, module.title, module.subtitle) { ChinModuleView(module: module) }
                        }
                    }

                    appearanceCard
                    aboutCard
                }
                .padding(ChinSpacing.xl)
                .chinReadableWidth()
            }
            .background(Color.chinPaper.ignoresSafeArea())
            .navigationTitle("宝藏")
            .sheet(isPresented: $showPaywall) { ChinPaywallView() }
        }
    }

    // MARK: 解锁

    private var unlockCard: some View {
        Button { showPaywall = true } label: {
            HStack(spacing: ChinSpacing.md) {
                Image(systemName: "crown.fill")
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: ChinRadius.inner))
                VStack(alignment: .leading, spacing: 3) {
                    Text("解锁完整版")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("五大专题完整题库 · 逐题解析 · 一次买断")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer(minLength: 0)
                Text(purchase.product?.displayPrice ?? "—")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(ChinSpacing.lg)
            .background(
                LinearGradient(colors: [Color.chinOchre, Color.chinCinnabar], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: ChinRadius.card)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: 区块

    private func treasureSection<Content: View>(_ title: String, icon: String, token: ChinColorToken,
                                               @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: title, systemImage: icon, token: token)
            VStack(spacing: ChinSpacing.md) { content() }
        }
    }

    private func treasureLink<Destination: View>(
        _ icon: String,
        _ token: ChinColorToken,
        _ title: String,
        _ subtitle: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            ChinLinkCard(title: title, subtitle: subtitle, icon: icon, token: token)
        }
        .buttonStyle(.plain)
    }

    // MARK: 外观与关于

    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "外观", systemImage: "paintbrush", token: .violet)
            Picker("显示模式", selection: $appearance.preference) {
                ForEach(ChinAppearancePreference.allCases) { pref in
                    Label(pref.label, systemImage: pref.icon).tag(pref)
                }
            }
            .pickerStyle(.navigationLink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "关于", systemImage: "info.circle", token: .ochre)
            aboutRow("知识点总数", "\(ChinQuestionBank.knowledgePointCatalog.count) 个")
            aboutRow("配套练习总数", "\(ChinQuestionBank.all.count) 道")
            aboutRow("每个知识点配套题量", "不少于 \(ChinQuestionBank.targetCount(importance: .extension)) 道")
            aboutRow("学习活动库", "\(ChinDailyTaskCatalog.all.count) 个每日任务")
            Divider()
            ChinLegalLinksView()
            Text("ChinTop · 语文登顶  v1.1.0\n© 2026 Top King. All rights reserved.")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private func aboutRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).font(ChinFont.body).foregroundStyle(Color.chinInkSoft)
            Spacer(minLength: ChinSpacing.sm)
            Text(value).font(ChinFont.body).bold().foregroundStyle(Color.chinInk)
        }
    }
}
