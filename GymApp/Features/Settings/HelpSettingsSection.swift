import SwiftUI

/// Settings → Help: support, questions, rating and sharing.
///
/// Every row goes somewhere real. "Rate Forge" needs the App Store listing, so it only appears once
/// `AppConfig.appStoreID` is set; "Contact support" uses email when a support address is configured
/// and the support page otherwise.
struct HelpSettingsSection: View {
    var body: some View {
        Section(L("help.section")) {
            Link(destination: AppConfig.faqURL) {
                SettingsNavigationRow(
                    systemImage: "questionmark.circle", title: L("help.faq"), tint: .appRecovery)
            }
            Link(destination: contactURL) {
                SettingsNavigationRow(systemImage: "envelope", title: L("help.contact"), tint: .appRecovery)
            }
            .accessibilityIdentifier("settings.help.contact")
            if let review = AppConfig.writeReviewURL {
                Link(destination: review) {
                    SettingsNavigationRow(systemImage: "star", title: L("help.rate"), tint: .appRecovery)
                }
            }
            ShareLink(item: AppConfig.shareURL, message: Text(L("help.share.message"))) {
                SettingsNavigationRow(
                    systemImage: "square.and.arrow.up", title: L("help.share"), tint: .appRecovery)
            }
        }
    }

    private var contactURL: URL {
        if let email = AppConfig.supportEmail,
            let url = URL(string: "mailto:\(email)?subject=Forge%20\(AppInfo.shortVersion)%20(\(AppInfo.build))")
        {
            return url
        }
        return AppConfig.supportURL
    }
}
