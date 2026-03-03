import SwiftUI
import Combine

@MainActor
final class AudioSnapshotViewModel: ObservableObject {

    @Published var isHolding = false
    @Published var recordingProgress: Double = 0
    @Published var recordingSeconds: Int = 0
    @Published var isRecordingComplete = false

    private let audioService: AudioService
    private let locationService: LocationService
    private let storage: StorageService

    private var completedSoundprint: Soundprint?
    private var cancellables = Set<AnyCancellable>()

    var currentCity: String { locationService.currentCity }

    var currentTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date())
    }

    init(audioService: AudioService, locationService: LocationService, storage: StorageService) {
        self.audioService = audioService
        self.locationService = locationService
        self.storage = storage

        audioService.$recordingProgress
            .receive(on: DispatchQueue.main)
            .assign(to: &$recordingProgress)

        audioService.$recordingDuration
            .receive(on: DispatchQueue.main)
            .map { Int($0) }
            .assign(to: &$recordingSeconds)

        audioService.$isRecording
            .receive(on: DispatchQueue.main)
            .assign(to: &$isHolding)
    }

    func startRecording() {
        isRecordingComplete = false
        completedSoundprint = nil

        audioService.onRecordingComplete = { [weak self] url, duration in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let soundprint = Soundprint(
                    audioFileName: url.lastPathComponent,
                    duration: duration,
                    timestamp: Date(),
                    locationName: self.locationService.currentCity,
                    latitude: self.locationService.latitude,
                    longitude: self.locationService.longitude
                )
                self.completedSoundprint = soundprint
                self.isRecordingComplete = true
            }
        }

        audioService.startRecording(to: storage.audioDir)
    }

    func stopRecording() {
        audioService.cancelRecording()
        recordingProgress = 0
        recordingSeconds = 0
    }

    func getCompletedSoundprint() -> Soundprint? {
        completedSoundprint
    }
}
