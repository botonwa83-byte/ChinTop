import SwiftUI

/// 本周计划：每天一个短任务，漏掉一天不用补做，继续完成今天即可。
struct ChinWeeklyPlanView: View {
    @EnvironmentObject private var learning: ChinLearningStore

    private var plan: ChinWeeklyPlan { learning.weeklyPlan }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                headerCard
                VStack(alignment: .leading, spacing: ChinSpacing.md) {
                    ChinSectionHeader(title: "七天路径", systemImage: "calendar", token: .daiQing)
                    ForEach(plan.days) { day in
                        NavigationLink {
                            ChinTaskView(task: task(for: day))
                        } label: {
                            dayRow(day)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(ChinSpacing.xl)
            .chinReadableWidth()
        }
        .background(Color.chinPaper.ignoresSafeArea())
        .navigationTitle("本周计划")
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "本周完成 \(plan.completedCount)/7 天", systemImage: "checkmark.circle", token: .celadon)
            ProgressView(value: plan.progress)
                .tint(Color.chinCeladon)
            Text("每天一个短任务，练习后留下作品。漏掉一天也不用补做，继续完成今天即可。")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private func dayRow(_ day: ChinPlanDay) -> some View {
        HStack(spacing: ChinSpacing.md) {
            VStack(spacing: 2) {
                Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                    .font(.caption.weight(.semibold))
                Text(day.date.formatted(.dateTime.day()))
                    .font(.title3.bold())
            }
            .frame(width: 46)
            .foregroundStyle(isToday(day.date) ? Color.chinCinnabar : Color.chinInk)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(day.title)
                        .font(ChinFont.cardTitle)
                        .foregroundStyle(Color.chinInk)
                    if isToday(day.date) {
                        ChinTagChip(text: "今天", token: .cinnabar, filled: true)
                    }
                    if day.isCompleted {
                        ChinTagChip(text: "已完成", token: .celadon)
                    }
                }
                Text(day.subtitle)
                    .font(ChinFont.caption)
                    .foregroundStyle(Color.chinInkSoft)
                Text("\(day.estimatedMinutes) 分钟")
                    .font(.caption2)
                    .foregroundStyle(Color.chinInkSoft)
            }
            Spacer(minLength: 0)
            Image(systemName: day.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(day.isCompleted ? Color.chinCeladon : Color.chinInkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface(padding: ChinSpacing.lg)
    }

    private func task(for day: ChinPlanDay) -> ChinDailyTask {
        ChinDailyTaskCatalog.task(for: day.date, grade: learning.grade)
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
}
