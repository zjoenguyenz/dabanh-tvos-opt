import XCTest

/// Screenshot tour of the "Manchester United" (design) theme on the
/// tvOS Simulator. Test-only target (shots/project-shots.yml); never
/// part of the shipped app or of the IPA build. The theme is chosen
/// through the app's own UserDefaults key via the launch-argument
/// domain (-dabanh-theme manchesterUnitedDesign), so nothing in the
/// app changes for the tour.
final class DaBanhShots: XCTestCase {

    private let app = XCUIApplication()
    private let remote = XCUIRemote.shared
    private var stop = 0
    private var focusLog: [String] = []

    override func setUp() { continueAfterFailure = true }

    private func focusedLabel() -> String {
        let f = app.descendants(matching: .any)
            .matching(NSPredicate(format: "hasFocus == true")).firstMatch
        guard f.exists else { return "<none>" }
        return f.label.isEmpty ? "<\(f.elementType.rawValue) \(f.identifier)>" : f.label
    }

    private func pause(_ s: Double) { Thread.sleep(forTimeInterval: s) }

    private func press(_ b: XCUIRemote.Button, _ n: Int = 1, wait: Double = 0.8) {
        for _ in 0..<n { remote.press(b); pause(wait) }
    }

    private func shot(_ name: String) {
        stop += 1
        let tag = String(format: "%02d-%@", stop, name)
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = tag
        a.lifetime = .keepAlways
        add(a)
        focusLog.append("\(tag)\tfocus=\(focusedLabel())")
    }

    private func attachText(_ name: String, _ text: String) {
        let a = XCTAttachment(string: text)
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    /// Walk focus until an element whose label contains `target` holds it.
    @discardableResult
    private func focus(containing target: String, upFirst: Int = 6) -> Bool {
        press(.up, upFirst, wait: 0.5)
        if focusedLabel().contains(target) { return true }
        for dir in [XCUIRemote.Button.right, .left, .down] {
            for _ in 0..<12 {
                press(dir, wait: 0.45)
                if focusedLabel().contains(target) { return true }
            }
        }
        focusLog.append("focus(\(target)) NOT FOUND, at \(focusedLabel())")
        return false
    }

    func testUnitedTour() {
        app.launchArguments += ["-dabanh-theme", "manchesterUnitedDesign"]
        app.launch()
        pause(35)
        shot("home-rest")
        attachText("tree-home.txt", app.debugDescription)

        press(.down, wait: 1.2)
        shot("home-down1")
        press(.right, wait: 1.2)
        shot("home-right1")
        press(.down, 2, wait: 1.2)
        pause(2)
        shot("home-deep")

        // Open the focused fixture card (focus is on a card here).
        press(.select, wait: 6)
        shot("match-open")
        attachText("tree-match.txt", app.debugDescription)
        press(.down, wait: 1.5)
        shot("match-down1")
        press(.down, wait: 1.5)
        shot("match-down2")
        press(.select, wait: 5)
        shot("match-select")
        attachText("tree-match-select.txt", app.debugDescription)
        // Play the focused source row and watch (playback study).
        press(.select, wait: 15)
        shot("play-15s")
        pause(20)
        shot("play-35s")
        pause(25)
        shot("play-60s")
        // One Menu at a time; re-activate if a press left the app.
        for _ in 0..<3 {
            press(.menu, wait: 3)
            if app.state != .runningForeground { app.activate(); pause(4) }
            if focusedLabel().contains("Trực tiếp") || focusedLabel().contains("Làm mới") { break }
        }
        shot("back-home")

        // Tabs
        if focus(containing: "Sắp diễn ra") {
            press(.select, wait: 6)
            shot("tab-upcoming")
        }
        if focus(containing: "Premier") {
            press(.select, wait: 6)
            shot("tab-premier")
        }

        // Theme picker
        if focus(containing: "Giao diện") {
            press(.select, wait: 4)
            shot("theme-picker")
            attachText("tree-theme.txt", app.debugDescription)
            press(.menu, wait: 2)
        }

        attachText("focus-log.txt", focusLog.joined(separator: "\n"))
    }
}
