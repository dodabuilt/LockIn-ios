import Foundation

/// Manages active session tracking — timer, location, motion.
/// In mock mode, simulates realistic step/distance/pace data.
@MainActor @Observable
public final class SessionViewModel {
    // MARK: - State

    public var isSessionActive = false
    public var stats = SessionStats()
    public var errorMessage: String?

    private let locationService: LocationService
    private let motionService: MotionService
    private var timerTask: Task<Void, Never>?
    private var sessionStartTime: Date?

    // Mock simulation state
    private var mockStepAccumulator: Double = 0
    private var mockDistanceAccumulator: Double = 0

    public init(locationService: LocationService, motionService: MotionService) {
        self.locationService = locationService
        self.motionService = motionService
    }

    // MARK: - Session Control

    public func startSession() {
        guard !isSessionActive else { return }

        // Skip permission check in mock mode
        if !AppEnvironment.isMockMode {
            if !locationService.hasPermission {
                locationService.requestPermission()
                errorMessage = "Location permission required to track your session."
                return
            }
        }

        isSessionActive = true
        sessionStartTime = Date()
        stats = SessionStats()
        errorMessage = nil
        mockStepAccumulator = 0
        mockDistanceAccumulator = 0

        if !AppEnvironment.isMockMode {
            locationService.startTracking()
            motionService.startTracking()
        }

        // Start timer
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, self.isSessionActive else { break }
                self.updateStats()
            }
        }
    }

    public func stopSession() {
        guard isSessionActive else { return }

        isSessionActive = false
        timerTask?.cancel()
        timerTask = nil

        // Final stats update
        updateStats()

        if !AppEnvironment.isMockMode {
            locationService.stopTracking()
            motionService.stopTracking()
        }

        // TODO: Send session data to backend
        // - GPS samples from locationService.samples
        // - Motion samples from motionService.motionSamples
        // - Session stats (duration, steps, distance)

        sessionStartTime = nil
    }

    // MARK: - Permissions

    public var hasLocationPermission: Bool {
        AppEnvironment.isMockMode ? true : locationService.hasPermission
    }

    public func requestLocationPermission() {
        locationService.requestPermission()
    }

    // MARK: - Private

    private func updateStats() {
        guard let startTime = sessionStartTime else { return }

        stats.elapsedTime = Date().timeIntervalSince(startTime)

        if AppEnvironment.isMockMode {
            updateMockStats()
        } else {
            stats.steps = motionService.steps
            stats.distance = motionService.distanceInMiles
            stats.currentPace = motionService.paceMinutesPerMile
        }
    }

    /// Simulates realistic walking/running data.
    /// Walking: ~100 steps/min, ~3 mph, ~20 min/mile pace
    /// Running: ~160 steps/min, ~6 mph, ~10 min/mile pace
    private func updateMockStats() {
        // Simulate steps (with slight randomness)
        let stepsPerSecond = Double.random(in: 1.4...1.9) // ~90-115 steps/min
        mockStepAccumulator += stepsPerSecond
        stats.steps = Int(mockStepAccumulator)

        // Simulate distance (walking ~3.1 mph = 0.000861 miles/sec)
        let milesPerSecond = Double.random(in: 0.0007...0.001)
        mockDistanceAccumulator += milesPerSecond
        stats.distance = mockDistanceAccumulator

        // Calculate pace (minutes per mile)
        if stats.distance > 0 {
            stats.currentPace = (stats.elapsedTime / 60.0) / stats.distance
        }
    }
}
