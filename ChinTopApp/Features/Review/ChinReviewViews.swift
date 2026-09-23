import SwiftUI

// MARK: - 错题复盘

struct ChinReviewView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                if learning.snapshot.mistakes.isEmpty {
                    ChinEmptyState(
                        title: "还没有错题",
                        systemImage: "checkmark.seal",
                        message: "在专题练习里提交答案，答错的题目会自动进入这里。"
                    )
                } else {
                    VStack(alignment: .leading, spacing: ChinSpacing.md) {
                        ChinSectionHeader(
                            title: "待复盘 · \(learning.snapshot.unresolvedMistakes.count)",
                            subtitle: "看清答案依据后再标一次「我已经掌握」",
                            systemImage: "arrow.triangle.2.circlepath",
                            token: .cinnabar
                        )
                        ForEach(learning.snapshot.unresolvedMistakes) { mistake in
                            NavigationLink {
                                ChinMistakeReviewView(mistake: mistake)
                            } label: {
                                mistakeRow(mistake)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    let resolved = learning.snapshot.mistakes.filter(\.isResolved)
                    if !resolved.isEmpty {
                        VStack(alignment: .leading, spacing: ChinSpacing.md) {
                            ChinSectionHeader(title: "已经掌握 · \(resolved.count)", systemImage: "checkmark.seal.fill", token: .celadon)
                            ForEach(resolved) { mistake in
                                NavigationLink {
                                    ChinMistakeReviewView(mistake: mistake)
                                } label: {
                                    mistakeRow(mistake)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("错题复盘")
    }

    private func mistakeRow(_ mistake: ChinMistakeRecord) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Text(mistake.skill)
                .font(ChinFont.cardTitle)
                .foregroundStyle(Color.chinInk)
            Text(mistake.prompt)
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .lineLimit(2)
            HStack(spacing: ChinSpacing.sm) {
                ChinTagChip(
                    text: mistake.isResolved ? "已复盘 \(mistake.reviewCount) 次" : "需要再看一次",
                    token: mistake.isResolved ? .celadon : .ochre
                )
                Spacer(minLength: 0)
                if let title = ChinModule.module(id: mistake.moduleID)?.title {
                    Text(title).font(.caption2).foregroundStyle(Color.chinInkSoft)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface(padding: ChinSpacing.lg)
    }
}

// MARK: - 单张错题复盘卡

struct ChinMistakeReviewView: View {
    let mistake: ChinMistakeRecord

    @EnvironmentObject private var learning: ChinLearningStore
    @Environment(\.dismiss) private var dismiss

    /// 这道错题属于学习路径上的哪一步：用于「回到这个知识点重练」。
    private var relatedStep: ChinPathStep? {
        guard let knowledgePointID = mistake.knowledgePointID else { return nil }
        let grade = mistake.gradeID.flatMap { ChinGradeLevel(rawValue: $0) } ?? learning.grade
        return learning.pathStep(knowledgePointID: knowledgePointID, grade: grade)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinTagChip(text: mistake.skill, token: .ochre, filled: true)
                    Text(mistake.prompt)
                        .font(.title3.bold())
                        .foregroundStyle(Color.chinInk)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                answerBlock(title: "你当时的答案", text: mistake.selectedAnswer, token: .cinnabar)
                answerBlock(title: "正确答案", text: mistake.correctAnswer, token: .celadon)

                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinSectionHeader(title: "为什么", systemImage: "questionmark.circle", token: .daiQing)
                    Text(mistake.explanation)
                        .font(ChinFont.body)
                        .foregroundStyle(Color.chinInk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                if let step = relatedStep {
                    NavigationLink {
                        ChinKnowledgePointPracticeView(step: step)
                    } label: {
                        Label("回到「\(step.title)」再练一组", systemImage: "arrow.counterclockwise")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.chinDaiQing)
                }

                Button {
                    learning.resolveMistake(mistake.id)
                    dismiss()
                } label: {
                    Label(mistake.isResolved ? "再次记录复盘" : "我已记住这个方法", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.chinCinnabar)
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("复盘卡")
    }

    private func answerBlock(title: String, text: String, token: ChinColorToken) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(token.color)
            Text(text)
                .font(.body)
                .foregroundStyle(Color.chinInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(ChinSpacing.lg)
        .background(token.color.opacity(0.1), in: RoundedRectangle(cornerRadius: ChinRadius.inner))
    }
}
