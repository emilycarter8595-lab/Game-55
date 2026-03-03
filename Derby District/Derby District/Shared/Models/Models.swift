import Foundation

struct Soundprint: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var note: String
    var audioFileName: String
    var imageName: String?
    var duration: TimeInterval
    var timestamp: Date
    var locationName: String
    var latitude: Double?
    var longitude: Double?

    init(
        id: UUID = UUID(),
        title: String = "",
        note: String = "",
        audioFileName: String = "",
        imageName: String? = nil,
        duration: TimeInterval = 0,
        timestamp: Date = Date(),
        locationName: String = "",
        latitude: Double? = nil,
        longitude: Double? = nil
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.audioFileName = audioFileName
        self.imageName = imageName
        self.duration = duration
        self.timestamp = timestamp
        self.locationName = locationName
        self.latitude = latitude
        self.longitude = longitude
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        return formatter.string(from: timestamp)
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}
