import SwiftUI
import HorseKit

extension View {
    /// Presents the paywall for `placement` (the current offering's without one) while
    /// `isPresented` is true: full screen on iPhone and iPad, a sheet elsewhere.
    public func presentPaywall(isPresented: Binding<Bool>, placement: String? = nil) -> some View {
        modifier(PaywallPresenter(isPresented: isPresented, placement: placement))
    }

    /// Presents the paywall whenever the user lacks `requiredEntitlement`, and takes it away once
    /// they have it (a purchase, a restore, a code). Waits for Horse to know who the user is, so a
    /// subscriber never sees it flash past at launch.
    public func presentPaywallIfNeeded(requiredEntitlement: String, placement: String? = nil) -> some View {
        modifier(EntitlementGate(entitlement: requiredEntitlement, placement: placement))
    }

    /// Opens the `launch_paywall` page (`Horse.launchPaywallKey`) once, for a new install without
    /// `requiredEntitlement`: e.g. a creator's link that switches onboarding off and sends its
    /// people straight to the creator's offer. Put it on the app's main screen (after onboarding),
    /// not on the onboarding. Does nothing while the remote config doesn't set it.
    public func presentLaunchPaywall(requiredEntitlement: String) -> some View {
        modifier(LaunchPaywall(entitlement: requiredEntitlement))
    }
}

private struct LaunchPaywall: ViewModifier {
    let entitlement: String
    @State private var page: String?

    func body(content: Content) -> some View {
        content
            .presentPaywall(isPresented: Binding(get: { page != nil }, set: { if !$0 { page = nil } }), placement: page)
            .task {
                guard Horse.isConfigured else { return }
                if Horse.shared.customerInfo == nil { _ = try? await Horse.shared.customerInfo() }
                _ = await Horse.shared.fetchRemoteConfig()
                check()
                // A link applied later in this first day (it opened the app) can still set one.
                for await _ in NotificationCenter.default.notifications(named: Horse.remoteConfigDidChangeNotification) {
                    check()
                }
            }
    }

    @MainActor private func check() {
        guard page == nil, !Horse.shared.isEntitled(entitlement) else { return }
        page = Horse.shared.takeLaunchPaywall()
    }
}

private struct PaywallPresenter: ViewModifier {
    @Binding var isPresented: Bool
    let placement: String?

    func body(content: Content) -> some View {
        #if os(iOS)
        content.fullScreenCover(isPresented: $isPresented) { paywall }
        #else
        content.sheet(isPresented: $isPresented) { paywall }
        #endif
    }

    @ViewBuilder private var paywall: some View {
        if let placement { PaywallView(placement: placement) } else { PaywallView() }
    }
}

private struct EntitlementGate: ViewModifier {
    let entitlement: String
    let placement: String?
    @State private var show = false

    func body(content: Content) -> some View {
        content
            .presentPaywall(isPresented: $show, placement: placement)
            .task {
                guard Horse.isConfigured else { return }
                if Horse.shared.customerInfo == nil { _ = try? await Horse.shared.customerInfo() }
                show = !Horse.shared.isEntitled(entitlement)
                for await info in Horse.shared.customerInfoStream {
                    show = !info.isEntitled(entitlement)
                }
            }
    }
}
