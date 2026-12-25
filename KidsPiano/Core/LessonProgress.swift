/// Where the child is in a song. The song waits for the right key, and a wrong key costs nothing.
struct LessonProgress: Equatable {
    enum Press { case correct, wrong, finished, ignored }

    let song: Song
    private(set) var index = 0

    var isFinished: Bool { index >= song.notes.count }
    var current: SongNote? { isFinished ? nil : song.notes[index] }

    mutating func press(_ midi: Int) -> Press {
        guard let current else { return .ignored }
        guard current.midi == midi else { return .wrong }
        index += 1
        return isFinished ? .finished : .correct
    }

    mutating func move(to newIndex: Int) { index = min(max(newIndex, 0), song.notes.count) }
}
