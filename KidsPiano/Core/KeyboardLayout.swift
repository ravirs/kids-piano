import Foundation

/// Where each key sits on screen. It is separate from the views so touches and drawing can't disagree.
struct KeyboardLayout: Equatable {
    struct Key: Identifiable, Equatable {
        let midi: Int
        let frame: CGRect
        var id: Int { midi }
        var isBlack: Bool { Pitch.isBlack(midi) }
    }

    let whiteKeys: [Key]
    let blackKeys: [Key]

    /// `range` must start and end on white keys.
    init(range: ClosedRange<Int>, size: CGSize) {
        let whites = range.filter { !Pitch.isBlack($0) }
        let width = size.width / CGFloat(max(whites.count, 1))
        whiteKeys = whites.enumerated().map { position, midi in
            Key(midi: midi, frame: CGRect(x: CGFloat(position) * width, y: 0, width: width, height: size.height))
        }
        let blackWidth = width * 0.56
        blackKeys = whites.enumerated().compactMap { position, midi in
            guard range.contains(midi + 1), Pitch.isBlack(midi + 1) else { return nil }
            let edge = CGFloat(position + 1) * width
            return Key(midi: midi + 1, frame: CGRect(x: edge - blackWidth / 2, y: 0, width: blackWidth, height: size.height * 0.56))
        }
    }

    func key(at point: CGPoint) -> Int? {
        (blackKeys.first { $0.frame.contains(point) } ?? whiteKeys.first { $0.frame.contains(point) })?.midi
    }

    func centerX(of midi: Int) -> CGFloat? {
        (whiteKeys + blackKeys).first { $0.midi == midi }?.frame.midX
    }
}

/// How far above the keyboard each coming note floats. Every note gets room for its bubble,
/// and long notes get more, so quick notes never overlap.
enum NoteLane {
    static func heights(for song: Song, from index: Int, bubble: CGFloat, laneHeight: CGFloat) -> [(index: Int, height: CGFloat)] {
        var result: [(index: Int, height: CGFloat)] = []
        var height: CGFloat = 0
        var next = index
        while next < song.notes.count, height < laneHeight {
            result.append((next, height))
            height += step(beats: song.notes[next].beats, bubble: bubble)
            next += 1
        }
        return result
    }

    static func step(beats: Double, bubble: CGFloat) -> CGFloat {
        bubble * (1.12 + 0.35 * CGFloat(min(max(beats - 1, 0), 3)))
    }
}
