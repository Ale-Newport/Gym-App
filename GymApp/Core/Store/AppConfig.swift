import Foundation

/// Every value that has to be confirmed or changed before launch, in one place.
///
/// The website, the App Store listing and the subscription products are referenced from many
/// screens; keeping them here means "the app is live" or "support has an email now" is a one-line
/// change. Service keys are not here: they come from `Config/Secrets.xcconfig` through Info.plist
/// (see `TelemetryKeys`), so nothing secret is ever committed. See docs/LAUNCH.md.
enum AppConfig {
    /// The public website (GitHub Pages). Legal and support pages live under it.
    static let websiteURL = URL(string: "https://ale-newport.github.io/Gym-App/")!
    static let privacyURL = websiteURL.appending(path: "privacy/")
    static let termsURL = websiteURL.appending(path: "terms/")
    static let supportURL = websiteURL.appending(path: "support/")
    static let faqURL = websiteURL.appending(path: "faq/")
    static let subscriptionsURL = websiteURL.appending(path: "subscriptions/")
    static let licensesURL = websiteURL.appending(path: "licenses/")

    /// The numeric App Store id (the digits in apps.apple.com/app/id…). `nil` until the listing is
    /// public: "Rate Forge" and the App Store link stay hidden instead of pointing nowhere.
    static let appStoreID: String? = nil

    /// A support mailbox, once one exists. Until then the support page is the contact route.
    static let supportEmail: String? = nil

    static var appStoreURL: URL? {
        appStoreID.flatMap { URL(string: "https://apps.apple.com/app/id\($0)") }
    }

    static var writeReviewURL: URL? {
        appStoreID.flatMap { URL(string: "https://apps.apple.com/app/id\($0)?action=write-review") }
    }

    /// What "Share Forge" shares: the listing once it exists, the website before that.
    static var shareURL: URL { appStoreURL ?? websiteURL }

    /// Auto-renewable subscriptions in the "Forge Pro" group. Prices, trials and introductory
    /// offers are set in App Store Connect (and mirrored in `StoreKit/Forge.storekit` for local
    /// testing); the app only ever shows what StoreKit returns.
    enum Pro {
        static let monthly = "com.alejandronewport.forge.pro.monthly"
        static let weekly = "com.alejandronewport.forge.pro.weekly"
        /// Display order on the paywall: the plan most people pick first. Both plans start with a
        /// one-week free trial (an introductory offer set in App Store Connect); Apple grants one
        /// introductory offer per subscription group, so a user gets the trial once, not per plan.
        static let productIDs = [monthly, weekly]
    }
}
