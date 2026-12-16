import Foundation
import Observation
import StoreKit

/// Forge Pro access, from StoreKit 2 and nothing else.
///
/// There is no account and no server: the App Store's signed transactions are the source of truth.
/// `Transaction.currentEntitlements` already answers "is this Apple ID subscribed right now" —
/// including in a billing grace period, on a fresh install and on another device with the same
/// Apple ID — and it works offline from the device's cached, signed transactions. This type turns
/// that into one `entitlement` value the interface can read, and keeps it current by listening to
/// `Transaction.updates` (renewals, refunds, revocations, Ask to Buy approvals, purchases made on
/// another device).
///
/// The last verified answer is cached only so the first frame after launch does not flash locks
/// at a subscriber; it is honoured until the entitlement's own expiry date and never longer, and
/// it is replaced by StoreKit's answer a moment later.
@MainActor
@Observable
final class SubscriptionStore {

    /// What the user is entitled to right now.
    struct Entitlement: Codable, Equatable, Sendable {
        var productID: String
        var expirationDate: Date?
        /// In a free trial or another introductory offer.
        var isIntroOffer: Bool
        /// `false` once the user has turned auto-renew off: access continues until `expirationDate`.
        var willAutoRenew: Bool
        /// Payment failed and Apple is retrying while access continues (billing grace period).
        var isInGracePeriod: Bool
    }

    /// Outcome of a purchase attempt, for the interface and analytics.
    enum PurchaseOutcome: Equatable {
        case purchased
        case pending
        case cancelled
    }

    enum LoadState: Equatable {
        case idle, loading, loaded, failed
    }

    private(set) var entitlement: Entitlement?
    /// Subscription products in paywall order. Empty until loaded, or when the store is unreachable.
    private(set) var products: [Product] = []
    private(set) var productsState: LoadState = .idle
    /// True when a renewal failed and access has lapsed while Apple retries the payment.
    private(set) var isInBillingRetry = false
    /// Products for which this Apple ID can still take the introductory offer (usually a trial).
    private(set) var introOfferEligibleProductIDs: Set<String> = []

    var isPro: Bool { entitlement != nil }

    let productIDs: [String]
    private let defaults: UserDefaults
    private let now: () -> Date
    private var updatesTask: Task<Void, Never>?
    /// Debug builds only: UI tests run as a subscriber without a StoreKit purchase.
    private var isFixed = false

    private static let cacheKey = "store.lastVerifiedEntitlement"

    init(
        productIDs: [String] = AppConfig.Pro.productIDs,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = Date.init
    ) {
        self.productIDs = productIDs
        self.defaults = defaults
        self.now = now
        entitlement = Self.cachedEntitlement(in: defaults, now: now())
    }

    #if DEBUG
        /// A store that reports Pro and never asks StoreKit. Used by UI tests (`-uiTestPro`).
        static func fixedPro() -> SubscriptionStore {
            let store = SubscriptionStore(defaults: UserDefaults(suiteName: "forge.uitest.store")!)
            store.entitlement = Entitlement(
                productID: AppConfig.Pro.monthly, expirationDate: nil, isIntroOffer: false,
                willAutoRenew: true, isInGracePeriod: false)
            store.isFixed = true
            return store
        }
    #endif

    /// Starts listening for transactions and loads the current state. Safe to call more than once.
    func start() {
        guard updatesTask == nil, !isFixed else { return }
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
                    await transaction.finish()
                }
                await self?.refreshEntitlement()
            }
        }
        Task {
            await refreshEntitlement()
            await loadProducts()
        }
    }

    // MARK: - Products

    func loadProducts() async {
        guard productsState != .loading else { return }
        productsState = .loading
        do {
            let loaded = try await Product.products(for: productIDs)
            products = loaded.sorted { lhs, rhs in
                (productIDs.firstIndex(of: lhs.id) ?? .max) < (productIDs.firstIndex(of: rhs.id) ?? .max)
            }
            var eligible: Set<String> = []
            for product in products where product.subscription?.introductoryOffer != nil {
                if await product.subscription?.isEligibleForIntroOffer == true { eligible.insert(product.id) }
            }
            introOfferEligibleProductIDs = eligible
            productsState = products.isEmpty ? .failed : .loaded
        } catch {
            AppLog.store.error("Loading products failed: \(String(describing: error), privacy: .public)")
            productsState = .failed
        }
        await refreshRenewalState()
    }

    // MARK: - Entitlement

    /// Re-reads the entitlement from StoreKit's signed transactions. Works offline.
    func refreshEntitlement() async {
        guard !isFixed else { return }
        var best: Entitlement?
        for await result in Transaction.currentEntitlements {
            // An unverified transaction is never trusted: it did not come signed from the App Store.
            guard case .verified(let transaction) = result,
                productIDs.contains(transaction.productID),
                transaction.revocationDate == nil,
                !transaction.isUpgraded
            else { continue }
            let candidate = Entitlement(
                productID: transaction.productID,
                expirationDate: transaction.expirationDate,
                isIntroOffer: transaction.offer?.type == .introductory,
                willAutoRenew: true,
                isInGracePeriod: false
            )
            // With two entitlements (an upgrade in flight), keep the one that lasts longer.
            if best == nil || (candidate.expirationDate ?? .distantFuture) > (best?.expirationDate ?? .distantPast) {
                best = candidate
            }
        }
        apply(best)
        await refreshRenewalState()
    }

    /// Adds what only the subscription status knows: auto-renew, grace period and billing retry.
    /// Needs the products (for the group id), so it is a no-op until they have loaded.
    private func refreshRenewalState() async {
        guard let subscription = products.first?.subscription,
            let statuses = try? await subscription.status
        else { return }
        var retry = false
        for status in statuses {
            guard case .verified(let renewal) = status.renewalInfo,
                case .verified(let transaction) = status.transaction,
                productIDs.contains(transaction.productID)
            else { continue }
            switch status.state {
            case .inBillingRetryPeriod:
                retry = true
            case .inGracePeriod, .subscribed:
                if var current = entitlement, current.productID == transaction.productID {
                    current.willAutoRenew = renewal.willAutoRenew
                    current.isInGracePeriod = status.state == .inGracePeriod
                    apply(current)
                }
            default:
                break
            }
        }
        isInBillingRetry = retry && entitlement == nil
    }

    private func apply(_ new: Entitlement?) {
        if entitlement != new { entitlement = new }
        if let new, let data = try? JSONEncoder().encode(new) {
            defaults.set(data, forKey: Self.cacheKey)
        } else {
            defaults.removeObject(forKey: Self.cacheKey)
        }
    }

    /// The cached entitlement, if it has not expired. Never grants access past its expiry date.
    static func cachedEntitlement(in defaults: UserDefaults, now: Date) -> Entitlement? {
        guard let data = defaults.data(forKey: cacheKey),
            let cached = try? JSONDecoder().decode(Entitlement.self, from: data)
        else { return nil }
        if let expiry = cached.expirationDate, expiry <= now { return nil }
        return cached
    }

    // MARK: - Purchase and restore

    /// Records the result of a purchase made through SwiftUI's `purchase` action.
    @discardableResult
    func handle(_ result: Product.PurchaseResult) async throws -> PurchaseOutcome {
        switch result {
        case .success(let verification):
            guard case .verified(let transaction) = verification else {
                throw StoreError.unverifiedTransaction
            }
            await transaction.finish()
            await refreshEntitlement()
            return .purchased
        case .pending:
            // Ask to Buy or Strong Customer Authentication: the transaction arrives later through
            // `Transaction.updates`, which unlocks Pro without the paywall needing to stay open.
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            return .cancelled
        }
    }

    /// Asks the App Store for this Apple ID's purchases. May show Apple's own sign-in sheet; that is
    /// the App Store authenticating the purchase account, not an account in Forge.
    func restore() async throws {
        try await AppStore.sync()
        await refreshEntitlement()
    }

    enum StoreError: LocalizedError {
        case unverifiedTransaction

        var errorDescription: String? {
            switch self {
            case .unverifiedTransaction: "The App Store could not verify this purchase."
            }
        }
    }
}
