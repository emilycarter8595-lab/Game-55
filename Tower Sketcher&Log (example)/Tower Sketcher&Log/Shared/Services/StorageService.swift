import Combine
import Foundation
import UIKit

@MainActor
final class StorageService: ObservableObject {

    private let fm = FileManager.default

    private var baseDir: URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var typesURL: URL { baseDir.appendingPathComponent("tower_types.json") }
    private var projectsURL: URL { baseDir.appendingPathComponent("projects.json") }
    private var imagesDir: URL { baseDir.appendingPathComponent("images") }

    init() {
        try? fm.createDirectory(at: imagesDir, withIntermediateDirectories: true)
    }

    func loadTypes() -> [TowerType] { load(from: typesURL) ?? [] }
    func saveTypes(_ items: [TowerType]) { save(items, to: typesURL) }

    func loadProjects() -> [Project] { load(from: projectsURL) ?? [] }
    func saveProjects(_ items: [Project]) { save(items, to: projectsURL) }

    func saveImage(_ image: UIImage, name: String) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let fileName = "\(name)_\(UUID().uuidString.prefix(8)).jpg"
        let url = imagesDir.appendingPathComponent(fileName)
        try? data.write(to: url)
        ImageCache.shared.setObject(image, forKey: url.absoluteString as NSString)
        return fileName
    }

    func imageURL(for fileName: String) -> URL {
        imagesDir.appendingPathComponent(fileName)
    }

    func deleteImage(named fileName: String) {
        let url = imagesDir.appendingPathComponent(fileName)
        try? fm.removeItem(at: url)
    }

    func saveSketchImage(_ image: UIImage) -> String? {
        saveImage(image, name: "sketch")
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
