import SwiftUI

/// 完整版付费墙（一次买断）。
/// 文案口径与《06_内购配置_IAP》一致：付费只解锁「完整题库」，
/// 每日能力任务、作品库、错题复盘、成长报告这些本来就要一直免费。
struct ChinPaywallView: View {
    @EnvironmentObject private var purchase: ChinPurchaseManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChinSpacing.lg) {
                    hero
                    benefitsCard
                    freeTierCard
                    ChinMilkTeaPitchCard()

                    Button { Task { await purchase.purchase() } } label: {
                        Label(purchase.isPurchasing ? "处理中…" : "立即解锁  \(purchase.product?.displayPrice ?? "—")",
                              systemImage: "lock.open.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.chinCinnabar)
                    .disabled(purchase.isPurchasing)

                    if purchase.productLoadFailed {
                        HStack(spacing: ChinSpacing.sm) {
                            Text("价格暂时无法加载，请检查网络")
                                .font(ChinFont.caption)
                                .foregroundStyle(Color.chinOchre)
                            Button("重试") { Task { await purchase.retryLoadProduct() } }
                                .font(ChinFont.caption)
                        }
                    }

                    Button("恢复购买") { Task { await purchase.restore() } }
                        .frame(maxWidth: .infinity)

                    if let error = purchase.errorMessage {
                        Text(error)
                            .font(ChinFont.caption)
                            .foregroundStyle(Color.chinCinnabar)
                    }

                    VStack(alignment: .leading, spacing: ChinSpacing.sm) {
                        Text("购买即视为同意《用户协议》与《隐私政策》。付款通过 Apple 账户完成，换机后可用「恢复购买」找回。")
                            .font(.caption2)
                            .foregroundStyle(Color.chinInkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                        ChinFamilyAdSection(current: .chin)
                        ChinLegalLinksView()
                    }
                }
                .padding(ChinSpacing.xl)
                .chinReadableWidth(560)
            }
            .background(Color.chinPaper.ignoresSafeArea())
            .navigationTitle("完整解锁")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .onChange(of: purchase.isUnlocked) { if $0 { dismiss() } }
        }
    }

    private var hero: some View {
        VStack(spacing: ChinSpacing.sm) {
            Image(systemName: "book.closed.fill")
                .font(ChinFont.promoLogo)
                .foregroundStyle(.white)
            Text("解锁完整版")
                .font(ChinFont.promoQuote)
                .foregroundStyle(.white)
            Text("五大专题、完整练习与逐题解析一次全开")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, ChinSpacing.xxl)
        .background(
            LinearGradient(colors: [Color.chinOchre, Color.chinCinnabar], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: ChinRadius.card)
        )
    }

    private var benefitsCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.md) {
            ChinSectionHeader(title: "解锁后有什么", systemImage: "crown.fill", token: .ochre)
            benefit("book.pages", .daiQing, "五大专题完整题库", "\(ChinQuestionBank.all.count) 道题，覆盖小学高年级与初中两个学段")
            benefit("checkmark.seal.fill", .celadon, "逐题解析与错题复盘", "每道题都写明依据，答错自动进复盘本")
            benefit("list.number", .violet, "\(ChinQuestionBank.knowledgePointCatalog.count) 个知识点的完整练习", "不限于前 \(ChinQuestionBank.freeQuestionCount) 题，一路练到进阶")
            benefit("infinity", .cinnabar, "一次买断，永久使用", "无订阅、无续费")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    /// 免费范围写清楚，避免用户误以为不付费就用不了：这也是审核备注里承诺的口径。
    private var freeTierCard: some View {
        VStack(alignment: .leading, spacing: ChinSpacing.sm) {
            ChinSectionHeader(title: "一直免费的部分", systemImage: "hand.raised", token: .celadon)
            Text("每日能力任务、作品库、方法工具箱、能力地图、错题复盘与成长报告永久免费；每个知识点仍可免费试练前 \(ChinQuestionBank.freeQuestionCount) 题。")
                .font(ChinFont.caption)
                .foregroundStyle(Color.chinInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .chinCardSurface()
    }

    private func benefit(_ icon: String, _ token: ChinColorToken, _ title: String, _ desc: String) -> some View {
        HStack(alignment: .top, spacing: ChinSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(token.color)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(ChinFont.cardTitle).foregroundStyle(Color.chinInk)
                Text(desc)
                    .font(ChinFont.caption)
                    .foregroundStyle(Color.chinInkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }
}
