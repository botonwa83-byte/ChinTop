import SwiftUI

// MARK: - 国风语义配色（「米纸底 + 朱砂 / 青瓷 / 黛青 / 赭金 / 檀紫」书卷调）
//
// 命名沿用家族语义习惯并加 Chin 前缀，页面里只写 `Color.chinPaper` / `.chinCinnabar`，
// 不再硬编码 `.blue / .pink`。深色模式全部下沉到这里，页面零判断。
// SwiftPM 目标只编 macOS，因此 UIKit 必须包在 canImport 分支里（否则 `swift test` 编不过）。

/// 五个语义色角色：能力、专题、模块都用它标记，避免到处写具体 UIColor。
public enum ChinColorToken: String, CaseIterable, Identifiable, Hashable {
    /// 朱砂 · 主强调（提分、今日任务、待复盘）
    case cinnabar
    /// 青瓷 · 已经拿到手的能力（已过关、已完成）
    case celadon
    /// 黛青 · 信息与结构（路径、工具箱、学习方法）
    case daiQing
    /// 赭金 · 累计成果（作品、作品库、 Highlight）
    case ochre
    /// 檀紫 · 迁移与开放表达（创作、开放题）
    case violet

    public var id: String { rawValue }

    public var color: Color {
        switch self {
        case .cinnabar: return .chinCinnabar
        case .celadon:  return .chinCeladon
        case .daiQing:  return .chinDaiQing
        case .ochre:    return .chinOchre
        case .violet:   return .chinViolet
        }
    }
}

extension Color {
    // MARK: 底色与文字

    /// 页面底色：米纸 / 水墨夜
    public static let chinPaper = chinAdaptive(light: 0xF7F2E7, dark: 0x1C1A16)
    /// 卡片底色：宣白 / 墨瓦
    public static let chinSurface = chinAdaptive(light: 0xFFFDF7, dark: 0x26231D)
    /// 卡片内的次级凹陷底色（标签、小题块）
    public static let chinInset = chinAdaptive(light: 0xF1EBDD, dark: 0x302C25)
    /// 主文字：墨
    public static let chinInk = chinAdaptive(light: 0x2B2721, dark: 0xEFE9DA)
    /// 次级文字
    public static let chinInkSoft = chinAdaptive(light: 0x6B6257, dark: 0xA79E8E)

    // MARK: 强调色

    public static let chinCinnabar = chinAdaptive(light: 0xC8442E, dark: 0xE4694F)
    public static let chinCeladon  = chinAdaptive(light: 0x5E8C7E, dark: 0x7FB3A2)
    public static let chinDaiQing  = chinAdaptive(light: 0x2F4A63, dark: 0x7FA3C4)
    public static let chinOchre    = chinAdaptive(light: 0xB8862F, dark: 0xD8AE5C)
    public static let chinViolet   = chinAdaptive(light: 0x6A5A8A, dark: 0xA996C8)

    // MARK: 兼容旧名（老页面迁移完成前仍可调用，语义已改为米纸/宣白）

    public static let chinBackground = chinPaper
    public static let chinCard = chinSurface
}

// MARK: - 自适应色（浅/深两套）

/// 自适应 hex 取色：iOS/iPadOS 走 UIColor 动态提供器，macOS 走 NSColor 动态提供器。
/// `swift test` 编到的 ChinTopCore 是 macOS 目标，因此不能无条件依赖 UIKit。
fileprivate func chinAdaptive(light: UInt32, dark: UInt32) -> Color {
    func components(_ hex: UInt32) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
        (
            CGFloat((hex >> 16) & 0xFF) / 255,
            CGFloat((hex >> 8) & 0xFF) / 255,
            CGFloat(hex & 0xFF) / 255
        )
    }

    #if canImport(UIKit)
    return Color(UIColor { trait in
        let c = components(trait.userInterfaceStyle == .dark ? dark : light)
        return UIColor(red: c.r, green: c.g, blue: c.b, alpha: 1)
    })
    #elseif canImport(AppKit)
    return Color(NSColor(name: NSColor.Name("chin-\(light)-\(dark)"), dynamicProvider: { appearance in
        let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        let c = components(isDark ? dark : light)
        return NSColor(red: c.r, green: c.g, blue: c.b, alpha: 1)
    }))
    #else
    let c = components(light)
    return Color(red: Double(c.r), green: Double(c.g), blue: Double(c.b))
    #endif
}
