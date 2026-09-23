import Foundation

public enum ChinGradeLevel: String, CaseIterable, Codable, Identifiable {
    case primary
    case middle

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .primary: return "小学高年级"
        case .middle: return "初中"
        }
    }

    public var subtitle: String {
        switch self {
        case .primary: return "先学会找依据，再把话说完整"
        case .middle: return "从证据到观点，稳定拿到过程分"
        }
    }
}
