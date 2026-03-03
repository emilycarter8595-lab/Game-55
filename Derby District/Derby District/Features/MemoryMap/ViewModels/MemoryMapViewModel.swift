import SwiftUI
import Combine

@MainActor
final class MemoryMapViewModel: ObservableObject {

    @Published var currentlyPlayingId: UUID?

    private let audioService: AudioService
    private let storage: StorageService

    init(audioService: AudioService, storage: StorageService) {
        self.audioService = audioService
        self.storage = storage
    }

    func togglePlayback(for soundprint: Soundprint) {
        if currentlyPlayingId == soundprint.id && audioService.isPlaying {
            audioService.stopPlayback()
            currentlyPlayingId = nil
        } else {
            audioService.stopPlayback()
            let url = storage.audioURL(for: soundprint.audioFileName)
            audioService.play(url: url)
            currentlyPlayingId = soundprint.id
        }
    }

    func isPlaying(_ soundprint: Soundprint) -> Bool {
        currentlyPlayingId == soundprint.id && audioService.isPlaying
    }

    func playbackProgress(for soundprint: Soundprint) -> Double {
        guard isPlaying(soundprint) else { return 0 }
        return audioService.playbackProgress
    }

    func currentTime(for soundprint: Soundprint) -> TimeInterval {
        guard isPlaying(soundprint) else { return 0 }
        return audioService.currentPlaybackTime
    }

    func imageForSoundprint(_ soundprint: Soundprint) -> UIImage? {
        guard let imageName = soundprint.imageName else { return nil }
        let url = storage.imageURL(for: imageName)
        return UIImage(contentsOfFile: url.path)
    }

    func stopAll() {
        audioService.stopPlayback()
        currentlyPlayingId = nil
    }
}
