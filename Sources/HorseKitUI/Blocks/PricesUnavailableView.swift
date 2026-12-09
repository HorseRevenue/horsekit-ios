import SwiftUI
import HorseKit

/// In place of the plans when StoreKit returned none of the offering's products: says so in the
/// paywall's language, with a Try again button. The paywall keeps asking on its own meanwhile
/// (`PaywallModel.keepRetryingPrices`), and the plans take this place as soon as they arrive.
struct PricesUnavailableView: View {
    @ObservedObject var model: PaywallModel
    /// False above a purchase button, which asks again itself.
    var showsButton = true

    var body: some View {
        let t = model.theme
        VStack(spacing: 12) {
            Text(model.messages.pricesUnavailable)
                .font(t.font(.subheadline))
                .foregroundColor(t.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if showsButton {
                Button { Task { await model.retryPrices() } } label: {
                    ZStack {
                        Text(model.messages.retry).opacity(model.loadingPrices ? 0 : 1)
                        if model.loadingPrices { ProgressView().progressViewStyle(.circular).tint(t.accent) }
                    }
                    .font(t.font(.subheadline, weight: .semibold))
                    .foregroundColor(t.accent)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 40)
                    .background(Capsule().strokeBorder(t.accent, lineWidth: 1.5))
                    .contentShape(Capsule())
                }
                .buttonStyle(PressStyle())
                .disabled(model.loadingPrices)
            }
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: t.cornerRadius, style: .continuous).fill(t.color("surface", "#F2F2F7")))
        .accessibilityElement(children: .contain)
    }
}
