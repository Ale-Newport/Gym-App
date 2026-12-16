import Foundation

/// A property value PostHog may receive: a short code, a count or a flag. There is deliberately no
/// case for free text, dates, body measurements or anything the user typed.
enum AnalyticsValue: Equatable, Sendable {
    case code(String)
    case count(Int)
    case flag(Bool)

    var raw: Any {
        switch self {
        case .code(let value): value
        case .count(let value): value
        case .flag(let value): value
        }
    }
}

/// Every product event Forge can send. Documented in docs/ANALYTICS.md; keep the two in step.
///
/// Properties are codes from fixed sets (a screen, a source, a product id), never content: no
/// exercise or food names, no weights, reps, body data, health data or search text.
enum AnalyticsEvent: Equatable, Sendable {
    // Onboarding
    case onboardingStarted
    case onboardingStepCompleted(step: String, number: Int)
    case onboardingCompleted

    // Training
    case programCreated(source: ProgramSource)
    case workoutStarted
    case workoutCompleted(duration: DurationBucket)
    case workoutDiscarded

    // Feature use
    case featureUsed(Feature)
    case searchPerformed(area: SearchArea, hasResults: Bool)
    case filterApplied(area: SearchArea, filter: String)

    // Subscriptions
    case paywallViewed(source: PaywallSource)
    case paywallPlanSelected(productID: String)
    case purchaseStarted(productID: String)
    /// `isTrial`: the purchase started the free trial rather than a paid period.
    case purchaseCompleted(productID: String, isTrial: Bool)
    case purchaseCancelled(productID: String)
    case purchasePending(productID: String)
    case purchaseFailed(productID: String, reason: String)
    case restoreStarted
    case restoreCompleted(isPro: Bool)
    case restoreFailed

    enum ProgramSource: String, Sendable { case generated, regenerated, manual, cloned, template }
    enum SearchArea: String, Sendable { case exercises, foods }

    enum Feature: String, Sendable {
        case exerciseSwapped = "exercise_swapped"
        case exerciseAdded = "exercise_added"
        case barcodeScanned = "barcode_scanned"
        case dataExported = "data_exported"
        case dataImported = "data_imported"
        case healthConnected = "health_connected"
        case exerciseAnimationViewed = "exercise_animation_viewed"
    }

    /// Workout length, bucketed so no exact session time is sent.
    enum DurationBucket: String, Sendable {
        case under30 = "lt_30m", under60 = "30_60m", under90 = "60_90m", over90 = "gt_90m"

        init(seconds: TimeInterval) {
            switch seconds {
            case ..<1800: self = .under30
            case ..<3600: self = .under60
            case ..<5400: self = .under90
            default: self = .over90
            }
        }
    }

    var name: String {
        switch self {
        case .onboardingStarted: "onboarding_started"
        case .onboardingStepCompleted: "onboarding_step_completed"
        case .onboardingCompleted: "onboarding_completed"
        case .programCreated: "program_created"
        case .workoutStarted: "workout_started"
        case .workoutCompleted: "workout_completed"
        case .workoutDiscarded: "workout_discarded"
        case .featureUsed: "feature_used"
        case .searchPerformed: "search_performed"
        case .filterApplied: "filter_applied"
        case .paywallViewed: "paywall_viewed"
        case .paywallPlanSelected: "paywall_plan_selected"
        case .purchaseStarted: "purchase_started"
        case .purchaseCompleted: "purchase_completed"
        case .purchaseCancelled: "purchase_cancelled"
        case .purchasePending: "purchase_pending"
        case .purchaseFailed: "purchase_failed"
        case .restoreStarted: "restore_started"
        case .restoreCompleted: "restore_completed"
        case .restoreFailed: "restore_failed"
        }
    }

    var properties: [String: AnalyticsValue] {
        switch self {
        case .onboardingStepCompleted(let step, let number):
            ["step": .code(step), "step_number": .count(number)]
        case .programCreated(let source):
            ["source": .code(source.rawValue)]
        case .workoutCompleted(let duration):
            ["duration": .code(duration.rawValue)]
        case .featureUsed(let feature):
            ["feature": .code(feature.rawValue)]
        case .searchPerformed(let area, let hasResults):
            ["area": .code(area.rawValue), "has_results": .flag(hasResults)]
        case .filterApplied(let area, let filter):
            ["area": .code(area.rawValue), "filter": .code(filter)]
        case .paywallViewed(let source):
            ["source": .code(source.rawValue)]
        case .paywallPlanSelected(let id), .purchaseStarted(let id), .purchaseCancelled(let id),
            .purchasePending(let id):
            ["product_id": .code(id)]
        case .purchaseCompleted(let id, let isTrial):
            ["product_id": .code(id), "is_trial": .flag(isTrial)]
        case .purchaseFailed(let id, let reason):
            ["product_id": .code(id), "reason": .code(reason)]
        case .restoreCompleted(let isPro):
            ["is_pro": .flag(isPro)]
        case .onboardingStarted, .onboardingCompleted, .workoutStarted, .workoutDiscarded, .restoreStarted,
            .restoreFailed:
            [:]
        }
    }
}
