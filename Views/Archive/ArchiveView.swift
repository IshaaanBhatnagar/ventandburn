import SwiftUI

struct ArchiveView: View {
    // Sample grouped recordings
    private let recordings = [
        ("Today", [
            RecordingItem(time: "10:05 PM", duration: "2:34", mood: .calm)
        ]),
        ("Yesterday", [
            RecordingItem(time: "9:32 PM", duration: "1:45", mood: .happy),
            RecordingItem(time: "2:15 PM", duration: "3:12", mood: .neutral),
            RecordingItem(time: "8:00 AM", duration: "4:21", mood: .angry)
        ]),
        ("Feb 9", [
            RecordingItem(time: "8:20 PM", duration: "2:08", mood: .calm)
        ])
    ]

    // Track which recording is currently playing
    @State private var playingRecordingId: UUID? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header with smoke icon
                HStack(spacing: 12) {
                    Text("Archive")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.ventTextPrimary)

                    // Small ash/smoke indicator
                    AshIcon()
                        .frame(width: 20, height: 20)
                        .foregroundColor(.ventTextTertiary.opacity(0.6))
                }

                // Subtitle
                Text("Your burned vents, transformed to ash")
                    .font(.system(size: 13))
                    .foregroundColor(.ventTextTertiary)
                    .padding(.top, -16)

                ForEach(Array(recordings.enumerated()), id: \.1.0) { index, group in
                    VStack(alignment: .leading, spacing: 12) {
                        // Section header with ember dot
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color.ventFlame.opacity(0.6))
                                .frame(width: 6, height: 6)
                                .shadow(color: Color.ventFlame.opacity(0.5), radius: 4)

                            Text(group.0.uppercased())
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.ventTextWarm.opacity(0.7))
                                .tracking(1.5)
                        }

                        ForEach(group.1) { recording in
                            RecordingCard(
                                recording: recording,
                                isRecent: index == 0,
                                isPlaying: playingRecordingId == recording.id,
                                onPlayTap: {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        if playingRecordingId == recording.id {
                                            playingRecordingId = nil
                                        } else {
                                            playingRecordingId = recording.id
                                        }
                                    }
                                }
                            )
                        }
                    }
                }

                // Bottom padding for tab bar
                Spacer().frame(height: 80)
            }
            .padding(20)
        }
        .background(
            ZStack {
                Color(hex: "#1a1410")

                // Top warm glow
                VStack {
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#B43C14").opacity(0.06),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 300
                            )
                        )
                        .frame(height: 300)
                        .offset(y: -100)
                    Spacer()
                }

                // Bottom ember glow
                VStack {
                    Spacer()
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#B43C14").opacity(0.15),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(height: 200)
                        .offset(y: 100)
                }
            }
            .ignoresSafeArea()
        )
    }
}

// Ash/smoke icon for archive header
struct AshIcon: View {
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24

            // Three rising smoke wisps
            var path1 = Path()
            path1.move(to: CGPoint(x: 8 * scale, y: 20 * scale))
            path1.addQuadCurve(
                to: CGPoint(x: 6 * scale, y: 10 * scale),
                control: CGPoint(x: 4 * scale, y: 15 * scale)
            )
            path1.addQuadCurve(
                to: CGPoint(x: 8 * scale, y: 4 * scale),
                control: CGPoint(x: 10 * scale, y: 7 * scale)
            )
            context.stroke(path1, with: .foreground, lineWidth: 1.5)

            var path2 = Path()
            path2.move(to: CGPoint(x: 12 * scale, y: 22 * scale))
            path2.addQuadCurve(
                to: CGPoint(x: 14 * scale, y: 12 * scale),
                control: CGPoint(x: 16 * scale, y: 17 * scale)
            )
            path2.addQuadCurve(
                to: CGPoint(x: 12 * scale, y: 4 * scale),
                control: CGPoint(x: 10 * scale, y: 8 * scale)
            )
            context.stroke(path2, with: .foreground, lineWidth: 1.5)

            var path3 = Path()
            path3.move(to: CGPoint(x: 16 * scale, y: 20 * scale))
            path3.addQuadCurve(
                to: CGPoint(x: 18 * scale, y: 12 * scale),
                control: CGPoint(x: 20 * scale, y: 16 * scale)
            )
            path3.addQuadCurve(
                to: CGPoint(x: 16 * scale, y: 6 * scale),
                control: CGPoint(x: 14 * scale, y: 9 * scale)
            )
            context.stroke(path3, with: .foreground, lineWidth: 1.5)
        }
    }
}

// MARK: - Recording Item
struct RecordingItem: Identifiable {
    let id = UUID()
    let time: String
    let duration: String
    let mood: Mood
}

// MARK: - Recording Card
struct RecordingCard: View {
    let recording: RecordingItem
    let isRecent: Bool
    let isPlaying: Bool
    let onPlayTap: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            // Glowing mood orb
            ZStack {
                // Outer glow
                Circle()
                    .fill(recording.mood.color.opacity(0.25))
                    .frame(width: 48, height: 48)
                    .blur(radius: 6)

                // Main orb with gradient
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                recording.mood.color.opacity(0.9),
                                recording.mood.color
                            ],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 20
                        )
                    )
                    .frame(width: 40, height: 40)
                    .shadow(color: recording.mood.color.opacity(0.5), radius: 8)

                // Small ash particle overlay (burned indicator)
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 8, height: 8)
                    .offset(x: 10, y: -10)
            }

            // Info
            VStack(alignment: .leading, spacing: 3) {
                Text(recording.time)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.ventTextPrimary)

                HStack(spacing: 6) {
                    // Duration with subtle icon
                    HStack(spacing: 3) {
                        Image(systemName: "waveform")
                            .font(.system(size: 9))
                            .foregroundColor(.ventTextTertiary)
                        Text(recording.duration)
                            .font(.system(size: 12))
                            .foregroundColor(.ventTextTertiary)
                    }

                    Text("•")
                        .foregroundColor(.ventTextTertiary.opacity(0.5))

                    // Mood with colored text
                    Text(recording.mood.displayName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(recording.mood.color.opacity(0.8))
                }
            }

            Spacer()

            // Ember-styled play button
            Button(action: onPlayTap) {
                ZStack {
                    // Background with warm tint
                    Circle()
                        .fill(
                            isPlaying
                                ? Color.ventFlame.opacity(0.25)
                                : Color.ventFlame.opacity(0.08)
                        )
                        .frame(width: 40, height: 40)

                    // Border
                    Circle()
                        .stroke(
                            isPlaying
                                ? Color.ventFlame.opacity(0.5)
                                : Color.ventFlame.opacity(0.2),
                            lineWidth: 1
                        )
                        .frame(width: 40, height: 40)

                    // Icon
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 13))
                        .foregroundColor(isPlaying ? .ventFlame : .ventTextWarm.opacity(0.8))
                        .offset(x: isPlaying ? 0 : 1)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.ventSurface)

                // Animated waveform when playing
                if isPlaying {
                    AnimatedWaveform(color: recording.mood.color)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [
                                isPlaying ? recording.mood.color.opacity(0.3) : (isRecent ? Color.ventFlame.opacity(0.2) : Color.ventBorder),
                                Color.ventBorder
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        )
        .shadow(color: isPlaying ? recording.mood.color.opacity(0.15) : (isRecent ? Color.ventFlame.opacity(0.08) : .clear), radius: 12, y: 4)
    }
}

// MARK: - Animated Waveform
struct AnimatedWaveform: View {
    let color: Color
    @State private var phase: CGFloat = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05)) { timeline in
            Canvas { context, size in
                let barCount = 40
                let barWidth: CGFloat = 3
                let spacing: CGFloat = size.width / CGFloat(barCount)
                let maxHeight: CGFloat = size.height * 0.6
                let time = timeline.date.timeIntervalSinceReferenceDate

                for i in 0..<barCount {
                    let x = CGFloat(i) * spacing + spacing / 2

                    // Create organic wave pattern
                    let wave1 = sin(Double(i) * 0.3 + time * 3) * 0.5 + 0.5
                    let wave2 = sin(Double(i) * 0.5 + time * 2.5 + 1) * 0.3 + 0.5
                    let wave3 = sin(Double(i) * 0.2 + time * 4) * 0.2 + 0.5

                    let heightMultiplier = (wave1 + wave2 + wave3) / 3
                    let barHeight = max(4, maxHeight * CGFloat(heightMultiplier) * 0.4)

                    let rect = CGRect(
                        x: x - barWidth / 2,
                        y: (size.height - barHeight) / 2,
                        width: barWidth,
                        height: barHeight
                    )

                    let path = Path(roundedRect: rect, cornerRadius: barWidth / 2)
                    context.fill(path, with: .color(color.opacity(0.08 + heightMultiplier * 0.07)))
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ArchiveView()
}
