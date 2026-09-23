import SwiftUI

/// 专题内练习：可按知识点筛题，题目以列表给出后进入连续会话作答。
struct ChinPracticeListView: View {
    let module: ChinModule
    let grade: ChinGradeLevel
    let isUnlocked: Bool
    let onUnlock: () -> Void

    @EnvironmentObject private var learning: ChinLearningStore
    @State private var selectedKnowledgePointID: String?

    private var allQuestions: [ChinPractice] {
        module.practice(grade: grade, knowledgePointID: selectedKnowledgePointID)
    }

    /// 免费档：每个专题每个学段前 N 题；解锁后全部开放。
    private var questions: [ChinPractice] {
        Array(allQuestions.prefix(isUnlocked ? allQuestions.count : ChinQuestionBank.freeQuestionCount))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinSectionHeader(title: "知识点筛选", systemImage: "line.3.horizontal.decrease.circle", token: module.colorToken)
                    Picker("知识点", selection: $selectedKnowledgePointID) {
                        Text("全部知识点").tag(String?.none)
                        ForEach(ChinQuestionBank.knowledgePoints(moduleID: module.id, grade: grade)) { point in
                            Text(point.title).tag(Optional(point.id))
                        }
                    }
                    .pickerStyle(.menu)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                VStack(alignment: .leading, spacing: ChinSpacing.md) {
                    ChinSectionHeader(
                        title: "精选练习 · \(questions.count) / \(allQuestions.count) 道",
                        subtitle: isUnlocked ? "点任意一题进入连续作答" : "免费开放前 \(ChinQuestionBank.freeQuestionCount) 题，解锁后开放全部",
                        systemImage: "play.circle.fill",
                        token: module.colorToken
                    )
                    ForEach(Array(questions.enumerated()), id: \.element.id) { index, question in
                        NavigationLink {
                            ChinPracticeSessionView(
                                title: module.title,
                                questions: questions,
                                isUnlocked: isUnlocked,
                                onUnlock: onUnlock,
                                startIndex: index
                            )
                        } label: {
                            HStack(alignment: .top, spacing: ChinSpacing.sm) {
                                Text("\(index + 1)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(module.colorToken.color)
                                    .frame(width: 20)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(question.prompt)
                                        .font(ChinFont.body)
                                        .foregroundStyle(Color.chinInk)
                                        .lineLimit(2)
                                    Text("\(question.point) · \(question.difficulty.title)")
                                        .font(.caption2)
                                        .foregroundStyle(Color.chinInkSoft)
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
                        .buttonStyle(.plain)
                    }

                    if allQuestions.isEmpty {
                        ChinEmptyState(
                            title: "这个知识点暂时没有练习",
                            systemImage: "tray",
                            message: "换一个知识点，或回到学习路径按顺序练。"
                        )
                    }

                    if !isUnlocked && allQuestions.count > ChinQuestionBank.freeQuestionCount {
                        Button("解锁该专题全部 \(allQuestions.count) 题", action: onUnlock)
                            .buttonStyle(.borderedProminent)
                            .tint(Color.chinCinnabar)
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle(module.title)
    }
}
