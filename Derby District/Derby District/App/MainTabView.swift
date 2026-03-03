import Combine
import SwiftUI

struct MainTabView: View {

    @State private var showLoading = true

    @StateObject private var router = Router()
    @StateObject private var storage: StorageService
    @StateObject private var store: SoundprintsStore
    @StateObject private var audioService = AudioService()
    @StateObject private var locationService = LocationService()

    init() {
        let storage = StorageService()
        _storage = StateObject(wrappedValue: storage)
        _store = StateObject(wrappedValue: SoundprintsStore(storage: storage))
    }

    var body: some View {
        if showLoading {
            SplashView {
                showLoading = false
            }
        } else {
            mainContent
        }
    }

    private var mainContent: some View {
        NavigationStack(path: $router.path) {
            AudioSnapshotView(
                audioService: audioService,
                locationService: locationService,
                storage: storage
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .soundprint(let soundprint):
                    SoundprintView(
                        soundprint: soundprint,
                        audioService: audioService,
                        storage: storage
                    )
                case .soundprintDetail(let soundprint):
                    SoundprintView(
                        soundprint: soundprint,
                        audioService: audioService,
                        storage: storage,
                        isEditing: true
                    )
                case .memoryMap:
                    MemoryMapView(
                        audioService: audioService,
                        storage: storage
                    )
                }
            }
        }
        .environmentObject(router)
        .environmentObject(store)
        .environmentObject(audioService)
        .environmentObject(storage)
        .preferredColorScheme(.dark)
        .onAppear { locationService.requestLocation() }
    }
}

#Preview {
    MainTabView()
}
