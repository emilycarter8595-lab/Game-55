import Combine
import Foundation

@MainActor
final class StorageService: ObservableObject {

    private let fm = FileManager.default

    var documentsURL: URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var soundprintsURL: URL {
        documentsURL.appendingPathComponent("soundprints.json")
    }

    var audioDir: URL {
        documentsURL.appendingPathComponent("audio")
    }

    init() {
        try? fm.createDirectory(at: audioDir, withIntermediateDirectories: true)
    }

    func loadSoundprints() -> [Soundprint] {
        load(from: soundprintsURL) ?? []
    }

    func saveSoundprints(_ items: [Soundprint]) {
        save(items, to: soundprintsURL)
    }

    func audioURL(for fileName: String) -> URL {
        audioDir.appendingPathComponent(fileName)
    }

    func deleteAudio(named fileName: String) {
        let url = audioDir.appendingPathComponent(fileName)
        try? fm.removeItem(at: url)
    }

    func imageURL(for fileName: String) -> URL {
        documentsURL.appendingPathComponent(fileName)
    }

    func deleteImage(named fileName: String) {
        let url = documentsURL.appendingPathComponent(fileName)
        try? fm.removeItem(at: url)
    }

    private func load<T: Decodable>(from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func save<T: Encodable>(_ value: T, to url: URL) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        try? data.write(to: url)
    }
}
