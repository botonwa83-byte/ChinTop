import SwiftUI

/// 题型场（Tab）：先给出整体说明，再按五大文体列出入口；想「从头按顺序学」的，指到学习路径。
struct ChinPracticeHubView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                    introCard
                    pathEntryCard
                    VStack(alignment: .leading, spacing: ChinSpacing.md) {
                        ChinSectionHeader(
                            title: "五大专题",
                            subtitle: "\(learning.grade.title)题库共 \(ChinQuestionBank.all.filter { $0.grade == learning.grade }.count) 道，知道自己哪里弱就直接点进去",
                            systemImage: "square.and.pencil",
                            token: .daiQing
                        )
                        ForEach(ChinModule.all) { module in
                            NavigationLink {
                                ChinModuleView(module: module)
                            } label: {
                                ChinLinkCard(
                                    title: module.title,
                                    subtitle: "\(module.knowledgePoints(grade: learning.grade).count) 个知识点 · \(module.questionCount(grade: learning.grade)) 道题 · \(module.subtitle)",
                                    icon: module.icon,
                                    token: module.colorToken
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(ChinSpacing.xl)
                .chinReadableWidth()
            }
            .background(Color.chinPaper.ignoresSafeArea())
            .navigationTitle("题型场")
        }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Text("先想清楚：我要练什么")
                .font(.system(size: 22, weight: .black, design: .serif))
                .foregroundStyle(Color.chinInk)
            Text("按文体挑题适合已经知道薄弱点的同学；还不确定从哪里开始，用「学习路径」按序号往下练更省心。")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var pathEntryCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "按顺序练", systemImage: "list.number", token: .celadon)
            NavigationLink {
                ChinLearningPathView()
            } label: {
                ChinLinkCard(
                    title: "\(learning.grade.title)学习路径",
                    subtitle: "\(ChinLearningPath.steps(for: learning.grade).count) 个知识点排好顺序，每个知识点自带配套题",
                    icon: "signpost.right",
                    token: .celadon
                )
            }
            .buttonStyle(.plain)
        }
    }
}
