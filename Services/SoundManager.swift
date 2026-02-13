import AVFoundation
import AudioToolbox

@Observable
class SoundManager {
    static let shared = SoundManager()

    private var audioPlayers: [String: AVAudioPlayer] = [:]
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?

    var isSoundEnabled: Bool = true
    var volume: Float = 0.7

    init() {
        setupAudioSession()
        setupAudioEngine()
    }

    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let engine = audioEngine, let player = playerNode else { return }

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)

        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    // MARK: - System Sounds (always available, no files needed)

    /// Tap sound - system click
    func playTap() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1104) // Tock sound
    }

    /// Button press - soft pop
    func playButtonPress() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1306) // Begin recording sound
    }

    /// Success sound
    func playSuccess() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1001) // Mail sent
    }

    /// Gentle whoosh
    func playWhoosh() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1004) // Mail received
    }

    // MARK: - Synthesized Sounds (generated programmatically)

    /// Generate and play a soft ember crackle using synthesis
    func playEmberCrackle() {
        guard isSoundEnabled else { return }
        // Use a subtle system sound as placeholder
        AudioServicesPlaySystemSound(1103) // Subtle tock
    }

    /// Generate recording start sound
    func playRecordingStart() {
        guard isSoundEnabled else { return }
        // Quick ascending tone
        playToneSequence(frequencies: [330, 440, 550], duration: 0.08)
    }

    /// Generate recording stop sound
    func playRecordingStop() {
        guard isSoundEnabled else { return }
        // Quick descending tone
        playToneSequence(frequencies: [550, 440, 330], duration: 0.08)
    }

    /// Mood selection sound - satisfying pop
    func playMoodSelect() {
        guard isSoundEnabled else { return }
        playTone(frequency: 880, duration: 0.1, volume: 0.4)
    }

    /// Burn/release sound - gentle fade
    func playBurnRelease() {
        guard isSoundEnabled else { return }
        // Soft descending tone
        playToneSequence(frequencies: [660, 550, 440, 330], duration: 0.3)
    }

    /// Cancel sound
    func playCancel() {
        guard isSoundEnabled else { return }
        playTone(frequency: 220, duration: 0.15, volume: 0.3)
    }

    // MARK: - Tone Generator

    private func playTone(frequency: Double, duration: Double, volume: Float = 0.5) {
        guard let engine = audioEngine, let player = playerNode else { return }

        let sampleRate = engine.mainMixerNode.outputFormat(forBus: 0).sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(
            pcmFormat: engine.mainMixerNode.outputFormat(forBus: 0),
            frameCapacity: frameCount
        ) else { return }

        buffer.frameLength = frameCount

        let channels = Int(buffer.format.channelCount)
        let omega = 2.0 * Double.pi * frequency / sampleRate

        for frame in 0..<Int(frameCount) {
            let value = Float(sin(omega * Double(frame))) * volume * self.volume

            // Apply envelope (fade in/out)
            let envelope: Float
            let fadeFrames = Int(sampleRate * 0.02) // 20ms fade
            if frame < fadeFrames {
                envelope = Float(frame) / Float(fadeFrames)
            } else if frame > Int(frameCount) - fadeFrames {
                envelope = Float(Int(frameCount) - frame) / Float(fadeFrames)
            } else {
                envelope = 1.0
            }

            for channel in 0..<channels {
                buffer.floatChannelData?[channel][frame] = value * envelope
            }
        }

        player.scheduleBuffer(buffer, completionHandler: nil)

        if !player.isPlaying {
            player.play()
        }
    }

    private func playToneSequence(frequencies: [Double], duration: Double) {
        for (index, freq) in frequencies.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + duration * Double(index)) {
                self.playTone(frequency: freq, duration: duration, volume: 0.3)
            }
        }
    }

    // MARK: - Mood-specific sounds

    func playSoundForMood(_ mood: String) {
        guard isSoundEnabled else { return }

        switch mood.lowercased() {
        case "angry":
            playTone(frequency: 220, duration: 0.15, volume: 0.5)
        case "stressed":
            playTone(frequency: 330, duration: 0.12, volume: 0.45)
        case "neutral":
            playTone(frequency: 440, duration: 0.1, volume: 0.4)
        case "calm":
            playTone(frequency: 550, duration: 0.12, volume: 0.35)
        case "happy":
            playTone(frequency: 660, duration: 0.1, volume: 0.4)
        default:
            playTone(frequency: 440, duration: 0.1, volume: 0.4)
        }
    }
}
