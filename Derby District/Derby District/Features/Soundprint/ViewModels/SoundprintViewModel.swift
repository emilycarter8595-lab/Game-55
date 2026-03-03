import SwiftUI
import Combine

@MainActor
final class SoundprintViewModel: ObservableObject {

    @Published var title: String = ""
    @Published var note: String = ""
    @Published var charCount: Int = 0

    let soundprint: Soundprint
    let isEditing: Bool

    private let audioService: AudioService
    private let storage: StorageService

    var audioURL: URL {
        storage.audioURL(for: soundprint.audioFileName)
    }

    init(soundprint: Soundprint, audioService: AudioService, storage: StorageService, isEditing: Bool = false) {
        self.soundprint = soundprint
        self.audioService = audioService
        self.storage = storage
        self.isEditing = isEditing

        if isEditing {
            self.title = soundprint.title
            self.note = soundprint.note
            self.charCount = soundprint.note.count
            self.savedImageName = soundprint.imageName
        }
    }

    func updateCharCount() {
        charCount = note.count
        if charCount > 1000 {
            note = String(note.prefix(1000))
            charCount = 1000
        }
    }

    private var savedImageName: String?

    func togglePlayback() {
        audioService.togglePlayback(url: audioURL)
    }

    func saveImage(_ image: UIImage) {
        let name = "\(soundprint.id.uuidString)_thumb.jpg"
        if let data = image.jpegData(compressionQuality: 0.8) {
            let url = storage.documentsURL.appendingPathComponent(name)
            try? data.write(to: url)
            savedImageName = name
        }
    }

    func loadExistingImage() -> UIImage? {
        guard let imageName = soundprint.imageName else { return nil }
        let url = storage.imageURL(for: imageName)
        return UIImage(contentsOfFile: url.path)
    }

    func buildFinalSoundprint() -> Soundprint {
        var result = soundprint
        result.title = title.isEmpty ? "Untitled" : title
        result.note = note
        result.imageName = savedImageName ?? soundprint.imageName
        return result
    }
}
