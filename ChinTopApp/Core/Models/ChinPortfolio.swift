import Foundation

public struct ChinPortfolioEntry: Identifiable, Codable, Hashable {
    public let id: String
    public let taskID: String
    public let title: String
    public let moduleID: String
    public let capabilityID: String
    public let prompt: String
    public let response: String
    public let reflection: String
    public let checklist: [String: Bool]
    public let createdAt: Date

    public var checklistProgress: Double {
        guard !checklist.isEmpty else { return 0 }
        return Double(checklist.values.filter { $0 }.count) / Double(checklist.count)
    }
}
