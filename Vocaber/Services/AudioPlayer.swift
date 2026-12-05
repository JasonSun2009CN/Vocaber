import AVFoundation
import Combine
import Foundation

@MainActor
final class AudioPlayer: ObservableObject {
    @Published private(set) var playingID: String?

    private var player: AVAudioPlayer?
    private var resetTask: Task<Void, Never>?

    init() {
        try? AVAudioSession.sharedInstance().setCategory(
            .playback,
            mode: .spokenAudio,
            options: [.duckOthers]
        )
    }

    func toggle(word: Word, listID: String) {
        let id = "\(listID)-\(word.index)"

        if playingID == id, let player, player.isPlaying {
            stop()
            return
        }

        play(word: word, listID: listID)
    }

    func isPlaying(word: Word, listID: String) -> Bool {
        playingID == "\(listID)-\(word.index)"
    }

    func play(word: Word, listID: String) {
        guard
            let path = word.audioPath,
            !path.isEmpty,
            let resourceURL = Bundle.main.resourceURL
        else { return }

        let url = resourceURL.appendingPathComponent(path)
        guard FileManager.default.fileExists(atPath: url.path) else { return }

        do {
            try AVAudioSession.sharedInstance().setActive(true)
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            player = newPlayer
            newPlayer.prepareToPlay()
            newPlayer.play()

            let id = "\(listID)-\(word.index)"
            playingID = id

            resetTask?.cancel()
            let nanoseconds = UInt64(max(newPlayer.duration + 0.25, 0.5) * 1_000_000_000)
            resetTask = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: nanoseconds)
                guard !Task.isCancelled, self?.playingID == id else { return }
                self?.playingID = nil
                self?.deactivateSession()
            }
        } catch {
            playingID = nil
        }
    }

    func stop() {
        resetTask?.cancel()
        player?.stop()
        player = nil
        playingID = nil
        deactivateSession()
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(
            false,
            options: [.notifyOthersOnDeactivation]
        )
    }
}
