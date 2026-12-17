import SwiftUI

/// 今日学习（Tab 首页）：每天只做三件事——看下一步学什么、完成今日能力任务、随手留下一份作品。
/// 布局沿用 ChinApex 首屏：解锁卡 → 数据看板 → 下一步 → 今日任务英雄卡 → 高频入口宫格。
struct ChinHomeView: View {
    @EnvironmentObject private var learning: ChinLearningStore
    @EnvironmentObject private var purchase: ChinPurchaseManager
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var gridWidth: CGFloat = 0
    @State private var showPaywall = false

    private var task: ChinDailyTask { learning.todayTask }
    private var capability: ChinCapability { ChinCapability.capability(for: task.capabilityID) }
    private var pathSteps: [ChinPathStep] { ChinLearningPath.steps(for: learning.grade) }
    private var passedStepCount: Int { pathSteps.filter { learning.isKnowledgePointPassed($0.knowledgePointID) }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                    if !purchase.isUnlocked { unlockBanner }
                    dashboard
                    gradeCard
                    nextStepCard
                    dailyTaskHero
                    progressCard
                    shortcutGrid
                }
                .padding(ChinSpacing.xl)
                .chinReadableWidth()
            }
            .background(Color.chinPaper.ignoresSafeArea())
            .navigationTitle("今日学习")
            .sheet(isPresented: $showPaywall) { ChinPaywallView() }
        }
    }

    // MARK: 解锁

    private var unlockBanner: some View {
        Button { showPaywall = true } label: {
            HStack(spacing: ChinSpacing.md) {
                Image(systemName: "crown.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: ChinRadius.inner))
                VStack(alignment: .leading, spacing: 2) {
                    Text("解锁完整版").font(ChinFont.cardTitle).foregroundStyle(.white)
                    Text("五大专题完整题库 · 逐题解析 · 错题复盘，一次买断")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Text(purchase.product?.displayPrice ?? "—")
                    .font(ChinFont.cardTitle)
                    .foregroundStyle(.white)
                    .padding(.horizontal, ChinSpacing.md)
                    .padding(.vertical, ChinSpacing.sm)
                    .background(Color.white.opacity(0.22), in: Capsule())
            }
            .padding(ChinSpacing.lg)
            .background(
                LinearGradient(colors: [Color.chinOchre, Color.chinCinnabar], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: ChinRadius.card)
            )
            .shadow(color: Color.chinCinnabar.opacity(0.28), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }

    // MARK: 看板

    private var dashboard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            Text("从找得到证据，到说得清楚")
                .font(.system(size: 22, weight: .black, design: .serif))
                .foregroundStyle(Color.chinInk)
            Text("每次练习都留下一个答案、一个方法，或者一次更清楚的自我表达。")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 0) {
                ChinStatBlock(value: "\(passedStepCount)/\(pathSteps.count)", label: "已过关知识点", icon: "checkmark.seal.fill", token: .celadon)
                ChinStatBlock(value: "\(learning.snapshot.currentStreak())", label: "连续学习天数", icon: "flame.fill", token: .cinnabar)
                ChinStatBlock(value: learning.snapshot.practiceCount == 0 ? "—" : "\(Int(learning.snapshot.accuracy * 100))%", label: "练习正确率", icon: "target", token: .daiQing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var gradeCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinSectionHeader(title: "你的学习阶段", systemImage: "graduationcap", token: .daiQing)
            Picker("学习阶段", selection: Binding(
                get: { learning.grade },
                set: { learning.setGrade($0) }
            )) {
                ForEach(ChinGradeLevel.allCases) { grade in
                    Text(grade.title).tag(grade)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 320)
            Text(learning.grade.subtitle)
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    // MARK: 下一步学什么

    @ViewBuilder
    private var nextStepCard: some View {
        if let step = learning.nextPathStep {
            VStack(alignment: .leading, spacing: ChinSpacing.md) {
                ChinSectionHeader(title: "\(learning.grade.title)学习路径 · 下一步", systemImage: "signpost.right", token: .daiQing)
                NavigationLink {
                    ChinKnowledgePointPracticeView(step: step)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            ChinTagChip(text: "第 \(step.order) 步", token: .daiQing, filled: true)
                            Spacer(minLength: 0)
                            Image(systemName: "arrow.up.right")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color.chinInkSoft)
                        }
                        Text(step.title).font(ChinFont.cardTitle).foregroundStyle(Color.chinInk)
                        Text(step.brief)
                            .font(ChinFont.caption)
                            .foregroundStyle(Color.chinInkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(step.questionCount) 道题 · 练完能拿下：\(step.goal)")
                            .font(.caption2)
                            .foregroundStyle(Color.chinInkSoft)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                ProgressView(value: Double(passedStepCount), total: Double(max(pathSteps.count, 1)))
                    .tint(Color.chinCeladon)
                Text("已过关 \(passedStepCount) / \(pathSteps.count) 个知识点 · 按顺序练，不用自己挑")
                    .font(ChinFont.caption)
                    .foregroundStyle(Color.chinInkSoft)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .chinCardSurface()
        }
    }

    // MARK: 今日能力任务

    private var dailyTaskHero: some View {
        NavigationLink {
            ChinTaskView(task: task)
        } label: {
            VStack(alignment: .leading, spacing: ChinSpacing.md) {
                HStack(spacing: ChinSpacing.sm) {
                    Label("今日能力任务", systemImage: "sun.max.fill")
                        .font(.subheadline.weight(.semibold))
                    Spacer(minLength: 0)
                    Image(systemName: capability.icon)
                    Text("\(task.estimatedMinutes) 分钟")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(.white.opacity(0.85))

                Text(task.title)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text(task.subtitle)
                    .font(ChinFont.body)
                    .foregroundStyle(.white.opacity(0.9))
                Text(task.challenge)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                HStack {
                    Text(learning.isTaskCompleted(task.id) ? "今天已完成，可以继续修改作品" : "先学方法，再写出自己的答案")
                        .font(ChinFont.caption)
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(.white.opacity(0.8))
            }
            .padding(ChinSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color.chinHeroStart, Color.chinHeroEnd],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: ChinRadius.hero)
            )
            .shadow(color: Color.chinHeroEnd.opacity(0.3), radius: 12, y: 6)
        }
        .buttonStyle(.plain)
    }

    // MARK: 学习轨迹

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "学习轨迹", systemImage: "chart.line.uptrend.xyaxis", token: .celadon)
            HStack(spacing: 0) {
                ChinStatBlock(value: "\(learning.snapshot.practiceCount)", label: "完成题目", icon: "checkmark.circle.fill", token: .celadon)
                ChinStatBlock(value: "\(learning.snapshot.portfolio.count)", label: "作品存档", icon: "folder.fill", token: .ochre)
                ChinStatBlock(value: "\(learning.snapshot.unresolvedMistakes.count)", label: "待复盘错题", icon: "arrow.triangle.2.circlepath", token: .cinnabar)
            }
            Divider()
            HStack(spacing: ChinSpacing.lg) {
                NavigationLink("成长报告") { ChinLearningReportView() }
                NavigationLink("错题复盘") { ChinReviewView() }
            }
            .font(ChinFont.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    // MARK: 高频入口

    private var shortcutGrid: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "继续今天的学习", systemImage: "bolt.fill", token: .cinnabar)
            LazyVGrid(columns: shortcutColumns, spacing: ChinSpacing.md) {
                NavigationLink {
                    ChinWeeklyPlanView()
                } label: {
                    ChinShortcutCard(
                        title: "本周计划",
                        subtitle: "\(learning.weeklyPlan.completedCount)/7 天 · 每天 8–10 分钟",
                        icon: "calendar",
                        token: .daiQing
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ChinToolboxView()
                } label: {
                    ChinShortcutCard(
                        title: "方法工具箱",
                        subtitle: "\(ChinMethodCardCatalog.all.count) 张方法卡 · 学完立即练",
                        icon: "books.vertical.fill",
                        token: .ochre
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ChinPortfolioView()
                } label: {
                    ChinShortcutCard(
                        title: "我的作品",
                        subtitle: "保存答案与自评，看到自己的变化",
                        icon: "folder.fill",
                        token: .celadon
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ChinCapabilityMapView()
                } label: {
                    ChinShortcutCard(
                        title: "能力地图",
                        subtitle: "五项能力，从证据到表达逐步练",
                        icon: "point.3.connected.trianglepath.dotted",
                        token: .violet
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .chinMeasureWidth($gridWidth)
    }

    /// iPhone Duo 合盖（外屏）两列，展开（内屏）或大屏四列，避免卡片被过度拉伸。
    private var shortcutColumns: [GridItem] {
        let count = (sizeClass == .regular || gridWidth >= 600) ? 4 : 2
        return Array(repeating: GridItem(.flexible(), spacing: ChinSpacing.md), count: count)
    }
}
