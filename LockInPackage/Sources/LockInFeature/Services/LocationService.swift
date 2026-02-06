import CoreLocation
import Foundation

/// Tracks GPS location during active sessions.
@MainActor @Observable
public final class LocationService: NSObject, @preconcurrency CLLocationManagerDelegate {
    public private(set) var isTracking = false
    public private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    public private(set) var samples: [GPSSample] = []
    public private(set) var totalDistance: Double = 0 // meters
    public private(set) var currentSpeed: Double = 0 // m/s

    private let manager = CLLocationManager()
    private var lastLocation: CLLocation?

    public override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5 // meters
        authorizationStatus = manager.authorizationStatus
    }

    // MARK: - Public API

    public func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    public var hasPermission: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    public func startTracking() {
        guard hasPermission else { return }
        samples = []
        totalDistance = 0
        currentSpeed = 0
        lastLocation = nil
        isTracking = true

        // Enable background updates only when starting a session
        manager.allowsBackgroundLocationUpdates = true
        manager.pausesLocationUpdatesAutomatically = false
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
    }

    public func stopTracking() {
        isTracking = false
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        lastLocation = nil
    }

    public var distanceInMiles: Double {
        totalDistance * 0.000621371
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated public func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        Task { @MainActor in
            for location in locations {
                guard location.horizontalAccuracy >= 0,
                      location.horizontalAccuracy < 50 else { continue }

                if let last = lastLocation {
                    totalDistance += location.distance(from: last)
                }
                lastLocation = location
                currentSpeed = max(0, location.speed)

                let sample = GPSSample(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude,
                    speed: location.speed,
                    heading: location.course,
                    horizontalAccuracy: location.horizontalAccuracy,
                    verticalAccuracy: location.verticalAccuracy,
                    timestamp: location.timestamp
                )
                samples.append(sample)
            }
        }
    }

    nonisolated public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            authorizationStatus = status
        }
    }

    nonisolated public func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        // Location errors are expected in some scenarios (e.g., indoor)
        // We silently continue tracking
    }
}
