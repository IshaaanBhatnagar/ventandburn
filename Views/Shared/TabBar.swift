import SwiftUI

enum Tab: String, CaseIterable {
    case home
    case calendar
    case archive
    case insights
    case settings
}

struct CustomTabBar: View {
    @Binding var selectedTab: Tab
    var isHidden: Bool = false

    var body: some View {
        if !isHidden {
            HStack(spacing: 0) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    TabBarButton(tab: tab, isSelected: selectedTab == tab) {
                        selectedTab = tab
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 14)
            .padding(.bottom, 34)
            // Gradient background matching HTML: linear-gradient(180deg, transparent 0%, rgba(20, 16, 14, 0.98) 30%)
            .background(
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0),
                        .init(color: Color(red: 20/255, green: 16/255, blue: 14/255).opacity(0.95), location: 0.3),
                        .init(color: Color(red: 20/255, green: 16/255, blue: 14/255).opacity(0.98), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}

struct TabBarButton: View {
    let tab: Tab
    let isSelected: Bool
    let action: () -> Void

    // Colors from HTML: inactive rgba(180, 140, 120, 0.5), active rgba(255, 180, 140, 0.95)
    private var iconColor: Color {
        isSelected
            ? Color(red: 255/255, green: 180/255, blue: 140/255).opacity(0.95)
            : Color(red: 180/255, green: 140/255, blue: 120/255).opacity(0.5)
    }

    var body: some View {
        Button(action: action) {
            tabIcon
                .frame(width: 26, height: 26)
                .shadow(color: isSelected ? Color(red: 255/255, green: 150/255, blue: 100/255).opacity(0.5) : .clear, radius: 10)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var tabIcon: some View {
        switch tab {
        case .home:
            HomeFlameIcon(color: iconColor)
        case .calendar:
            CalendarIcon(color: iconColor)
        case .archive:
            ArchiveSmokeIcon(color: iconColor)
        case .insights:
            InsightsRobotIcon(color: iconColor)
        case .settings:
            SettingsGearIcon(color: iconColor)
        }
    }
}

// MARK: - Tab Icons matching HTML SVGs exactly

// Home: Flame/ember icon
// <path d="M12 2C12 2 4 10 4 15C4 19.4 7.6 22 12 22C16.4 22 20 19.4 20 15C20 10 12 2 12 2Z"/>
struct HomeFlameIcon: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24
            var path = Path()
            // Flame drop shape
            path.move(to: CGPoint(x: 12 * scale, y: 2 * scale))
            path.addCurve(
                to: CGPoint(x: 4 * scale, y: 15 * scale),
                control1: CGPoint(x: 12 * scale, y: 2 * scale),
                control2: CGPoint(x: 4 * scale, y: 10 * scale)
            )
            path.addCurve(
                to: CGPoint(x: 12 * scale, y: 22 * scale),
                control1: CGPoint(x: 4 * scale, y: 19.4 * scale),
                control2: CGPoint(x: 7.6 * scale, y: 22 * scale)
            )
            path.addCurve(
                to: CGPoint(x: 20 * scale, y: 15 * scale),
                control1: CGPoint(x: 16.4 * scale, y: 22 * scale),
                control2: CGPoint(x: 20 * scale, y: 19.4 * scale)
            )
            path.addCurve(
                to: CGPoint(x: 12 * scale, y: 2 * scale),
                control1: CGPoint(x: 20 * scale, y: 10 * scale),
                control2: CGPoint(x: 12 * scale, y: 2 * scale)
            )
            path.closeSubpath()
            context.stroke(path, with: .color(color), lineWidth: 1.5)

            // Inner ellipse hint
            var innerPath = Path()
            innerPath.addEllipse(in: CGRect(x: 8 * scale, y: 13 * scale, width: 8 * scale, height: 7 * scale))
            context.stroke(innerPath, with: .color(color.opacity(0.3)), lineWidth: 1)
        }
    }
}

// Calendar icon
// <rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>
struct CalendarIcon: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24
            var path = Path()
            // Main rect with rounded corners
            path.addRoundedRect(
                in: CGRect(x: 3 * scale, y: 4 * scale, width: 18 * scale, height: 18 * scale),
                cornerSize: CGSize(width: 2 * scale, height: 2 * scale)
            )
            // Top pins
            path.move(to: CGPoint(x: 16 * scale, y: 2 * scale))
            path.addLine(to: CGPoint(x: 16 * scale, y: 6 * scale))
            path.move(to: CGPoint(x: 8 * scale, y: 2 * scale))
            path.addLine(to: CGPoint(x: 8 * scale, y: 6 * scale))
            // Horizontal divider
            path.move(to: CGPoint(x: 3 * scale, y: 10 * scale))
            path.addLine(to: CGPoint(x: 21 * scale, y: 10 * scale))
            context.stroke(path, with: .color(color), lineWidth: 1.5)
        }
    }
}

// Archive: Smoke wisps icon
// <path d="M8 21c0-3 2-4 2-7s-2-4-2-7c0-2 1-4 3-5"/><path d="M12 21c0-3 2-4 2-7s-2-4-2-7c0-2 1-4 3-5"/><path d="M16 21c0-3 2-4 2-7s-2-4-2-7"/>
// <circle cx="8" cy="21" r="1.5"/><circle cx="12" cy="21" r="1.5"/><circle cx="16" cy="21" r="1.5"/>
struct ArchiveSmokeIcon: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24

            // Smoke wisp 1
            var path1 = Path()
            path1.move(to: CGPoint(x: 8 * scale, y: 21 * scale))
            path1.addCurve(
                to: CGPoint(x: 10 * scale, y: 14 * scale),
                control1: CGPoint(x: 8 * scale, y: 18 * scale),
                control2: CGPoint(x: 10 * scale, y: 17 * scale)
            )
            path1.addCurve(
                to: CGPoint(x: 8 * scale, y: 7 * scale),
                control1: CGPoint(x: 10 * scale, y: 11 * scale),
                control2: CGPoint(x: 8 * scale, y: 10 * scale)
            )
            path1.addCurve(
                to: CGPoint(x: 11 * scale, y: 2 * scale),
                control1: CGPoint(x: 8 * scale, y: 5 * scale),
                control2: CGPoint(x: 9 * scale, y: 3 * scale)
            )
            context.stroke(path1, with: .color(color), lineWidth: 1.5)

            // Smoke wisp 2
            var path2 = Path()
            path2.move(to: CGPoint(x: 12 * scale, y: 21 * scale))
            path2.addCurve(
                to: CGPoint(x: 14 * scale, y: 14 * scale),
                control1: CGPoint(x: 12 * scale, y: 18 * scale),
                control2: CGPoint(x: 14 * scale, y: 17 * scale)
            )
            path2.addCurve(
                to: CGPoint(x: 12 * scale, y: 7 * scale),
                control1: CGPoint(x: 14 * scale, y: 11 * scale),
                control2: CGPoint(x: 12 * scale, y: 10 * scale)
            )
            path2.addCurve(
                to: CGPoint(x: 15 * scale, y: 2 * scale),
                control1: CGPoint(x: 12 * scale, y: 5 * scale),
                control2: CGPoint(x: 13 * scale, y: 3 * scale)
            )
            context.stroke(path2, with: .color(color), lineWidth: 1.5)

            // Smoke wisp 3
            var path3 = Path()
            path3.move(to: CGPoint(x: 16 * scale, y: 21 * scale))
            path3.addCurve(
                to: CGPoint(x: 18 * scale, y: 14 * scale),
                control1: CGPoint(x: 16 * scale, y: 18 * scale),
                control2: CGPoint(x: 18 * scale, y: 17 * scale)
            )
            path3.addCurve(
                to: CGPoint(x: 16 * scale, y: 7 * scale),
                control1: CGPoint(x: 18 * scale, y: 11 * scale),
                control2: CGPoint(x: 16 * scale, y: 10 * scale)
            )
            context.stroke(path3, with: .color(color), lineWidth: 1.5)

            // Bottom circles (ash dots)
            var circles = Path()
            circles.addEllipse(in: CGRect(x: 6.5 * scale, y: 19.5 * scale, width: 3 * scale, height: 3 * scale))
            circles.addEllipse(in: CGRect(x: 10.5 * scale, y: 19.5 * scale, width: 3 * scale, height: 3 * scale))
            circles.addEllipse(in: CGRect(x: 14.5 * scale, y: 19.5 * scale, width: 3 * scale, height: 3 * scale))
            context.stroke(circles, with: .color(color), lineWidth: 1.5)
        }
    }
}

// Insights: AI/Robot icon
// <path d="M12 2a2 2 0 0 1 2 2c0 .74-.4 1.39-1 1.73V7h1a7 7 0 0 1 7 7h1a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v1a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-1H2a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1h1a7 7 0 0 1 7-7h1V5.73A2 2 0 0 1 12 2z"/>
// <circle cx="8" cy="14" r="1.5"/><circle cx="16" cy="14" r="1.5"/>
struct InsightsRobotIcon: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24

            // Robot head/body outline
            var path = Path()
            // Antenna circle at top
            path.addEllipse(in: CGRect(x: 10 * scale, y: 2 * scale, width: 4 * scale, height: 4 * scale))
            // Neck
            path.move(to: CGPoint(x: 12 * scale, y: 6 * scale))
            path.addLine(to: CGPoint(x: 12 * scale, y: 7 * scale))
            // Head - rounded rectangle
            path.addRoundedRect(
                in: CGRect(x: 5 * scale, y: 7 * scale, width: 14 * scale, height: 13 * scale),
                cornerSize: CGSize(width: 3 * scale, height: 3 * scale)
            )
            // Left ear
            path.addRoundedRect(
                in: CGRect(x: 1 * scale, y: 14 * scale, width: 3 * scale, height: 5 * scale),
                cornerSize: CGSize(width: 1 * scale, height: 1 * scale)
            )
            // Right ear
            path.addRoundedRect(
                in: CGRect(x: 20 * scale, y: 14 * scale, width: 3 * scale, height: 5 * scale),
                cornerSize: CGSize(width: 1 * scale, height: 1 * scale)
            )
            context.stroke(path, with: .color(color), lineWidth: 1.5)

            // Eyes
            var eyes = Path()
            eyes.addEllipse(in: CGRect(x: 6.5 * scale, y: 12.5 * scale, width: 3 * scale, height: 3 * scale))
            eyes.addEllipse(in: CGRect(x: 14.5 * scale, y: 12.5 * scale, width: 3 * scale, height: 3 * scale))
            context.stroke(eyes, with: .color(color), lineWidth: 1.5)
        }
    }
}

// Settings: Gear icon (Feather icons style)
// <circle cx="12" cy="12" r="3"/><path d="M19.4 15..."/>
struct SettingsGearIcon: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24

            // Center circle
            var centerCircle = Path()
            centerCircle.addEllipse(in: CGRect(x: 9 * scale, y: 9 * scale, width: 6 * scale, height: 6 * scale))
            context.stroke(centerCircle, with: .color(color), lineWidth: 1.5)

            // Gear teeth - simplified Feather style
            let center = CGPoint(x: 12 * scale, y: 12 * scale)
            let outerR: CGFloat = 10 * scale
            let midR: CGFloat = 8.5 * scale
            let innerR: CGFloat = 7 * scale

            var gearPath = Path()
            let toothCount = 8
            let toothAngle: CGFloat = .pi / 12 // Half-width of each tooth

            for i in 0..<toothCount {
                let baseAngle = CGFloat(i) * .pi * 2 / CGFloat(toothCount) - .pi / 2

                let outerStart = CGPoint(
                    x: center.x + outerR * cos(baseAngle - toothAngle),
                    y: center.y + outerR * sin(baseAngle - toothAngle)
                )
                let outerEnd = CGPoint(
                    x: center.x + outerR * cos(baseAngle + toothAngle),
                    y: center.y + outerR * sin(baseAngle + toothAngle)
                )
                let innerStart = CGPoint(
                    x: center.x + innerR * cos(baseAngle + toothAngle),
                    y: center.y + innerR * sin(baseAngle + toothAngle)
                )

                let nextAngle = CGFloat(i + 1) * .pi * 2 / CGFloat(toothCount) - .pi / 2
                let innerEnd = CGPoint(
                    x: center.x + innerR * cos(nextAngle - toothAngle),
                    y: center.y + innerR * sin(nextAngle - toothAngle)
                )
                let nextOuterStart = CGPoint(
                    x: center.x + outerR * cos(nextAngle - toothAngle),
                    y: center.y + outerR * sin(nextAngle - toothAngle)
                )

                if i == 0 {
                    gearPath.move(to: outerStart)
                }
                gearPath.addLine(to: outerEnd)
                gearPath.addLine(to: innerStart)
                // Arc along inner radius
                gearPath.addArc(
                    center: center,
                    radius: innerR,
                    startAngle: Angle(radians: baseAngle + toothAngle),
                    endAngle: Angle(radians: nextAngle - toothAngle),
                    clockwise: false
                )
                gearPath.addLine(to: nextOuterStart)
            }
            gearPath.closeSubpath()
            context.stroke(gearPath, with: .color(color), lineWidth: 1.5)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "#1a1410").ignoresSafeArea()
        VStack {
            Spacer()
            CustomTabBar(selectedTab: .constant(.home))
        }
    }
}
