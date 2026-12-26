import SwiftUI

struct SongView: View {
    @State private var lesson: LessonModel
    private let app: AppModel
    private let onClose: () -> Void

    init(song: Song, app: AppModel, onClose: @escaping () -> Void) {
        _lesson = State(initialValue: LessonModel(song: song, app: app))
        self.app = app
        self.onClose = onClose
    }

    var body: some View {
        let progress = lesson.progress
        ZStack {
            VStack(spacing: 6) {
                HStack(spacing: 12) {
                    RoundButton(symbol: "house.fill", label: "Home", action: onClose)
                    LyricsView(song: lesson.song, index: progress.index)
                        .frame(maxWidth: .infinity)
                    RoundButton(symbol: lesson.isListening ? "stop.fill" : "ear.fill",
                                label: lesson.isListening ? "Stop" : "Listen",
                                tint: Theme.color(for: 60)) {
                        lesson.isListening ? lesson.stopListening() : lesson.listen()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)

                GeometryReader { proxy in
                    VStack(spacing: 0) {
                        NoteLaneView(song: lesson.song, index: progress.index)
                            .frame(height: proxy.size.height * 0.48)
                        KeyboardView(range: lesson.song.keyRange, pressed: lesson.pressed,
                                     target: progress.current?.midi, targetStep: progress.index + lesson.misses,
                                     finger: progress.current?.finger,
                                     onDown: lesson.keyDown, onUp: lesson.keyUp)
                            .modifier(Wiggle(misses: lesson.misses))
                    }
                }
            }
            if progress.isFinished {
                CelebrationView(song: lesson.song, onAgain: lesson.restart, onHome: onClose)
            }
        }
        .onAppear {
            app.keyboard.onDown = lesson.realKeyDown
            app.keyboard.onUp = lesson.realKeyUp
            app.speaker.say("\(lesson.song.title). Press the bouncing key!")
        }
        .onDisappear {
            app.keyboard.onDown = nil
            app.keyboard.onUp = nil
            lesson.stopListening()
            app.speaker.stop()
        }
        .animation(.easeOut(duration: 0.25), value: progress.isFinished)
    }
}

/// A gentle shake after a wrong key. There is no buzzer and no lost points.
private struct Wiggle: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let misses: Int

    func body(content: Content) -> some View {
        let strength: CGFloat = reduceMotion ? 0 : 1
        content.keyframeAnimator(initialValue: 0.0, trigger: misses) { view, x in
            view.offset(x: x * strength)
        } keyframes: { _ in
            LinearKeyframe(-5, duration: 0.06)
            LinearKeyframe(5, duration: 0.08)
            LinearKeyframe(0, duration: 0.06)
        }
    }
}

/// The words of the current line, with the syllable to sing picked out.
private struct LyricsView: View {
    let song: Song
    let index: Int

    var body: some View {
        line
            .font(.system(size: 28, weight: .bold, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .accessibilityIdentifier("lyrics")
    }

    private var line: Text {
        let current = min(index, song.notes.count - 1)
        let phrase = song.notes[current].phrase
        // A held syllable stays lit until the next one starts.
        let lit = song.notes[...current].lastIndex { !$0.syllable.isEmpty }
        var text = Text("")
        for (position, note) in song.notes.enumerated() where note.phrase == phrase && !note.syllable.isEmpty {
            let joins = note.syllable.hasSuffix("-")
            let word = joins ? String(note.syllable.dropLast()) : note.syllable + " "
            text = text + Text(word).foregroundColor(position == lit ? Theme.color(for: 64) : .white)
        }
        return text
    }
}

/// Coming notes float down in line with their keys. The lowest one is next, and it waits.
private struct NoteLaneView: View {
    let song: Song
    let index: Int

    var body: some View {
        GeometryReader { proxy in
            let layout = KeyboardLayout(range: song.keyRange, size: CGSize(width: proxy.size.width, height: 100))
            let keyWidth = layout.whiteKeys.first?.frame.width ?? 60
            let bubble = min(keyWidth * 0.8, proxy.size.height * 0.27, 84)
            ZStack {
                ForEach(NoteLane.heights(for: song, from: index, bubble: bubble, laneHeight: proxy.size.height), id: \.index) { item in
                    let note = song.notes[item.index]
                    let isNext = item.index == index
                    Text(Pitch.letter(note.midi))
                        .font(.system(size: bubble * 0.55, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink(for: note.midi))
                        .frame(width: bubble, height: bubble)
                        .background(Theme.color(for: note.midi), in: Circle())
                        .overlay(Circle().stroke(.white, lineWidth: isNext ? 5 : 0))
                        .opacity(isNext ? 1 : 0.8)
                        .position(x: layout.centerX(of: note.midi) ?? 0,
                                  y: proxy.size.height - bubble * 0.56 - item.height)
                        .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.18), value: index)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

private struct CelebrationView: View {
    let song: Song
    let onAgain: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.09, blue: 0.22).opacity(0.85).ignoresSafeArea()
            SnowView().ignoresSafeArea()
            VStack(spacing: 14) {
                Text(song.picture).font(.system(size: 96))
                Text("You did it!")
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("you-did-it")
                HStack(spacing: 28) {
                    RoundButton(symbol: "arrow.counterclockwise", label: "Play again", tint: Theme.color(for: 60), action: onAgain)
                    RoundButton(symbol: "🎄", isEmoji: true, label: "See the tree", action: onHome)
                }
            }
        }
        .transition(.opacity)
    }
}

private struct SnowView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for flake in 0..<36 {
                    let seed = Double(flake)
                    let kind = seed.truncatingRemainder(dividingBy: 5)
                    let speed: Double = 0.10 + 0.02 * kind
                    let across: Double = (seed * 0.618).truncatingRemainder(dividingBy: 1)
                    let down: Double = (seed * 0.371 + time * speed).truncatingRemainder(dividingBy: 1)
                    let x: Double = across * Double(size.width) + sin(time + seed) * 14
                    let y: Double = down * Double(size.height)
                    let side: Double = 6 + kind * 2.5
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: side, height: side)), with: .color(.white.opacity(0.85)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct FreePlayView: View {
    @Environment(AppModel.self) private var app
    @State private var pressed: Set<Int> = []
    private let range = 60...77
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                RoundButton(symbol: "house.fill", label: "Home", action: onClose)
                Spacer()
                Text("Free play")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Color.clear.frame(width: 60, height: 60)
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            KeyboardView(range: range, pressed: pressed, slides: true) { midi in
                app.audio.play(midi)
                pressed.insert(midi)
            } onUp: { midi in
                pressed.remove(midi)
            }
        }
        .onAppear {
            app.keyboard.onDown = { midi in
                if let key = Pitch.onScreen(midi, range: range, target: nil) { pressed.insert(key) }
            }
            app.keyboard.onUp = { midi in
                if let key = Pitch.onScreen(midi, range: range, target: nil) { pressed.remove(key) }
            }
        }
        .onDisappear {
            app.keyboard.onDown = nil
            app.keyboard.onUp = nil
        }
    }
}
