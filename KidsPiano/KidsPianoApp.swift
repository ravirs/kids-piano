import SwiftUI

@main
struct KidsPianoApp: App {
    @State private var app = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(app)
                .preferredColorScheme(.light)
                .persistentSystemOverlays(.hidden)
                .statusBarHidden()
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        app.audio.start()
                        app.keyboard.refresh()
                    }
                    // Keep the screen on while the child finds the next key.
                    UIApplication.shared.isIdleTimerDisabled = phase == .active
                }
        }
    }
}
