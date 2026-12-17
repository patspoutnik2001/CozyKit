import SwiftUI
import CozyKit

/// Shop screen: gem balance, a daily reward chest and a list of things to buy.
///
/// The purchase here is a demo (a short loading state, then the gems are deducted).
/// Replace `buy(_:)` with your real purchase call.
public struct CozyShopScreen: View {
    @Environment(\.cozyTheme) private var theme
    @State private var loadingID: String?
    @State private var chestOpen = false
    @State private var showToast = false
    @State private var toastText = ""

    @Binding private var gems: Int

    private let items: [CozyShopItem]
    private let dailyReward: Int
    private let onBack: (() -> Void)?
    private let onBuy: ((CozyShopItem) -> Void)?

    public init(gems: Binding<Int>,
                items: [CozyShopItem] = CozySampleData.shopItems,
                dailyReward: Int = 25,
                onBack: (() -> Void)? = nil,
                onBuy: ((CozyShopItem) -> Void)? = nil) {
        self._gems = gems
        self.items = items
        self.dailyReward = dailyReward
        self.onBack = onBack
        self.onBuy = onBuy
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            CozyNavigationBar("Shop", onBack: onBack) {
                CozyStatPill.gems(gems)
            }

            ScrollView {
                VStack(spacing: 22) {
                    CozyMochiSays("Spend your gems on power-ups!", mood: .cheer, tone: .sunny)

                    CozyCard(tone: .sunny) {
                        HStack(spacing: 8) {
                            CozyRewardChest(isOpen: chestOpen, reward: "+\(dailyReward)", size: 90) {
                                openChest()
                            }
                            .frame(width: 126, height: 135)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Daily chest")
                                    .font(CozyFont.title)
                                    .foregroundColor(p.textPrimary)
                                Text(chestOpen ? "Come back tomorrow for more!" : "Tap the chest to claim gems.")
                                    .font(CozyFont.body)
                                    .foregroundColor(p.textSecondary)
                            }
                            Spacer(minLength: 0)
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Power-ups")
                            .font(CozyFont.title)
                            .foregroundColor(p.textPrimary)
                        ForEach(items) { item in
                            itemRow(item)
                        }
                    }
                }
                .padding(20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cozyScreenBackground()
        .cozyToast(isPresented: $showToast, message: toastText)
    }

    private func itemRow(_ item: CozyShopItem) -> some View {
        let p = theme.palette
        let colors = p.tone(item.tone)
        let tile = RoundedRectangle(cornerRadius: 16, style: .continuous)

        return CozyCard {
            HStack(spacing: 14) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(colors.onFace)
                    .frame(width: 56, height: 56)
                    .background(tile.fill(colors.face))
                    .background(tile.fill(colors.depth).offset(y: 4))
                    .padding(.bottom, 4)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(CozyFont.headline)
                        .foregroundColor(p.textPrimary)
                    Text(item.subtitle)
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                }
                Spacer(minLength: 6)
                CozyButton("\(item.price)", systemImage: "diamond.fill", tone: .blueberry, size: .small,
                           fullWidth: false, isLoading: loadingID == item.id) {
                    buy(item)
                }
                .disabled(gems < item.price)
            }
        }
    }

    private func buy(_ item: CozyShopItem) {
        guard loadingID == nil, gems >= item.price else { return }
        loadingID = item.id
        // Demo only: pretend to talk to a server for a moment.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            loadingID = nil
            gems -= item.price
            toastText = "\(item.title) purchased!"
            showToast = true
            CozyHaptics.success()
            onBuy?(item)
        }
    }

    private func openChest() {
        guard !chestOpen else { return }
        chestOpen = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            gems += dailyReward
            toastText = "+\(dailyReward) gems"
            showToast = true
        }
    }
}
