import XCTest

/// Forge Pro gating, the paywall, the privacy controls, and Apple's accessibility audit on the
/// screens this release added or changed.
///
/// Purchases themselves are not driven here: StoreKit's purchase sheet belongs to the system, and
/// the products only load under a StoreKit configuration. What these tests pin is everything Forge
/// owns around it — that a free user meets a clear lock with a way out, that the paywall always
/// closes, and that a subscriber never sees a lock.
final class ProAndPrivacyUITests: ForgeUITestCase {

    private let strengthRow = "Strength"

    // MARK: - Gating

    func testFreeUserMeetsALockThatLeadsToAClosablePaywall() {
        launch(.seasonedUser)
        openTab(EN.Tab.progress)
        let row = button(labelBeginningWith: strengthRow)
        scrollIntoView(row)
        tap(row, "The Strength insight row")

        let seePlans = app.buttons["pro.locked.seePlans"]
        awaitExistence(seePlans, "The Forge Pro lock on Strength")
        seePlans.tap()

        let close = app.buttons["paywall.close"]
        awaitExistence(close, "The paywall's close button")
        // Restore is reachable without buying anything (App Review guideline 3.1.1).
        XCTAssertTrue(
            app.buttons["paywall.restore"].waitForExistence(timeout: Timeout.quick) || scrollToFind("paywall.restore"))
        close.tap()
        awaitDisappearance(close, "The paywall")
        awaitExistence(seePlans, "The locked screen, back where the user was")
    }

    func testSubscriberSeesNoLocks() {
        launch(.seasonedUser, extraArguments: ["-uiTestPro"])
        openTab(EN.Tab.progress)
        let row = button(labelBeginningWith: strengthRow)
        scrollIntoView(row)
        tap(row, "The Strength insight row")
        // The chart screen, not the lock.
        _ = XCTWaiter.wait(for: [XCTestExpectation(description: "settle")], timeout: 2)
        XCTAssertFalse(app.buttons["pro.locked.seePlans"].exists, "A subscriber was shown a Forge Pro lock.")
    }

    // MARK: - Settings

    func testSubscriptionSettingsOfferPlansRestoreAndCodes() {
        launch(.seasonedUser)
        openSettings()
        let row = app.buttons["settings.subscription"]
        awaitExistence(row, "The Forge Pro row in Settings")
        row.tap()
        awaitExistence(app.buttons["Restore purchases"], "Restore purchases")
        let seePlans = app.buttons["settings.subscription.seePlans"]
        awaitExistence(seePlans, "See plans, for a free user")
        seePlans.tap()
        let close = app.buttons["paywall.close"]
        awaitExistence(close, "The paywall")
        close.tap()
        awaitDisappearance(close, "The paywall")
    }

    func testPrivacySettingsExplainAndOfferBothSwitches() {
        launch(.seasonedUser)
        openSettings()
        let row = app.buttons["settings.privacy"]
        scrollIntoView(row)
        tap(row, "The Privacy row in Settings")
        // Both switches are there, and both start off: consent is opt-in.
        for id in ["privacy.analytics", "privacy.diagnostics"] {
            let toggle = app.switches[id]
            awaitExistence(toggle, "The \(id) switch")
            XCTAssertEqual(toggle.value as? String, "0", "\(id) was on by default.")
        }
    }

    // MARK: - Accessibility audit

    /// Runs Xcode's accessibility audit (contrast, hit regions, labels, Dynamic Type, traits) on
    /// Home, Settings, Forge Pro settings and the paywall.
    func testAccessibilityAuditOnNewAndChangedScreens() throws {
        continueAfterFailure = true
        defer { reportAuditIssues() }
        launch(.seasonedUser)
        awaitMainTabBar()
        try audit("Home")

        openSettings()
        try audit("Settings")

        app.buttons["settings.subscription"].tap()
        awaitExistence(app.buttons["settings.subscription.seePlans"], "Forge Pro settings")
        try audit("Forge Pro settings")

        app.buttons["settings.subscription.seePlans"].tap()
        awaitExistence(app.buttons["paywall.close"], "The paywall")
        try audit("Paywall")
    }

    // MARK: - Helpers

    private var auditIssues: [String] = []

    private func audit(_ screen: String) throws {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "audit-\(screen)"
        shot.lifetime = .keepAlways
        add(shot)
        // The system fades content into the floating tab bar over a band above it (the scroll edge
        // effect), and the bar's reported frame starts a few points below its visible edge, so
        // that band counts as "under the bar" too. Those rows are checked by eye once scrolled.
        let scrollEdgeBand: CGFloat = 48
        let tabBarTop =
            app.tabBars.firstMatch.exists
            ? app.tabBars.firstMatch.frame.minY - scrollEdgeBand : .greatestFiniteMagnitude
        try app.performAccessibilityAudit { issue in
            // Text scrolled under the floating tab bar is measured against the blur and cut by the
            // bar, not by its own frame: false contrast and clipping failures that move with the
            // scroll position and the day's data.
            if [.contrast, .textClipped].contains(issue.auditType), let frame = issue.element?.frame,
                frame.maxY > tabBarTop
            {
                print("AUDIT-SKIPPED (under tab bar)", screen, issue.element?.label ?? "")
                return true
            }
            // Two kinds are logged for the manual pass rather than failed: a contrast issue the
            // audit cannot attribute to any element (it has nothing to fix), and "Dynamic Type
            // partially unsupported", which the audit also raises for system rows such as a
            // List `Link`; those screens are checked by eye at the largest accessibility size.
            if (issue.auditType == .contrast && issue.element == nil)
                || (issue.auditType == .dynamicType && issue.compactDescription.contains("partially"))
            {
                print("AUDIT-WARNING", screen, issue.compactDescription, issue.element?.label ?? "no element")
                return true
            }
            let element = issue.element.map { "\($0.elementType.rawValue) '\($0.label)' \($0.frame)" } ?? "no element"
            self.auditIssues.append("\(screen): \(issue.compactDescription) — \(element)")
            return true
        }
    }

    private func reportAuditIssues() {
        for issue in auditIssues { print("AUDIT", issue) }
        XCTAssertTrue(auditIssues.isEmpty, "\(auditIssues.count) accessibility audit issue(s); see AUDIT lines.")
    }

    private func scrollToFind(_ identifier: String) -> Bool {
        for _ in 0..<4 {
            if app.buttons[identifier].exists { return true }
            app.swipeUp()
        }
        return app.buttons[identifier].exists
    }
}
