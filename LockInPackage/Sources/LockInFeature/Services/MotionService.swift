import CoreMotion
import Foundation

/// Tracks pedometer (steps/distance) and device motion during sessions.
@MainActor @Observable
public final class MotionService {
    public private(set) var steps: Int = 0
    public private(set) var pedometerDistance: Double = 0 // meters
    public private(set) var currentPace: Double = 0 // seconds per meter
    public private(set) var isTracking = false
    public private(set) var motionSamples: [MotionSample] = []

    private let pedometer = CMPedometer()
    private let motionManager = CMMotionManager()
    private var sessionStartDate: Date?

    public init() {}

    // MARK: - Pedometer

    public static var isPedometerAvailable: Bool {
        CMPedometer.isStepCountingAvailable()
    }

    public func startTracking() {
        guard Self.isPedometerAvailable else { return }

        steps = 0
        pedometerDistance = 0
        currentPace = 0
        motionSamples = []
        isTracking = true

        let startDate = Date()
        sessionStartDate = startDate

        // Start pedometer updates
        pedometer.startUpdates(from: startDate) { [weak self] data, _ in
            guard let data else { return }
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.steps = data.numberOfSteps.intValue
                if let distance = data.distance {
                    self.pedometerDistance = distance.doubleValue
                }
                if let pace = data.currentPace {
                    self.currentPace = pace.doubleValue
                }
            }
        }

        // Start device motion for fraud verification
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = AppConstants.motionUpdateInterval
            motionManager.startDeviceMotionUpdates(to: .init()) { [weak self] motion, _ in
                guard let motion else { return }
                let sample = MotionSample(
                    accelerationX: motion.userAcceleration.x,
                    accelerationY: motion.userAcceleration.y,
                    accelerationZ: motion.userAcceleration.z,
                    rotationX: motion.rotationRate.x,
                    rotationY: motion.rotationRate.y,
                    rotationZ: motion.rotationRate.z,
                    timestamp: Date()
                )
                Task { @MainActor [weak self] in
                    self?.motionSamples.append(sample)
                }
            }
        }
    }

    public func stopTracking() {
        isTracking = false
        pedometer.stopUpdates()
        motionManager.stopDeviceMotionUpdates()
        sessionStartDate = nil
    }

    /// Pedometer distance converted to miles.
    public var distanceInMiles: Double {
        pedometerDistance * 0.000621371
    }

    /// Pace in minutes per mile.
    public var paceMinutesPerMile: Double {
        guard currentPace > 0 else { return 0 }
        // currentPace is seconds per meter, convert to minutes per mile
        return (currentPace * 1609.34) / 60.0
    }
}
