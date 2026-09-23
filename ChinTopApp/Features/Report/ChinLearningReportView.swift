import SwiftUI

/// 成长报告：只统计本设备上的真实记录——题目、作品、错题与目标 TODO。
/// 报告不生成任何"能力分数"，只把已经留下的证据摆出来，并指一条下一步。
struct ChinLearningReportView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    private var report: ChinLearningReport { learning.learningReport }
    private var focus: ChinCapability? { report.focusCapability }
    private var todayTask: ChinDailyTask { learning.todayTask }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                headerCard
                summaryCard
                if let focus { focusCard(focus) }
                evidenceCard
                noteCard
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("成长报告")
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Text("你的学习证据")
                .font(.system(size: 24, weight: .black, design: .serif))
                .foregroundStyle(Color.chinInk)
            Text("报告只统计你在本设备上完成的题目、任务和作品，不用猜测，也不把一次表现定义成能力。")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Text(report.headline)
                .font(.headline)
                .foregroundStyle(Color.chinCinnabar)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "累计证据", systemImage: "chart.bar.doc.horizontal", token: .celadon)
            HStack(spacing: 0) {
                ChinStatBlock(value: "\(report.activeDayCount)", label: "有记录的天数", icon: "calendar.badge.checkmark", token: .daiQing)
                ChinStatBlock(value: "\(report.portfolioCount)", label: "作品", icon: "folder.fill", token: .ochre)
                ChinStatBlock(value: "\(report.unresolvedMistakeCount)", label: "待复盘", icon: "arrow.triangle.2.circlepath", token: .cinnabar)
                ChinStatBlock(value: report.accuracyPercent.map { "\($0)%" } ?? "—", label: "练习正确率", icon: "target", token: .celadon)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    // MARK: 下一步建议（并给出可点的练习入口）

    private func focusCard(_ capability: ChinCapability) -> some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "下一步建议", systemImage: "arrow.right.circle.fill", token: .ochre)
            Text("把注意力放在「\(capability.title)」")
                .font(.title3.bold())
                .foregroundStyle(Color.chinInk)
            if let evidence = report.capabilities.first(where: { $0.capabilityID == capability.id }) {
                Text(evidence.nextAction)
                    .font(ChinFont.body)
                    .foregroundStyle(Color.chinInkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            NavigationLink {
                ChinCapabilityDetailView(capability: capability)
            } label: {
                Label("看这个能力怎么练", systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.chinOchre)

            NavigationLink {
                ChinTaskView(task: todayTask)
            } label: {
                Label("现在就练今天的：\(todayTask.title)", systemImage: "sun.max.fill")
                    .font(ChinFont.body)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var evidenceCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "五项能力的当前证据", systemImage: "brain.head.profile", token: .daiQing)
            ForEach(report.capabilities) { evidence in
                ChinCapabilityEvidenceRow(evidence: evidence)
                Divider()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinSectionHeader(title: "怎样让报告变得更有用", systemImage: "lightbulb", token: .cinnabar)
            Text("每完成一次任务，写下自己的答案和下一步；每道错题看清正确依据。记录越完整，下一步建议越具体。")
                .font(ChinFont.body)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }
}
