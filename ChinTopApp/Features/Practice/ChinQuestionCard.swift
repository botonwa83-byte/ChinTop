import SwiftUI

// MARK: - 单题卡：题干 + 选项 + 提交后的解析反馈
//
// 由 `ChinPracticeSessionView` 用 `.id(question.id)` 驱动，切题时自动重置选择状态，
// 不需要在会话里手动清理 @State。

struct ChinQuestionCard: View {
    let question: ChinPractice
    /// （选择的答案，是否答对）只在首次提交时回调一次，上层负责记录答题与错题。
    let onSubmit: (String, Bool) -> Void

    @State private var selected: String?
    @State private var submitted = false

    var body: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.lg) {
            VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                ChinTagChip(text: question.point, token: .daiQing)
                Text(question.prompt)
                    .font(.title3.bold())
                    .foregroundStyle(Color.chinInk)
                if let source = question.source {
                    Text("难点：\(question.difficulty.title) · \(source)")
                        .font(ChinFont.caption)
                        .foregroundStyle(Color.chinInkSoft)
                }
            }

            VStack(spacing: ChinSpacing.sm) {
                ForEach(question.choices, id: \.self) { choice in
                    Button {
                        guard !submitted else { return }
                        selected = choice
                    } label: {
                        HStack(alignment: .top, spacing: ChinSpacing.sm) {
                            Text(choice)
                                .foregroundStyle(Color.chinInk)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            if submitted && choice == question.answer {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.chinCeladon)
                            } else if submitted && choice == selected {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Color.chinCinnabar)
                            }
                        }
                        .padding(ChinSpacing.md)
                        .background(choiceBackground(choice), in: RoundedRectangle(cornerRadius: ChinRadius.pill))
                    }
                    .buttonStyle(.plain)
                    .disabled(submitted)
                }
            }

            if submitted {
                feedback
            }

            Button(submitted ? "再做一次" : "提交答案") {
                if submitted {
                    selected = nil
                    submitted = false
                } else if let selected {
                    submitted = true
                    onSubmit(selected, selected == question.answer)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.chinCinnabar)
            .disabled(selected == nil && !submitted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(ChinSpacing.xl)
    }

    private var feedback: some View {
        let isCorrect = selected == question.answer
        return VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Label(isCorrect ? "回答正确" : "这题未答对",
                  systemImage: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.headline)
                .foregroundStyle(isCorrect ? Color.chinCeladon : Color.chinCinnabar)
            if !isCorrect {
                Text("正确答案：\(question.answer)")
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.chinInk)
            }
            Text(question.explanation)
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Label(isCorrect ? "继续保持：把这个方法带到下一题。" : "这道题已加入「错题复盘」，看清依据后再试一次。",
                  systemImage: "lightbulb")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .padding(ChinSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((isCorrect ? Color.chinCeladon : Color.chinOchre).opacity(0.12), in: RoundedRectangle(cornerRadius: ChinRadius.inner))
    }

    private func choiceBackground(_ choice: String) -> Color {
        if !submitted {
            return selected == choice ? Color.chinDaiQing.opacity(0.14) : Color.chinInset
        }
        if choice == question.answer { return Color.chinCeladon.opacity(0.18) }
        if choice == selected { return Color.chinCinnabar.opacity(0.14) }
        return Color.chinInset
    }
}
