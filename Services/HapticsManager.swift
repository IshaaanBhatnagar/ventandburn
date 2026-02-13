import UIKit
import CoreHaptics

@Observable
class HapticsManager {
    static let shared = HapticsManager()

    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool = false

    init() {
        setupHaptics()
    }

    private func setupHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            supportsHaptics = false
            return
        }

        do {
            engine = try CHHapticEngine()
            try engine?.start()
            supportsHaptics = true

            engine?.resetHandler = { [weak self] in
                do {
                    try self?.engine?.start()
                } catch {
                    self?.supportsHaptics = false
                }
            }
        } catch {
            supportsHaptics = false
        }
    }

    // MARK: - Simple Haptics

    /// Light tap - for subtle feedback
    func lightTap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    /// Medium tap - for button presses
    func mediumTap() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    /// Heavy tap - for important actions
    func heavyTap() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }

    /// Soft tap - gentle feedback
    func softTap() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred()
    }

    /// Rigid tap - sharp feedback
    func rigidTap() {
        let generator = UIImpactFeedbackGenerator(style: .rigid)
        generator.impactOccurred()
    }

    /// Success notification
    func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    /// Warning notification
    func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }

    /// Error notification
    func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }

    /// Selection changed
    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    /// Very subtle tick - for ambient movement feedback
    func subtleTick() {
        guard supportsHaptics, let engine = engine else { return }

        do {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.15)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.1)

            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [intensity, sharpness],
                relativeTime: 0
            )

            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            // Silently fail - this is ambient feedback
        }
    }

    // MARK: - Custom Haptic Patterns

    /// Amoeba button press - organic feeling
    func amoebaPress() {
        guard supportsHaptics, let engine = engine else {
            mediumTap()
            return
        }

        do {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)

            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [intensity, sharpness],
                relativeTime: 0,
                duration: 0.15
            )

            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            mediumTap()
        }
    }

    /// Recording start - building intensity
    func recordingStart() {
        guard supportsHaptics, let engine = engine else {
            heavyTap()
            return
        }

        do {
            var events: [CHHapticEvent] = []

            // Build up pattern
            for i in 0..<3 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(i + 1) * 0.3)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)

                let event = CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [intensity, sharpness],
                    relativeTime: Double(i) * 0.1
                )
                events.append(event)
            }

            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            heavyTap()
        }
    }

    /// Recording stop - descending pattern
    func recordingStop() {
        guard supportsHaptics, let engine = engine else {
            mediumTap()
            return
        }

        do {
            var events: [CHHapticEvent] = []

            // Wind down pattern
            for i in 0..<2 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8 - Float(i) * 0.3)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4)

                let event = CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [intensity, sharpness],
                    relativeTime: Double(i) * 0.12
                )
                events.append(event)
            }

            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            mediumTap()
        }
    }

    /// Mood selection - satisfying pop
    func moodSelect() {
        guard supportsHaptics, let engine = engine else {
            success()
            return
        }

        do {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.9)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)

            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [intensity, sharpness],
                relativeTime: 0
            )

            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            success()
        }
    }

    /// Burn animation - gentle pulsing fade
    func burnPulse() {
        guard supportsHaptics, let engine = engine else {
            softTap()
            return
        }

        do {
            var events: [CHHapticEvent] = []

            // Gentle pulsing pattern
            for i in 0..<5 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3 - Float(i) * 0.05)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)

                let event = CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [intensity, sharpness],
                    relativeTime: Double(i) * 0.5
                )
                events.append(event)
            }

            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            softTap()
        }
    }

    /// Streak celebration - exciting pattern
    func streakCelebration() {
        guard supportsHaptics, let engine = engine else {
            success()
            return
        }

        do {
            var events: [CHHapticEvent] = []

            // Exciting celebration pattern
            let times: [Double] = [0, 0.1, 0.2, 0.35, 0.5]
            let intensities: [Float] = [0.6, 0.8, 1.0, 0.7, 0.5]

            for (index, time) in times.enumerated() {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: intensities[index])
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.7)

                let event = CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [intensity, sharpness],
                    relativeTime: time
                )
                events.append(event)
            }

            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            success()
        }
    }
}
