import SwiftUI

/// Settings → Privacy: the two optional data flows, each with its own switch.
///
/// Both default to off and are worded so that "no" is as easy as "yes". When this build has no key
/// for a service (a local build without `Config/Secrets.xcconfig`), its switch is shown disabled
/// with a note, rather than pretending to do something.
struct PrivacySettingsView: View {
    @State private var telemetry = Telemetry.shared

    var body: some View {
        SettingsList {
            Section {
                Text(L("privacy.intro"))
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .listRowBackground(Color.appSurface)

            PrivacyConsentToggles(telemetry: telemetry)
                .listRowBackground(Color.appSurface)

            Section {
                Link(L("legal.privacyPolicy"), destination: AppConfig.privacyURL)
                Link(L("privacy.dataPage"), destination: AppConfig.websiteURL.appending(path: "data-privacy/"))
            } footer: {
                Text(L("privacy.footer"))
                    .foregroundStyle(Color.appTextSecondary)
            }
            .listRowBackground(Color.appSurface)
        }
        .tint(Color.appAccentText)
        .navigationTitle(L("privacy.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// The two consent switches. Shared by Settings and the setup step.
struct PrivacyConsentToggles: View {
    let telemetry: Telemetry

    var body: some View {
        Section {
            Toggle(
                isOn: Binding(
                    get: { telemetry.analyticsConsent == .granted },
                    set: { telemetry.setAnalytics($0) }
                )
            ) {
                ToggleLabel(title: L("privacy.analytics.title"), detail: L("privacy.analytics.detail"))
            }
            .disabled(!telemetry.isAnalyticsAvailable)
            .accessibilityIdentifier("privacy.analytics")

            Toggle(
                isOn: Binding(
                    get: { telemetry.diagnosticsConsent == .granted },
                    set: { telemetry.setDiagnostics($0) }
                )
            ) {
                ToggleLabel(title: L("privacy.diagnostics.title"), detail: L("privacy.diagnostics.detail"))
            }
            .disabled(!telemetry.isDiagnosticsAvailable)
            .accessibilityIdentifier("privacy.diagnostics")
        } footer: {
            if !telemetry.isAvailable {
                Text(L("privacy.unavailable"))
                    .foregroundStyle(Color.appTextSecondary)
            } else {
                Text(L("privacy.neverSent"))
            }
        }
    }

    private struct ToggleLabel: View {
        let title: String
        let detail: String

        var body: some View {
            VStack(alignment: .leading, spacing: Metrics.spacing2) {
                Text(title)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Color.appTextSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
