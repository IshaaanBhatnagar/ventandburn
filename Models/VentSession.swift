import Foundation
import SwiftData

@Model
final class VentSession {
    // MARK: - Properties
    var id: UUID
    var recordedAt: Date
    var duration: TimeInterval
    var moodRawValue: String
    var audioFileName: String?
    var transcript: String?
    var isTranscribed: Bool

    // MARK: - Computed Properties
    var mood: Mood {
        get { Mood(rawValue: moodRawValue) ?? .neutral }
        set { moodRawValue = newValue.rawValue }
    }

    var audioURL: URL? {
        guard let fileName = audioFileName else { return nil }
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: recordedAt)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: recordedAt)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(recordedAt)
    }

    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(recordedAt)
    }

    var dayOfMonth: Int {
        Calendar.current.component(.day, from: recordedAt)
    }

    // MARK: - Initialization
    init(
        id: UUID = UUID(),
        recordedAt: Date = Date(),
        duration: TimeInterval,
        mood: Mood,
        audioFileName: String? = nil,
        transcript: String? = nil,
        isTranscribed: Bool = false
    ) {
        self.id = id
        self.recordedAt = recordedAt
        self.duration = duration
        self.moodRawValue = mood.rawValue
        self.audioFileName = audioFileName
        self.transcript = transcript
        self.isTranscribed = isTranscribed
    }
}

// MARK: - Sample Data
extension VentSession {
    static var sampleSessions: [VentSession] {
        let calendar = Calendar.current
        let today = Date()

        return [
            VentSession(
                recordedAt: today,
                duration: 154,
                mood: .calm,
                transcript: "Just needed to let off some steam about work today..."
            ),
            VentSession(
                recordedAt: calendar.date(byAdding: .day, value: -1, to: today)!,
                duration: 105,
                mood: .happy,
                transcript: "Feeling grateful for the small wins today."
            ),
            VentSession(
                recordedAt: calendar.date(byAdding: .day, value: -1, to: today)!,
                duration: 192,
                mood: .neutral
            ),
            VentSession(
                recordedAt: calendar.date(byAdding: .day, value: -1, to: today)!,
                duration: 261,
                mood: .angry,
                transcript: "My boss really frustrated me in the meeting..."
            ),
            VentSession(
                recordedAt: calendar.date(byAdding: .day, value: -2, to: today)!,
                duration: 128,
                mood: .calm
            ),
            VentSession(
                recordedAt: calendar.date(byAdding: .day, value: -3, to: today)!,
                duration: 95,
                mood: .stressed,
                transcript: "Project deadline is killing me..."
            )
        ]
    }
}
