import StoreKit
import SwiftUI

/// Where the paywall was opened from. Sent with analytics events, nothing else.
enum PaywallSource: String, Identifiable, Sendable {
    case settings
    case progress
    case programLibrary
    case nutritionCoach

    var id: String { rawValue }
}

/// Forge Pro: what it adds, what it costs, and how to leave.
///
/// Built on StoreKit's own products and SwiftUI's `purchase` action rather than
/// `SubscriptionStoreView`, so every word follows the in-app language setting like the rest of the
/// app. Every price, period and trial on screen comes from StoreKit for the user's storefront;
/// nothing is typed in. The close button is always there, rejecting is as easy as accepting, and
/// there is no countdown or invented discount.
struct PaywallView: View {
    let source: PaywallSource

    @Environment(SubscriptionStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.purchase) private var purchase
    @Environment(\.openURL) private var openURL

    @State private var selectedID: String?
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var message: PaywallMessage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.spacing24) {
                    header
                    benefits
                    if store.isPro {
                        alreadyPro
                    } else {
                        plans
                    }
                    footerLinks
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.spacing24)
                .readableWidth()
            }
            .background(Color.appBackground)
            .safeAreaInset(edge: .bottom) {
                if !store.isPro, store.productsState == .loaded { purchaseBar }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("common.close"), systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .accessibilityIdentifier("paywall.close")
                }
            }
            .alert(item: $message) { message in
                Alert(title: Text(message.title), message: Text(message.body))
            }
        }
        .task {
            Analytics.track(.paywallViewed(source: source))
            if store.productsState != .loaded { await store.loadProducts() }
            if selectedID == nil { selectedID = store.products.first?.id }
        }
        .onChange(of: store.isPro) { _, isPro in
            // An Ask to Buy approval or a purchase on another device can land while this is open.
            if isPro { Haptics.success() }
        }
    }

    // MARK: - Header and benefits

    private var header: some View {
        VStack(alignment: .leading, spacing: Metrics.spacing8) {
            Image(systemName: "flame.fill")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Color.appAccent)
                .accessibilityHidden(true)
            Text(L("paywall.title"))
                .font(.appTitle)
                .foregroundStyle(Color.appTextPrimary)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Text(L("paywall.subtitle"))
                .font(.body)
                .foregroundStyle(Color.appTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, Metrics.spacing8)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Metrics.spacing16) {
            ForEach(ProBenefit.allCases) { benefit in
                HStack(alignment: .firstTextBaseline, spacing: Metrics.spacing12) {
                    Image(systemName: benefit.symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.appAccent)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Metrics.spacing2) {
                        Text(L(benefit.titleKey))
                            .font(.headline)
                            .foregroundStyle(Color.appTextPrimary)
                        Text(L(benefit.detailKey))
                            .font(.subheadline)
                            .foregroundStyle(Color.appTextSecondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            Label(L("paywall.freeForever"), systemImage: "checkmark.circle")
                .font(.footnote)
                .foregroundStyle(Color.appTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Plans

    @ViewBuilder
    private var plans: some View {
        switch store.productsState {
        case .idle, .loading:
            ProgressView(L("paywall.loading"))
                .frame(maxWidth: .infinity, minHeight: 120)
        case .failed:
            ContentUnavailableView {
                Label(L("paywall.unavailable.title"), systemImage: "wifi.exclamationmark")
            } description: {
                Text(L("paywall.unavailable.message"))
            } actions: {
                Button(L("common.retry")) { Task { await store.loadProducts() } }
                    .buttonStyle(.bordered)
            }
        case .loaded:
            VStack(spacing: Metrics.spacing12) {
                ForEach(store.products) { product in
                    PlanRow(
                        product: product,
                        isSelected: product.id == selectedID,
                        hasTrial: store.introOfferEligibleProductIDs.contains(product.id)
                    ) {
                        selectedID = product.id
                        Haptics.selectionChanged()
                        Analytics.track(.paywallPlanSelected(productID: product.id))
                    }
                }
            }
            .accessibilityElement(children: .contain)
        }
    }

    private var selectedProduct: Product? {
        store.products.first { $0.id == selectedID } ?? store.products.first
    }

    private var purchaseBar: some View {
        VStack(spacing: Metrics.spacing8) {
            Button {
                Task { await buy() }
            } label: {
                if isPurchasing {
                    ProgressView().tint(Color.appOnAccent)
                } else {
                    Text(callToAction)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(isPurchasing || selectedProduct == nil)
            .accessibilityIdentifier("paywall.subscribe")

            if let product = selectedProduct {
                Text(renewalTerms(for: product))
                    .font(.caption)
                    .foregroundStyle(Color.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .padding(.vertical, Metrics.spacing12)
        .readableWidth()
        .background(.bar)
    }

    private var callToAction: String {
        guard let product = selectedProduct else { return L("paywall.subscribe") }
        if let trial = freeTrial(for: product) {
            return L("paywall.startTrial", StoreFormat.duration(trial.period, count: trial.periodCount))
        }
        return L("paywall.subscribe")
    }

    private func freeTrial(for product: Product) -> Product.SubscriptionOffer? {
        guard store.introOfferEligibleProductIDs.contains(product.id),
            let offer = product.subscription?.introductoryOffer,
            offer.paymentMode == .freeTrial
        else { return nil }
        return offer
    }

    /// The auto-renewal disclosure App Review asks for, built from the product itself.
    private func renewalTerms(for product: Product) -> String {
        let recurring = StoreFormat.recurringPrice(product)
        if let trial = freeTrial(for: product) {
            return L("paywall.terms.trial", StoreFormat.duration(trial.period, count: trial.periodCount), recurring)
        }
        return L("paywall.terms.standard", recurring)
    }

    private var alreadyPro: some View {
        Label(L("paywall.alreadyPro"), systemImage: "checkmark.seal.fill")
            .font(.headline)
            .foregroundStyle(Color.appSuccess)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Metrics.cardPadding)
            .background(Color.appSurface, in: RoundedRectangle(cornerRadius: Metrics.cornerLarge, style: .continuous))
    }

    // MARK: - Footer

    private var footerLinks: some View {
        VStack(spacing: Metrics.spacing12) {
            Button(L("store.restore")) { Task { await restore() } }
                .disabled(isRestoring)
                .accessibilityIdentifier("paywall.restore")
            HStack(spacing: Metrics.spacing16) {
                Link(L("legal.terms"), destination: AppConfig.termsURL)
                Link(L("legal.privacyPolicy"), destination: AppConfig.privacyURL)
            }
            Text(L("paywall.restoreExplainer"))
                .font(.caption)
                .foregroundStyle(Color.appTextTertiary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.footnote.weight(.medium))
        .tint(Color.appAccentText)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Actions

    private func buy() async {
        guard let product = selectedProduct else { return }
        isPurchasing = true
        defer { isPurchasing = false }
        Analytics.track(.purchaseStarted(productID: product.id))
        do {
            let outcome = try await store.handle(try await purchase(product))
            switch outcome {
            case .purchased:
                Analytics.track(
                    .purchaseCompleted(productID: product.id, isTrial: store.entitlement?.isIntroOffer == true))
                Haptics.success()
                dismiss()
            case .pending:
                Analytics.track(.purchasePending(productID: product.id))
                message = PaywallMessage(title: L("paywall.pending.title"), body: L("paywall.pending.message"))
            case .cancelled:
                Analytics.track(.purchaseCancelled(productID: product.id))
            }
        } catch {
            Analytics.track(.purchaseFailed(productID: product.id, reason: StoreFormat.errorCode(error)))
            Diagnostics.capture(error, area: .store)
            message = PaywallMessage(title: L("paywall.error.title"), body: L("paywall.error.message"))
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        Analytics.track(.restoreStarted)
        do {
            try await store.restore()
            Analytics.track(.restoreCompleted(isPro: store.isPro))
            if store.isPro {
                Haptics.success()
                dismiss()
            } else {
                message = PaywallMessage(title: L("store.restore.none.title"), body: L("store.restore.none.message"))
            }
        } catch {
            Analytics.track(.restoreFailed)
            message = PaywallMessage(title: L("paywall.error.title"), body: L("store.restore.failed"))
        }
    }
}

// MARK: - Pieces

/// The three things Pro adds, in the order people ask about them.
enum ProBenefit: String, CaseIterable, Identifiable {
    case insights
    case programs
    case nutritionCoach

    var id: String { rawValue }
    var titleKey: String { "paywall.benefit.\(rawValue).title" }
    var detailKey: String { "paywall.benefit.\(rawValue).detail" }

    var symbol: String {
        switch self {
        case .insights: "chart.line.uptrend.xyaxis"
        case .programs: "square.stack.3d.up"
        case .nutritionCoach: "fork.knife.circle"
        }
    }
}

private struct PaywallMessage: Identifiable {
    let id = UUID()
    let title: String
    let body: String
}

/// One selectable plan: name, price per period and, for longer plans, the monthly equivalent.
private struct PlanRow: View {
    let product: Product
    let isSelected: Bool
    let hasTrial: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: Metrics.spacing12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.appAccent : Color.appTextTertiary)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Metrics.spacing2) {
                    Text(StoreFormat.planName(product))
                        .font(.headline)
                        .foregroundStyle(Color.appTextPrimary)
                    if let monthly = StoreFormat.monthlyEquivalent(product) {
                        Text(L("paywall.perMonthEquivalent", monthly))
                            .font(.footnote)
                            .foregroundStyle(Color.appTextSecondary)
                    }
                    if hasTrial, let offer = product.subscription?.introductoryOffer, offer.paymentMode == .freeTrial {
                        Text(L("paywall.trialIncluded", StoreFormat.duration(offer.period, count: offer.periodCount)))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.appSuccess)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Metrics.spacing8)
                Text(StoreFormat.recurringPrice(product))
                    .font(.headline)
                    .foregroundStyle(Color.appTextPrimary)
                    .multilineTextAlignment(.trailing)
            }
            .padding(Metrics.cardPadding)
            .frame(maxWidth: .infinity, minHeight: Metrics.gymTapTarget, alignment: .leading)
            .background(Color.appSurface, in: RoundedRectangle(cornerRadius: Metrics.cornerLarge, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Metrics.cornerLarge, style: .continuous)
                    .strokeBorder(isSelected ? Color.appAccent : Color.appSeparator, lineWidth: isSelected ? 2 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityIdentifier("paywall.plan.\(product.id)")
    }
}

/// Turns StoreKit's periods and prices into text in the app's language.
@MainActor
enum StoreFormat {
    static func planName(_ product: Product) -> String {
        switch product.subscription?.subscriptionPeriod.unit {
        case .year: L("store.plan.yearly")
        case .month: L("store.plan.monthly")
        case .week: L("store.plan.weekly")
        default: product.displayName
        }
    }

    /// "€39.99 / year". The price is StoreKit's, formatted for the storefront's currency.
    static func recurringPrice(_ product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else { return product.displayPrice }
        if period.value == 1 {
            return L("store.pricePer.\(unitKey(period.unit))", product.displayPrice)
        }
        return L("store.priceEvery", product.displayPrice, duration(period, count: 1))
    }

    /// The yearly price divided by twelve, in the same currency. Shown as information, not as a
    /// discount: there is no "save N %" claim to keep honest.
    static func monthlyEquivalent(_ product: Product) -> String? {
        guard let period = product.subscription?.subscriptionPeriod, period.unit == .year, period.value == 1 else {
            return nil
        }
        let monthly = product.price / 12
        return monthly.formatted(product.priceFormatStyle)
    }

    /// "1 week", "3 days", "1 month".
    static func duration(_ period: Product.SubscriptionPeriod, count: Int) -> String {
        LPlural("store.duration.\(unitKey(period.unit))", period.value * max(count, 1))
    }

    private static func unitKey(_ unit: Product.SubscriptionPeriod.Unit) -> String {
        switch unit {
        case .day: "day"
        case .week: "week"
        case .month: "month"
        case .year: "year"
        @unknown default: "month"
        }
    }

    /// A short, non-identifying reason for analytics: the error's type and code, never its message.
    static func errorCode(_ error: Error) -> String {
        let ns = error as NSError
        return "\(ns.domain).\(ns.code)"
    }
}
