import Foundation
#if canImport(UIKit)
import UIKit
#endif

public final class ChinLearningRepository {
    public private(set) var snapshot: ChinLearningSnapshot

    private let defaults: UserDefaults
    private let storageKey: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(
        defaults: UserDefaults = .standard,
        storageKey: String = "chintop.learning.snapshot"
    ) {
        self.defaults = defaults
        self.storageKey = storageKey
        if let data = defaults.data(forKey: storageKey),
           let saved = try? decoder.decode(ChinLearningSnapshot.self, from: data) {
            snapshot = saved
        } else {
            snapshot = ChinLearningSnapshot()
        }
        #if canImport(UIKit)
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil, queue: .main
        ) { [weak self] _ in self?.flushNow() }
        #endif
    }

    public func setGrade(_ grade: ChinGradeLevel) {
        snapshot.setGrade(grade)
        persist()
    }

    public func completeTask(_ taskID: String, date: Date = .now, calendar: Calendar = .current) {
        snapshot.completeTask(taskID, date: date, calendar: calendar)
        persist()
    }

    public func recordPractice(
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
        date: Date = .now,
        calendar: Calendar = .current
    ) {
        snapshot.recordPractice(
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
            isCorrect: isCorrect,
            date: date,
            calendar: calendar
        )
        persist()
    }

    public func savePortfolio(
        task: ChinDailyTask,
        response: String,
        reflection: String,
        checklist: [String: Bool],
        date: Date = .now,
        calendar: Calendar = .current
    ) {
        snapshot.savePortfolio(
            task: task,
            response: response,
            reflection: reflection,
            checklist: checklist,
            date: date,
            calendar: calendar
        )
        persist()
    }

    public func resolveMistake(_ id: String, date: Date = .now, calendar: Calendar = .current) {
        guard let index = snapshot.mistakes.firstIndex(where: { $0.id == id }) else { return }
        snapshot.mistakes[index].isResolved = true
        snapshot.mistakes[index].reviewCount += 1
        snapshot.mistakes[index].lastAttemptAt = date
        snapshot.completeTask("mistake-review-\(id)", date: date, calendar: calendar)
        persist()
    }

    /// 合并写入：一次作答里的多次改动只在 0.25 秒后落盘一次（避免作答时主线程卡顿）。
    ///
    /// 合约：调用任何写入接口后，快照立即生效；落盘最迟 0.25 秒后完成，
    /// App 进入后台时会立即 flush，流程里需要立刻见到落盘结果时可以手动调用 `flushNow()`。
    private var needsSave = false
    private var saveScheduled = false

    private func persist() {
        needsSave = true
        guard !saveScheduled else { return }
        saveScheduled = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            self.saveScheduled = false
            if self.needsSave { self.flushNow() }
        }
    }

    /// 立即落盘（App 进入后台时必须调用，避免丢数据）。
    public func flushNow() {
        needsSave = false
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
