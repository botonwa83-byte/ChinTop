import Foundation

public struct ChinLearningSnapshot: Codable, Equatable {
    public var gradeID: String
    public var completedTaskIDs: [String]
    public var completedTaskKeys: [String]
    public var portfolio: [ChinPortfolioEntry]
    public var mistakes: [ChinMistakeRecord]
    public var practiceCount: Int
    public var correctCount: Int
    public var activityDates: [String]
    /// 知识点 ID → 已练题数。用于在学习路径上标出"学到第几步、哪一步练过"。
    /// 新增字段：旧存档没有此键时按空解码，不影响老用户数据。
    public var knowledgePointProgress: [String: Int]

    public init(
        gradeID: String = ChinGradeLevel.middle.rawValue,
        completedTaskIDs: [String] = [],
        completedTaskKeys: [String] = [],
        portfolio: [ChinPortfolioEntry] = [],
        mistakes: [ChinMistakeRecord] = [],
        practiceCount: Int = 0,
        correctCount: Int = 0,
        activityDates: [String] = [],
        knowledgePointProgress: [String: Int] = [:]
    ) {
        self.gradeID = gradeID
        self.completedTaskIDs = completedTaskIDs
        self.completedTaskKeys = completedTaskKeys
        self.portfolio = portfolio
        self.mistakes = mistakes
        self.practiceCount = practiceCount
        self.correctCount = correctCount
        self.activityDates = activityDates
        self.knowledgePointProgress = knowledgePointProgress
    }

    private enum CodingKeys: String, CodingKey {
        case gradeID
        case completedTaskIDs
        case completedTaskKeys
        case portfolio
        case mistakes
        case practiceCount
        case correctCount
        case activityDates
        case knowledgePointProgress
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            gradeID: try container.decodeIfPresent(String.self, forKey: .gradeID) ?? ChinGradeLevel.middle.rawValue,
            completedTaskIDs: try container.decodeIfPresent([String].self, forKey: .completedTaskIDs) ?? [],
            completedTaskKeys: try container.decodeIfPresent([String].self, forKey: .completedTaskKeys) ?? [],
            portfolio: try container.decodeIfPresent([ChinPortfolioEntry].self, forKey: .portfolio) ?? [],
            mistakes: try container.decodeIfPresent([ChinMistakeRecord].self, forKey: .mistakes) ?? [],
            practiceCount: try container.decodeIfPresent(Int.self, forKey: .practiceCount) ?? 0,
            correctCount: try container.decodeIfPresent(Int.self, forKey: .correctCount) ?? 0,
            activityDates: try container.decodeIfPresent([String].self, forKey: .activityDates) ?? [],
            knowledgePointProgress: try container.decodeIfPresent([String: Int].self, forKey: .knowledgePointProgress) ?? [:]
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(gradeID, forKey: .gradeID)
        try container.encode(completedTaskIDs, forKey: .completedTaskIDs)
        try container.encode(completedTaskKeys, forKey: .completedTaskKeys)
        try container.encode(portfolio, forKey: .portfolio)
        try container.encode(mistakes, forKey: .mistakes)
        try container.encode(practiceCount, forKey: .practiceCount)
        try container.encode(correctCount, forKey: .correctCount)
        try container.encode(activityDates, forKey: .activityDates)
        try container.encode(knowledgePointProgress, forKey: .knowledgePointProgress)
    }

    public var accuracy: Double {
        guard practiceCount > 0 else { return 0 }
        return Double(correctCount) / Double(practiceCount)
    }

    public var unresolvedMistakes: [ChinMistakeRecord] {
        mistakes.filter { !$0.isResolved }
    }

    public func currentStreak(now: Date = .now, calendar: Calendar = .current) -> Int {
        let activeDays = Set(activityDates)
        var day = calendar.startOfDay(for: now)
        let todayKey = Self.dayKey(for: day, calendar: calendar)
        if !activeDays.contains(todayKey) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }

        var result = 0
        while activeDays.contains(Self.dayKey(for: day, calendar: calendar)) {
            result += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return result
    }

    public mutating func setGrade(_ grade: ChinGradeLevel) {
        gradeID = grade.rawValue
    }

    public mutating func completeTask(_ taskID: String, date: Date, calendar: Calendar = .current) {
        if !completedTaskIDs.contains(taskID) {
            completedTaskIDs.append(taskID)
        }
        let completionKey = Self.completedTaskKey(for: taskID, date: date, calendar: calendar)
        if !completedTaskKeys.contains(completionKey) {
            completedTaskKeys.append(completionKey)
        }
        recordActivity(on: date, calendar: calendar)
    }

    public func isTaskCompleted(
        _ taskID: String,
        on date: Date,
        calendar: Calendar = .current
    ) -> Bool {
        let completionKey = Self.completedTaskKey(for: taskID, date: date, calendar: calendar)
        if completedTaskKeys.contains(completionKey) {
            return true
        }
        return portfolio.contains {
            $0.taskID == taskID && calendar.isDate($0.createdAt, inSameDayAs: date)
        }
    }

    public mutating func recordPractice(
        questionID: String,
        moduleID: String,
        capabilityID: String? = nil,
        gradeID: String? = nil,
        knowledgePointID: String? = nil,
        difficulty: String? = nil,
        skill: String,
        prompt: String,
        selectedAnswer: String,
        correctAnswer: String,
        explanation: String,
        isCorrect: Bool,
        date: Date,
        calendar: Calendar = .current
    ) {
        practiceCount += 1
        if isCorrect {
            correctCount += 1
        }
        if let knowledgePointID {
            knowledgePointProgress[knowledgePointID, default: 0] += 1
        }
        recordActivity(on: date, calendar: calendar)

        if let index = mistakes.firstIndex(where: { $0.questionID == questionID }) {
            mistakes[index].selectedAnswer = selectedAnswer
            if let capabilityID {
                mistakes[index].capabilityID = capabilityID
            }
            if let gradeID {
                mistakes[index].gradeID = gradeID
            }
            if let knowledgePointID {
                mistakes[index].knowledgePointID = knowledgePointID
            }
            if let difficulty {
                mistakes[index].difficulty = difficulty
            }
            mistakes[index].lastAttemptAt = date
            if isCorrect {
                mistakes[index].isResolved = true
                mistakes[index].reviewCount += 1
            } else {
                mistakes[index].isResolved = false
            }
        } else if !isCorrect {
            mistakes.append(
                ChinMistakeRecord(
                    questionID: questionID,
                    moduleID: moduleID,
                    capabilityID: capabilityID,
                    gradeID: gradeID,
                    knowledgePointID: knowledgePointID,
                    difficulty: difficulty,
                    skill: skill,
                    prompt: prompt,
                    selectedAnswer: selectedAnswer,
                    correctAnswer: correctAnswer,
                    explanation: explanation,
                    lastAttemptAt: date
                )
            )
        }
    }

    public mutating func savePortfolio(
        task: ChinDailyTask,
        response: String,
        reflection: String,
        checklist: [String: Bool],
        date: Date,
        calendar: Calendar = .current
    ) {
        let entryID = "\(task.id)-\(Self.dayKey(for: date, calendar: calendar))"
        let entry = ChinPortfolioEntry(
            id: entryID,
            taskID: task.id,
            title: task.title,
            moduleID: task.moduleID,
            capabilityID: task.capabilityID,
            prompt: task.challenge,
            response: response,
            reflection: reflection,
            checklist: checklist,
            createdAt: date
        )
        if let index = portfolio.firstIndex(where: { $0.id == entryID }) {
            portfolio[index] = entry
        } else {
            portfolio.insert(entry, at: 0)
        }
        completeTask(task.id, date: date, calendar: calendar)
    }

    private mutating func recordActivity(on date: Date, calendar: Calendar) {
        let key = Self.dayKey(for: date, calendar: calendar)
        if !activityDates.contains(key) {
            activityDates.append(key)
            activityDates.sort()
        }
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }

    private static func completedTaskKey(
        for taskID: String,
        date: Date,
        calendar: Calendar
    ) -> String {
        "\(dayKey(for: date, calendar: calendar))|\(taskID)"
    }

    public func learningReport(
        now: Date = .now,
        calendar: Calendar = .current
    ) -> ChinLearningReport {
        ChinLearningReport.make(from: self, now: now, calendar: calendar)
    }
}

public struct ChinLearningReport: Codable, Hashable {
    public let practiceCount: Int
    public let correctCount: Int
    public let portfolioCount: Int
    public let unresolvedMistakeCount: Int
    public let activeDayCount: Int
    public let streak: Int
    public let capabilities: [ChinCapabilityEvidence]
    public let focusCapabilityID: String?
    public let headline: String

    public var accuracyPercent: Int? {
        guard practiceCount > 0 else { return nil }
        return Int((Double(correctCount) / Double(practiceCount) * 100).rounded())
    }

    public var focusCapability: ChinCapability? {
        guard let focusCapabilityID else { return nil }
        return ChinCapability.capability(for: focusCapabilityID)
    }

    public static func make(
        from snapshot: ChinLearningSnapshot,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> ChinLearningReport {
        let tasks = ChinDailyTaskCatalog.all
        let reviewCapabilityIDs = Set(
            snapshot.unresolvedMistakes.compactMap { mistake in
                mistake.capabilityID ?? tasks.first(where: { $0.moduleID == mistake.moduleID })?.capabilityID
            }
        )

        let evidence = ChinCapability.all.map { capability in
            let capabilityTasks = tasks.filter { $0.capabilityID == capability.id }
            let portfolioCount = snapshot.portfolio.filter { $0.capabilityID == capability.id }.count
            let hasReview = reviewCapabilityIDs.contains(capability.id)
            let status: ChinCapabilityStatus
            let nextAction: String

            if hasReview {
                status = .needsReview
                nextAction = "先复盘一张错题，再完成一个同类任务"
            } else if portfolioCount > 0 {
                status = .building
                nextAction = "再完成 1 份作品，形成连续练习"
            } else {
                status = .notStarted
                nextAction = "从一个短任务开始，留下第一份作品"
            }

            return ChinCapabilityEvidence(
                capabilityID: capability.id,
                title: capability.title,
                portfolioCount: portfolioCount,
                taskCount: capabilityTasks.count,
                status: status,
                nextAction: nextAction
            )
        }

        let focusID: String?
        let headline: String
        if let review = evidence.first(where: { $0.status == .needsReview }) {
            focusID = review.capabilityID
            headline = "先处理 \(snapshot.unresolvedMistakes.count) 张待复盘错题"
        } else if !snapshot.portfolio.isEmpty {
            focusID = evidence.first(where: { $0.status == .notStarted })?.capabilityID
            headline = "你已经留下 \(snapshot.portfolio.count) 份作品"
        } else {
            focusID = evidence.first?.capabilityID
            headline = "先完成第一份作品，报告才会有你的学习证据"
        }

        return ChinLearningReport(
            practiceCount: snapshot.practiceCount,
            correctCount: snapshot.correctCount,
            portfolioCount: snapshot.portfolio.count,
            unresolvedMistakeCount: snapshot.unresolvedMistakes.count,
            activeDayCount: Set(snapshot.activityDates).count,
            streak: snapshot.currentStreak(now: now, calendar: calendar),
            capabilities: evidence,
            focusCapabilityID: focusID,
            headline: headline
        )
    }
}
