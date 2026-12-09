import StoreKit
import SwiftUI

/// Settings → Forge Pro: the current plan, and every lever Apple provides over it.
///
/// Manage, cancel, refund and offer codes all open Apple's own sheets; Forge never handles payment
/// details. The screen also says plainly that restoring a purchase and restoring training data are
/// different things, because "I reinstalled and my workouts are gone" is the question it prevents.
struct SubscriptionSettingsView: View {
    @Environment(SubscriptionStore.self) private var store
    @Environment(AppRouter.self) private var router

    @State private var isManaging = false
    @State private var isRedeeming = false
    @State private var refundTransactionID: UInt64?
    @State private var isRequestingRefund = false
    @State private var isRestoring = false
    @State private var restoreMessage: String?

    var body: some View {
        SettingsList {
            Section {
                statusRow
                if store.isInBillingRetry {
                    Label(L("store.status.billingRetry"), systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.appWarning)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } footer: {
                if !store.isPro {
                    Text(L("store.freeFooter"))
                        .foregroundStyle(Color.appTextSecondary)
                }
            }
            .listRowBackground(Color.appSurface)

            Section {
                if store.isPro {
                    Button(L("store.manage")) { isManaging = true }
                    if refundTransactionID != nil {
                        Button(L("store.refund")) { isRequestingRefund = true }
                    }
                } else {
                    Button(L("store.seePlans")) { router.presentPaywall(.settings) }
                        .accessibilityIdentifier("settings.subscription.seePlans")
                }
                Button(L("store.restore")) { Task { await restore() } }
                    .disabled(isRestoring)
                Button(L("store.redeemCode")) { isRedeeming = true }
            } footer: {
                Text(L("store.restoreVsBackup"))
                    .foregroundStyle(Color.appTextSecondary)
            }
            .listRowBackground(Color.appSurface)

            Section {
                Link(L("store.subscriptionInfo"), destination: AppConfig.subscriptionsURL)
                Link(L("legal.terms"), destination: AppConfig.termsURL)
                Link(L("legal.privacyPolicy"), destination: AppConfig.privacyURL)
            }
            .listRowBackground(Color.appSurface)
        }
        .tint(Color.appAccentText)
        .navigationTitle(L("store.title"))
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $isManaging)
        .offerCodeRedemption(isPresented: $isRedeeming) { _ in
            Task { await store.refreshEntitlement() }
        }
        .refundRequestSheet(for: refundTransactionID ?? 0, isPresented: $isRequestingRefund) { _ in
            Task { await store.refreshEntitlement() }
        }
        .alert(
            L("store.restore"),
            isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })
        ) {
            Button(L("common.ok"), role: .cancel) {}
        } message: {
            Text(restoreMessage ?? "")
        }
        .task(id: store.entitlement) {
            refundTransactionID = await latestTransactionID()
        }
        .onChange(of: isManaging) { _, open in
            if !open { Task { await store.refreshEntitlement() } }
        }
    }

    private var statusRow: some View {
        VStack(alignment: .leading, spacing: Metrics.spacing4) {
            HStack(spacing: Metrics.spacing8) {
                Image(systemName: store.isPro ? "checkmark.seal.fill" : "seal")
                    .foregroundStyle(store.isPro ? Color.appSuccess : Color.appTextTertiary)
                    .accessibilityHidden(true)
                Text(store.isPro ? L("store.status.pro") : L("store.status.free"))
                    .font(.headline)
            }
            if let detail = statusDetail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, Metrics.spacing4)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("settings.subscription.status")
    }

    private var statusDetail: String? {
        guard let entitlement = store.entitlement else { return nil }
        let plan =
            entitlement.productID == AppConfig.Pro.yearly ? L("store.plan.yearly") : L("store.plan.monthly")
        guard let date = entitlement.expirationDate?.formatted(date: .long, time: .omitted) else { return plan }
        if entitlement.isInGracePeriod { return L("store.status.grace", plan, date) }
        if entitlement.isIntroOffer { return L("store.status.trial", plan, date) }
        return entitlement.willAutoRenew ? L("store.status.renews", plan, date) : L("store.status.ends", plan, date)
    }

    private func latestTransactionID() async -> UInt64? {
        guard let productID = store.entitlement?.productID,
            case .verified(let transaction)? = await Transaction.latest(for: productID)
        else { return nil }
        return transaction.id
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        Analytics.track(.restoreStarted)
        do {
            try await store.restore()
            Analytics.track(.restoreCompleted(isPro: store.isPro))
            restoreMessage = store.isPro ? L("store.restore.success") : L("store.restore.none.message")
        } catch {
            Analytics.track(.restoreFailed)
            restoreMessage = L("store.restore.failed")
        }
    }
}
