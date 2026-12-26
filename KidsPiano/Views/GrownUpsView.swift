import SwiftUI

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
