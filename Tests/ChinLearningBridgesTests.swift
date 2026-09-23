import XCTest

// SwiftPM(ChinTopCore 模块) 与 Xcode 测试目标(Core 源码同模块编译) 双跑兼容
#if canImport(ChinTopCore)
@testable import ChinTopCore
#endif

// MARK: - UI 层与 Core 之间的桥接 API 测试
//
// 这些方法是「功能连贯」改造新加的：任务完成状态按日期判断、
// 错题能反查到学习路径上的知识点、能力有统一语义色。行为要在 Core 里保证，
// 否则界面上的"今天已完成"会继续误判。

final class ChinLearningBridgesTests: XCTestCase {

    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "ChinTopBridgesTests.\(UUID().uuidString)")!
    }

    /// 「今天是否完成」必须按日期判断，不能用历史完成清单。
    @MainActor
    func testIsTaskCompletedIsScopedByDay() {
        let store = ChinLearningStore(defaults: makeDefaults())
        let taskID = "unit-bridge-task"
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let today = Date()

        XCTAssertFalse(store.isTaskCompleted(taskID, on: today))

        store.completeTask(taskID)
        XCTAssertTrue(store.isTaskCompleted(taskID, on: today))

        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        XCTAssertFalse(store.isTaskCompleted(taskID, on: yesterday),
                       "前一天没有练习记录时不能显示成已完成")
    }

    /// 错题「回到这个知识点重练」：能通过学习路径反查到那一步。
    @MainActor
    func testPathStepLookupByKnowledgePoint() {
        let store = ChinLearningStore(defaults: makeDefaults())

        let step = store.pathStep(knowledgePointID: "reading.evidence", grade: .primary)
        XCTAssertNotNil(step, "知识点应能在学习路径上找到对应步骤")
        XCTAssertEqual(step?.knowledgePointID, "reading.evidence")
        XCTAssertEqual(step?.grade, .primary)
        XCTAssertFalse(step?.questions.isEmpty ?? true, "步骤必须带着配套练习题")

        XCTAssertNil(store.pathStep(knowledgePointID: "does-not-exist", grade: .primary))
    }

    /// 能力的语义色必须全部有映射，避免出现某个能力显示成系统默认色。
    func testEveryCapabilityHasColorToken() {
        for capability in ChinCapability.all {
            XCTAssertTrue(ChinColorToken.allCases.contains(capability.colorToken),
                          "\(capability.title) 缺少语义色映射")
        }
    }
}
