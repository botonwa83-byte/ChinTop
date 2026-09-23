import Foundation

public struct ChinMethodCard: Identifiable, Codable, Hashable {
    public let id: String
    public let title: String
    public let capabilityID: String
    public let summary: String
    public let steps: [String]
    public let example: String
    public let practicePrompt: String
    public let taskID: String?

    public init(
        id: String,
        title: String,
        capabilityID: String,
        summary: String,
        steps: [String],
        example: String,
        practicePrompt: String,
        taskID: String?
    ) {
        self.id = id
        self.title = title
        self.capabilityID = capabilityID
        self.summary = summary
        self.steps = steps
        self.example = example
        self.practicePrompt = practicePrompt
        self.taskID = taskID
    }
}

public enum ChinMethodCardCatalog {
    public static let all: [ChinMethodCard] = [
        ChinMethodCard(
            id: "evidence-action-quality",
            title: "动作是人物品质的证据",
            capabilityID: "evidence",
            summary: "人物做了什么，往往比“他很善良”更能证明人物形象。",
            steps: ["圈出人物的具体动作", "把动作翻译成品质", "补上动作带来的结果"],
            example: "他把唯一的雨伞递给同学，自己跑进雨幕，表现出乐于助人的品质。",
            practicePrompt: "遇到人物形象题，先问：他做了什么？",
            taskID: "reading-evidence-chain"
        ),
        ChinMethodCard(
            id: "evidence-data-boundary",
            title: "数据结论要有边界",
            capabilityID: "reasoning",
            summary: "图表能支持差异和趋势，但不能自动证明唯一原因。",
            steps: ["说清比较对象", "准确描述变化或差异", "用“本次调查”限定结论"],
            example: "本次调查中，阅读时间较长的同学平均成绩更高，但不能据此断定阅读是唯一原因。",
            practicePrompt: "看到数据时，先检查自己的结论有没有夸大。",
            taskID: "integrated-data-conclusion"
        ),
        ChinMethodCard(
            id: "reasoning-title-two-layers",
            title: "标题要读两层",
            capabilityID: "reasoning",
            summary: "先解释字面意思，再联系事件、人物和主题读出深层含义。",
            steps: ["解释关键词的字面义", "联系文章中的事件", "说出标题寄托的情感或主题"],
            example: "“迟到的掌声”表面指演出后的掌声，深层暗示主人公得到认可来得很晚。",
            practicePrompt: "标题题不要只写“点明中心”，要把中心说具体。",
            taskID: "reading-title-two-layers"
        ),
        ChinMethodCard(
            id: "reasoning-context-replacement",
            title: "文言词义用语境验证",
            capabilityID: "reasoning",
            summary: "同一个古汉字可能有多个意思，搭配和上下文才是判断依据。",
            steps: ["看词语所在短语", "观察前后搭配关系", "用现代词替换并通读验证"],
            example: "“见贤思齐”的“齐”是看齐，因为“见贤”之后的“思”指向向贤者学习。",
            practicePrompt: "解释实词时，不要脱离句子背词典义。",
            taskID: "classical-context-meaning"
        ),
        ChinMethodCard(
            id: "reasoning-answer-chain",
            title: "答案按因果链组织",
            capabilityID: "expression",
            summary: "把“观点—依据—结果”连起来，答案才有完整的推理过程。",
            steps: ["先写判断", "补充文本证据", "说明证据为什么支持判断"],
            example: "他体贴，因为把最后一块年糕留给奶奶，说明他愿意把别人的需要放在前面。",
            practicePrompt: "检查答案：别人能不能看懂我为什么这样判断？",
            taskID: "expression-answer-upgrade"
        ),
        ChinMethodCard(
            id: "expression-three-parts",
            title: "观点、证据、作用",
            capabilityID: "expression",
            summary: "语文主观题的稳定句式：先判断，再引用，再解释作用。",
            steps: ["观点先行，回答“是什么”", "证据跟上，回答“从哪里看出”", "作用收束，回答“说明了什么”"],
            example: "“落红”运用借物抒情，写落花化泥护花，表现诗人离开岗位后仍愿奉献的情怀。",
            practicePrompt: "写完答案后，用“因为……所以……”检查是否闭环。",
            taskID: "expression-answer-upgrade"
        ),
        ChinMethodCard(
            id: "expression-poetry-picture",
            title: "诗句画面要有动作",
            capabilityID: "expression",
            summary: "不要只罗列意象，要把景物组织成读者能看见的场景。",
            steps: ["列出意象", "补上动作和空间关系", "用氛围词收束画面"],
            example: "枯藤缠绕老树，黄昏时乌鸦停在枝头，画面凄清，流露出羁旅孤寂。",
            practicePrompt: "画面题至少写出景物、动作和氛围。",
            taskID: "poetry-image-and-feeling"
        ),
        ChinMethodCard(
            id: "creation-sensory-detail",
            title: "把情绪变成细节",
            capabilityID: "creation",
            summary: "删掉“我很紧张”这类抽象判断，让读者从身体和动作感受到情绪。",
            steps: ["删掉“我很……”", "加入身体感受", "补一个可观察的动作或声音"],
            example: "我盯着台下黑压压的人群，手心渗出汗，稿纸边角被我捏出折痕。",
            practicePrompt: "写情绪时，优先选择一个能被看见或听见的细节。",
            taskID: "writing-sensory-detail"
        ),
        ChinMethodCard(
            id: "creation-opening-memory",
            title: "用感官打开回忆",
            capabilityID: "creation",
            summary: "气味、声音和触感可以自然触发回忆，比直接说“我想起了”更有画面。",
            steps: ["选择一个现场感官", "写出它带来的变化", "让回忆自然接入事件"],
            example: "风把院里的桂花香送进来，我忽然想起那年秋天和奶奶一起等人的下午。",
            practicePrompt: "开头先给读者一个可感的瞬间，再进入故事。",
            taskID: "writing-sensory-detail"
        ),
        ChinMethodCard(
            id: "reflection-mistake-card",
            title: "错题复盘三句话",
            capabilityID: "reflection",
            summary: "复盘不是抄答案，而是找出下一次可以执行的动作。",
            steps: ["我具体错在哪", "正确依据在文本哪里", "下一次我先做什么"],
            example: "我把感受当成了文本意思；正确依据是人物动作；下次先圈证据，再写观点。",
            practicePrompt: "把“粗心”改写成一个具体、可改变的错误动作。",
            taskID: "mistake-to-method"
        ),
        ChinMethodCard(
            id: "reflection-retry-transfer",
            title: "复盘后换一道题",
            capabilityID: "reflection",
            summary: "真正掌握方法，不是记住这一题，而是能迁移到相似的新题。",
            steps: ["说清原题的关键方法", "找一道同技能新题", "比较两题证据是否同类"],
            example: "原题用动作判断人物品质，新题仍先找动作，再判断品质，最后补结果。",
            practicePrompt: "复盘结束后，用同一个方法完成一题新任务。",
            taskID: "mistake-to-method"
        )
    ]

    public static func search(query: String, capabilityID: String? = nil) -> [ChinMethodCard] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return all.filter { card in
            let matchesCapability = capabilityID == nil || card.capabilityID == capabilityID
            guard matchesCapability else { return false }
            guard !trimmed.isEmpty else { return true }
            let searchableText = ([card.title, card.summary, card.example, card.practicePrompt] + card.steps).joined(separator: " ")
            return searchableText.localizedCaseInsensitiveContains(trimmed)
        }
    }

    public static func card(forTaskID taskID: String) -> ChinMethodCard? {
        all.first(where: { $0.taskID == taskID })
    }
}
