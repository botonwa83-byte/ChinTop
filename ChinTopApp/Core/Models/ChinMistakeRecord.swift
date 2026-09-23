import Foundation

public struct ChinMistakeRecord: Identifiable, Codable, Hashable {
    public let id: String
    public let questionID: String
    public let moduleID: String
    public var capabilityID: String?
    public var gradeID: String?
    public var knowledgePointID: String?
    public var difficulty: String?
    public let skill: String
    public let prompt: String
    public var selectedAnswer: String
    public let correctAnswer: String
    public let explanation: String
    public var reviewCount: Int
    public var isResolved: Bool
    public var lastAttemptAt: Date

    public init(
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
        reviewCount: Int = 0,
        isResolved: Bool = false,
        lastAttemptAt: Date
    ) {
        self.id = questionID
        self.questionID = questionID
        self.moduleID = moduleID
        self.capabilityID = capabilityID
        self.gradeID = gradeID
        self.knowledgePointID = knowledgePointID
        self.difficulty = difficulty
        self.skill = skill
        self.prompt = prompt
        self.selectedAnswer = selectedAnswer
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.reviewCount = reviewCount
        self.isResolved = isResolved
        self.lastAttemptAt = lastAttemptAt
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case questionID
        case moduleID
        case capabilityID
        case gradeID
        case knowledgePointID
        case difficulty
        case skill
        case prompt
        case selectedAnswer
        case correctAnswer
        case explanation
        case reviewCount
        case isResolved
        case lastAttemptAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let decodedQuestionID = try container.decodeIfPresent(String.self, forKey: .questionID)
            ?? container.decode(String.self, forKey: .id)
        self.init(
            questionID: decodedQuestionID,
            moduleID: try container.decodeIfPresent(String.self, forKey: .moduleID) ?? "",
            capabilityID: try container.decodeIfPresent(String.self, forKey: .capabilityID),
            gradeID: try container.decodeIfPresent(String.self, forKey: .gradeID),
            knowledgePointID: try container.decodeIfPresent(String.self, forKey: .knowledgePointID),
            difficulty: try container.decodeIfPresent(String.self, forKey: .difficulty),
            skill: try container.decodeIfPresent(String.self, forKey: .skill) ?? "",
            prompt: try container.decodeIfPresent(String.self, forKey: .prompt) ?? "",
            selectedAnswer: try container.decodeIfPresent(String.self, forKey: .selectedAnswer) ?? "",
            correctAnswer: try container.decodeIfPresent(String.self, forKey: .correctAnswer) ?? "",
            explanation: try container.decodeIfPresent(String.self, forKey: .explanation) ?? "",
            reviewCount: try container.decodeIfPresent(Int.self, forKey: .reviewCount) ?? 0,
            isResolved: try container.decodeIfPresent(Bool.self, forKey: .isResolved) ?? false,
            lastAttemptAt: try container.decodeIfPresent(Date.self, forKey: .lastAttemptAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(questionID, forKey: .questionID)
        try container.encode(moduleID, forKey: .moduleID)
        try container.encodeIfPresent(capabilityID, forKey: .capabilityID)
        try container.encodeIfPresent(gradeID, forKey: .gradeID)
        try container.encodeIfPresent(knowledgePointID, forKey: .knowledgePointID)
        try container.encodeIfPresent(difficulty, forKey: .difficulty)
        try container.encode(skill, forKey: .skill)
        try container.encode(prompt, forKey: .prompt)
        try container.encode(selectedAnswer, forKey: .selectedAnswer)
        try container.encode(correctAnswer, forKey: .correctAnswer)
        try container.encode(explanation, forKey: .explanation)
        try container.encode(reviewCount, forKey: .reviewCount)
        try container.encode(isResolved, forKey: .isResolved)
        try container.encode(lastAttemptAt, forKey: .lastAttemptAt)
    }
}
