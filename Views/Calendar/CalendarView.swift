import SwiftUI

struct CalendarView: View {
    @State private var currentMonth = Date()

    private let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Month Header
                HStack {
                    Text(monthYearString)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.ventTextPrimary)

                    Spacer()

                    HStack(spacing: 8) {
                        Button(action: previousMonth) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.ventTextWarm.opacity(0.7))
                                .padding(10)
                                .background(
                                    Circle()
                                        .fill(Color.ventFlame.opacity(0.08))
                                )
                                .overlay(
                                    Circle()
                                        .stroke(Color.ventFlame.opacity(0.15), lineWidth: 1)
                                )
                        }

                        Button(action: nextMonth) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.ventTextWarm.opacity(0.7))
                                .padding(10)
                                .background(
                                    Circle()
                                        .fill(Color.ventFlame.opacity(0.08))
                                )
                                .overlay(
                                    Circle()
                                        .stroke(Color.ventFlame.opacity(0.15), lineWidth: 1)
                                )
                        }
                    }
                }

                // Weekday Headers
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.ventTextTertiary)
                            .frame(height: 30)
                    }
                }

                // Calendar Grid
                LazyVGrid(columns: columns, spacing: 4) {
                    // Empty cells for offset
                    ForEach(0..<firstWeekdayOffset, id: \.self) { _ in
                        Color.clear.frame(height: 48)
                    }

                    // Day cells
                    ForEach(1...daysInMonth, id: \.self) { day in
                        DayCell(
                            day: day,
                            isToday: isToday(day),
                            isMissed: isMissed(day),
                            moods: moodsForDay(day)
                        )
                    }
                }

                // Stats Card
                StatsCard()

                // Inspirational Quote
                InspirationCard()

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
                                    Color(hex: "#B43C14").opacity(0.08),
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

    // MARK: - Computed Properties
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }

    private var firstWeekdayOffset: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        let firstDay = calendar.date(from: components)!
        return calendar.component(.weekday, from: firstDay) - 1
    }

    private var daysInMonth: Int {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        return range.count
    }

    private func isToday(_ day: Int) -> Bool {
        let calendar = Calendar.current
        let today = Date()
        return calendar.component(.day, from: today) == day &&
               calendar.isDate(currentMonth, equalTo: today, toGranularity: .month)
    }

    private func isMissed(_ day: Int) -> Bool {
        // Placeholder: days 1, 2, 4 are missed
        let missedDays = [1, 2, 4]
        let today = Calendar.current.component(.day, from: Date())
        return missedDays.contains(day) && day < today
    }

    private func moodsForDay(_ day: Int) -> [Mood] {
        // Placeholder mood data
        let moodData: [Int: [Mood]] = [
            3: [.angry],
            5: [.stressed],
            6: [.angry, .stressed],
            7: [.neutral],
            8: [.stressed, .calm],
            9: [.calm],
            10: [.angry, .neutral, .happy],
            11: [.calm]
        ]
        return moodData[day] ?? []
    }

    private func previousMonth() {
        withAnimation(.spring(response: 0.3)) {
            currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth)!
        }
    }

    private func nextMonth() {
        withAnimation(.spring(response: 0.3)) {
            currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth)!
        }
    }
}

// MARK: - Day Cell
struct DayCell: View {
    let day: Int
    let isToday: Bool
    let isMissed: Bool
    let moods: [Mood]

    var body: some View {
        VStack(spacing: 4) {
            Text("\(day)")
                .font(.system(size: 14, weight: isToday ? .bold : .medium))
                .foregroundColor(textColor)

            if !moods.isEmpty {
                HStack(spacing: 2) {
                    ForEach(moods.prefix(3), id: \.self) { mood in
                        // Glowing mood orbs
                        Circle()
                            .fill(mood.color)
                            .frame(width: 6, height: 6)
                            .shadow(color: mood.color.opacity(0.6), radius: 3, x: 0, y: 0)
                    }
                }
            } else if isMissed {
                // Shield/frozen indicator with warmer ice-blue
                ShieldIcon()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(hex: "#7BA3C9").opacity(0.6))
            }
        }
        .frame(height: 48)
        .frame(maxWidth: .infinity)
        .background(backgroundColor)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(borderColor, lineWidth: isToday ? 1.5 : 0)
        )
        .shadow(color: isToday ? Color.ventFlame.opacity(0.3) : .clear, radius: 8, x: 0, y: 0)
    }

    private var textColor: Color {
        if isToday {
            return Color(hex: "#FFB496")
        } else if isMissed {
            return Color(hex: "#7BA3C9").opacity(0.7)
        }
        return .ventTextSecondary
    }

    private var backgroundColor: Color {
        if isToday {
            return Color.ventFlame.opacity(0.18)
        } else if isMissed {
            return Color(hex: "#7BA3C9").opacity(0.08)
        }
        return .clear
    }

    private var borderColor: Color {
        if isToday {
            return Color.ventFlame.opacity(0.5)
        } else if isMissed {
            return Color(hex: "#7BA3C9").opacity(0.2)
        }
        return .clear
    }
}

// Shield icon for missed days
struct ShieldIcon: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let w = size.width
            let h = size.height
            path.move(to: CGPoint(x: w * 0.5, y: 0))
            path.addLine(to: CGPoint(x: w, y: h * 0.25))
            path.addLine(to: CGPoint(x: w, y: h * 0.6))
            path.addQuadCurve(to: CGPoint(x: w * 0.5, y: h), control: CGPoint(x: w * 0.9, y: h * 0.85))
            path.addQuadCurve(to: CGPoint(x: 0, y: h * 0.6), control: CGPoint(x: w * 0.1, y: h * 0.85))
            path.addLine(to: CGPoint(x: 0, y: h * 0.25))
            path.closeSubpath()
            context.stroke(path, with: .foreground, lineWidth: 1)
        }
    }
}

// MARK: - Stats Card
struct StatsCard: View {
    var body: some View {
        HStack(spacing: 0) {
            StatItem(value: "8", label: "Sessions", icon: nil)
                .frame(maxWidth: .infinity)

            // Divider
            Rectangle()
                .fill(Color.ventBorder)
                .frame(width: 1, height: 50)

            MoodStatItem(mood: .calm, label: "Avg Mood")
                .frame(maxWidth: .infinity)

            // Divider
            Rectangle()
                .fill(Color.ventBorder)
                .frame(width: 1, height: 50)

            StreakStatItem(value: 5, label: "Streak")
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.ventSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [Color.ventFlame.opacity(0.2), Color.ventBorder],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

struct StatItem: View {
    let value: String
    let label: String
    let icon: String?

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(.ventFlame)
                }
                Text(value)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.ventTextPrimary)
            }

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.ventTextTertiary)
        }
    }
}

// Mood stat with visual orb instead of emoji
struct MoodStatItem: View {
    let mood: Mood
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Outer glow
                Circle()
                    .fill(mood.color.opacity(0.3))
                    .frame(width: 32, height: 32)
                    .blur(radius: 4)

                // Inner orb
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [mood.color.opacity(0.9), mood.color],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 12
                        )
                    )
                    .frame(width: 22, height: 22)
                    .shadow(color: mood.color.opacity(0.5), radius: 4)
            }

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.ventTextTertiary)
        }
    }
}

// Streak stat with flame icon
struct StreakStatItem: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                // Mini flame icon
                MiniFlameIcon()
                    .frame(width: 18, height: 18)
                    .foregroundColor(.ventFlame)

                Text("\(value)")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.ventTextPrimary)
            }

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.ventTextTertiary)
        }
    }
}

// Mini flame for streak
struct MiniFlameIcon: View {
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24
            var path = Path()
            path.move(to: CGPoint(x: 12 * scale, y: 2 * scale))
            path.addCurve(
                to: CGPoint(x: 5 * scale, y: 14 * scale),
                control1: CGPoint(x: 12 * scale, y: 2 * scale),
                control2: CGPoint(x: 5 * scale, y: 9 * scale)
            )
            path.addCurve(
                to: CGPoint(x: 12 * scale, y: 21 * scale),
                control1: CGPoint(x: 5 * scale, y: 18 * scale),
                control2: CGPoint(x: 8 * scale, y: 21 * scale)
            )
            path.addCurve(
                to: CGPoint(x: 19 * scale, y: 14 * scale),
                control1: CGPoint(x: 16 * scale, y: 21 * scale),
                control2: CGPoint(x: 19 * scale, y: 18 * scale)
            )
            path.addCurve(
                to: CGPoint(x: 12 * scale, y: 2 * scale),
                control1: CGPoint(x: 19 * scale, y: 9 * scale),
                control2: CGPoint(x: 12 * scale, y: 2 * scale)
            )
            path.closeSubpath()
            context.fill(path, with: .foreground)
        }
    }
}

// MARK: - Inspirational Quotes Card
struct InspirationCard: View {
    private let quotes: [(text: String, author: String)] = [
        ("Peace comes from within.", "Buddha"),
        ("Letting go gives us freedom.", "Thich Nhat Hanh"),
        ("This too shall pass.", "Persian Proverb"),
        ("The wound is the place where the light enters you.", "Rumi"),
        ("What we resist, persists.", "Carl Jung"),
        ("Feelings are just visitors, let them come and go.", "Mooji"),
        ("You don't have to control your thoughts. You just have to stop letting them control you.", "Dan Millman"),
        ("The greatest glory in living lies not in never falling, but in rising every time we fall.", "Nelson Mandela"),
        ("In the middle of difficulty lies opportunity.", "Albert Einstein"),
        ("Be kind, for everyone you meet is fighting a hard battle.", "Plato")
    ]

    @State private var currentQuote: (text: String, author: String)

    init() {
        let randomQuote = quotes.randomElement() ?? quotes[0]
        _currentQuote = State(initialValue: randomQuote)
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("\"\(currentQuote.text)\"")
                .font(.system(size: 16, weight: .light))
                .italic()
                .foregroundColor(.ventTextSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Text("— \(currentQuote.author)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.ventTextTertiary)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.ventSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [Color.ventFlame.opacity(0.15), Color.ventBorder, Color.ventFlame.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

// MARK: - Preview
#Preview {
    CalendarView()
}
