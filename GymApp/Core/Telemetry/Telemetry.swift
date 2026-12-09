import Foundation
import Observation
import PostHog
import Sentry
import StoreKit

/// Opt-in product analytics (PostHog) and crash reporting (Sentry).
///
/// Both are off until the user says yes, each on its own switch, and both can be turned off again
/// at any time in Settings → Privacy. Neither is needed for anything to work: with no consent, no
/// keys (a build without `Config/Secrets.xcconfig`) or no network, every call here is a no-op.
///
/// - PostHog receives only the typed events in `AnalyticsEvent`, under a random identifier that is
///   discarded when consent is withdrawn. No autocapture, screen views, session replay, surveys,
///   crash capture or person profiles.
/// - Sentry receives crashes, hangs and the handful of handled errors passed to `Diagnostics`,
///   scrubbed by `DiagnosticsScrubber` first: no screenshots, view hierarchy, user, device name,
///   network breadcrumbs or file paths.
///
/// Errors go to Sentry only and product events to PostHog only, so nothing is reported twice.
@MainActor
@Observable
final class Telemetry {
    enum Consent: String, Sendable {
        case undecided, granted, denied
    }

    static let shared = Telemetry()

    private(set) var analyticsConsent: Consent
    private(set) var diagnosticsConsent: Consent

    let keys: TelemetryKeys
    private let defaults: UserDefaults
    private let analyticsSink: any AnalyticsSink
    private let diagnosticsSink: any DiagnosticsSink
    private var analyticsRunning = false
    private var diagnosticsRunning = false

    private static let analyticsKey = "privacy.analyticsConsent"
    private static let diagnosticsKey = "privacy.diagnosticsConsent"

    init(
        keys: TelemetryKeys = .fromBundle(),
        defaults: UserDefaults = .standard,
        analyticsSink: (any AnalyticsSink)? = nil,
        diagnosticsSink: (any DiagnosticsSink)? = nil
    ) {
        self.keys = keys
        self.defaults = defaults
        self.analyticsSink = analyticsSink ?? PostHogSink()
        self.diagnosticsSink = diagnosticsSink ?? SentrySink()
        analyticsConsent = Consent(rawValue: defaults.string(forKey: Self.analyticsKey) ?? "") ?? .undecided
        diagnosticsConsent = Consent(rawValue: defaults.string(forKey: Self.diagnosticsKey) ?? "") ?? .undecided
    }

    /// True when this build can send analytics at all (a PostHog key is configured).
    var isAnalyticsAvailable: Bool { keys.postHogKey != nil }
    /// True when this build can send crash reports at all (a Sentry DSN is configured).
    var isDiagnosticsAvailable: Bool { keys.sentryDSN != nil }
    var isAvailable: Bool { isAnalyticsAvailable || isDiagnosticsAvailable }

    var isAnalyticsEnabled: Bool { analyticsRunning }
    var isDiagnosticsEnabled: Bool { diagnosticsRunning }

    /// One-word state for the Settings row.
    var summary: String {
        let sharesAnalytics = isAnalyticsAvailable && analyticsConsent == .granted
        let sharesDiagnostics = isDiagnosticsAvailable && diagnosticsConsent == .granted
        return sharesAnalytics || sharesDiagnostics ? L("privacy.summary.sharing") : L("privacy.summary.off")
    }

    /// Starts whatever the user has already agreed to. Called once at launch.
    func start(environment: String) {
        startEnvironment = environment
        if analyticsConsent == .granted { startAnalytics() }
        if diagnosticsConsent == .granted { startDiagnostics(environment: environment) }
    }

    private var startEnvironment = "production"

    /// "development" for Xcode and debug builds, "testflight" for sandbox (TestFlight) installs,
    /// "production" for the App Store. Keeps the three apart in Sentry.
    nonisolated static func detectEnvironment() async -> String {
        #if DEBUG
            return "development"
        #else
            guard case .verified(let transaction)? = try? await AppTransaction.shared else { return "production" }
            switch transaction.environment {
            case .sandbox: return "testflight"
            case .xcode: return "development"
            default: return "production"
            }
        #endif
    }

    func setAnalytics(_ granted: Bool) {
        analyticsConsent = granted ? .granted : .denied
        defaults.set(analyticsConsent.rawValue, forKey: Self.analyticsKey)
        if granted {
            startAnalytics()
        } else if analyticsRunning {
            // Forget the random id and anything still queued, so a later opt-in starts afresh.
            analyticsSink.stop()
            analyticsRunning = false
        }
    }

    func setDiagnostics(_ granted: Bool) {
        diagnosticsConsent = granted ? .granted : .denied
        defaults.set(diagnosticsConsent.rawValue, forKey: Self.diagnosticsKey)
        if granted {
            startDiagnostics(environment: startEnvironment)
        } else if diagnosticsRunning {
            diagnosticsSink.stop()
            diagnosticsRunning = false
        }
    }

    private func startAnalytics() {
        guard !analyticsRunning, let key = keys.postHogKey else { return }
        analyticsSink.start(apiKey: key, host: keys.postHogHost)
        analyticsRunning = true
    }

    private func startDiagnostics(environment: String) {
        guard !diagnosticsRunning, let dsn = keys.sentryDSN else { return }
        diagnosticsSink.start(dsn: dsn, environment: environment)
        diagnosticsRunning = true
    }

    // MARK: - Capture

    func capture(_ event: AnalyticsEvent) {
        guard analyticsRunning else { return }
        analyticsSink.capture(event.name, properties: event.properties)
    }

    func capture(_ error: Error, area: DiagnosticArea) {
        guard diagnosticsRunning else { return }
        diagnosticsSink.capture(error, area: area)
    }
}

// MARK: - Keys

/// Service keys, read from Info.plist, where `Config/Forge.xcconfig` (and the git-ignored
/// `Config/Secrets.xcconfig`) put them. Empty or unexpanded values count as absent.
struct TelemetryKeys: Equatable, Sendable {
    var postHogKey: String?
    var postHogHost: String
    var sentryDSN: String?

    static let none = TelemetryKeys(postHogKey: nil, postHogHost: Self.euHost, sentryDSN: nil)
    /// PostHog's EU cloud: event data is stored in the EU.
    static let euHost = "https://eu.i.posthog.com"

    static func fromBundle(_ bundle: Bundle = .main) -> TelemetryKeys {
        func value(_ key: String) -> String? {
            guard let raw = bundle.object(forInfoDictionaryKey: key) as? String else { return nil }
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty || trimmed.hasPrefix("$(") ? nil : trimmed
        }
        return TelemetryKeys(
            postHogKey: value("ForgePostHogKey"),
            postHogHost: value("ForgePostHogHost") ?? euHost,
            sentryDSN: value("ForgeSentryDSN")
        )
    }
}

// MARK: - Facades

/// The only way product events are recorded. See docs/ANALYTICS.md for every event.
enum Analytics {
    @MainActor
    static func track(_ event: AnalyticsEvent) {
        Telemetry.shared.capture(event)
    }
}

/// Which part of the app a handled error came from. A tag on the Sentry event, nothing more.
enum DiagnosticArea: String, Sendable {
    case persistence, store, media, export, health
}

/// Handled errors worth knowing about (crashes and hangs are captured automatically).
enum Diagnostics {
    @MainActor
    static func capture(_ error: Error, area: DiagnosticArea) {
        Telemetry.shared.capture(error, area: area)
    }
}

// MARK: - Sinks

protocol AnalyticsSink {
    func start(apiKey: String, host: String)
    func capture(_ name: String, properties: [String: AnalyticsValue])
    func stop()
}

protocol DiagnosticsSink {
    func start(dsn: String, environment: String)
    func capture(_ error: Error, area: DiagnosticArea)
    func stop()
}

struct PostHogSink: AnalyticsSink {
    func start(apiKey: String, host: String) {
        let config = PostHogConfig(projectToken: apiKey, host: host)
        // Only the explicit events in AnalyticsEvent. App opened/installed/updated are kept: they
        // carry nothing but the app version and are what retention is measured with.
        config.captureApplicationLifecycleEvents = true
        config.captureScreenViews = false
        config.captureElementInteractions = false
        config.sessionReplay = false
        config.surveys = false
        config.errorTrackingConfig.autoCapture = false
        config.personProfiles = .never
        config.preloadFeatureFlags = false
        config.sendFeatureFlagEvent = false
        config.capturePushNotificationSubscriptions = false
        config.capturePushNotificationOpened = false
        config.disableGeoIp = true
        PostHogSDK.shared.setup(config)
        PostHogSDK.shared.optIn()
    }

    func capture(_ name: String, properties: [String: AnalyticsValue]) {
        PostHogSDK.shared.capture(name, properties: properties.mapValues(\.raw))
    }

    func stop() {
        PostHogSDK.shared.optOut()
        PostHogSDK.shared.reset()
        PostHogSDK.shared.close()
    }
}

struct SentrySink: DiagnosticsSink {
    func start(dsn: String, environment: String) {
        SentrySDK.start { options in
            options.dsn = dsn
            options.environment = environment
            options.sendDefaultPii = false
            options.attachScreenshot = false
            options.attachViewHierarchy = false
            options.enableAppHangTracking = true
            options.enableWatchdogTerminationTracking = true
            // Performance: launch, screen loads and frames. File and network spans are off because
            // they would carry file paths and URLs (an online food search term is in its URL).
            options.tracesSampleRate = 0.2
            options.enableFileIOTracing = false
            options.enableNetworkTracking = false
            options.enableNetworkBreadcrumbs = false
            options.enableCaptureFailedRequests = false
            options.enableUserInteractionTracing = false
            options.enableCoreDataTracing = false
            options.maxBreadcrumbs = 30
            options.beforeBreadcrumb = { DiagnosticsScrubber.keep(category: $0.category) ? $0 : nil }
            options.beforeSend = { DiagnosticsScrubber.scrub($0) }
        }
    }

    func capture(_ error: Error, area: DiagnosticArea) {
        SentrySDK.capture(error: error) { scope in
            scope.setTag(value: area.rawValue, key: "area")
        }
    }

    func stop() {
        SentrySDK.close()
    }
}

/// Strips anything personal from a Sentry event before it leaves the device.
enum DiagnosticsScrubber {
    /// Only navigation and app-lifecycle breadcrumbs: they say which screen, never what was typed.
    static func keep(category: String?) -> Bool {
        guard let category else { return false }
        return ["navigation", "app.lifecycle", "device.orientation", "device.event"].contains(category)
    }

    static func scrub(_ event: Event) -> Event? {
        event.user = nil
        event.request = nil
        event.serverName = nil
        event.extra = nil
        event.message = event.message.map { SentryMessage(formatted: redactPaths($0.formatted)) }
        for exception in event.exceptions ?? [] {
            exception.value = redactPaths(exception.value ?? "")
        }
        if var device = event.context?["device"] {
            device.removeValue(forKey: "name")
            event.context?["device"] = device
        }
        return event
    }

    /// Replaces file-system paths (which contain the app's container id) with a placeholder.
    static func redactPaths(_ text: String) -> String {
        text.replacingOccurrences(
            of: #"(/private)?/(var|Users|private|Library)/[^\s"']+"#,
            with: "<path>",
            options: .regularExpression
        )
    }
}
