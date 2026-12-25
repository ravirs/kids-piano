import Observation
import SwiftUI

/// Shared by every screen: the sounds, and the ornaments won so far, which are saved on the device.
@MainActor
@Observable
final class AppModel {
    private static let ornamentsKey = "ornaments"

    @ObservationIgnored let audio = PianoAudio()
    @ObservationIgnored let speaker = Speaker()
    private(set) var ornaments: Set<String>

    init() {
        ornaments = Set(UserDefaults.standard.stringArray(forKey: Self.ornamentsKey) ?? [])
    }

    func hangOrnament(for song: Song) {
        ornaments.insert(song.id)
        save()
    }

    func clearTree() {
        ornaments = []
        save()
    }

    private func save() { UserDefaults.standard.set(Array(ornaments), forKey: Self.ornamentsKey) }
}

/// Runs one song. Keys arrive as plain MIDI note numbers, so a real keyboard can call the same methods later.
@MainActor
@Observable
final class LessonModel {
    private(set) var progress: LessonProgress
    private(set) var pressed: Set<Int> = []
    private(set) var isListening = false
    /// Goes up with each wrong key, so the view can wiggle the right one.
    private(set) var misses = 0

    @ObservationIgnored private let app: AppModel
    @ObservationIgnored private var demo: Task<Void, Never>?

    var song: Song { progress.song }

    init(song: Song, app: AppModel) {
        progress = LessonProgress(song: song)
        self.app = app
    }

    func keyDown(_ midi: Int) {
        if isListening { stopListening() }
        app.speaker.stop()
        app.audio.play(midi)
        pressed.insert(midi)
        switch progress.press(midi) {
        case .wrong: misses += 1
        case .finished:
            app.hangOrnament(for: song)
            app.speaker.say("You did it!")
        case .correct, .ignored: break
        }
    }

    func keyUp(_ midi: Int) { pressed.remove(midi) }

    func restart() {
        stopListening()
        progress.move(to: 0)
    }

    /// Plays the song by itself, lighting each key, then goes back to the start for the child's turn.
    func listen() {
        restart()
        app.speaker.stop()
        isListening = true
        demo = Task { [weak self] in
            guard let song = self?.song else { return }
            for (index, note) in song.notes.enumerated() {
                guard let self, !Task.isCancelled else { return }
                self.progress.move(to: index)
                self.pressed = [note.midi]
                self.app.audio.play(note.midi)
                let seconds = song.seconds(for: note)
                try? await Task.sleep(for: .seconds(seconds * 0.8))
                if Task.isCancelled { return }
                self.pressed = []
                try? await Task.sleep(for: .seconds(seconds * 0.2))
            }
            guard let self, !Task.isCancelled else { return }
            self.stopListening()
            self.app.speaker.say("Your turn!")
        }
    }

    func stopListening() {
        demo?.cancel()
        demo = nil
        guard isListening else { return }
        isListening = false
        pressed = []
        progress.move(to: 0)
    }
}
