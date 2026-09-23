import SwiftUI

/// 今日能力任务：先学方法 → 写下自己的答案 → 自评 → 存入作品库。
/// 保存作品同时会把这一天标记为已完成（`ChinLearningRepository.savePortfolio` 内部完成）。
struct ChinTaskView: View {
    let task: ChinDailyTask

    @EnvironmentObject private var learning: ChinLearningStore
    @Environment(\.dismiss) private var dismiss

    @State private var response = ""
    @State private var reflection = ""
    @State private var hasEvidence = false
    @State private var isClear = false
    @State private var isComplete = false
    @State private var showExample = false

    private var capability: ChinCapability { ChinCapability.capability(for: task.capabilityID) }

    private var canSave: Bool {
        !response.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                header
                methodCard
                challengeCard
                responseEditor
                reflectionEditor
                selfReview
                saveButton
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle(task.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let existing = learning.snapshot.portfolio.first(where: { $0.taskID == task.id }) {
                response = existing.response
                reflection = existing.reflection
                hasEvidence = existing.checklist["有文本证据"] ?? false
                isClear = existing.checklist["观点说清楚"] ?? false
                isComplete = existing.checklist["语言完整"] ?? false
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinTagChip(text: capability.title, token: capability.colorToken, filled: true)
            Text(task.subtitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(capability.colorToken.color)
            Text("\(task.estimatedMinutes) 分钟 · 写下自己的答案，系统会保存到作品库")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var methodCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "先学方法", systemImage: "lightbulb.fill", token: .ochre)
            Text(task.method)
                .font(ChinFont.cardTitle)
                .foregroundStyle(Color.chinInk)
            ForEach(Array(task.steps.enumerated()), id: \.offset) { index, step in
                Label(step, systemImage: "\(index + 1).circle.fill")
                    .font(ChinFont.body)
                    .foregroundStyle(Color.chinInk)
            }
            if let methodCard = ChinMethodCardCatalog.card(forTaskID: task.id) {
                NavigationLink {
                    ChinMethodCardDetailView(card: methodCard)
                } label: {
                    Label("查看完整方法卡", systemImage: "arrow.up.right")
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var challengeCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinSectionHeader(title: "挑战", systemImage: "target", token: .cinnabar)
            Text(task.challenge)
                .font(.body)
                .foregroundStyle(Color.chinInk)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var responseEditor: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinSectionHeader(title: task.prompt, token: .daiQing)
            TextEditor(text: $response)
                .frame(minHeight: 150)
                .padding(ChinSpacing.sm)
                .background(Color.chinSurface)
                .overlay {
                    RoundedRectangle(cornerRadius: ChinRadius.pill)
                        .stroke(Color.chinInkSoft.opacity(0.35))
                }
            Text("先写自己的版本，再对照示例修改。")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var reflectionEditor: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinSectionHeader(title: "我的下一步", systemImage: "arrow.turn.down.right", token: .celadon)
            TextField("例如：下次先圈出动作，再写人物品质", text: $reflection, axis: .vertical)
                .lineLimit(2...4)
                .padding(ChinSpacing.md)
                .background(Color.chinSurface)
                .overlay {
                    RoundedRectangle(cornerRadius: ChinRadius.pill)
                        .stroke(Color.chinInkSoft.opacity(0.35))
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var selfReview: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "提交前自评", systemImage: "checklist", token: .celadon)
            Toggle("我找到了文本或题目中的证据", isOn: $hasEvidence)
            Toggle("我把观点说清楚了", isOn: $isClear)
            Toggle("我的句子完整、读起来通顺", isOn: $isComplete)
            Button(showExample ? "收起示例" : "查看示例") {
                withAnimation { showExample.toggle() }
            }
            .font(ChinFont.body)
            if showExample {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    Text("参考示例")
                        .font(.subheadline.weight(.semibold))
                    Text(task.example)
                        .font(ChinFont.body)
                        .foregroundStyle(Color.chinInkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(ChinSpacing.md)
                .background(Color.chinDaiQing.opacity(0.08), in: RoundedRectangle(cornerRadius: ChinRadius.pill))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var saveButton: some View {
        Button {
            learning.savePortfolio(
                task: task,
                response: response.trimmingCharacters(in: .whitespacesAndNewlines),
                reflection: reflection.trimmingCharacters(in: .whitespacesAndNewlines),
                checklist: [
                    "有文本证据": hasEvidence,
                    "观点说清楚": isClear,
                    "语言完整": isComplete
                ]
            )
            dismiss()
        } label: {
            Label("保存到我的作品", systemImage: "tray.and.arrow.down.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.chinCinnabar)
        .disabled(!canSave)
    }
}
