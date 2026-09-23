import SwiftUI

// MARK: - 能力地图

struct ChinCapabilityMapView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                ChinSectionHeader(
                    title: "能力地图",
                    subtitle: "能力不是一个分数，而是一组可以反复使用的方法。完成任务、写下作品、复盘错题，都会留下可回看的证据。",
                    systemImage: "point.3.connected.trianglepath.dotted",
                    token: .daiQing
                )
                ForEach(ChinCapability.all) { capability in
                    NavigationLink {
                        ChinCapabilityDetailView(capability: capability)
                    } label: {
                        ChinLinkCard(
                            title: capability.title,
                            subtitle: "\(capability.subtitle) · \(learning.capabilityActivityCount(capability.id)) 份作品 · \(taskCount(for: capability.id)) 个任务",
                            icon: capability.icon,
                            token: capability.colorToken
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("能力地图")
    }

    private func taskCount(for capabilityID: String) -> Int {
        ChinDailyTaskCatalog.all.filter { $0.capabilityID == capabilityID }.count
    }
}

// MARK: - 能力详情

struct ChinCapabilityDetailView: View {
    let capability: ChinCapability

    @EnvironmentObject private var learning: ChinLearningStore

    private var tasks: [ChinDailyTask] {
        ChinDailyTaskCatalog.all.filter { $0.capabilityID == capability.id }
    }

    private var methodCards: [ChinMethodCard] {
        ChinMethodCardCatalog.search(query: "", capabilityID: capability.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                    ChinTagChip(text: capability.title, token: capability.colorToken, filled: true)
                    Text(capability.detail)
                        .font(ChinFont.body)
                        .foregroundStyle(Color.chinInkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("已留下 \(learning.capabilityActivityCount(capability.id)) 份作品")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(capability.colorToken.color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .chinCardSurface()

                if !tasks.isEmpty {
                    VStack(alignment: .leading, spacing: ChinSpacing.md) {
                        ChinSectionHeader(title: "练习路径", systemImage: "figure.walk", token: capability.colorToken)
                        ForEach(tasks) { task in
                            NavigationLink {
                                ChinTaskView(task: task)
                            } label: {
                                ChinLinkCard(
                                    title: task.title,
                                    subtitle: task.method,
                                    icon: ChinCapability.capability(for: task.capabilityID).icon,
                                    token: capability.colorToken
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if let card = methodCards.first {
                    VStack(alignment: .leading, spacing: ChinSpacing.md) {
                        ChinSectionHeader(title: "配套方法", systemImage: "books.vertical.fill", token: .ochre)
                        NavigationLink {
                            ChinMethodCardDetailView(card: card)
                        } label: {
                            ChinLinkCard(
                                title: card.title,
                                subtitle: card.summary,
                                icon: capability.icon,
                                token: capability.colorToken,
                                badge: methodCards.count > 1 ? "共 \(methodCards.count) 张" : nil
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink("查看这个能力的全部方法卡") {
                            ChinToolboxView(initialCapabilityID: capability.id)
                        }
                        .font(ChinFont.body)
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle(capability.title)
    }
}

// MARK: - 报告里的能力证据行

struct ChinCapabilityEvidenceRow: View {
    let evidence: ChinCapabilityEvidence

    private var capability: ChinCapability { ChinCapability.capability(for: evidence.capabilityID) }

    var body: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            HStack(spacing: ChinSpacing.md) {
                Image(systemName: capability.icon)
                    .font(.title3)
                    .foregroundStyle(capability.colorToken.color)
                    .frame(width: 36, height: 36)
                    .background(capability.colorToken.color.opacity(0.12), in: RoundedRectangle(cornerRadius: ChinRadius.chip))
                VStack(alignment: .leading, spacing: 3) {
                    Text(evidence.title).font(ChinFont.cardTitle).foregroundStyle(Color.chinInk)
                    ChinTagChip(text: evidence.status.title, token: statusToken)
                }
                Spacer(minLength: 0)
            }
            Text("\(evidence.portfolioCount) 份作品 · \(evidence.taskCount) 个任务 · \(evidence.nextAction)")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusToken: ChinColorToken {
        switch evidence.status {
        case .notStarted: return .daiQing
        case .building: return .celadon
        case .needsReview: return .ochre
        }
    }
}
