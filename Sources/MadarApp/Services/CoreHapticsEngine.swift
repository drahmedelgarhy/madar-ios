import CoreHaptics
import UIKit

@MainActor
final class CoreHapticsEngine {
    static let shared = CoreHapticsEngine()

    private var engine: CHHapticEngine?

    private init() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            let hapticEngine = try CHHapticEngine()
            hapticEngine.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
            try hapticEngine.start()
            self.engine = hapticEngine
        } catch {
            self.engine = nil
        }
    }

    func playBreathCue(intensity: Float = 0.65, sharpness: Float = 0.35, duration: TimeInterval = 0.45) {
        if let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            let intensityParam = CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity)
            let sharpnessParam = CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [intensityParam, sharpnessParam],
                relativeTime: 0,
                duration: duration
            )
            if let pattern = try? CHHapticPattern(events: [event], parameters: []),
               let player = try? engine.makePlayer(with: pattern) {
                try? engine.start()
                try? player.start(atTime: 0)
                return
            }
        }
        let fallback = UIImpactFeedbackGenerator(style: .soft)
        fallback.impactOccurred()
    }

    func playSuccessTap() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    func playLightTap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}
