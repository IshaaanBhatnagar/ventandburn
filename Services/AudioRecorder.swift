import Foundation
import AVFoundation

@Observable
class AudioRecorder {
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?

    var isRecording = false
    var isPlaying = false
    var recordingURL: URL?
    var recordingDuration: TimeInterval = 0

    private var timer: Timer?

    // MARK: - Recording
    func startRecording() async throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default)
        try session.setActive(true)

        let fileName = "\(UUID().uuidString).m4a"
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        recordingURL = documentsPath.appendingPathComponent(fileName)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        audioRecorder = try AVAudioRecorder(url: recordingURL!, settings: settings)
        audioRecorder?.record()
        isRecording = true
        recordingDuration = 0

        // Start timer for duration
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.recordingDuration += 1
        }
    }

    func stopRecording() -> URL? {
        audioRecorder?.stop()
        isRecording = false
        timer?.invalidate()
        timer = nil
        return recordingURL
    }

    func cancelRecording() {
        audioRecorder?.stop()
        isRecording = false
        timer?.invalidate()
        timer = nil

        // Delete the file
        if let url = recordingURL {
            try? FileManager.default.removeItem(at: url)
        }
        recordingURL = nil
        recordingDuration = 0
    }

    // MARK: - Playback
    func play(url: URL) throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default)
        try session.setActive(true)

        audioPlayer = try AVAudioPlayer(contentsOf: url)
        audioPlayer?.play()
        isPlaying = true
    }

    func stopPlaying() {
        audioPlayer?.stop()
        isPlaying = false
    }

    // MARK: - Permissions
    func requestPermission() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }
}
