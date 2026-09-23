import Foundation

public struct ChinPlanDay: Identifiable, Codable, Hashable {
    public let id: String
    public let date: Date
    public let taskID: String
    public let title: String
    public let subtitle: String
    public let capabilityID: String
    public let estimatedMinutes: Int
    public let isCompleted: Bool
}

public struct ChinWeeklyPlan: Codable, Hashable {
    public let startDate: Date
    public let days: [ChinPlanDay]

    public var completedCount: Int {
        days.filter(\.isCompleted).count
    }

    public var progress: Double {
        guard !days.isEmpty else { return 0 }
        return Double(completedCount) / Double(days.count)
    }

    public static func make(
        for date: Date = .now,
        snapshot: ChinLearningSnapshot,
        calendar: Calendar = .current
    ) -> ChinWeeklyPlan {
        let dayStart = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: dayStart)
        let daysFromMonday = (weekday + 5) % 7
        let startDate = calendar.date(byAdding: .day, value: -daysFromMonday, to: dayStart) ?? dayStart
        let grade = ChinGradeLevel(rawValue: snapshot.gradeID) ?? .middle

        let days = (0..<7).compactMap { offset -> ChinPlanDay? in
            guard let planDate = calendar.date(byAdding: .day, value: offset, to: startDate) else { return nil }
            let task = ChinDailyTaskCatalog.task(for: planDate, grade: grade, calendar: calendar)
            return ChinPlanDay(
                id: dayKey(for: planDate, calendar: calendar),
                date: planDate,
                taskID: task.id,
                title: task.title,
                subtitle: task.subtitle,
                capabilityID: task.capabilityID,
                estimatedMinutes: task.estimatedMinutes,
                isCompleted: snapshot.isTaskCompleted(task.id, on: planDate, calendar: calendar)
            )
        }

        return ChinWeeklyPlan(startDate: startDate, days: days)
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}
