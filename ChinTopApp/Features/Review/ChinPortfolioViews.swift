import SwiftUI

// MARK: - 我的作品

struct ChinPortfolioView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                if learning.snapshot.portfolio.isEmpty {
                    ChinEmptyState(
                        title: "作品库还是空的",
                        systemImage: "folder",
                        message: "完成今日能力任务，写下你的答案，它会出现在这里。"
                    )
                } else {
                    ChinSectionHeader(
                        title: "我的作品 · \(learning.snapshot.portfolio.count)",
                        subtitle: "每次保存都带着自评清单和下一步，回看时能看到自己的变化",
                        systemImage: "folder.fill",
                        token: .ochre
                    )
                    ForEach(learning.snapshot.portfolio) { entry in
                        NavigationLink {
                            ChinPortfolioDetailView(entry: entry)
                        } label: {
                            entryRow(entry)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("我的作品")
    }

    private func entryRow(_ entry: ChinPortfolioEntry) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            HStack(alignment: .top, spacing: ChinSpacing.sm) {
                Text(entry.title)
                    .font(ChinFont.cardTitle)
                    .foregroundStyle(Color.chinInk)
                Spacer(minLength: 0)
                ChinTagChip(text: "\(Int(entry.checklistProgress * 100))% 自评", token: .ochre)
            }
            Text(entry.response)
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .lineLimit(2)
            Text(entry.createdAt.formatted(date: .abbreviated, time: .omitted))
                .font(.caption2)
                .foregroundStyle(Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface(padding: ChinSpacing.lg)
    }
}

// MARK: - 作品详情

struct ChinPortfolioDetailView: View {
    let entry: ChinPortfolioEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    Text(entry.title)
                        .font(.title2.bold())
                        .foregroundStyle(Color.chinInk)
                    Text(entry.prompt)
                        .font(.headline)
                        .foregroundStyle(Color.chinInkSoft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                detailCard(title: "我的答案", systemImage: "pencil.and.outline", token: .daiQing) {
                    Text(entry.response)
                        .font(ChinFont.body)
                        .foregroundStyle(Color.chinInk)
                        .textSelection(.enabled)
                }

                detailCard(title: "我的下一步", systemImage: "arrow.turn.down.right", token: .celadon) {
                    Text(entry.reflection.isEmpty ? "还没有写下下一步。" : entry.reflection)
                        .font(ChinFont.body)
                        .foregroundStyle(entry.reflection.isEmpty ? Color.chinInkSoft : Color.chinInk)
                }

                detailCard(title: "提交前自评", systemImage: "checklist", token: .ochre) {
                    ForEach(entry.checklist.keys.sorted(), id: \.self) { key in
                        Label(key, systemImage: entry.checklist[key] == true ? "checkmark.circle.fill" : "circle")
                            .font(ChinFont.body)
                            .foregroundStyle(entry.checklist[key] == true ? Color.chinCeladon : Color.chinInkSoft)
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("作品详情")
    }

    private func detailCard<Content: View>(title: String, systemImage: String, token: ChinColorToken,
                                           @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: title, systemImage: systemImage, token: token)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }
}
