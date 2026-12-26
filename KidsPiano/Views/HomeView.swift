import SwiftUI

struct HomeView: View {
    private enum Destination: Hashable {
        case song(String)
        case freePlay
    }

    @Environment(AppModel.self) private var app
    @State private var destination: Destination?
    @State private var showsGrownUps = false

    var body: some View {
        ZStack {
            Theme.sky.ignoresSafeArea()
            switch destination {
            case .song(let id):
                if let song = SongLibrary.all.first(where: { $0.id == id }) {
                    SongView(song: song, app: app) { destination = nil }
                }
            case .freePlay:
                FreePlayView { destination = nil }
            case nil:
                menu
            }
        }
        .sheet(isPresented: $showsGrownUps) { GrownUpsView() }
    }

    private var menu: some View {
        GeometryReader { proxy in
            let isLarge = proxy.size.height > 600
            HStack(spacing: 16) {
                VStack(spacing: 8) {
                    TreeView(ornaments: app.ornaments)
                    if app.keyboard.name != nil {
                        Label("Keyboard connected", systemImage: "pianokeys")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .accessibilityIdentifier("keyboard-connected")
                    }
                    // A long press keeps small fingers out.
                    Label("Grown-ups: hold", systemImage: "lock.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                        .onLongPressGesture(minimumDuration: 1.5) { showsGrownUps = true }
                        .accessibilityAddTraits(.isButton)
                        .accessibilityAction { showsGrownUps = true }
                        .accessibilityIdentifier("Grown-ups")
                }
                .frame(width: proxy.size.width * 0.3)

                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: isLarge ? 220 : 130), spacing: 14)], spacing: 14) {
                        ForEach(SongLibrary.all) { song in
                            Card(picture: song.picture, title: song.title, level: song.level, isDone: app.ornaments.contains(song.id), isLarge: isLarge) {
                                destination = .song(song.id)
                            }
                            .accessibilityIdentifier("song-\(song.id)")
                        }
                        Card(picture: "🎹", title: "Free play", level: nil, isDone: false, isLarge: isLarge) { destination = .freePlay }
                            .accessibilityIdentifier("free-play")
                    }
                    .padding(.vertical, 16)
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 16)
        }
    }
}

private struct Card: View {
    let picture: String
    let title: String
    let level: Int?
    let isDone: Bool
    let isLarge: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(picture).font(.system(size: isLarge ? 96 : 50))
                Text(title)
                    .font(.system(isLarge ? .title2 : .headline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
                    .minimumScaleFactor(0.8)
                HStack(spacing: 5) {
                    if let level {
                        ForEach(1...3, id: \.self) { step in
                            Circle().fill(step <= level ? Theme.color(for: 67) : Color(white: 0.82)).frame(width: 9, height: 9)
                        }
                    }
                }
                .frame(height: 10)
            }
            .padding(isLarge ? 20 : 12)
            .frame(maxWidth: .infinity)
            .background(.white, in: RoundedRectangle(cornerRadius: 22))
            .overlay(alignment: .topTrailing) {
                if isDone {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white, Color(red: 0.13, green: 0.50, blue: 0.24))
                        .padding(8)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title + (level.map { ", level \($0)" } ?? "") + (isDone ? ", finished" : ""))
    }
}

/// Each finished song hangs its picture on the tree.
struct TreeView: View {
    let ornaments: Set<String>

    /// Spots on the tree, as fractions of its width and height. One per song.
    private static let spots: [(x: CGFloat, y: CGFloat)] = [
        (0.50, 0.29), (0.39, 0.50), (0.61, 0.50), (0.30, 0.81), (0.50, 0.65), (0.70, 0.81), (0.50, 0.82),
    ]

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                TreeShape().fill(Color(red: 0.12, green: 0.47, blue: 0.27))
                Rectangle().fill(Color(red: 0.42, green: 0.26, blue: 0.15))
                    .frame(width: side * 0.12, height: side * 0.1)
                    .position(x: side * 0.5, y: side * 0.95)
                Image(systemName: "star.fill")
                    .font(.system(size: side * 0.13))
                    .foregroundStyle(Theme.color(for: 64))
                    .position(x: side * 0.5, y: side * 0.06)
                ForEach(Array(zip(SongLibrary.all, Self.spots)), id: \.0.id) { song, spot in
                    Group {
                        if ornaments.contains(song.id) {
                            Text(song.picture).font(.system(size: side * 0.12))
                        } else {
                            Circle().strokeBorder(.white.opacity(0.55), style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                                .frame(width: side * 0.09, height: side * 0.09)
                        }
                    }
                    .position(x: side * spot.x, y: side * spot.y)
                }
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Christmas tree with \(ornaments.count) of \(SongLibrary.all.count) ornaments")
        .accessibilityIdentifier("tree")
    }
}

private struct TreeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (top, bottom, half) in [(0.06, 0.40, 0.24), (0.24, 0.63, 0.34), (0.44, 0.91, 0.45)] {
            path.move(to: CGPoint(x: rect.midX, y: rect.height * top))
            path.addLine(to: CGPoint(x: rect.midX + rect.width * half, y: rect.height * bottom))
            path.addLine(to: CGPoint(x: rect.midX - rect.width * half, y: rect.height * bottom))
            path.closeSubpath()
        }
        return path
    }
}
