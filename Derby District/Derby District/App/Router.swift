import Combine
import SwiftUI

enum AppRoute: Hashable {
    case soundprint(Soundprint)
    case soundprintDetail(Soundprint)
    case memoryMap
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
