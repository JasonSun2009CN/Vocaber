import SwiftUI

@main
struct VocaberApp: App {
    @StateObject private var audioPlayer = AudioPlayer()
    @StateObject private var store = VocabularyStore()

    var body: some Scene {
        WindowGroup {
            ListsView()
                .environmentObject(audioPlayer)
                .environmentObject(store)
                .tint(Theme.indigo)
        }
    }
}
