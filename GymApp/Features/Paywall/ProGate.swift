import SwiftUI

/// Shows `content` to Forge Pro subscribers and an explanation with a way in to everyone else.
///
/// Gating the destination rather than every link into it means a deep link, a back-swipe or a
/// subscription that lapses mid-session all land somewhere sensible. Nothing the user recorded is
/// hidden by it: history, records, body weight and exports stay free, and a lapsed subscriber's
/// programs, templates and logs are all still there when they come back.
struct ProGate<Content: View>: View {
    let source: PaywallSource
    @ViewBuilder var content: Content

    @Environment(SubscriptionStore.self) private var store

    var body: some View {
        if store.isPro {
            content
        } else {
            ProLockedView(source: source)
        }
    }
}

/// The full-screen "this is part of Pro" state.
struct ProLockedView: View {
    let source: PaywallSource

    @Environment(AppRouter.self) private var router

    var body: some View {
        ContentUnavailableView {
            Label(L("pro.locked.title"), systemImage: "lock.fill")
        } description: {
            Text(L(ProLockedView.messageKey(for: source)))
        } actions: {
            Button(L("pro.locked.action")) { router.presentPaywall(source) }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("pro.locked.seePlans")
        }
        .background(Color.appBackground)
    }

    static func messageKey(for source: PaywallSource) -> String {
        switch source {
        case .progress, .settings: "pro.locked.insights"
        case .programLibrary: "pro.locked.programs"
        case .nutritionCoach: "pro.locked.nutrition"
        }
    }
}

/// A small "PRO" tag for rows that lead to a Pro feature. Hidden from subscribers.
struct ProBadge: View {
    @Environment(SubscriptionStore.self) private var store

    var body: some View {
        if !store.isPro {
            Text(L("pro.badge"))
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.appAccent)
                .padding(.horizontal, Metrics.spacing6)
                .padding(.vertical, Metrics.spacing2)
                .background(Color.appAccentMuted, in: Capsule())
                .accessibilityLabel(Text(L("pro.badge.accessibility")))
        }
    }
}
