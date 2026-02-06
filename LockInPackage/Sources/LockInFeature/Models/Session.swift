import Foundation

// MARK: - Session Stats (local tracking state)

public struct SessionStats: Sendable {
    public var elapsedTime: TimeInterval = 0
    public var steps: Int = 0
    public var distance: Double = 0 // miles
    public var currentPace: Double = 0 // minutes per mile

    public init() {}

    public var distanceFormatted: String {
        String(format: "%.2f", distance)
    }

    public var paceFormatted: String {
        guard currentPace > 0, currentPace.isFinite else { return "--:--" }
        let totalSeconds = Int(currentPace * 60)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - GPS Sample (sent to backend)

public struct GPSSample: Codable, Sendable {
    public let latitude: Double
    public let longitude: Double
    public let speed: Double?
    public let heading: Double?
    public let horizontalAccuracy: Double?
    public let verticalAccuracy: Double?
    public let timestamp: String

    public init(
        latitude: Double,
        longitude: Double,
        speed: Double?,
        heading: Double?,
        horizontalAccuracy: Double?,
        verticalAccuracy: Double?,
        timestamp: Date
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.speed = speed
        self.heading = heading
        self.horizontalAccuracy = horizontalAccuracy
        self.verticalAccuracy = verticalAccuracy
        self.timestamp = ISO8601DateFormatter().string(from: timestamp)
    }
}

// MARK: - Motion Sample (sent to backend)

public struct MotionSample: Codable, Sendable {
    public let accelerationX: Double
    public let accelerationY: Double
    public let accelerationZ: Double
    public let rotationX: Double
    public let rotationY: Double
    public let rotationZ: Double
    public let timestamp: String

    public init(
        accelerationX: Double,
        accelerationY: Double,
        accelerationZ: Double,
        rotationX: Double,
        rotationY: Double,
        rotationZ: Double,
        timestamp: Date
    ) {
        self.accelerationX = accelerationX
        self.accelerationY = accelerationY
        self.accelerationZ = accelerationZ
        self.rotationX = rotationX
        self.rotationY = rotationY
        self.rotationZ = rotationZ
        self.timestamp = ISO8601DateFormatter().string(from: timestamp)
    }
}
