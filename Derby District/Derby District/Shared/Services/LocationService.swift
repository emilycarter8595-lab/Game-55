import CoreLocation
import Combine

@MainActor
final class LocationService: NSObject, ObservableObject {

    @Published var currentCity: String = "Unknown"
    @Published var latitude: Double?
    @Published var longitude: Double?

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var hasResolved = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestLocation() {
        let status = manager.authorizationStatus
        if status == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    private func reverseGeocode(_ location: CLLocation) {
        guard !hasResolved else { return }
        hasResolved = true

        geocoder.reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "en")) { [weak self] placemarks, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if let placemark = placemarks?.first {
                    let city = placemark.locality ?? ""
                    let country = placemark.country ?? ""
                    if !city.isEmpty && !country.isEmpty {
                        self.currentCity = "\(city), \(country)"
                    } else if !city.isEmpty {
                        self.currentCity = city
                    } else if !country.isEmpty {
                        self.currentCity = country
                    }
                }
            }
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.latitude = location.coordinate.latitude
            self.longitude = location.coordinate.longitude
            self.reverseGeocode(location)
            self.manager.stopUpdatingLocation()
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
