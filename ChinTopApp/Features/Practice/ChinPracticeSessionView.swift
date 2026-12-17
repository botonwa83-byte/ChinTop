import SwiftUI

// MARK: - 连续刷题会话
//
// 之前每题是一个独立详情页，答完只能返回列表：没有进度感，也没法一口气把一个知识点做完。
// 这里改成 ChinApex 的游标式会话：顶部进度条 + 中部题目滚动区 + 底部上一题/下一题，
// 题卡用 `.id(question.id)` 重建选择状态，答题结果由本会话统一记录一次。

struct ChinPracticeSessionView: View {
    let title: String
    let questions: [ChinPractice]
    var isUnlocked: Bool = true
    var onUnlock: (() -> Void)? = nil

    @EnvironmentObject private var learning: ChinLearningStore
    @Environment(\.dismiss) private var dismiss

    @State private var index: Int
    /// 题目 ID → 是否答对；同一题重复提交只记录一次。
    @State private var results: [String: Bool] = [:]
    @State private var showSummary = false

    init(title: String,
         questions: [ChinPractice],
         isUnlocked: Bool = true,
         onUnlock: (() -> Void)? = nil,
         startIndex: Int = 0) {
        self.title = title
        self.questions = questions
        self.isUnlocked = isUnlocked
        self.onUnlock = onUnlock
        _index = State(initialValue: min(max(startIndex, 0), max(questions.count - 1, 0)))
    }

    var body: some View {
        Group {
            if questions.isEmpty {
                ChinEmptyState(
                    title: "这一组还没有题目",
                    systemImage: "tray",
                    message: "换一个知识点或专题，回到列表重新选一组。"
                )
                .background(Color.chinPaper.ignoresSafeArea())
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
            } else {
                sessionBody
            }
        }
    }

    private var sessionBody: some View {
        VStack(spacing: 0) {
            ChinProgressHeader(current: index + 1, total: questions.count, caption: title)
            Divider()

            ScrollView {
                ChinQuestionCard(question: questions[index]) { answer, isCorrect in
                    record(answer: answer, isCorrect: isCorrect)
                }
                .id(questions[index].id)
            }

            Divider()
            bottomBar
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSummary) {
            ChinSessionSummaryView(
                total: questions.count,
                correctCount: results.values.filter { $0 }.count,
                hasMistake: results.values.contains { !$0 },
                isUnlocked: isUnlocked,
                onUnlock: onUnlock,
                onFinish: { dismiss() }
            )
        }
    }

    // MARK: 底部导航

    private var bottomBar: some View {
        HStack(spacing: ChinSpacing.md) {
            Button {
                guard index > 0 else { return }
                index -= 1
            } label: {
                Label("上一题", systemImage: "chevron.left")
            }
            .disabled(index == 0)

            Spacer(minLength: 0)

            Text("已答 \(results.count)/\(questions.count)")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)

            Spacer(minLength: 0)

            Button {
                if index < questions.count - 1 {
                    index += 1
                } else {
                    showSummary = true
                }
            } label: {
                Label(index < questions.count - 1 ? "下一题" : "完成这一组", systemImage: index < questions.count - 1 ? "chevron.right" : "checkmark.seal.fill")
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.chinDaiQing)
        .padding(ChinSpacing.lg)
    }

    // MARK: 记录

    private func record(answer: String, isCorrect: Bool) {
        let question = questions[index]
        guard results[question.id] == nil else { return }
        results[question.id] = isCorrect
        learning.recordPractice(question: question, selectedAnswer: answer, isCorrect: isCorrect)
    }
}

// MARK: - 一组练完的小结

struct ChinSessionSummaryView: View {
    let total: Int
    let correctCount: Int
    let hasMistake: Bool
    let isUnlocked: Bool
    let onUnlock: (() -> Void)?
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: ChinSpacing.lg) {
            Image(systemName: hasMistake ? "arrow.triangle.2.circlepath" : "checkmark.seal.fill")
                .font(.system(size: 44))
                .foregroundStyle(hasMistake ? Color.chinOchre : Color.chinCeladon)
            Text(hasMistake ? "这组做完了，错题已经进复盘本" : "这组全部答对")
                .font(.title3.bold())
            Text("共 \(total) 题，答对 \(correctCount) 题。\(hasMistake ? "错题复盘里看清依据，明天再来一轮。" : "可以把这个方法带到下一种题型。")")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .multilineTextAlignment(.center)
            Button(action: onFinish) {
                Label("回到本组练习", systemImage: "xmark.circle")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.chinCinnabar)
            if !isUnlocked {
                Text("免费版每组开放前 \(ChinQuestionBank.freeQuestionCount) 题，解锁后开放完整题库。")
                    .font(ChinFont.caption)
                    .foregroundStyle(Color.chinInkSoft)
                    .multilineTextAlignment(.center)
                if let onUnlock {
                    Button(action: onUnlock) {
                        Label("解锁完整题库", systemImage: "crown.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.chinOchre)
                }
            }
        }
        .padding(ChinSpacing.xl)
        .chinReadableWidth(480)
    }
}
