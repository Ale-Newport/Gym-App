import SwiftUI

/// Optional analytics and crash reports, asked once, before anything could be measured.
///
/// Both switches start off and "Next" with both off is a complete answer: nothing is sent, and the
/// app works exactly the same. The switches write consent immediately; Settings → Privacy has the
/// same two switches for later.
struct PrivacyStepView: View {
    @State private var telemetry = Telemetry.shared

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.spacing20) {
            Card {
                VStack(alignment: .leading, spacing: Metrics.spacing12) {
                    if telemetry.isAnalyticsAvailable {
                        OnboardingToggleRow(
                            systemImage: "chart.bar",
                            title: L("privacy.analytics.title"),
                            detail: L("privacy.analytics.detail"),
                            isOn: Binding(
                                get: { telemetry.analyticsConsent == .granted },
                                set: { telemetry.setAnalytics($0) }
                            )
                        )
                        .accessibilityIdentifier("onboarding.privacy.analytics")
                    }
                    if telemetry.isAnalyticsAvailable, telemetry.isDiagnosticsAvailable {
                        Divider().overlay(Color.appSeparator)
                    }
                    if telemetry.isDiagnosticsAvailable {
                        OnboardingToggleRow(
                            systemImage: "stethoscope",
                            title: L("privacy.diagnostics.title"),
                            detail: L("privacy.diagnostics.detail"),
                            isOn: Binding(
                                get: { telemetry.diagnosticsConsent == .granted },
                                set: { telemetry.setDiagnostics($0) }
                            )
                        )
                        .accessibilityIdentifier("onboarding.privacy.diagnostics")
                    }
                }
            }
            OnboardingInlineHint(message: L("privacy.neverSent"), systemImage: "lock.shield")
            Link(L("legal.privacyPolicy"), destination: AppConfig.privacyURL)
                .font(.footnote.weight(.medium))
                .tint(Color.appAccentText)
        }
    }
}
