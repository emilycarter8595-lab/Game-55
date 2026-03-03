import AVFoundation
import Combine

@MainActor
final class AudioService: ObservableObject {

    @Published var isRecording = false
    @Published var isPlaying = false
    @Published var recordingProgress: Double = 0
    @Published var playbackProgress: Double = 0
    @Published var currentPlaybackTime: TimeInterval = 0
    @Published var recordingDuration: TimeInterval = 0

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var recordingTimer: Timer?
    private var playbackTimer: Timer?
    private var maxDuration: TimeInterval = 10

    private var currentFileURL: URL?
    var onRecordingComplete: ((URL, TimeInterval) -> Void)?

    func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? session.setActive(true)
    }

    func startRecording(to directory: URL) {
        configureSession()

        let fileName = "soundprint_\(UUID().uuidString.prefix(8)).m4a"
        let fileURL = directory.appendingPathComponent(fileName)
        currentFileURL = fileURL

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        guard let newRecorder = try? AVAudioRecorder(url: fileURL, settings: settings) else { return }
        recorder = newRecorder
        recorder?.record()

        isRecording = true
        recordingProgress = 0
        recordingDuration = 0

        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.recordingDuration += 0.05
                self.recordingProgress = min(self.recordingDuration / self.maxDuration, 1.0)

                if self.recordingDuration >= self.maxDuration {
                    self.finishRecording()
                }
            }
        }
    }

    func cancelRecording() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        recorder?.stop()
        recorder?.deleteRecording()
        recorder = nil
        isRecording = false
        recordingProgress = 0
        recordingDuration = 0
        currentFileURL = nil
    }

    func finishRecording() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        recorder?.stop()
        recorder = nil
        isRecording = false

        let finalDuration = min(recordingDuration, maxDuration)
        if let url = currentFileURL {
            onRecordingComplete?(url, finalDuration)
        }
    }

    func play(url: URL) {
        stopPlayback()
        configureSession()

        guard let newPlayer = try? AVAudioPlayer(contentsOf: url) else { return }
        player = newPlayer
        player?.play()
        isPlaying = true
        playbackProgress = 0
        currentPlaybackTime = 0

        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let player = self.player else { return }
                self.currentPlaybackTime = player.currentTime
                self.playbackProgress = player.duration > 0 ? player.currentTime / player.duration : 0

                if !player.isPlaying {
                    self.stopPlayback()
                }
            }
        }
    }

    func stopPlayback() {
        playbackTimer?.invalidate()
        playbackTimer = nil
        player?.stop()
        player = nil
        isPlaying = false
        playbackProgress = 0
        currentPlaybackTime = 0
    }

    func togglePlayback(url: URL) {
        if isPlaying {
            stopPlayback()
        } else {
            play(url: url)
        }
    }
}
