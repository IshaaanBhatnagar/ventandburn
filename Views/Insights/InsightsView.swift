import SwiftUI

struct InsightsView: View {
    @State private var selectedPeriod: InsightPeriod = .week

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                HStack(spacing: 10) {
                    Text("Insights")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.ventTextPrimary)

                    // Subtle sparkle icon
                    SparkleIcon()
                        .frame(width: 18, height: 18)
                        .foregroundColor(.ventFlame.opacity(0.6))
                }

                // Period tabs
                HStack(spacing: 10) {
                    ForEach(InsightPeriod.allCases) { period in
                        PeriodTab(
                            title: period.title,
                            isSelected: selectedPeriod == period
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                selectedPeriod = period
                            }
                        }
                    }
                    Spacer()
                }

                // Mood Journey Card
                InsightCard(title: "Your Mood Journey", icon: .flame) {
                    MoodTrendChart(moods: selectedPeriod.sampleMoods)

                    // Legend with glowing orbs
                    HStack(spacing: 14) {
                        ForEach(Mood.allCases) { mood in
                            HStack(spacing: 5) {
                                ZStack {
                                    Circle()
                                        .fill(mood.color.opacity(0.3))
                                        .frame(width: 12, height: 12)
                                        .blur(radius: 2)
                                    Circle()
                                        .fill(mood.color)
                                        .frame(width: 8, height: 8)
                                }
                                Text(mood.displayName)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.ventTextTertiary)
                            }
                        }
                    }
                    .padding(.top, 10)
                }

                // Reflect Back Card
                InsightCard(title: "Reflect Back", icon: .lightbulb) {
                    VStack(spacing: 0) {
                        ForEach(selectedPeriod.sampleBullets) { bullet in
                            InsightBullet(bullet: bullet)
                        }
                    }
                }

                // Disclaimer
                DisclaimerView()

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

// Sparkle icon for header
struct SparkleIcon: View {
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let r = min(size.width, size.height) / 2

            // Four-point star sparkle
            var path = Path()
            path.move(to: CGPoint(x: center.x, y: center.y - r))
            path.addQuadCurve(to: CGPoint(x: center.x + r, y: center.y), control: CGPoint(x: center.x + r * 0.2, y: center.y - r * 0.2))
            path.addQuadCurve(to: CGPoint(x: center.x, y: center.y + r), control: CGPoint(x: center.x + r * 0.2, y: center.y + r * 0.2))
            path.addQuadCurve(to: CGPoint(x: center.x - r, y: center.y), control: CGPoint(x: center.x - r * 0.2, y: center.y + r * 0.2))
            path.addQuadCurve(to: CGPoint(x: center.x, y: center.y - r), control: CGPoint(x: center.x - r * 0.2, y: center.y - r * 0.2))
            context.fill(path, with: .foreground)
        }
    }
}

// MARK: - Insight Period
enum InsightPeriod: String, CaseIterable, Identifiable {
    case week
    case month
    case year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: return "Week"
        case .month: return "Month"
        case .year: return "Year"
        }
    }

    var sampleMoods: [Mood] {
        switch self {
        case .week:
            return [.stressed, .angry, .stressed, .calm, .neutral, .happy, .calm]
        case .month:
            return [.angry, .stressed, .stressed, .neutral, .calm, .stressed, .angry, .calm, .happy, .calm, .neutral, .calm]
        case .year:
            return [.angry, .angry, .stressed, .stressed, .neutral, .neutral, .calm, .stressed, .calm, .happy, .calm, .happy]
        }
    }

    var sampleBullets: [InsightBulletData] {
        switch self {
        case .week:
            return [
                InsightBulletData(type: .person, text: "Mom was mentioned 5 times this week", highlight: "Mom", highlightValue: "5 times", meta: "Mostly on Monday & Tuesday"),
                InsightBulletData(type: .work, text: "Project deadline came up 7 times", highlight: "Project deadline", highlightValue: "7 times", meta: "Peak stress on Wednesday"),
                InsightBulletData(type: .trend, text: "Your mood shifted calmer towards the end", highlight: nil, highlightValue: nil, meta: "Thursday onwards showed improvement"),
                InsightBulletData(type: .question, text: "Sat & Sun had no vents — blissful weekend?", highlight: nil, highlightValue: nil, meta: "No sessions recorded"),
                InsightBulletData(type: .alert, text: "Boss triggered 3 angry sessions", highlight: "Boss", highlightValue: "3 angry", meta: "All during work hours")
            ]
        case .month:
            return [
                InsightBulletData(type: .work, text: "Work deadlines dominated with 12 mentions", highlight: "Work deadlines", highlightValue: "12 mentions", meta: "Heaviest in week 1 & 2"),
                InsightBulletData(type: .person, text: "Partner was mentioned 8 times this month", highlight: "Partner", highlightValue: "8 times", meta: "Mix of frustration and gratitude"),
                InsightBulletData(type: .travel, text: "Travel plans came up 4 times", highlight: "Travel plans", highlightValue: "4 times", meta: "Seems to excite and stress you"),
                InsightBulletData(type: .trend, text: "Week 3 was your calmest — what changed?", highlight: "Week 3", highlightValue: "calmest", meta: "5 peaceful sessions in a row"),
                InsightBulletData(type: .health, text: "Sleep issues mentioned 6 times", highlight: "Sleep issues", highlightValue: "6 times", meta: "Often linked to work stress")
            ]
        case .year:
            return [
                InsightBulletData(type: .work, text: "Career & work was your #1 stressor", highlight: "Career & work", highlightValue: "45 mentions", meta: "Peaked in Q1, improved in Q3"),
                InsightBulletData(type: .person, text: "Family members appeared in 32 sessions", highlight: "Family", highlightValue: "32 sessions", meta: "Mom (18), Dad (8), Sibling (6)"),
                InsightBulletData(type: .money, text: "Financial stress came up 18 times", highlight: "Financial stress", highlightValue: "18 times", meta: "Mostly Jan-Mar"),
                InsightBulletData(type: .trend, text: "Your mood has trended 40% calmer", highlight: nil, highlightValue: "40% calmer", meta: "Clear progress over the year"),
                InsightBulletData(type: .positive, text: "Gratitude moments increased 3x in Q4", highlight: "Gratitude", highlightValue: "3x", meta: "You're growing!")
            ]
        }
    }
}

// MARK: - Period Tab
struct PeriodTab: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSelected ? .ventTextPrimary : .ventTextTertiary)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.ventFlame.opacity(0.2) : Color.ventSurface)
                )
                .overlay(
                    Capsule()
                        .stroke(
                            isSelected ? Color.ventFlame.opacity(0.4) : Color.ventBorder,
                            lineWidth: 1
                        )
                )
                .shadow(color: isSelected ? Color.ventFlame.opacity(0.2) : .clear, radius: 8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Insight Card Icon
enum InsightCardIcon {
    case flame, lightbulb
}

// MARK: - Insight Card
struct InsightCard<Content: View>: View {
    let title: String
    var icon: InsightCardIcon? = nil
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                if let icon = icon {
                    ZStack {
                        Circle()
                            .fill(Color.ventFlame.opacity(0.15))
                            .frame(width: 28, height: 28)

                        switch icon {
                        case .flame:
                            MiniFlameIconInsight()
                                .frame(width: 14, height: 14)
                                .foregroundColor(.ventFlame)
                        case .lightbulb:
                            LightbulbIcon()
                                .frame(width: 14, height: 14)
                                .foregroundColor(.ventFlame)
                        }
                    }
                }
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.ventTextWarm)
            }

            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.ventSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [Color.ventFlame.opacity(0.15), Color.ventBorder],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

// Mini flame for insight card
struct MiniFlameIconInsight: View {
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

// Lightbulb icon
struct LightbulbIcon: View {
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24

            // Bulb
            var bulb = Path()
            bulb.addArc(center: CGPoint(x: 12 * scale, y: 10 * scale), radius: 6 * scale, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
            bulb.addLine(to: CGPoint(x: 6 * scale, y: 10 * scale))
            bulb.addQuadCurve(to: CGPoint(x: 8 * scale, y: 18 * scale), control: CGPoint(x: 6 * scale, y: 14 * scale))
            bulb.addLine(to: CGPoint(x: 16 * scale, y: 18 * scale))
            bulb.addQuadCurve(to: CGPoint(x: 18 * scale, y: 10 * scale), control: CGPoint(x: 18 * scale, y: 14 * scale))
            bulb.closeSubpath()
            context.fill(bulb, with: .foreground)

            // Base lines
            var base = Path()
            base.move(to: CGPoint(x: 9 * scale, y: 19 * scale))
            base.addLine(to: CGPoint(x: 15 * scale, y: 19 * scale))
            base.move(to: CGPoint(x: 9 * scale, y: 21 * scale))
            base.addLine(to: CGPoint(x: 15 * scale, y: 21 * scale))
            context.stroke(base, with: .foreground, lineWidth: 1.5)
        }
    }
}

// MARK: - Mood Trend Chart
struct MoodTrendChart: View {
    let moods: [Mood]

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(moods.enumerated()), id: \.offset) { index, mood in
                ZStack(alignment: .bottom) {
                    // Glow behind bar
                    RoundedRectangle(cornerRadius: 6)
                        .fill(mood.color.opacity(0.3))
                        .frame(width: 14, height: mood.trendHeight + 8)
                        .blur(radius: 4)

                    // Main bar
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [mood.color, mood.color.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 12, height: mood.trendHeight)
                        .shadow(color: mood.color.opacity(0.4), radius: 4, y: 2)
                }
                .frame(maxWidth: .infinity) // Spread evenly
            }
        }
        .frame(height: 70, alignment: .bottom)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

// MARK: - Insight Bullet
struct InsightBulletData: Identifiable {
    let id = UUID()
    let type: BulletType
    let text: String
    let highlight: String?
    let highlightValue: String?
    let meta: String

    enum BulletType {
        case person, work, trend, question, alert, travel, health, money, positive

        var color: Color {
            switch self {
            case .person: return Color(hex: "#E74C3C")
            case .work: return Color(hex: "#F39C12")
            case .trend: return Color(hex: "#2ECC71")
            case .question: return Color(hex: "#3498DB")
            case .alert: return Color(hex: "#E74C3C")
            case .travel: return Color(hex: "#9B59B6")
            case .health: return Color(hex: "#E91E63")
            case .money: return Color(hex: "#1ABC9C")
            case .positive: return Color(hex: "#27AE60")
            }
        }
    }
}

struct InsightBullet: View {
    let bullet: InsightBulletData

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Custom icon based on type - fixed width container
            ZStack {
                Circle()
                    .fill(bullet.type.color.opacity(0.15))

                BulletIcon(type: bullet.type)
                    .frame(width: 14, height: 14)
                    .foregroundColor(bullet.type.color)
            }
            .frame(width: 32, height: 32) // Fixed size container

            VStack(alignment: .leading, spacing: 4) {
                Text(bullet.text)
                    .font(.system(size: 14))
                    .foregroundColor(.ventTextSecondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                if let value = bullet.highlightValue {
                    Text(value)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(bullet.type.color)
                }

                Text(bullet.meta)
                    .font(.system(size: 11))
                    .foregroundColor(.ventTextTertiary)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .overlay(
            Rectangle()
                .fill(Color.ventBorder.opacity(0.5))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

// Custom icons for bullet types
struct BulletIcon: View {
    let type: InsightBulletData.BulletType

    var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)

            switch type {
            case .person:
                // Simple person silhouette
                var path = Path()
                path.addEllipse(in: CGRect(x: s * 0.3, y: 0, width: s * 0.4, height: s * 0.4))
                path.addArc(center: CGPoint(x: s * 0.5, y: s), radius: s * 0.45, startAngle: .degrees(-160), endAngle: .degrees(-20), clockwise: false)
                context.fill(path, with: .foreground)

            case .work:
                // Briefcase
                var path = Path()
                path.addRoundedRect(in: CGRect(x: 0, y: s * 0.3, width: s, height: s * 0.6), cornerSize: CGSize(width: s * 0.1, height: s * 0.1))
                path.move(to: CGPoint(x: s * 0.3, y: s * 0.3))
                path.addLine(to: CGPoint(x: s * 0.3, y: s * 0.15))
                path.addLine(to: CGPoint(x: s * 0.7, y: s * 0.15))
                path.addLine(to: CGPoint(x: s * 0.7, y: s * 0.3))
                context.stroke(path, with: .foreground, lineWidth: 1.5)

            case .trend:
                // Upward arrow/chart
                var path = Path()
                path.move(to: CGPoint(x: 0, y: s * 0.8))
                path.addLine(to: CGPoint(x: s * 0.4, y: s * 0.5))
                path.addLine(to: CGPoint(x: s * 0.6, y: s * 0.6))
                path.addLine(to: CGPoint(x: s, y: s * 0.2))
                context.stroke(path, with: .foreground, lineWidth: 2)
                // Arrow head
                var arrow = Path()
                arrow.move(to: CGPoint(x: s * 0.7, y: s * 0.2))
                arrow.addLine(to: CGPoint(x: s, y: s * 0.2))
                arrow.addLine(to: CGPoint(x: s, y: s * 0.5))
                context.stroke(arrow, with: .foreground, lineWidth: 2)

            case .question:
                // Question mark
                var path = Path()
                path.addArc(center: CGPoint(x: s * 0.5, y: s * 0.3), radius: s * 0.25, startAngle: .degrees(-180), endAngle: .degrees(45), clockwise: false)
                path.addLine(to: CGPoint(x: s * 0.5, y: s * 0.6))
                context.stroke(path, with: .foreground, lineWidth: 2)
                var dot = Path()
                dot.addEllipse(in: CGRect(x: s * 0.4, y: s * 0.75, width: s * 0.2, height: s * 0.2))
                context.fill(dot, with: .foreground)

            case .alert:
                // Exclamation in triangle
                var tri = Path()
                tri.move(to: CGPoint(x: s * 0.5, y: 0))
                tri.addLine(to: CGPoint(x: s, y: s))
                tri.addLine(to: CGPoint(x: 0, y: s))
                tri.closeSubpath()
                context.stroke(tri, with: .foreground, lineWidth: 1.5)
                var line = Path()
                line.move(to: CGPoint(x: s * 0.5, y: s * 0.35))
                line.addLine(to: CGPoint(x: s * 0.5, y: s * 0.6))
                context.stroke(line, with: .foreground, lineWidth: 2)
                var dot = Path()
                dot.addEllipse(in: CGRect(x: s * 0.4, y: s * 0.72, width: s * 0.2, height: s * 0.15))
                context.fill(dot, with: .foreground)

            case .travel:
                // Airplane
                var path = Path()
                path.move(to: CGPoint(x: s * 0.1, y: s * 0.7))
                path.addLine(to: CGPoint(x: s * 0.9, y: s * 0.3))
                path.move(to: CGPoint(x: s * 0.3, y: s * 0.3))
                path.addLine(to: CGPoint(x: s * 0.5, y: s * 0.5))
                path.addLine(to: CGPoint(x: s * 0.3, y: s * 0.7))
                context.stroke(path, with: .foreground, lineWidth: 2)

            case .health:
                // Heart
                var path = Path()
                path.move(to: CGPoint(x: s * 0.5, y: s * 0.25))
                path.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.9), control1: CGPoint(x: 0, y: 0), control2: CGPoint(x: 0, y: s * 0.6))
                path.move(to: CGPoint(x: s * 0.5, y: s * 0.25))
                path.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.9), control1: CGPoint(x: s, y: 0), control2: CGPoint(x: s, y: s * 0.6))
                context.fill(path, with: .foreground)

            case .money:
                // Dollar sign
                var path = Path()
                path.move(to: CGPoint(x: s * 0.5, y: 0))
                path.addLine(to: CGPoint(x: s * 0.5, y: s))
                path.move(to: CGPoint(x: s * 0.75, y: s * 0.25))
                path.addCurve(to: CGPoint(x: s * 0.25, y: s * 0.5), control1: CGPoint(x: s * 0.2, y: s * 0.15), control2: CGPoint(x: s * 0.2, y: s * 0.45))
                path.addCurve(to: CGPoint(x: s * 0.75, y: s * 0.75), control1: CGPoint(x: s * 0.8, y: s * 0.55), control2: CGPoint(x: s * 0.8, y: s * 0.85))
                context.stroke(path, with: .foreground, lineWidth: 2)

            case .positive:
                // Star
                let points = 5
                var path = Path()
                for i in 0..<points * 2 {
                    let angle = (Double(i) * .pi / Double(points)) - .pi / 2
                    let radius = i % 2 == 0 ? s * 0.5 : s * 0.2
                    let point = CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius)
                    if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                path.closeSubpath()
                context.fill(path, with: .foreground)
            }
        }
    }
}

// MARK: - Disclaimer
struct DisclaimerView: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Warm info icon
            ZStack {
                Circle()
                    .fill(Color.ventFlame.opacity(0.1))
                    .frame(width: 24, height: 24)
                Image(systemName: "heart.fill")
                    .font(.system(size: 10))
                    .foregroundColor(.ventFlame.opacity(0.7))
            }

            Text("This is a reflection of your journey, not advice. We're here to help you look back — not to solve. For support, please reach out to a professional.")
                .font(.system(size: 12))
                .foregroundColor(.ventTextTertiary)
                .lineSpacing(4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.ventSurface.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.ventBorder.opacity(0.5), lineWidth: 1)
                )
        )
    }
}

// MARK: - Preview
#Preview {
    InsightsView()
}
