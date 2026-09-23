import SwiftUI

/// 学习路径总览（Tab 根页）：按学段列出「先学什么、后学什么」，每一步都能直接点进去做题。
struct ChinLearningPathView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    private var stages: [ChinPathStage] { ChinLearningPath.stages(for: learning.grade) }
    private var steps: [ChinPathStep] { stages.flatMap(\.steps) }
    private var passedCount: Int { steps.filter { learning.isKnowledgePointPassed($0.knowledgePointID) }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                    header
                    ForEach(stages) { stage in
                        stageSection(stage)
                    }
                }
                .padding(ChinSpacing.xl)
                .chinReadableWidth()
            }
            .background(Color.chinPaper.ignoresSafeArea())
            .navigationTitle("\(learning.grade.title)学习路径")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Text("按顺序练，不用自己挑")
                .font(.system(size: 22, weight: .black, design: .serif))
                .foregroundStyle(Color.chinInk)
            Text("\(learning.grade.title)共 \(steps.count) 个知识点、\(steps.reduce(0) { $0 + $1.questionCount }) 道配套练习。已过关 \(passedCount) / \(steps.count)，从第一个没练过的知识点开始就行。")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private func stageSection(_ stage: ChinPathStage) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(
                title: stage.title,
                subtitle: stage.subtitle,
                systemImage: stage.icon,
                token: .daiQing
            )
            ForEach(stage.steps) { step in
                NavigationLink {
                    ChinKnowledgePointPracticeView(step: step)
                } label: {
                    ChinPathStepRow(step: step)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }
}

// MARK: - 单个步骤行

struct ChinPathStepRow: View {
    let step: ChinPathStep

    @EnvironmentObject private var learning: ChinLearningStore

    var body: some View {
        HStack(alignment: .top, spacing: ChinSpacing.md) {
            Text("\(step.order)")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(statusToken.color, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(step.title)
                        .font(ChinFont.cardTitle)
                        .foregroundStyle(Color.chinInk)
                    Spacer(minLength: 0)
                    ChinTagChip(text: statusTitle, token: statusToken)
                }
                Text(step.brief)
                    .font(ChinFont.caption)
                    .foregroundStyle(Color.chinInkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                Text("练完能拿下：\(step.goal) · \(step.questionCount) 题")
                    .font(.caption2)
                    .foregroundStyle(Color.chinInkSoft)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var passed: Bool { learning.isKnowledgePointPassed(step.knowledgePointID) }
    private var practiced: Bool { learning.practicedCount(for: step.knowledgePointID) > 0 }
    private var weak: Bool { learning.weakKnowledgePoints.contains(step.knowledgePointID) }

    private var statusToken: ChinColorToken {
        if weak { return .ochre }
        if passed { return .celadon }
        return practiced ? .daiQing : .violet
    }

    private var statusTitle: String {
        if weak { return "待巩固" }
        if passed { return "已过关" }
        return practiced ? "练过" : "未开始"
    }
}
