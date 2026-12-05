import SwiftUI

@main
struct VocaberApp: App {
    @StateObject private var audioPlayer = AudioPlayer()

    var body: some Scene {
        WindowGroup {
            ListsView()
                .environmentObject(audioPlayer)
                .tint(Theme.indigo)
        }
    }
}
