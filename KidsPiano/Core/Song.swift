import Foundation

/// One note of a melody. `midi` uses the usual numbering, where 60 is middle C.
struct SongNote: Equatable {
    let midi: Int
    let beats: Double
    /// The syllable sung on this note. Ends in "-" when the word carries on. Empty when a syllable is held.
    let syllable: String
    /// Right-hand finger, 1 (thumb) to 5, for songs that stay in one hand position.
    let finger: Int?
    /// Which line of the words this note belongs to.
    let phrase: Int
}

struct Song: Identifiable, Equatable {
    let id: String
    let title: String
    /// The picture on the song's card, and the ornament it adds to the tree.
    let picture: String
    /// 1 is easiest, 3 is hardest.
    let level: Int
    let beatsPerMinute: Double
    let notes: [SongNote]

    /// The melody is written as `syllable/pitch/beats`, with one line per phrase.
    /// `_` stands for a syllable held over from the note before.
    init(id: String, title: String, picture: String, level: Int, beatsPerMinute: Double,
         oneHandPosition: Bool = false, melody: String) {
        self.id = id
        self.title = title
        self.picture = picture
        self.level = level
        self.beatsPerMinute = beatsPerMinute
        var notes: [SongNote] = []
        for (phrase, line) in melody.split(separator: "\n").enumerated() {
            for token in line.split(separator: " ") {
                let parts = token.split(separator: "/")
                guard parts.count == 3, let midi = Pitch.midi(String(parts[1])), let beats = Double(parts[2]) else {
                    preconditionFailure("Bad note \(token) in \(title)")
                }
                notes.append(SongNote(
                    midi: midi,
                    beats: beats,
                    syllable: parts[0] == "_" ? "" : String(parts[0]),
                    finger: oneHandPosition ? Pitch.fingerInCPosition(midi) : nil,
                    phrase: phrase))
            }
        }
        self.notes = notes
    }

    /// The white-key range to show: every note of the song, and never fewer than eight white keys.
    var keyRange: ClosedRange<Int> {
        let low = notes.map(\.midi).min() ?? 60
        var high = notes.map(\.midi).max() ?? 72
        while Pitch.isBlack(high) || (low...high).filter({ !Pitch.isBlack($0) }).count < 8 { high += 1 }
        return low...high
    }

    func seconds(for note: SongNote) -> Double { note.beats * 60 / beatsPerMinute }
}

enum Pitch {
    private static let names = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
    private static let letters = ["C", "C", "D", "D", "E", "F", "F", "G", "G", "A", "A", "B"]

    /// "C4" is 60. The songs only use white keys, so there are no sharps to parse.
    static func midi(_ name: String) -> Int? {
        guard let first = name.first, let step = names[String(first)], let octave = Int(name.dropFirst()) else { return nil }
        return (octave + 1) * 12 + step
    }

    static func isBlack(_ midi: Int) -> Bool { [1, 3, 6, 8, 10].contains(midi % 12) }

    /// The on-screen key that stands for a key on a real keyboard. A real keyboard has many octaves and a young
    /// child can't tell which is the "right" one, so any octave of the wanted letter counts.
    static func onScreen(_ midi: Int, range: ClosedRange<Int>, target: Int?) -> Int? {
        if let target, target % 12 == midi % 12 { return target }
        return range.filter { $0 % 12 == midi % 12 }.min { abs($0 - midi) < abs($1 - midi) }
    }

    static func letter(_ midi: Int) -> String { letters[midi % 12] }

    static func name(_ midi: Int) -> String { letter(midi) + (isBlack(midi) ? " sharp" : "") }

    /// Right thumb on middle C, one finger per white key up to G.
    static func fingerInCPosition(_ midi: Int) -> Int? { [60: 1, 62: 2, 64: 3, 65: 4, 67: 5][midi] }
}
