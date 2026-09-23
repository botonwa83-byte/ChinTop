import SwiftUI

// MARK: - 五大专题与练习数据
//
// `ChinModule` 是 UI 层的专题入口模型：考点清单与练习题全部来自题库目录（`ChinQuestionBank`），
// 不在这里另建一份知识点列表，避免两边不一致。

struct ChinModule: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    /// 语义色角色（页面只认 token，不认具体颜色）
    let colorToken: ChinColorToken

    static let all = [
        ChinModule(id: "reading", title: "现代文阅读", subtitle: "小学高年级到初中 · 证据链、人物与主旨", icon: "book.pages", colorToken: .daiQing),
        ChinModule(id: "classical", title: "文言文解码", subtitle: "实词、虚词、句式与翻译", icon: "scroll", colorToken: .ochre),
        ChinModule(id: "poetry", title: "古诗词鉴赏", subtitle: "意象、炼字与表达技巧", icon: "wind", colorToken: .violet),
        ChinModule(id: "writing", title: "考场作文升格", subtitle: "审题、选材、结构与细节", icon: "pencil.and.outline", colorToken: .cinnabar),
        ChinModule(id: "integrated", title: "综合性学习与材料题", subtitle: "图表、新闻、口语与探究", icon: "rectangle.3.group", colorToken: .celadon)
    ]

    static func module(id: String) -> ChinModule? { all.first { $0.id == id } }

    /// 覆盖知识点，与学习路径、练习筛选器同源，统一来自题库目录。
    func knowledgePoints(grade: ChinGradeLevel) -> [ChinKnowledgePoint] {
        ChinQuestionBank.knowledgePoints(moduleID: id, grade: grade)
    }

    func questionCount(grade: ChinGradeLevel) -> Int {
        ChinQuestionBank.questions(moduleID: id, grade: grade).count
    }

    /// 该专题在当前学段的练习题；同一道题的选项随机循环移位，避免背选项位置。
    func practice(grade: ChinGradeLevel, knowledgePointID: String? = nil) -> [ChinPractice] {
        ChinQuestionBank.questions(moduleID: id, grade: grade, knowledgePointID: knowledgePointID).enumerated().map { index, q in
            let shift = index % q.choices.count
            let choices = Array(q.choices[shift...] + q.choices[..<shift])
            let pointTitle = ChinQuestionBank.knowledgePoint(id: q.knowledgePointID)?.title ?? q.knowledgePointID
            return ChinPractice(
                id: q.id,
                moduleID: id,
                grade: q.grade,
                knowledgePointID: q.knowledgePointID,
                difficulty: q.difficulty,
                point: pointTitle,
                prompt: q.prompt,
                choices: choices,
                answer: q.choices[q.answerIndex],
                explanation: q.explanation,
                skill: pointTitle,
                source: q.source
            )
        }
    }
}
