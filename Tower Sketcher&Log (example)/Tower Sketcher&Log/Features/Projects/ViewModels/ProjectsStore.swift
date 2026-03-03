import Combine
import SwiftUI

@MainActor
final class ProjectsStore: ObservableObject {
    @Published var projects: [Project] = []

    private let storage: StorageService

    init(storage: StorageService) {
        self.storage = storage
        loadProjects()
    }

    func loadProjects() {
        projects = storage.loadProjects()
    }

    func addProject(_ project: Project) {
        projects.append(project)
        storage.saveProjects(projects)
    }

    func updateProject(_ project: Project) {
        guard let idx = projects.firstIndex(where: { $0.id == project.id }) else { return }
        projects[idx] = project
        storage.saveProjects(projects)
    }

    func deleteProject(_ project: Project) {
        if let fileName = project.imageFileName {
            storage.deleteImage(named: fileName)
        }
        if let fileName = project.sketchImageFileName {
            storage.deleteImage(named: fileName)
        }
        projects.removeAll { $0.id == project.id }
        storage.saveProjects(projects)
    }

    func saveImage(_ image: UIImage, for project: Project) -> Project {
        var updated = project
        if let old = updated.imageFileName {
            storage.deleteImage(named: old)
        }
        updated.imageFileName = storage.saveImage(image, name: "project")
        return updated
    }

    func saveSketchImage(_ image: UIImage, for project: Project) -> Project {
        var updated = project
        if let old = updated.sketchImageFileName {
            storage.deleteImage(named: old)
        }
        updated.sketchImageFileName = storage.saveSketchImage(image)
        return updated
    }

    func imageURL(for fileName: String) -> URL {
        storage.imageURL(for: fileName)
    }
}
