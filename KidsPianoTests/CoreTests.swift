import XCTest
@testable import KidsPiano

final class CoreTests: XCTestCase {
    private func song(_ id: String) -> Song { SongLibrary.all.first { $0.id == id }! }
    private func letters(_ id: String) -> String { song(id).notes.map { Pitch.letter($0.midi) }.joined() }

    func testMelodies() {
        XCTAssertEqual(letters("jingle-bells"),
                       "EEEEEE" + "EGCDE" + "FFFFFEEEE" + "EDDEDG" + "EEEEEE" + "EGCDE" + "FFFFFEEEE" + "GGFDC")
        XCTAssertEqual(letters("joy-to-the-world"), "CBAGFEDC" + "GAABBC")
        XCTAssertEqual(letters("o-christmas-tree"), "GCCCDEEE" + "EDEFBDC")
        XCTAssertEqual(letters("we-wish-you"), "GCCDCBAA" + "ADDEDCBG" + "GEEFEDCA" + "GGADBC")
        XCTAssertEqual(letters("silent-night"),
                       "GAGEGAGE" + "DDBCCG" + "AACBAGAGE" + "AACBAGAGE" + "DDFDBCE" + "CGEGFDC")
        XCTAssertEqual(letters("mary-lamb"), "EDCDEEE" + "DDDEGG" + "EDCDEEEE" + "DDEDC")
        XCTAssertEqual(letters("twinkle"), "CCGGAAG" + "FFEEDDC" + "GGFFEED" + "GGFFEED" + "CCGGAAG" + "FFEEDDC")
    }

    /// Beats per bar and beats in the pickup. Bars must come out even, so a mistyped length fails here.
    func testRhythmsFillWholeBars() {
        let meters: [String: (bar: Double, pickup: Double, total: Double)] = [
            "jingle-bells": (4, 0, 64), "joy-to-the-world": (2, 0, 14), "o-christmas-tree": (3, 0.5, 11.5),
            "we-wish-you": (3, 1, 24), "silent-night": (3, 0, 69), "mary-lamb": (4, 0, 32), "twinkle": (4, 0, 48),
        ]
        for song in SongLibrary.all {
            guard let meter = meters[song.id] else { XCTFail("No meter for \(song.id)"); continue }
            XCTAssertEqual(song.notes.map(\.beats).reduce(0, +), meter.total, accuracy: 0.001, song.title)
            // Every bar line has to fall between two notes.
            var starts: Set<Double> = []
            var beat = -meter.pickup
            for note in song.notes { starts.insert(beat); beat += note.beats }
            for bar in stride(from: 0, to: beat, by: meter.bar) { XCTAssertTrue(starts.contains(bar), "\(song.title) bar at \(bar)") }
        }
    }

    func testEverySongFitsTheRecordedKeysAndEasySongsFitOneHand() {
        for song in SongLibrary.all {
            XCTAssertTrue((60...79).contains(song.keyRange.lowerBound) && (60...79).contains(song.keyRange.upperBound), song.title)
            XCTAssertFalse(Pitch.isBlack(song.keyRange.lowerBound) || Pitch.isBlack(song.keyRange.upperBound), song.title)
            XCTAssertTrue(song.notes.allSatisfy { !Pitch.isBlack($0.midi) }, song.title)
        }
        for id in ["jingle-bells", "mary-lamb"] {
            XCTAssertTrue(song(id).notes.allSatisfy { $0.finger != nil }, id)
        }
        XCTAssertEqual(Set(SongLibrary.all.map(\.id)).count, SongLibrary.all.count)
    }

    func testSongWaitsForTheRightKey() {
        var progress = LessonProgress(song: song("mary-lamb"))
        XCTAssertEqual(progress.press(60), .wrong)
        XCTAssertEqual(progress.index, 0)
        XCTAssertEqual(progress.press(64), .correct)
        XCTAssertEqual(progress.index, 1)
        for note in progress.song.notes[1...].dropLast() { XCTAssertEqual(progress.press(note.midi), .correct) }
        XCTAssertEqual(progress.press(60), .finished)
        XCTAssertNil(progress.current)
        XCTAssertEqual(progress.press(60), .ignored)
    }

    func testTouchesFindTheKeyThatIsDrawn() {
        let layout = KeyboardLayout(range: 60...72, size: CGSize(width: 800, height: 200))
        XCTAssertEqual(layout.whiteKeys.map(\.midi), [60, 62, 64, 65, 67, 69, 71, 72])
        XCTAssertEqual(layout.blackKeys.map(\.midi), [61, 63, 66, 68, 70])
        XCTAssertEqual(layout.key(at: CGPoint(x: 100, y: 20)), 61)
        XCTAssertEqual(layout.key(at: CGPoint(x: 95, y: 180)), 60)
        XCTAssertEqual(layout.key(at: CGPoint(x: 300, y: 20)), 65)
        XCTAssertNil(layout.key(at: CGPoint(x: 900, y: 20)))
        for key in layout.whiteKeys + layout.blackKeys {
            XCTAssertEqual(layout.key(at: CGPoint(x: key.frame.midX, y: key.frame.maxY - 1)), key.midi)
        }
    }

    func testBubblesNeverOverlap() {
        for song in SongLibrary.all {
            let lane = NoteLane.heights(for: song, from: 0, bubble: 50, laneHeight: 5000)
            XCTAssertEqual(lane.first?.height, 0)
            for (lower, upper) in zip(lane, lane.dropFirst()) { XCTAssertGreaterThan(upper.height - lower.height, 50) }
        }
    }
}
