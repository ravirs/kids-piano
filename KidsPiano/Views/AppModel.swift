import Observation
import SwiftUI

/// Shared by every screen: the sounds, and the ornaments won so far, which are saved on the device.
@MainActor
@Observable
final class AppModel {
    private static let ornamentsKey = "ornaments"

    @ObservationIgnored let audio = PianoAudio()
    @ObservationIgnored let speaker = Speaker()
    @ObservationIgnored let keyboard = MIDIKeyboard()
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

/// Runs one song. Keys arrive as plain MIDI note numbers, from the screen or from a real keyboard.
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
    /// Which on-screen key each held real key lit up.
    @ObservationIgnored private var realKeys: [Int: Int] = [:]

    var song: Song { progress.song }

    init(song: Song, app: AppModel) {
        progress = LessonProgress(song: song)
        self.app = app
    }

    func keyDown(_ midi: Int) { press(midi, sounds: true) }

    /// A real keyboard makes its own sound, so the app stays quiet.
    func realKeyDown(_ midi: Int) {
        if isListening { stopListening() }
        guard let key = Pitch.onScreen(midi, range: song.keyRange, target: progress.current?.midi) else { return }
        realKeys[midi] = key
        press(key, sounds: false)
    }

    func realKeyUp(_ midi: Int) {
        guard let key = realKeys.removeValue(forKey: midi), !realKeys.values.contains(key) else { return }
        keyUp(key)
    }

    private func press(_ midi: Int, sounds: Bool) {
        if isListening { stopListening() }
        app.speaker.stop()
        if sounds { app.audio.play(midi) }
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
