import SwiftUI

enum Theme {
    static let sky = LinearGradient(
        colors: [Color(red: 0.09, green: 0.16, blue: 0.36), Color(red: 0.24, green: 0.38, blue: 0.64)],
        startPoint: .top, endPoint: .bottom)

    /// One color per letter, the same in every octave.
    static func color(for midi: Int) -> Color {
        switch Pitch.letter(midi) {
        case "C": Color(red: 0.86, green: 0.18, blue: 0.20)
        case "D": Color(red: 0.95, green: 0.51, blue: 0.10)
        case "E": Color(red: 0.98, green: 0.80, blue: 0.16)
        case "F": Color(red: 0.36, green: 0.69, blue: 0.24)
        case "G": Color(red: 0.07, green: 0.55, blue: 0.60)
        case "A": Color(red: 0.42, green: 0.30, blue: 0.75)
        default: Color(red: 0.85, green: 0.30, blue: 0.62)
        }
    }

    /// Letters stay readable on the light colors as well as the dark ones.
    static func ink(for midi: Int) -> Color {
        ["D", "E", "F"].contains(Pitch.letter(midi)) ? .black : .white
    }
}

/// Large round picture button, sized for small hands.
struct RoundButton: View {
    /// An SF Symbol name, or an emoji when `isEmoji` is on.
    let symbol: String
    var isEmoji = false
    let label: String
    var tint: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            (isEmoji ? Text(symbol) : Text(Image(systemName: symbol)))
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(tint == .white ? Color(red: 0.09, green: 0.16, blue: 0.36) : .white)
                .frame(width: 60, height: 60)
                .background(tint, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(label)
    }
}
