import Combine
import SwiftUI

enum AppRoute: Hashable {
    case createType
    case editType(TowerType)
    case typeDetail(TowerType)
    case newProject
    case newProjectWithType(TowerType)
    case projectDetail(Project)
    case editProject(Project)
    case sketchCanvas(Project)
}

@MainActor
final class Router: ObservableObject {
    @Published var path = NavigationPath()

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }
}
