import Foundation

/// 一道可作答的练习：由题库的 `ChinQuestion` 展平而来，带上考点、难度与能力映射，
/// UI 层只依赖这个结构，不直接碰题库数据。
public struct ChinPractice: Identifiable, Hashable {
    public let id: String
    public let moduleID: String
    public let grade: ChinGradeLevel
    public let knowledgePointID: String
    public let difficulty: ChinQuestionDifficulty
    public let point: String
    public let prompt: String
    public let choices: [String]
    public let answer: String
    public let explanation: String
    public let skill: String
    public let source: String?

    public init(
        id: String,
        moduleID: String,
        grade: ChinGradeLevel,
        knowledgePointID: String,
        difficulty: ChinQuestionDifficulty,
        point: String,
        prompt: String,
        choices: [String],
        answer: String,
        explanation: String,
        skill: String,
        source: String?
    ) {
        self.id = id
        self.moduleID = moduleID
        self.grade = grade
        self.knowledgePointID = knowledgePointID
        self.difficulty = difficulty
        self.point = point
        self.prompt = prompt
        self.choices = choices
        self.answer = answer
        self.explanation = explanation
        self.skill = skill
        self.source = source
    }

    /// 按知识点 ID 精确映射到五项能力；旧数据没有知识点 ID 时回退中文关键词匹配。
    public var capabilityID: String {
        ChinCapability.capabilityID(knowledgePointID: knowledgePointID, moduleID: moduleID, skill: skill)
    }
}
