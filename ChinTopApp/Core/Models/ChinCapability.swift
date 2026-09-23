import Foundation

public struct ChinCapability: Identifiable, Codable, Hashable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let detail: String
    public let icon: String
    public let colorName: String

    /// 能力对应的语义色角色：页面不再各自把 `colorName` 翻译成 UIColor，
    /// 统一走 `ChinColorToken`，避免同一个能力在不同页显示成不同颜色。
    public var colorToken: ChinColorToken {
        switch colorName {
        case "orange": return .ochre
        case "green": return .celadon
        case "pink", "purple": return .violet
        default: return .daiQing
        }
    }

    public init(id: String, title: String, subtitle: String, detail: String, icon: String, colorName: String) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.icon = icon
        self.colorName = colorName
    }

    public static let all: [ChinCapability] = [
        ChinCapability(
            id: "evidence",
            title: "证据提取",
            subtitle: "从文字里找到能支持观点的依据",
            detail: "学会圈出动作、语言、数据和关键词，不再只凭感觉答题。",
            icon: "scope",
            colorName: "blue"
        ),
        ChinCapability(
            id: "reasoning",
            title: "结构推理",
            subtitle: "把零散信息组织成清晰的因果链",
            detail: "知道先说什么、后说什么，能解释“为什么这样判断”。",
            icon: "point.3.connected.trianglepath.dotted",
            colorName: "orange"
        ),
        ChinCapability(
            id: "expression",
            title: "规范表达",
            subtitle: "用完整、准确、有层次的语言作答",
            detail: "把答案写成阅卷人看得懂、找得到采分点的句子。",
            icon: "text.alignleft",
            colorName: "green"
        ),
        ChinCapability(
            id: "creation",
            title: "创意写作",
            subtitle: "把观察、感受和想象写成自己的作品",
            detail: "用细节、结构和有画面的语言表达真实想法。",
            icon: "wand.and.stars",
            colorName: "pink"
        ),
        ChinCapability(
            id: "reflection",
            title: "复盘迁移",
            subtitle: "看懂错因，把一次练习变成下一次进步",
            detail: "记录卡在哪里、下一步怎么改，把方法带到新题和生活中。",
            icon: "arrow.triangle.2.circlepath",
            colorName: "purple"
        )
    ]

    public static func capability(for id: String) -> ChinCapability {
        all.first(where: { $0.id == id }) ?? all[0]
    }

    /// 表驱动映射：优先按知识点 ID 归类，旧数据没有知识点 ID 时回退到中文关键词匹配。
    public static func capabilityID(knowledgePointID: String?, moduleID: String, skill: String) -> String {
        if let knowledgePointID, let mapped = knowledgePointCapability[knowledgePointID] {
            return mapped
        }
        return capabilityID(moduleID: moduleID, skill: skill)
    }

    private static let knowledgePointCapability: [String: String] = [
        "reading.character": "evidence",
        "reading.evidence": "evidence",
        "reading.environment": "evidence",
        "reading.inquiry": "evidence",
        "reading.title": "reasoning",
        "reading.structure": "reasoning",
        "reading.expository": "reasoning",
        "reading.argumentative": "reasoning",
        "reading.strategy": "reasoning",
        "reading.language": "expression",
        "classical.word": "reasoning",
        "classical.function": "reasoning",
        "classical.sentence": "reasoning",
        "classical.summary": "reasoning",
        "classical.appreciation": "reasoning",
        "classical.translation": "expression",
        "poetry.imagery": "expression",
        "poetry.word": "expression",
        "poetry.technique": "expression",
        "poetry.emotion": "expression",
        "writing.topic": "creation",
        "writing.detail": "creation",
        "writing.structure": "creation",
        "writing.language": "expression",
        "writing.application": "expression",
        "writing.argument": "expression",
        "integrated.chart": "reasoning",
        "integrated.news": "reasoning",
        "integrated.activity": "reasoning",
        "integrated.material": "reasoning",
        "integrated.oral": "expression",
        "integrated.slogan": "expression",
        "integrated.language": "expression"
    ]

    public static func capabilityID(moduleID: String, skill: String) -> String {
        switch moduleID {
        case "classical":
            return "reasoning"
        case "poetry":
            return "expression"
        case "writing":
            return "creation"
        case "integrated":
            let expressionSkills = ["宣传", "口语", "病句", "标点", "对联", "演讲", "表达"]
            return expressionSkills.contains(where: skill.contains) ? "expression" : "reasoning"
        case "reading":
            let expressionSkills = ["句子", "赏析", "语言"]
            if expressionSkills.contains(where: skill.contains) {
                return "expression"
            }
            let reasoningSkills = ["标题", "结构", "顺序", "线索", "论证", "论点", "阅读策略", "说明方法", "说明顺序", "伏笔"]
            return reasoningSkills.contains(where: skill.contains) ? "reasoning" : "evidence"
        default:
            return "reasoning"
        }
    }
}

public enum ChinCapabilityStatus: String, Codable, Hashable {
    case notStarted
    case building
    case needsReview

    public var title: String {
        switch self {
        case .notStarted: return "尚未开始"
        case .building: return "已有作品"
        case .needsReview: return "需要复盘"
        }
    }
}

public struct ChinCapabilityEvidence: Identifiable, Codable, Hashable {
    public let capabilityID: String
    public let title: String
    public let portfolioCount: Int
    public let taskCount: Int
    public let status: ChinCapabilityStatus
    public let nextAction: String

    public var id: String { capabilityID }
}
