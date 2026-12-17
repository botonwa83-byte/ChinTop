import SwiftUI

// MARK: - ChinTop 设计系统：统一间距 / 圆角 / 字阶 / 卡片样式（参照 EngTop DesignSystem）

enum ChinSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    /// 输入框 / 表单行内边距
    static let field: CGFloat = 14
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    /// 页面左右留白
    static let page: CGFloat = 24
    static let xxl: CGFloat = 28
}

enum ChinRadius {
    static let chip: CGFloat = 8
    /// 标签 / 胶囊（输入框描边、小标签）
    static let pill: CGFloat = 10
    static let inner: CGFloat = 12
    /// 面板 / 内嵌区块
    static let panel: CGFloat = 14
    static let card: CGFloat = 16
    static let hero: CGFloat = 20
}

enum ChinFont {
    static let sectionTitle = Font.headline
    static let cardTitle = Font.subheadline.weight(.bold)
    static let body = Font.subheadline
    static let caption = Font.caption
    static func bigStat(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    // MARK: 品牌页专用字阶（PromoView）
    static let promoGlyph = Font.system(size: 46, weight: .bold)
    static let promoLogo = Font.system(size: 42)
    static let promoHeadline = Font.system(size: 34)
    static let promoBrand = Font.system(size: 30, weight: .heavy, design: .rounded)
    static let promoQuote = Font.system(size: 24, weight: .black, design: .serif)
}

extension Color {
    /// 今日任务英雄卡的渐变：朱砂 → 檀紫，取自统一语义配色。
    static let chinHeroStart = Color.chinCinnabar
    static let chinHeroEnd = Color.chinViolet
}

extension View {
    func chinCardShadow() -> some View {
        shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    /// 白底卡片：padding + 白底 + 圆角 + 轻投影
    func chinCardSurface(padding: CGFloat = ChinSpacing.lg) -> some View {
        self
            .padding(padding)
            .background(Color.chinCard)
            .cornerRadius(ChinRadius.card)
            .chinCardShadow()
    }

    /// 宽屏可读宽度：iPad / Catalyst / 折叠屏展开态下限制最大宽度并居中；
    /// 折叠屏合盖与普通 iPhone 保持原样。以实际容器宽度辅助判断，
    /// 因为部分折叠屏展开后仍上报 .compact，仅靠 size class 会把内容拉得过长。
    func chinReadableWidth(_ maxWidth: CGFloat = 720) -> some View {
        modifier(ChinReadableWidthModifier(maxWidth: maxWidth))
    }
}

/// iPhone Duo 这类折叠屏展开后，horizontalSizeClass 未必变成 .regular，
/// 需要在不影响布局的前提下读取容器真实宽度。
enum ChinWidthPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

extension View {
    func chinMeasureWidth(_ width: Binding<CGFloat>) -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(key: ChinWidthPreferenceKey.self, value: proxy.size.width)
            }
        )
        .onPreferenceChange(ChinWidthPreferenceKey.self) { width.wrappedValue = $0 }
    }
}

private struct ChinReadableWidthModifier: ViewModifier {
    let maxWidth: CGFloat
    @Environment(\.horizontalSizeClass) private var sizeClass
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            let isWide = sizeClass == .regular || proxy.size.width > maxWidth * 1.1
            content
                .frame(maxWidth: isWide ? maxWidth : .infinity)
                .frame(maxWidth: .infinity)
        }
    }
}
