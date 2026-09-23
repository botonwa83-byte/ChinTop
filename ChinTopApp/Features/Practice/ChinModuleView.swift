import SwiftUI

/// 专题页：先按顺序给出知识点（每题都挂在这下面），再给「完整练习」和能力任务入口。
struct ChinModuleView: View {
    let module: ChinModule

    @EnvironmentObject private var purchase: ChinPurchaseManager
    @EnvironmentObject private var learning: ChinLearningStore
    @State private var showPaywall = false

    private var tasks: [ChinDailyTask] {
        ChinDailyTaskCatalog.all.filter { $0.moduleID == module.id }
    }

    private var questionCount: Int { module.questionCount(grade: learning.grade) }

    /// 本专题在当前学段的知识点，按学习路径排好顺序（学生照着序号往下练即可）。
    private var orderedSteps: [ChinPathStep] {
        ChinLearningPath.steps(for: learning.grade).filter { $0.moduleID == module.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                introCard
                stepsSection
                practiceEntrySection
                if !tasks.isEmpty { taskSection }
                if !purchase.isUnlocked { unlockCard }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle(module.title)
        .sheet(isPresented: $showPaywall) { ChinPaywallView() }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Text(module.subtitle)
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
            HStack(spacing: ChinSpacing.lg) {
                ChinStatBlock(value: "\(orderedSteps.count)", label: "知识点", icon: "list.number", token: module.colorToken)
                ChinStatBlock(value: "\(questionCount)", label: "配套练习", icon: "square.and.pencil", token: module.colorToken)
                ChinStatBlock(value: "\(tasks.count)", label: "能力任务", icon: "brain.head.profile", token: module.colorToken)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "知识点 · 按顺序练", subtitle: "先过第 1 步，再往下走", systemImage: "list.number", token: module.colorToken)
            ForEach(orderedSteps) { step in
                NavigationLink {
                    ChinKnowledgePointPracticeView(step: step)
                } label: {
                    ChinLinkCard(
                        title: step.title,
                        subtitle: "\(step.brief) · \(step.questionCount) 题",
                        icon: module.icon,
                        token: module.colorToken,
                        badge: "第 \(step.order) 步"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var practiceEntrySection: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "精选题目", subtitle: "可按知识点筛选后连续作答", systemImage: "play.circle.fill", token: .cinnabar)
            NavigationLink {
                ChinPracticeListView(
                    module: module,
                    grade: learning.grade,
                    isUnlocked: purchase.isUnlocked,
                    onUnlock: { showPaywall = true }
                )
            } label: {
                ChinLinkCard(
                    title: purchase.isUnlocked ? "开始完整练习" : "免费试练 \(ChinQuestionBank.freeQuestionCount) 题",
                    subtitle: purchase.isUnlocked
                        ? "\(learning.grade.title)题库共 \(questionCount) 题 · 逐题作答、解析与错题复盘"
                        : "解锁后开放\(learning.grade.title)全部 \(questionCount) 题",
                    icon: "list.bullet.rectangle",
                    token: .cinnabar
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var taskSection: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "能力任务 · 学完知识点再做", systemImage: "brain.head.profile", token: .ochre)
            ForEach(tasks) { task in
                NavigationLink {
                    ChinTaskView(task: task)
                } label: {
                    ChinLinkCard(
                        title: task.title,
                        subtitle: task.method,
                        icon: ChinCapability.capability(for: task.capabilityID).icon,
                        token: ChinCapability.capability(for: task.capabilityID).colorToken
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var unlockCard: some View {
        Button { showPaywall = true } label: {
            Label("解锁完整模块", systemImage: "crown.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.chinCinnabar)
    }
}
