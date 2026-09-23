import SwiftUI

/// 单个知识点的练习页：先说清这个知识点考什么，再把配套练习按 基础 → 提高 → 挑战 列出，点进去连续作答。
struct ChinKnowledgePointPracticeView: View {
    let step: ChinPathStep

    @EnvironmentObject private var learning: ChinLearningStore
    @EnvironmentObject private var purchase: ChinPurchaseManager
    @State private var showPaywall = false

    private var module: ChinModule? { ChinModule.module(id: step.moduleID) }

    private var allQuestions: [ChinPractice] {
        (module?.practice(grade: step.grade, knowledgePointID: step.knowledgePointID) ?? [])
            .sorted { $0.difficulty.sortRank < $1.difficulty.sortRank }
    }

    /// 免费档：每个知识点前 N 题；解锁后全部开放。
    private var questions: [ChinPractice] {
        Array(allQuestions.prefix(purchase.isUnlocked ? allQuestions.count : ChinQuestionBank.freeQuestionCount))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                introCard

                VStack(alignment: .leading, spacing: ChinSpacing.md) {
                    ChinSectionHeader(
                        title: "配套练习 · \(questions.count) / \(allQuestions.count) 道",
                        subtitle: "按 基础 → 提高 → 挑战 排列，点任意一题开始连续作答",
                        systemImage: "list.bullet.rectangle",
                        token: (module?.colorToken ?? .daiQing)
                    )
                    ForEach(Array(questions.enumerated()), id: \.element.id) { index, question in
                        NavigationLink {
                            ChinPracticeSessionView(
                                title: step.title,
                                questions: questions,
                                isUnlocked: purchase.isUnlocked,
                                onUnlock: { showPaywall = true },
                                startIndex: index
                            )
                        } label: {
                            questionRow(index: index, question: question)
                        }
                        .buttonStyle(.plain)
                    }

                    if allQuestions.isEmpty {
                        ChinEmptyState(
                            title: "这个知识点暂时没有练习",
                            systemImage: "tray",
                            message: "继续往下走，或回到专题页看看别的知识点。"
                        )
                    }

                    if !purchase.isUnlocked && allQuestions.count > ChinQuestionBank.freeQuestionCount {
                        Button("解锁该知识点全部 \(allQuestions.count) 题") { showPaywall = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Color.chinCinnabar)
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle(step.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) { ChinPaywallView() }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            HStack(spacing: 6) {
                ChinTagChip(text: "第 \(step.order) 步", token: (module?.colorToken ?? .daiQing), filled: true)
                if let title = module?.title {
                    Text(title).font(ChinFont.caption).foregroundStyle(Color.chinInkSoft)
                }
            }
            Text("考什么：\(step.brief)")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInk)
                .fixedSize(horizontal: false, vertical: true)
            Text("练完能拿下：\(step.goal)")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInk)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(step.grade.title)配套 \(allQuestions.count) 道题 · 已练 \(learning.practicedCount(for: step.knowledgePointID)) 道")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private func questionRow(index: Int, question: ChinPractice) -> some View {
        HStack(alignment: .top, spacing: ChinSpacing.sm) {
            Text("\(index + 1)")
                .font(.caption.weight(.bold))
                .foregroundStyle((module?.colorToken ?? .daiQing).color)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text(question.prompt)
                    .font(ChinFont.body)
                    .foregroundStyle(Color.chinInk)
                    .lineLimit(2)
                ChinTagChip(text: question.difficulty.title, token: token(for: question.difficulty))
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .padding(ChinSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.chinSurface, in: RoundedRectangle(cornerRadius: ChinRadius.inner))
    }

    private func token(for difficulty: ChinQuestionDifficulty) -> ChinColorToken {
        switch difficulty {
        case .foundation: return .celadon
        case .developing: return .daiQing
        case .challenge: return .cinnabar
        }
    }
}
