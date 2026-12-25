import AVFoundation

/// Plays one recorded piano sound per key. Notes ring and fade by themselves, so nothing can get stuck on.
@MainActor
final class PianoAudio {
    static let range = 60...79

    private let engine = AVAudioEngine()
    private var players: [AVAudioPlayerNode] = []
    private var sounds: [Int: AVAudioPCMBuffer] = [:]
    private var nextPlayer = 0

    init() {
        for midi in Self.range {
            guard let url = Bundle.main.url(forResource: "piano-\(midi)", withExtension: "wav"),
                  let file = try? AVAudioFile(forReading: url),
                  let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)),
                  (try? file.read(into: buffer)) != nil
            else {
                assertionFailure("Missing piano sound \(midi)")
                continue
            }
            sounds[midi] = buffer
        }
        guard let format = sounds.values.first?.format else { return }
        for _ in 0..<12 {
            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            players.append(player)
        }
        engine.mainMixerNode.outputVolume = 0.8
        start()
    }

    /// Safe to call again after a phone call or a headphone change stops the engine.
    func start() {
        guard !players.isEmpty, !engine.isRunning else { return }
        // "Playback" keeps the piano audible when the silent switch is on.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setPreferredIOBufferDuration(0.005)
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
    }

    func play(_ midi: Int) {
        start()
        guard engine.isRunning, let sound = sounds[midi] else { return }
        let player = players[nextPlayer]
        nextPlayer = (nextPlayer + 1) % players.count
        player.scheduleBuffer(sound, at: nil, options: .interrupts)
        player.play()
    }
}

/// Speaks short prompts, because the child may not read yet.
@MainActor
final class Speaker {
    private let synthesizer = AVSpeechSynthesizer()

    func say(_ text: String) {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: Settings.voiceKey) == nil || defaults.bool(forKey: Settings.voiceKey) else { return }
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        synthesizer.speak(utterance)
    }

    func stop() { synthesizer.stopSpeaking(at: .immediate) }
}

enum Settings {
    static let voiceKey = "voiceOn"
}
