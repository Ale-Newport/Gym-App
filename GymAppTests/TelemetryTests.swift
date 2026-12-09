import Foundation
import SwiftData
import Testing

@testable import GymApp

/// Analytics and crash reporting are opt-in, keyed and content-free. These tests pin all three.
@MainActor
@Suite("Telemetry consent and privacy")
struct TelemetryTests {

    final class RecordingAnalytics: AnalyticsSink {
        var started = 0
        var stopped = 0
        var events: [(String, [String: AnalyticsValue])] = []
        func start(apiKey: String, host: String) { started += 1 }
        func capture(_ name: String, properties: [String: AnalyticsValue]) { events.append((name, properties)) }
        func stop() { stopped += 1 }
    }

    final class RecordingDiagnostics: DiagnosticsSink {
        var started: [String] = []
        var stopped = 0
        var errors = 0
        func start(dsn: String, environment: String) { started.append(environment) }
        func capture(_ error: Error, area: DiagnosticArea) { errors += 1 }
        func stop() { stopped += 1 }
    }

    private nonisolated static let keys = TelemetryKeys(
        postHogKey: "phc_test", postHogHost: TelemetryKeys.euHost, sentryDSN: "https://k@example.invalid/1")

    private func make(keys: TelemetryKeys = keys) -> (Telemetry, RecordingAnalytics, RecordingDiagnostics) {
        let analytics = RecordingAnalytics()
        let diagnostics = RecordingDiagnostics()
        let telemetry = Telemetry(
            keys: keys,
            defaults: UserDefaults(suiteName: UUID().uuidString)!,
            analyticsSink: analytics,
            diagnosticsSink: diagnostics
        )
        return (telemetry, analytics, diagnostics)
    }

    @Test("Nothing starts or is sent before the user consents")
    func offUntilConsent() {
        let (telemetry, analytics, diagnostics) = make()
        telemetry.start(environment: "production")
        telemetry.capture(.workoutStarted)
        telemetry.capture(CocoaError(.fileNoSuchFile), area: .persistence)
        #expect(telemetry.analyticsConsent == .undecided)
        #expect(analytics.started == 0 && analytics.events.isEmpty)
        #expect(diagnostics.started.isEmpty && diagnostics.errors == 0)
    }

    @Test("Each switch controls only its own service")
    func independentSwitches() {
        let (telemetry, analytics, diagnostics) = make()
        telemetry.start(environment: "testflight")
        telemetry.setAnalytics(true)
        telemetry.capture(.workoutStarted)
        #expect(analytics.events.map(\.0) == ["workout_started"])
        #expect(diagnostics.started.isEmpty)

        telemetry.setDiagnostics(true)
        #expect(diagnostics.started == ["testflight"])
    }

    @Test("Withdrawing consent stops sending immediately and forgets the identifier")
    func withdrawal() {
        let (telemetry, analytics, diagnostics) = make()
        telemetry.setAnalytics(true)
        telemetry.setDiagnostics(true)
        telemetry.setAnalytics(false)
        telemetry.setDiagnostics(false)
        telemetry.capture(.workoutStarted)
        #expect(analytics.stopped == 1 && analytics.events.isEmpty)
        #expect(diagnostics.stopped == 1)
        #expect(telemetry.analyticsConsent == .denied)
    }

    @Test("Without keys, consent changes nothing: the build cannot send")
    func noKeysNoSending() {
        let (telemetry, analytics, diagnostics) = make(keys: .none)
        #expect(!telemetry.isAvailable)
        telemetry.setAnalytics(true)
        telemetry.setDiagnostics(true)
        telemetry.capture(.workoutStarted)
        #expect(analytics.started == 0 && analytics.events.isEmpty)
        #expect(diagnostics.started.isEmpty)
    }

    @Test("Unexpanded or empty Info.plist values count as no key")
    func keyParsing() {
        let keys = TelemetryKeys.fromBundle(Bundle(for: RecordingAnalytics.self))
        #expect(keys.postHogKey == nil)
        #expect(keys.sentryDSN == nil)
        #expect(keys.postHogHost == TelemetryKeys.euHost)
    }

    @Test("Event properties are codes, counts and flags — never free text or measurements")
    func propertiesAreContentFree() {
        let events: [AnalyticsEvent] = [
            .onboardingStepCompleted(step: "about", number: 1),
            .workoutCompleted(duration: .init(seconds: 2700)),
            .searchPerformed(area: .foods, hasResults: true),
            .filterApplied(area: .exercises, filter: "muscle"),
            .purchaseFailed(productID: AppConfig.Pro.yearly, reason: "SKErrorDomain.2"),
        ]
        let forbidden = ["weight", "height", "age", "query", "name", "kg", "reps"]
        for event in events {
            for key in event.properties.keys {
                #expect(!forbidden.contains { key.contains($0) }, "\(event.name) has property \(key)")
            }
        }
        #expect(
            AnalyticsEvent.workoutCompleted(duration: .init(seconds: 2700)).properties["duration"] == .code("30_60m"))
    }

    @Test("Workout length is sent only as a bucket")
    func durationBuckets() {
        #expect(AnalyticsEvent.DurationBucket(seconds: 600) == .under30)
        #expect(AnalyticsEvent.DurationBucket(seconds: 3599) == .under60)
        #expect(AnalyticsEvent.DurationBucket(seconds: 4000) == .under90)
        #expect(AnalyticsEvent.DurationBucket(seconds: 9000) == .over90)
    }

    @Test("File-system paths are redacted from crash report text")
    func pathRedaction() {
        #expect(
            DiagnosticsScrubber.redactPaths(
                "Could not open /var/mobile/Containers/Data/Application/ABC/Library/store.sqlite")
                == "Could not open <path>")
        #expect(DiagnosticsScrubber.redactPaths("/Users/someone/Library/x.json failed") == "<path> failed")
        #expect(DiagnosticsScrubber.redactPaths("No path here") == "No path here")
    }

    @Test("Only navigation and lifecycle breadcrumbs are kept")
    func breadcrumbs() {
        #expect(DiagnosticsScrubber.keep(category: "navigation"))
        #expect(!DiagnosticsScrubber.keep(category: "http"))
        #expect(!DiagnosticsScrubber.keep(category: "touch"))
        #expect(!DiagnosticsScrubber.keep(category: nil))
    }
}

/// Setup and a running rest period both survive the app being closed.
@MainActor
@Suite("Interruptions")
struct InterruptionTests {

    @Test("The privacy step is asked only on a first run of a build that can send something")
    func privacyStepPlan() {
        #expect(
            OnboardingStepPlan.plan(isReturningUser: false, asksPrivacy: true).steps.prefix(3) == [
                .welcome, .privacy, .about,
            ])
        #expect(!OnboardingStepPlan.plan(isReturningUser: false, asksPrivacy: false).steps.contains(.privacy))
        #expect(!OnboardingStepPlan.plan(isReturningUser: true, asksPrivacy: true).steps.contains(.privacy))
    }

    @Test("Setup closed mid-way reopens on the same step, still as a first run")
    func onboardingResumes() throws {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let container = try PersistenceController.makeInMemoryContainer()
        let context = ModelContext(container)
        context.insert(UserSettings())
        context.insert(UserProfile())
        context.insert(EquipmentProfile())
        try context.save()

        let first = OnboardingViewModel(resumeDefaults: defaults, asksPrivacy: false)
        first.load(context: context)
        first.advance(context: context)  // welcome → about
        first.advance(context: context)  // about → goal (defaults are valid)
        first.goals = [.buildMuscle]
        first.advance(context: context)  // goal → week; goals are now on file
        #expect(first.step == .week)

        // The process dies here. A new model must not treat the saved goal as a returning user.
        let relaunched = OnboardingViewModel(resumeDefaults: defaults, asksPrivacy: false)
        relaunched.load(context: context)
        #expect(relaunched.step == .week)
        #expect(!relaunched.isReturningUser)
        #expect(relaunched.goals == [.buildMuscle])
    }

    @Test("A running rest period is restored for its own workout only, and only while it runs")
    func savedRest() {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let workout = UUID()
        let now = Date()
        SavedRest.save(SavedRest(workoutID: workout, endsAt: now.addingTimeInterval(90), totalSeconds: 120), defaults)
        #expect(SavedRest.load(workoutID: workout, now: now, defaults)?.totalSeconds == 120)
        #expect(SavedRest.load(workoutID: UUID(), now: now, defaults) == nil)
        #expect(SavedRest.load(workoutID: workout, now: now.addingTimeInterval(91), defaults) == nil)

        let timer = RestTimerModel()
        timer.resume(endsAt: now.addingTimeInterval(90), totalSeconds: 120, now: now)
        #expect(timer.isRunning)
        let stale = RestTimerModel()
        stale.resume(endsAt: now.addingTimeInterval(-1), totalSeconds: 120, now: now)
        #expect(!stale.isRunning)
        timer.skip()
    }
}
