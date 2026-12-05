import XCTest

/// Screenshot tour of the Private Cinema theme on the tvOS
/// Simulator. Test-only target (shots/project-shots.yml); it is
/// never part of the shipped app or of the IPA build.
///
/// The tour drives the app like a person with a Siri Remote
/// (XCUIRemote) and attaches one full-screen screenshot per
/// stop. Every stop also records which element held focus, so a
/// stop that landed somewhere unexpected is visible in the log.
final class JoeTVShots: XCTestCase {

    private let app = XCUIApplication()
    private let remote = XCUIRemote.shared
    private var stop = 0
    private var focusLog: [String] = []

    override func setUp() {
        continueAfterFailure = true
    }

    // MARK: helpers

    private var focused: XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "hasFocus == true"))
            .firstMatch
    }

    private func focusedLabel() -> String {
        let f = focused
        guard f.exists else { return "<none>" }
        let l = f.label
        return l.isEmpty ? "<\(f.elementType.rawValue) \(f.identifier)>" : l
    }

    private func pause(_ s: Double) {
        Thread.sleep(forTimeInterval: s)
    }

    private func press(_ b: XCUIRemote.Button, _ n: Int = 1, wait: Double = 0.7) {
        for _ in 0..<n {
            remote.press(b)
            pause(wait)
        }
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

    private let navNames: Set<String> = [
        "Trang chủ", "Phim", "TVB", "Phim Torrent", "TV", "Tìm phim", "Cài đặt",
    ]

    private func onNav() -> Bool {
        let l = focusedLabel()
        return navNames.contains(l) || l.hasSuffix("Tìm phim")
    }

    /// Climb to the top bar, walk to `target`, optionally press OK.
    @discardableResult
    private func goNav(_ target: String, select: Bool = true, settle: Double = 12) -> Bool {
        for _ in 0..<3 {
            for _ in 0..<10 where !onNav() && focusedLabel() != "Quay lại" { press(.up) }
            if onNav() { break }
            if focusedLabel() == "Quay lại" {
                // A pushed screen (detail): its own back control.
                press(.select, wait: 3)
            } else {
                // A Menu press closes an overlay.
                press(.menu, wait: 2)
            }
        }
        func hit() -> Bool {
            let l = focusedLabel()
            return l == target || (target == "Tìm phim" && l.hasSuffix("Tìm phim"))
        }
        var found = hit()
        for dir in [XCUIRemote.Button.left, .right] where !found {
            for _ in 0..<8 {
                press(dir, wait: 0.5)
                if hit() { found = true; break }
            }
        }
        focusLog.append("goNav(\(target)) found=\(found) focus=\(focusedLabel())")
        if found && select {
            press(.select, wait: settle)
        }
        return found
    }

    // MARK: tour

    func testPrivateCinemaTour() {
        app.launch()
        // First launch: catalogues come over the network.
        pause(35)
        shot("home-rest")
        attachText("tree-home.txt", app.debugDescription)

        // Trang chủ: into the rails, then deep.
        press(.down, wait: 1.2)
        shot("home-down1")
        press(.down, wait: 1.2)
        shot("home-down2")
        press(.right, 2, wait: 1.0)
        pause(3)
        shot("home-rail-focus-moved")
        press(.down, 3, wait: 1.0)
        pause(3)
        shot("home-deep")

        // Phim
        goNav("Phim", settle: 15)
        shot("phim-rest")
        press(.down, wait: 1.2)
        shot("phim-down1")
        press(.down, 2, wait: 1.0)
        pause(3)
        shot("phim-deep")

        // Detail from a Phim card
        press(.select, wait: 12)
        shot("detail-rest")
        attachText("tree-detail.txt", app.debugDescription)
        press(.down, wait: 1.5)
        shot("detail-down1")
        press(.down, 4, wait: 1.0)
        shot("detail-deep")

        // TVB
        goNav("TVB", settle: 15)
        shot("tvb-rest")
        press(.down, 2, wait: 1.2)
        pause(3)
        shot("tvb-down2")

        // Phim Torrent
        goNav("Phim Torrent", settle: 15)
        shot("torrent-rest")
        press(.down, 2, wait: 1.2)
        pause(3)
        shot("torrent-down2")

        // TV
        goNav("TV", settle: 12)
        shot("tv-rest")

        // Search
        if goNav("Tìm phim", settle: 8) {
            shot("search-rest")
            press(.down, wait: 1.5)
            shot("search-down1")
        }

        // Settings
        goNav("Cài đặt", settle: 6)
        shot("settings-rest")
        press(.down, wait: 1.2)
        shot("settings-down1")
        press(.right, wait: 1.2)
        shot("settings-right")
        press(.left, wait: 0.8)
        press(.down, 2, wait: 1.2)
        shot("settings-down3")
        press(.right, wait: 1.2)
        shot("settings-down3-right")
        attachText("tree-settings.txt", app.debugDescription)

        attachText("focus-log.txt", focusLog.joined(separator: "\n"))
    }
}
