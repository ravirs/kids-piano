import SwiftUI

struct KeyboardView: View {
    let range: ClosedRange<Int>
    let pressed: Set<Int>
    /// The key to press next, if there is one.
    var target: Int?
    /// Changes with each new target, so a repeated note still flashes.
    var targetStep = 0
    var finger: Int?
    /// Lets a finger slide across keys. On for free play, off in songs, where a slide would hit wrong notes.
    var slides = false
    let onDown: (Int) -> Void
    let onUp: (Int) -> Void

    var body: some View {
        GeometryReader { proxy in
            let layout = KeyboardLayout(range: range, size: proxy.size)
            ZStack(alignment: .topLeading) {
                ForEach(layout.whiteKeys + layout.blackKeys) { key in
                    KeyView(key: key, isPressed: pressed.contains(key.midi), isTarget: target == key.midi,
                            targetStep: targetStep, finger: target == key.midi ? finger : nil)
                        .frame(width: key.frame.width, height: key.frame.height)
                        .offset(x: key.frame.minX, y: key.frame.minY)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Pitch.letter(key.midi) + (key.isBlack ? " sharp" : ""))
                        .accessibilityHint(target == key.midi ? "Press this key next" : "")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityIdentifier("key-\(key.midi)")
                        .accessibilityAction { onDown(key.midi); onUp(key.midi) }
                }
                KeyTouchArea(layout: layout, slides: slides, onDown: onDown, onUp: onUp)
                    .accessibilityHidden(true)
            }
        }
    }
}

private struct KeyView: View {
    let key: KeyboardLayout.Key
    let isPressed: Bool
    let isTarget: Bool
    let targetStep: Int
    let finger: Int?

    var body: some View {
        let color = Theme.color(for: key.midi)
        let shape = UnevenRoundedRectangle(bottomLeadingRadius: 10, bottomTrailingRadius: 10)
        ZStack(alignment: .bottom) {
            shape.fill(key.isBlack ? Color(white: isPressed ? 0.4 : 0.1) : .white)
            if !key.isBlack {
                if isPressed || isTarget {
                    shape.fill(color.opacity(isPressed ? 0.75 : 0.4))
                }
                VStack(spacing: 13) {
                    if let finger {
                        Text("\(finger)")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundStyle(.black)
                            .frame(width: 34, height: 34)
                            .background(.white, in: Circle())
                    }
                    Text(Pitch.letter(key.midi))
                        .font(.system(size: min(key.frame.width * 0.42, 34), weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink(for: key.midi))
                        .frame(width: min(key.frame.width * 0.72, 58), height: min(key.frame.width * 0.72, 58))
                        .background(color, in: Circle())
                        .overlay(Circle().stroke(.white, lineWidth: isTarget ? 4 : 0))
                        .modifier(Bounce(isOn: isTarget, step: targetStep))
                }
                .padding(.bottom, 10)
            }
            shape.stroke(Color(white: 0.55), lineWidth: 1)
        }
    }
}

/// A small hop that draws the eye to the next key.
private struct Bounce: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isOn: Bool
    let step: Int

    func body(content: Content) -> some View {
        if isOn && !reduceMotion {
            content
                .phaseAnimator([false, true]) { view, up in
                    view.offset(y: up ? -9 : 0)
                } animation: { _ in .easeInOut(duration: 0.4) }
                .id(step)
        } else {
            content
        }
    }
}

/// Raw multi-touch, because SwiftUI gestures can drop notes when several fingers land at once.
private struct KeyTouchArea: UIViewRepresentable {
    let layout: KeyboardLayout
    let slides: Bool
    let onDown: (Int) -> Void
    let onUp: (Int) -> Void

    func makeUIView(context: Context) -> TouchView {
        let view = TouchView()
        view.isMultipleTouchEnabled = true
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ view: TouchView, context: Context) {
        view.layout = layout
        view.slides = slides
        view.onDown = onDown
        view.onUp = onUp
    }

    final class TouchView: UIView {
        var layout: KeyboardLayout?
        var slides = false
        var onDown: (Int) -> Void = { _ in }
        var onUp: (Int) -> Void = { _ in }
        private var held: [UITouch: Int] = [:]

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches { press(touch) }
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard slides else { return }
            for touch in touches where layout?.key(at: touch.location(in: self)) != held[touch] {
                release(touch)
                press(touch)
            }
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { touches.forEach(release) }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { touches.forEach(release) }

        private func press(_ touch: UITouch) {
            guard let midi = layout?.key(at: touch.location(in: self)) else { return }
            held[touch] = midi
            onDown(midi)
        }

        private func release(_ touch: UITouch) {
            guard let midi = held.removeValue(forKey: touch), !held.values.contains(midi) else { return }
            onUp(midi)
        }
    }
}
