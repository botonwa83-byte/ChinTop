import SwiftUI

// MARK: - 方法工具箱

struct ChinToolboxView: View {
    @State private var query = ""
    @State private var selectedCapabilityID: String

    init(initialCapabilityID: String? = nil) {
        _selectedCapabilityID = State(initialValue: initialCapabilityID ?? "all")
    }

    private var cards: [ChinMethodCard] {
        ChinMethodCardCatalog.search(
            query: query,
            capabilityID: selectedCapabilityID == "all" ? nil : selectedCapabilityID
        )
    }

    private var filterTitle: String {
        selectedCapabilityID == "all"
            ? "全部能力"
            : ChinCapability.capability(for: selectedCapabilityID).title
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinSectionHeader(
                        title: "方法工具箱",
                        subtitle: "方法卡不是背诵清单，而是遇到新题时可以调用的步骤。先选一张，再用关联任务练一次。",
                        systemImage: "books.vertical.fill",
                        token: .ochre
                    )
                    ChinTagChip(text: "当前筛选：\(filterTitle)", token: .ochre)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                if cards.isEmpty {
                    ChinEmptyState(
                        title: "没有匹配的方法卡",
                        systemImage: "magnifyingglass",
                        message: "换一个关键词，或把能力筛选切换为全部。"
                    )
                } else {
                    VStack(alignment: .leading, spacing: ChinSpacing.md) {
                        ChinSectionHeader(title: "\(cards.count) 张方法卡", systemImage: "list.bullet", token: .ochre)
                        ForEach(cards) { card in
                            NavigationLink {
                                ChinMethodCardDetailView(card: card)
                            } label: {
                                ChinMethodCardRow(card: card)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("方法工具箱")
        .searchable(text: $query, prompt: "搜索证据、语境、表达……")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Menu {
                    Button { selectedCapabilityID = "all" } label: {
                        Label("全部能力", systemImage: selectedCapabilityID == "all" ? "checkmark" : "")
                    }
                    ForEach(ChinCapability.all) { capability in
                        Button { selectedCapabilityID = capability.id } label: {
                            Label(capability.title, systemImage: selectedCapabilityID == capability.id ? "checkmark" : "")
                        }
                    }
                } label: {
                    Label("筛选：\(filterTitle)", systemImage: "line.3.horizontal.decrease.circle")
                }
            }
        }
    }
}

// MARK: - 方法卡行

struct ChinMethodCardRow: View {
    let card: ChinMethodCard

    var body: some View {
        HStack(spacing: ChinSpacing.md) {
            Image(systemName: capability.icon)
                .font(.title3)
                .foregroundStyle(capability.colorToken.color)
                .frame(width: 38, height: 38)
                .background(capability.colorToken.color.opacity(0.12), in: RoundedRectangle(cornerRadius: ChinRadius.chip))
            VStack(alignment: .leading, spacing: 3) {
                Text(card.title)
                    .font(ChinFont.cardTitle)
                    .foregroundStyle(Color.chinInk)
                Text(card.summary)
                    .font(ChinFont.body)
                    .foregroundStyle(Color.chinInkSoft)
                    .lineLimit(2)
                ChinTagChip(text: capability.title, token: capability.colorToken)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface(padding: ChinSpacing.lg)
    }

    private var capability: ChinCapability { ChinCapability.capability(for: card.capabilityID) }
}

// MARK: - 方法卡详情

struct ChinMethodCardDetailView: View {
    let card: ChinMethodCard

    private var capability: ChinCapability { ChinCapability.capability(for: card.capabilityID) }

    private var relatedTask: ChinDailyTask? {
        guard let taskID = card.taskID else { return nil }
        return ChinDailyTaskCatalog.all.first(where: { $0.id == taskID })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinTagChip(text: capability.title, token: capability.colorToken, filled: true)
                    Text(card.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.chinInk)
                    Text(card.summary)
                        .font(.headline)
                        .foregroundStyle(Color.chinInkSoft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: ChinSpacing.md) {
                    ChinSectionHeader(title: "使用步骤", systemImage: "list.number", token: .ochre)
                    ForEach(Array(card.steps.enumerated()), id: \.offset) { index, step in
                        Label(step, systemImage: "\(index + 1).circle.fill")
                            .font(ChinFont.body)
                            .foregroundStyle(Color.chinInk)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinSectionHeader(title: "示例", systemImage: "text.quote", token: .daiQing)
                    Text(card.example)
                        .font(ChinFont.body)
                        .foregroundStyle(Color.chinInk)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinSectionHeader(title: "自我提醒", systemImage: "checkmark.bubble", token: .celadon)
                    Text(card.practicePrompt)
                        .font(ChinFont.body)
                        .foregroundStyle(Color.chinInkSoft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                if let relatedTask {
                    NavigationLink {
                        ChinTaskView(task: relatedTask)
                    } label: {
                        Label("立即练习这张方法卡", systemImage: "arrow.right.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.chinCinnabar)
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("方法卡")
        .navigationBarTitleDisplayMode(.inline)
    }
}
