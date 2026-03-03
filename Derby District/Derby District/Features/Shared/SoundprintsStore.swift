import Combine
import Foundation

@MainActor
final class SoundprintsStore: ObservableObject {

    @Published var soundprints: [Soundprint] = []

    private let storage: StorageService

    init(storage: StorageService) {
        self.storage = storage
        self.soundprints = storage.loadSoundprints()
    }

    func add(_ soundprint: Soundprint) {
        soundprints.insert(soundprint, at: 0)
        storage.saveSoundprints(soundprints)
    }

    func delete(_ soundprint: Soundprint) {
        storage.deleteAudio(named: soundprint.audioFileName)
        soundprints.removeAll { $0.id == soundprint.id }
        storage.saveSoundprints(soundprints)
    }

    func update(_ soundprint: Soundprint) {
        guard let index = soundprints.firstIndex(where: { $0.id == soundprint.id }) else { return }
        soundprints[index] = soundprint
        storage.saveSoundprints(soundprints)
    }
}
