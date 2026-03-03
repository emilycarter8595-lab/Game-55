import Combine
import SwiftUI

@MainActor
final class TypesStore: ObservableObject {
    @Published var types: [TowerType] = []

    private let storage: StorageService

    init(storage: StorageService) {
        self.storage = storage
        loadTypes()
    }

    func loadTypes() {
        let saved = storage.loadTypes()
        types = saved.isEmpty ? TowerType.defaults : saved
    }

    func addType(_ type: TowerType) {
        types.append(type)
        storage.saveTypes(types)
    }

    func updateType(_ type: TowerType) {
        guard let idx = types.firstIndex(where: { $0.id == type.id }) else { return }
        types[idx] = type
        storage.saveTypes(types)
    }

    func deleteType(_ type: TowerType) {
        if let fileName = type.imageFileName {
            storage.deleteImage(named: fileName)
        }
        types.removeAll { $0.id == type.id }
        storage.saveTypes(types)
    }

    func saveImage(_ image: UIImage, for type: TowerType) -> TowerType {
        var updated = type
        if let old = updated.imageFileName {
            storage.deleteImage(named: old)
        }
        updated.imageFileName = storage.saveImage(image, name: "type")
        return updated
    }

    func imageURL(for fileName: String) -> URL {
        storage.imageURL(for: fileName)
    }
}
