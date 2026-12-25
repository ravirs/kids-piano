import XCTest

final class PlayThroughTests: XCTestCase {
    /// Plays a whole song by touch, then checks that its ornament is on the tree.
    @MainActor
    func testPlayingASongHangsItsOrnament() {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments = ["-ornaments", "()", "-voiceOn", "NO"]
        app.launch()
        XCTAssertTrue(app.buttons["song-jingle-bells"].waitForExistence(timeout: 20))
        snapshot("1-home")

        app.buttons["song-jingle-bells"].tap()
        XCTAssertTrue(app.buttons["key-64"].waitForExistence(timeout: 10))
        press(60, in: app)
        snapshot("2-song")
        let melody = [64, 64, 64, 64, 64, 64, 64, 67, 60, 62, 64, 65, 65, 65, 65, 65, 64, 64, 64, 64, 64, 62, 62, 64, 62, 67,
                      64, 64, 64, 64, 64, 64, 64, 67, 60, 62, 64, 65, 65, 65, 65, 65, 64, 64, 64, 64, 67, 67, 65, 62, 60]
        for midi in melody { press(midi, in: app) }
        XCTAssertTrue(app.staticTexts["you-did-it"].waitForExistence(timeout: 5))
        snapshot("3-finished")
        app.buttons["See the tree"].tap()
        XCTAssertTrue(app.buttons["song-jingle-bells"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["song-jingle-bells"].label.contains("finished"))
        snapshot("4-tree")

        let freePlay = app.buttons["free-play"]
        if !freePlay.isHittable { app.swipeUp() }
        freePlay.tap()
        XCTAssertTrue(app.buttons["key-61"].waitForExistence(timeout: 5))
        press(61, in: app)
        snapshot("5-free-play")
    }

    /// Touches the lower part of the key, clear of the black keys.
    @MainActor
    private func press(_ midi: Int, in app: XCUIApplication) {
        app.buttons["key-\(midi)"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8)).tap()
    }

    @MainActor
    private func snapshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
