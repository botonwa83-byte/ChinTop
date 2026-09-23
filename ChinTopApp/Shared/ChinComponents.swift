import SwiftUI

// MARK: - 通用小组件（对齐 ChinApex 的 TagChip / SectionHeader / linkCard / stat 范式）
//
// 页面里不要再手写 icon + 标题 + 副标题的行式卡片，统一用这里的组件，
// 保证间距、圆角、字号和语义色一致。

/// 语义色标签：「已过关」「待巩固」「第 3 步」这类短标记。
struct ChinTagChip: View {
    let text: String
    var token: ChinColorToken = .daiQing
    /// 实心（用于强调状态），否则为浅底描边。
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, ChinSpacing.sm)
            .padding(.vertical, ChinSpacing.xs)
            .foregroundStyle(filled ? Color.chinSurface : token.color)
            .background((filled ? token.color : token.color.opacity(0.14)), in: Capsule())
    }
}

/// 区块标题（可带图标与副标题）。
struct ChinSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var systemImage: String? = nil
    var token: ChinColorToken = .cinnabar

    var body: some View {
        HStack(spacing: ChinSpacing.sm) {
            if let systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(token.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(ChinFont.sectionTitle)
                if let subtitle {
                    Text(subtitle)
                        .font(ChinFont.caption)
                        .foregroundStyle(Color.chinInkSoft)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

/// 统计数字块（连续天数、完成题数、正确率……）。
struct ChinStatBlock: View {
    let value: String
    let label: String
    let icon: String
    var token: ChinColorToken = .daiQing

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundStyle(token.color)
            Text(value)
                .font(ChinFont.bigStat())
                .foregroundStyle(Color.chinInk)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color.chinInkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 行式入口卡：图标 + 标题 + 副标题 + chevron。
/// 跳转一律用它做 `NavigationLink` 的 label，Button 只留给真正的动作。
struct ChinLinkCard: View {
    let title: String
    let subtitle: String
    let icon: String
    var token: ChinColorToken = .daiQing
    var badge: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: ChinSpacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(token.color)
                .frame(width: 38, height: 38)
                .background(token.color.opacity(0.12), in: RoundedRectangle(cornerRadius: ChinRadius.chip))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(ChinFont.cardTitle)
                    .foregroundStyle(Color.chinInk)
                Text(subtitle)
                    .font(ChinFont.caption)
                    .foregroundStyle(Color.chinInkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if let badge {
                ChinTagChip(text: badge, token: token)
            }
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.chinInkSoft)
                .padding(.top, 5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface(padding: ChinSpacing.lg)
    }
}

/// 两列宫格入口（首页高频入口用），同样作为 NavigationLink 的 label。
struct ChinShortcutCard: View {
    let title: String
    let subtitle: String
    let icon: String
    var token: ChinColorToken = .daiQing

    var body: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(token.color)
            Text(title)
                .font(ChinFont.cardTitle)
                .foregroundStyle(Color.chinInk)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(Color.chinInkSoft)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .chinCardSurface(padding: ChinSpacing.lg)
    }
}

/// 顶部进度条 + 计数（刷题会话、学习路径进度共用）。
struct ChinProgressHeader: View {
    let current: Int
    let total: Int
    var token: ChinColorToken = .cinnabar
    var caption: String? = nil

    var body: some View {
        VStack(spacing: ChinSpacing.sm) {
            HStack {
                if let caption {
                    Text(caption)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.chinInkSoft)
                }
                Spacer(minLength: 0)
                Text("第 \(current) / \(total) 题")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(token.color)
            }
            ProgressView(value: Double(current), total: Double(max(total, 1)))
                .tint(token.color)
        }
        .padding(.horizontal, ChinSpacing.xl)
        .padding(.vertical, ChinSpacing.md)
    }
}
