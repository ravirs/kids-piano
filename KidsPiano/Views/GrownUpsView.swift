import SwiftUI

/// Asks for a sum before the grown-ups page opens. Apple wants an adult-level task in front of any link out of a kids' app.
struct GrownUpsGate: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var left = Int.random(in: 6...9)
    @State private var right = Int.random(in: 12...19)
    @State private var answer = ""
    @State private var isOpen = false
    @FocusState private var isTyping: Bool

    var body: some View {
        if isOpen {
            GrownUpsView()
        } else {
            NavigationStack {
                Form {
                    Section("Grown-ups, please answer to continue") {
                        Text("What is \(left) × \(right)?")
                            .font(.title2.weight(.semibold))
                            .accessibilityIdentifier("gate-question")
                        TextField("Answer", text: $answer)
                            .keyboardType(.numberPad)
                            .focused($isTyping)
                            .accessibilityIdentifier("gate-answer")
                    }
                }
                .navigationTitle("For grown-ups")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Continue", action: check).disabled(answer.isEmpty) }
                }
            }
            .onAppear {
                isTyping = true
                app.speaker.say("Ask a grown-up to help with this page.")
            }
            .onDisappear { app.speaker.stop() }
        }
    }

    private func check() {
        if Int(answer) == left * right {
            isOpen = true
        } else {
            // A new sum each time, so guessing gets nowhere.
            left = Int.random(in: 6...9)
            right = Int.random(in: 12...19)
            answer = ""
        }
    }
}

struct GrownUpsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Settings.voiceKey) private var voiceOn = true
    @State private var confirmsClear = false

    var body: some View {
        NavigationStack {
            Form {
                Section("How it works") {
                    Text("The next key bounces, and the song waits until your child presses it. A wrong key still makes its sound and nothing is lost.")
                    Text("Numbers on a key are right-hand fingers. The thumb is 1 and the little finger is 5.")
                    Text("Tap the ear to hear the whole song first.")
                }
                Section("Real keyboard") {
                    if let name = app.keyboard.name {
                        LabeledContent("Connected", value: name)
                        LabeledContent("Last key pressed", value: app.keyboard.lastKey.map(Pitch.name) ?? "Press a key to test")
                    } else {
                        Text("Not connected. Turn the keyboard on, then plug its USB port into this device with a cable that carries data. A charge-only cable won't work. A device with a Lightning port also needs Apple's Lightning to USB camera adapter.")
                    }
                    Text("The sound comes from the keyboard itself, so turn its volume up. Any key with the right letter counts, high or low.")
                }
                Section("Settings") {
                    Toggle("Spoken prompts", isOn: $voiceOn)
                    Button("Clear the tree", role: .destructive) { confirmsClear = true }
                        .confirmationDialog("Take every ornament off the tree?", isPresented: $confirmsClear, titleVisibility: .visible) {
                            Button("Clear the tree", role: .destructive) { app.clearTree() }
                        }
                }
                Section("Stay in the app") {
                    Text("To stop your child leaving the app, turn on Guided Access in the Settings app under Accessibility, then triple-click the side or top button here.")
                }
                Section("Privacy") {
                    Text("There is no account, no ads and no purchases. The app does not go online, and progress stays on this device.")
                    Link("Privacy policy", destination: URL(string: "https://ravirs.github.io/kids-piano/privacy.html")!)
                    Link("Help and contact", destination: URL(string: "https://ravirs.github.io/kids-piano/")!)
                }
                Section("Credits") {
                    Text("Piano sound: Salamander Grand Piano by Alexander Holm, licensed under Creative Commons Attribution 3.0. The recordings were shortened, retuned to cover every key, and converted to mono.")
                    Link("creativecommons.org/licenses/by/3.0", destination: URL(string: "https://creativecommons.org/licenses/by/3.0/")!)
                }
            }
            .navigationTitle("For grown-ups")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
