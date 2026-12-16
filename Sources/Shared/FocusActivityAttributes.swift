import ActivityKit
import Foundation

public struct FocusActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var endDate: Date
        public var phaseLabel: String
        public var progress: Double
        public var isPaused: Bool

        public init(
            endDate: Date,
            phaseLabel: String,
            progress: Double,
            isPaused: Bool = false
        ) {
            self.endDate = endDate
            self.phaseLabel = phaseLabel
            self.progress = progress
            self.isPaused = isPaused
        }
    }

    public var sessionTitle: String
    public var sessionType: String // "focus" or "breathing"
    public var totalSeconds: Int

    public init(sessionTitle: String, sessionType: String, totalSeconds: Int) {
        self.sessionTitle = sessionTitle
        self.sessionType = sessionType
        self.totalSeconds = totalSeconds
    }
}
