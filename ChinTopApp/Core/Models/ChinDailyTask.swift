import Foundation

public struct ChinDailyTask: Identifiable, Codable, Hashable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let moduleID: String
    public let capabilityID: String
    public let method: String
    public let challenge: String
    public let example: String
    public let steps: [String]
    public let prompt: String
    public let estimatedMinutes: Int

    public init(
        id: String,
        title: String,
        subtitle: String,
        moduleID: String,
        capabilityID: String,
        method: String,
        challenge: String,
        example: String,
        steps: [String],
        prompt: String,
        estimatedMinutes: Int
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.moduleID = moduleID
        self.capabilityID = capabilityID
        self.method = method
        self.challenge = challenge
        self.example = example
        self.steps = steps
        self.prompt = prompt
        self.estimatedMinutes = estimatedMinutes
    }
}

public enum ChinDailyTaskCatalog {
    public static let all: [ChinDailyTask] = [
        ChinDailyTask(
            id: "reading-evidence-chain",
            title: "把证据说完整",
            subtitle: "现代文阅读 · 人物形象",
            moduleID: "reading",
            capabilityID: "evidence",
            method: "证据三步法：找动作 → 说品质 → 补结果",
            challenge: "雨停了，屋檐还在滴水。小明把唯一的雨伞递给同学，自己跑进了雨幕。请用一句完整的话说明小明的品质。",
            example: "小明把雨伞给同学、自己淋雨的动作，表现了他乐于助人的品质。",
            steps: ["圈出人物做了什么", "把动作翻译成品质", "用“因为……所以……”补足证据"],
            prompt: "你的答案",
            estimatedMinutes: 8
        ),
        ChinDailyTask(
            id: "classical-context-meaning",
            title: "让古文字回到语境",
            subtitle: "文言文解码 · 实词",
            moduleID: "classical",
            capabilityID: "reasoning",
            method: "语境替换法：先看搭配，再用现代词替换验证",
            challenge: "“见贤思齐焉”中的“齐”是什么意思？请写出词义，并说明你从哪里判断。",
            example: "“齐”是看齐、向他看齐。前文有“见贤”，后文是“思”，说明看到贤人就想向他学习。",
            steps: ["找出词语所在短语", "观察它和谁搭配", "用完整句子解释判断依据"],
            prompt: "你的解释",
            estimatedMinutes: 10
        ),
        ChinDailyTask(
            id: "poetry-image-and-feeling",
            title: "让诗句成为画面",
            subtitle: "古诗词鉴赏 · 画面描绘",
            moduleID: "poetry",
            capabilityID: "expression",
            method: "意象组合法：景物 + 动作 + 氛围 + 情感",
            challenge: "“枯藤老树昏鸦”描绘了怎样的画面？请用一到两句话写出画面和氛围。",
            example: "枯藤缠绕着老树，黄昏时乌鸦停在枝头，画面凄清，流露出羁旅中的孤寂。",
            steps: ["列出诗句中的意象", "补上动作和空间关系", "用一个氛围词收束画面"],
            prompt: "你的画面",
            estimatedMinutes: 10
        ),
        ChinDailyTask(
            id: "writing-sensory-detail",
            title: "把情绪写成细节",
            subtitle: "考场作文升格 · 细节描写",
            moduleID: "writing",
            capabilityID: "creation",
            method: "抽象情绪变具体：身体感受 + 动作 + 周围声音",
            challenge: "把“我很紧张”改写成一句读者能看见、听见或感受到的细节。",
            example: "我盯着台下黑压压的人群，手心渗出汗，稿纸的边角被我捏出了一道折痕。",
            steps: ["删掉“我很……”", "选择一个身体感受", "加一个可观察的动作或声音"],
            prompt: "你的改写",
            estimatedMinutes: 8
        ),
        ChinDailyTask(
            id: "integrated-data-conclusion",
            title: "从数据得出稳妥结论",
            subtitle: "综合性学习 · 图表解读",
            moduleID: "integrated",
            capabilityID: "reasoning",
            method: "图表四问：对象、变化、差异、边界",
            challenge: "调查显示：每天阅读20分钟的同学平均分88分，阅读不足10分钟的同学平均分76分。请写出不夸大的结论。",
            example: "在本次调查中，阅读时间较长的同学平均成绩更高，但这不等于阅读时间是成绩的唯一原因。",
            steps: ["说清比较的对象", "说出数据呈现的差异", "补上“本次调查”这样的边界"],
            prompt: "你的结论",
            estimatedMinutes: 10
        ),
        ChinDailyTask(
            id: "mistake-to-method",
            title: "把错题变成方法",
            subtitle: "学习复盘 · 错因迁移",
            moduleID: "reading",
            capabilityID: "reflection",
            method: "错因复盘卡：我错在哪 → 正确依据 → 下次动作",
            challenge: "回想最近一道做错的语文题，用三句话写清：错因、正确依据、下一次准备怎么做。",
            example: "我把自己的感受当成了文本意思。正确依据是人物的动作细节。下次先圈证据，再写观点。",
            steps: ["描述具体错因", "补上能验证的依据", "写一个下一次可执行的动作"],
            prompt: "你的复盘",
            estimatedMinutes: 8
        ),
        ChinDailyTask(
            id: "reading-title-two-layers",
            title: "标题要读两层",
            subtitle: "现代文阅读 · 标题含义",
            moduleID: "reading",
            capabilityID: "reasoning",
            method: "表层 + 深层：先解释字面，再联系人物和主题",
            challenge: "标题“迟到的掌声”既指演出结束后的掌声，也可能暗示什么？",
            example: "表层是演出后的掌声，深层是主人公得到认可来得很晚，表现等待和成长。",
            steps: ["解释标题中的关键词", "联系文章事件", "补上标题寄托的情感"],
            prompt: "你的两层解释",
            estimatedMinutes: 8
        ),
        ChinDailyTask(
            id: "expression-answer-upgrade",
            title: "让答案更像答案",
            subtitle: "规范表达 · 采分点组织",
            moduleID: "integrated",
            capabilityID: "expression",
            method: "观点 + 证据 + 作用：三段式组织句",
            challenge: "把“他很善良”扩写成有证据的完整答案，材料是“他把最后一块年糕夹给奶奶，自己只喝粥”。",
            example: "他体贴、愿意付出，因为他把最后一块年糕留给奶奶，自己的需要放在了后面。",
            steps: ["先写人物或内容判断", "补上原文行为", "用“表现出/说明”收束"],
            prompt: "你的完整答案",
            estimatedMinutes: 8
        )
    ]

    public static func task(
        for date: Date = .now,
        grade: ChinGradeLevel = .middle,
        calendar: Calendar = .current
    ) -> ChinDailyTask {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let year = calendar.component(.year, from: date)
        let index = abs(year * 367 + day) % all.count
        let base = all[index]
        guard grade == .primary else { return base }
        return ChinDailyTask(
            id: base.id,
            title: base.title,
            subtitle: base.subtitle,
            moduleID: base.moduleID,
            capabilityID: base.capabilityID,
            method: "\(base.method)（先说后写）",
            challenge: "\(base.challenge) 小提示：先列出两个关键词，再组成句子。",
            example: base.example,
            steps: base.steps,
            prompt: base.prompt,
            estimatedMinutes: base.estimatedMinutes
        )
    }
}
