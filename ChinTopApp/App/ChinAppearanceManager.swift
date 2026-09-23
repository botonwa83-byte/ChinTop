import SwiftUI

enum ChinAppearancePreference: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self { case .system: return "跟随系统"; case .light: return "浅色"; case .dark: return "深色" }
    }
    var icon: String {
        switch self { case .system: return "circle.lefthalf.filled"; case .light: return "sun.max.fill"; case .dark: return "moon.fill" }
    }
    var colorScheme: ColorScheme? { self == .light ? .light : (self == .dark ? .dark : nil) }
}

@MainActor final class ChinAppearanceManager: ObservableObject {
    static let shared = ChinAppearanceManager()
    @Published var preference: ChinAppearancePreference {
        didSet { UserDefaults.standard.set(preference.rawValue, forKey: "chintop.appearance") }
    }
    var colorScheme: ColorScheme? { preference.colorScheme }
    private init() {
        preference = ChinAppearancePreference(rawValue: UserDefaults.standard.string(forKey: "chintop.appearance") ?? "") ?? .system
    }
}
