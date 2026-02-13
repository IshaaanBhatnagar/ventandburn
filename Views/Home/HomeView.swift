import SwiftUI

struct HomeView: View {
    @State private var isRecording = false
    @State private var showMoodSelector = false
    @State private var showBurnAnimation = false
    @State private var selectedMood: Mood?
    @State private var recordingSeconds: Int = 0
    @State private var recordingTimer: Timer?

    private let haptics = HapticsManager.shared
    private let sounds = SoundManager.shared
    private let notifications = NotificationManager.shared

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Layer 1: Background with ember glow
                EmberBackground()

                // Layer 2: Floating sparks
                SparkParticles()

                // Layer 3: Main content
                if !isRecording && !showMoodSelector && !showBurnAnimation {
                    // Streak badge - centered at top, well below safe area/notch
                    VStack {
                        StreakBadge(count: 7)
                            .padding(.top, geo.safeAreaInsets.top + 55)
                        Spacer()
                    }

                    // Amoeba - lower portion with slow random movement
                    WanderingAmoeba(screenSize: geo.size) {
                        startRecording()
                    }
                }

                // Overlays
                if isRecording {
                    RecordingOverlay(
                        seconds: recordingSeconds,
                        onStop: stopRecording,
                        onCancel: cancelRecording
                    )
                }

                if showMoodSelector {
                    MoodSelectorView(onSelect: selectMood)
                }

                if showBurnAnimation, let mood = selectedMood {
                    BurnAnimationView(mood: mood, onComplete: completeBurn)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func startRecording() {
        haptics.recordingStart()
        sounds.playRecordingStart()
        withAnimation(.easeOut(duration: 0.3)) { isRecording = true }
        recordingSeconds = 0
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            recordingSeconds += 1
        }
    }

    private func stopRecording() {
        haptics.recordingStop()
        sounds.playRecordingStop()
        recordingTimer?.invalidate()
        withAnimation(.easeOut(duration: 0.25)) { isRecording = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { showMoodSelector = true }
        }
    }

    private func cancelRecording() {
        haptics.lightTap()
        recordingTimer?.invalidate()
        withAnimation(.easeOut(duration: 0.25)) { isRecording = false }
    }

    private func selectMood(_ mood: Mood) {
        haptics.moodSelect()
        selectedMood = mood
        withAnimation { showMoodSelector = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { showBurnAnimation = true }
        }
    }

    private func completeBurn() {
        // Record the vent session - clears badge
        notifications.recordVentSession()

        withAnimation {
            showBurnAnimation = false
            selectedMood = nil
        }
    }
}

// MARK: - Ember Background (matches HTML prototype exactly)
struct EmberBackground: View {
    @State private var glowPulse: CGFloat = 0.7

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Base gradient from HTML: linear-gradient(180deg, #1a1410 0%, #261812 40%, #2d1a12 60%, #3a2218 80%, #2a1610 100%)
                LinearGradient(
                    colors: [
                        Color(hex: "#1a1410"),
                        Color(hex: "#261812"),
                        Color(hex: "#2d1a12"),
                        Color(hex: "#3a2218"),
                        Color(hex: "#2a1610")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Ember glow at bottom center (50% 85%)
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 180/255, green: 60/255, blue: 20/255).opacity(0.4 * glowPulse),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: geo.size.width * 0.5
                        )
                    )
                    .frame(width: geo.size.width * 1.2, height: geo.size.height * 0.5)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.85)

                // Left ember glow (30% 90%)
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 200/255, green: 80/255, blue: 30/255).opacity(0.3 * glowPulse),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: geo.size.width * 0.4
                        )
                    )
                    .frame(width: geo.size.width * 0.8, height: geo.size.height * 0.4)
                    .position(x: geo.size.width * 0.3, y: geo.size.height * 0.9)

                // Right ember glow (70% 88%)
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 160/255, green: 50/255, blue: 20/255).opacity(0.3 * glowPulse),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: geo.size.width * 0.4
                        )
                    )
                    .frame(width: geo.size.width * 0.8, height: geo.size.height * 0.4)
                    .position(x: geo.size.width * 0.7, y: geo.size.height * 0.88)

                // Ember bed layer (extra warmth at very bottom)
                VStack {
                    Spacer()
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.clear,
                                    Color(red: 220/255, green: 100/255, blue: 40/255).opacity(0.15 * glowPulse)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 180)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                glowPulse = 1.0
            }
        }
    }
}

// MARK: - Spark Particles (matches HTML prototype)
struct SparkParticles: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Ember particles (darker, scattered) - floating animation
                ForEach(0..<30, id: \.self) { i in
                    EmberParticle(index: i, screenSize: geo.size)
                }
                // Sparkles (brighter, gold/orange) - twinkling animation
                ForEach(0..<15, id: \.self) { i in
                    SparkleParticle(index: i, screenSize: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct EmberParticle: View {
    let index: Int
    let screenSize: CGSize

    // Animation state
    @State private var animationPhase: CGFloat = 0

    // Ember colors from HTML
    private let emberColors = [
        "#8B0000", "#DC143C", "#800000", "#B22222", "#B8860B",
        "#DAA520", "#CD853F", "#8B4513", "#D2691E", "#A52A2A"
    ]

    private var baseX: CGFloat {
        let positions: [CGFloat] = [0.08, 0.25, 0.70, 0.88, 0.45, 0.05, 0.92, 0.70, 0.03, 0.08,
                                     0.05, 0.95, 0.90, 0.97, 0.10, 0.88, 0.80, 0.15, 0.35, 0.75,
                                     0.85, 0.60, 0.20, 0.80, 0.25, 0.15, 0.55, 0.75, 0.35, 0.82]
        return positions[index % positions.count]
    }

    private var baseY: CGFloat {
        let positions: [CGFloat] = [0.10, 0.15, 0.08, 0.18, 0.22, 0.28, 0.30, 0.25, 0.40, 0.50,
                                     0.58, 0.45, 0.55, 0.62, 0.72, 0.75, 0.68, 0.82, 0.85, 0.80,
                                     0.88, 0.78, 0.35, 0.65, 0.60, 0.20, 0.12, 0.22, 0.32, 0.38]
        return positions[index % positions.count]
    }

    private var size: CGFloat { CGFloat([3, 4, 5, 3, 4][index % 5]) }
    private var color: String { emberColors[index % emberColors.count] }
    private var animDuration: Double { Double([5, 6, 7, 5.5, 6.5][index % 5]) }
    private var delay: Double { Double(index % 10) * 0.6 }

    var body: some View {
        Circle()
            .fill(Color(hex: color))
            .frame(width: size, height: size)
            .shadow(color: Color(hex: color).opacity(0.8), radius: 8)
            .modifier(EmberAnimationModifier(
                phase: animationPhase,
                baseX: baseX,
                baseY: baseY,
                screenSize: screenSize
            ))
            .onAppear {
                withAnimation(
                    .easeInOut(duration: animDuration)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    animationPhase = 1
                }
            }
    }
}

// Modifier to animate ember position and opacity
struct EmberAnimationModifier: ViewModifier {
    let phase: CGFloat
    let baseX: CGFloat
    let baseY: CGFloat
    let screenSize: CGSize

    // Compute animation values based on phase (matches HTML keyframes)
    private var xOffset: CGFloat {
        if phase < 0.25 { return 8 * (phase / 0.25) }
        else if phase < 0.5 { return 8 - 13 * ((phase - 0.25) / 0.25) }
        else if phase < 0.75 { return -5 - 7 * ((phase - 0.5) / 0.25) }
        else { return -12 + 12 * ((phase - 0.75) / 0.25) }
    }

    private var yOffset: CGFloat {
        if phase < 0.25 { return -25 * (phase / 0.25) }
        else if phase < 0.5 { return -25 - 15 * ((phase - 0.25) / 0.25) }
        else if phase < 0.75 { return -40 + 20 * ((phase - 0.5) / 0.25) }
        else { return -20 + 20 * ((phase - 0.75) / 0.25) }
    }

    private var scaleValue: CGFloat {
        if phase < 0.25 { return 1 + 0.3 * (phase / 0.25) }
        else if phase < 0.5 { return 1.3 - 0.6 * ((phase - 0.25) / 0.25) }
        else if phase < 0.75 { return 0.7 + 0.4 * ((phase - 0.5) / 0.25) }
        else { return 1.1 - 0.1 * ((phase - 0.75) / 0.25) }
    }

    private var opacityValue: Double {
        if phase < 0.25 { return 0.6 + 0.4 * Double(phase / 0.25) }
        else if phase < 0.5 { return 1.0 - 0.2 * Double((phase - 0.25) / 0.25) }
        else if phase < 0.75 { return 0.8 - 0.3 * Double((phase - 0.5) / 0.25) }
        else { return 0.5 + 0.1 * Double((phase - 0.75) / 0.25) }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scaleValue)
            .position(
                x: screenSize.width * baseX + xOffset,
                y: screenSize.height * baseY + yOffset
            )
            .opacity(opacityValue)
    }
}

struct SparkleParticle: View {
    let index: Int
    let screenSize: CGSize

    @State private var phase: CGFloat = 0

    private let sparkleColors = ["#FFD700", "#FFA500", "#FF6347"]

    private var baseX: CGFloat {
        let positions: [CGFloat] = [0.12, 0.80, 0.08, 0.90, 0.18, 0.95, 0.05, 0.85, 0.20, 0.78,
                                     0.08, 0.92, 0.25, 0.72, 0.40]
        return positions[index % positions.count]
    }

    private var baseY: CGFloat {
        let positions: [CGFloat] = [0.08, 0.15, 0.22, 0.28, 0.35, 0.40, 0.48, 0.55, 0.62, 0.68,
                                     0.72, 0.78, 0.82, 0.88, 0.92]
        return positions[index % positions.count]
    }

    private var color: String { sparkleColors[index % sparkleColors.count] }
    private var delay: Double { Double(index) * 0.15 }

    var body: some View {
        Circle()
            .fill(Color(hex: color))
            .frame(width: 2, height: 2)
            .shadow(color: Color(hex: color), radius: 6)
            .scaleEffect(0.5 + phase)
            .position(
                x: screenSize.width * baseX,
                y: screenSize.height * baseY
            )
            .opacity(0.2 + 0.8 * Double(phase))
            .onAppear {
                // Sparkle: 2s pulse animation
                withAnimation(
                    .easeInOut(duration: 2)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    phase = 1
                }
            }
    }
}

// MARK: - Streak Badge (single horizontal line)
struct StreakBadge: View {
    let count: Int
    @State private var wiggle = false

    var body: some View {
        HStack(spacing: 8) {
            // Custom flame icon matching HTML SVG
            StreakFlameIcon()
                .frame(width: 32, height: 32)
                .rotationEffect(.degrees(wiggle ? -2 : 2))
                .scaleEffect(wiggle ? 1.0 : 1.02)

            // Count and label in one line
            Text("\(count)")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color(red: 255/255, green: 200/255, blue: 150/255))

            Text("day streak")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 255/255, green: 180/255, blue: 120/255).opacity(0.6))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            // Subtle glow behind
            Capsule()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 251/255, green: 191/255, blue: 36/255).opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 60
                    )
                )
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                wiggle = true
            }
        }
    }
}

// Custom flame SVG matching HTML: viewBox="0 0 64 64"
// <path d="M32 2 C32 2 8 26 8 42 C8 54 18 62 32 62 C46 62 56 54 56 42 C56 26 32 2 32 2Z" fill="#F59E0B"/>
// <ellipse cx="32" cy="44" rx="14" ry="16" fill="#FCD34D"/>
struct StreakFlameIcon: View {
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 64

            // Outer flame shape - orange
            var flamePath = Path()
            flamePath.move(to: CGPoint(x: 32 * scale, y: 2 * scale))
            flamePath.addCurve(
                to: CGPoint(x: 8 * scale, y: 42 * scale),
                control1: CGPoint(x: 32 * scale, y: 2 * scale),
                control2: CGPoint(x: 8 * scale, y: 26 * scale)
            )
            flamePath.addCurve(
                to: CGPoint(x: 32 * scale, y: 62 * scale),
                control1: CGPoint(x: 8 * scale, y: 54 * scale),
                control2: CGPoint(x: 18 * scale, y: 62 * scale)
            )
            flamePath.addCurve(
                to: CGPoint(x: 56 * scale, y: 42 * scale),
                control1: CGPoint(x: 46 * scale, y: 62 * scale),
                control2: CGPoint(x: 56 * scale, y: 54 * scale)
            )
            flamePath.addCurve(
                to: CGPoint(x: 32 * scale, y: 2 * scale),
                control1: CGPoint(x: 56 * scale, y: 26 * scale),
                control2: CGPoint(x: 32 * scale, y: 2 * scale)
            )
            flamePath.closeSubpath()
            context.fill(flamePath, with: .color(Color(hex: "#F59E0B")))

            // Inner ellipse - yellow
            var innerPath = Path()
            innerPath.addEllipse(in: CGRect(
                x: (32 - 14) * scale,
                y: (44 - 16) * scale,
                width: 28 * scale,
                height: 32 * scale
            ))
            context.fill(innerPath, with: .color(Color(hex: "#FCD34D")))
        }
    }
}

// MARK: - Wandering Amoeba (slow random movement in lower half)
struct WanderingAmoeba: View {
    let screenSize: CGSize
    let onTap: () -> Void

    @State private var offsetX: CGFloat = 0
    @State private var offsetY: CGFloat = 0
    @State private var wanderTimer: Timer?

    private let haptics = HapticsManager.shared

    // Movement bounds - stay in lower half, with padding from edges
    private var maxOffsetX: CGFloat { screenSize.width * 0.12 }
    private var maxOffsetY: CGFloat { screenSize.height * 0.06 }

    // Center position in lower third of screen (accounting for tab bar ~88px)
    private var centerY: CGFloat { screenSize.height * 0.65 }

    var body: some View {
        LivingAmoeba(onTap: onTap)
            .position(x: screenSize.width / 2 + offsetX, y: centerY + offsetY)
        .onAppear {
            startWandering()
        }
        .onDisappear {
            wanderTimer?.invalidate()
        }
    }

    private func startWandering() {
        // Initial random position
        offsetX = CGFloat.random(in: -maxOffsetX...maxOffsetX) * 0.5
        offsetY = CGFloat.random(in: -maxOffsetY...maxOffsetY) * 0.5

        // Wander every 3-5 seconds
        wanderTimer = Timer.scheduledTimer(withTimeInterval: Double.random(in: 3...5), repeats: true) { _ in
            wander()
        }
    }

    private func wander() {
        // Calculate new random position within bounds
        let newX = CGFloat.random(in: -maxOffsetX...maxOffsetX)
        let newY = CGFloat.random(in: -maxOffsetY...maxOffsetY)

        // Very subtle haptic when starting to move
        haptics.subtleTick()

        // Slow, smooth animation (4-6 seconds)
        withAnimation(.easeInOut(duration: Double.random(in: 4...6))) {
            offsetX = newX
            offsetY = newY
        }

        // Schedule next wander with random interval
        wanderTimer?.invalidate()
        wanderTimer = Timer.scheduledTimer(withTimeInterval: Double.random(in: 4...7), repeats: false) { _ in
            wander()
        }
    }
}

// MARK: - Living Amoeba (matches HTML prototype exactly)
struct LivingAmoeba: View {
    let onTap: () -> Void

    @State private var breathe: CGFloat = 1
    @State private var morphPhase: CGFloat = 0
    @State private var rageGlow: CGFloat = 0.8
    @State private var isPressed = false

    private let haptics = HapticsManager.shared

    var body: some View {
        Button(action: {
            haptics.amoebaPress()
            onTap()
        }) {
            ZStack {
                // Layer 1: Outer haze (amoeba-haze from HTML)
                // blur(50px), blends into background
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 200/255, green: 80/255, blue: 80/255).opacity(0.35),
                                Color(red: 160/255, green: 50/255, blue: 50/255).opacity(0.2),
                                Color(red: 80/255, green: 40/255, blue: 40/255).opacity(0.25),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 175
                        )
                    )
                    .frame(width: 350, height: 350)
                    .blur(radius: 50)
                    .opacity(breathe)

                // Layer 2: Rage glow (amoeba-glow from HTML)
                // Pulsing inner glow, blur(40px)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 220/255, green: 90/255, blue: 90/255).opacity(0.6),
                                Color(red: 180/255, green: 60/255, blue: 60/255).opacity(0.4),
                                Color(red: 240/255, green: 80/255, blue: 80/255).opacity(0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 140
                        )
                    )
                    .frame(width: 280, height: 280)
                    .blur(radius: 40)
                    .scaleEffect(rageGlow)
                    .opacity(rageGlow)

                // Layer 3: The orb body (amoeba-body from HTML)
                // radial-gradient(circle at 35% 35%, #E25555 0%, #C94444 40%, #A33 70%, #822 100%)
                OrganicOrbShape(phase: morphPhase)
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "#E25555"),  // Bright red at highlight
                                Color(hex: "#C94444"),  // Mid red
                                Color(hex: "#AA3333"),  // Darker
                                Color(hex: "#882222")   // Dark base
                            ],
                            center: UnitPoint(x: 0.35, y: 0.35),
                            startRadius: 0,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    // Multiple shadows matching box-shadow from HTML
                    .shadow(color: Color(red: 200/255, green: 70/255, blue: 70/255).opacity(0.9), radius: 40)
                    .shadow(color: Color(red: 180/255, green: 50/255, blue: 50/255).opacity(0.6), radius: 60)
                    .shadow(color: Color(red: 140/255, green: 40/255, blue: 40/255).opacity(0.4), radius: 80)
                    .scaleEffect(isPressed ? 0.92 : (rageGlow > 0.9 ? 1.06 : 1.0))
                    .brightness(isPressed ? 0.3 : (rageGlow > 0.9 ? 0.15 : 0))

                // Layer 4: Inner highlight (::before pseudo-element)
                // Top-left specular highlight
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 255/255, green: 150/255, blue: 150/255).opacity(0.5),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 20
                        )
                    )
                    .frame(width: 40, height: 20)
                    .blur(radius: 15)
                    .offset(x: -25, y: -35)
                    .rotationEffect(.degrees(-20))
            }
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                        haptics.lightTap()
                    }
                }
                .onEnded { _ in isPressed = false }
        )
        .onAppear {
            // Breathing animation (hazeBreath)
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                breathe = 1.0
            }
            // Morphing shape (4s morph animation)
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                morphPhase = 1
            }
            // Rage pulse (0.8s ragePulse)
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                rageGlow = 1.0
            }
        }
    }
}

// Organic blob matching CSS border-radius: 60% 40% 55% 45% / 55% 60% 40% 45%
struct OrganicOrbShape: Shape {
    var phase: CGFloat

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        // CSS border-radius maps to corner ellipse radii
        // Morph between different organic states like the CSS animation
        let states: [[(CGFloat, CGFloat)]] = [
            // State 0: 60% 40% 55% 45% / 55% 60% 40% 45%
            [(0.60, 0.55), (0.40, 0.60), (0.55, 0.40), (0.45, 0.45)],
            // State 1: 45% 55% 40% 60% / 60% 40% 55% 45%
            [(0.45, 0.60), (0.55, 0.40), (0.40, 0.55), (0.60, 0.45)],
            // State 2: 55% 45% 60% 40% / 40% 55% 45% 55%
            [(0.55, 0.40), (0.45, 0.55), (0.60, 0.45), (0.40, 0.55)],
            // State 3: 40% 60% 45% 55% / 55% 45% 60% 40%
            [(0.40, 0.55), (0.60, 0.45), (0.45, 0.60), (0.55, 0.40)]
        ]

        // Interpolate between states based on phase
        let t = phase * 4 // 0 to 4
        let stateIndex = Int(t) % 4
        let nextIndex = (stateIndex + 1) % 4
        let localT = t - CGFloat(Int(t))

        func lerp(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * localT }

        let current = states[stateIndex]
        let next = states[nextIndex]

        // Interpolated corner radii (horizontal, vertical)
        let tl = (lerp(current[0].0, next[0].0) * w, lerp(current[0].1, next[0].1) * h)
        let tr = (lerp(current[1].0, next[1].0) * w, lerp(current[1].1, next[1].1) * h)
        let br = (lerp(current[2].0, next[2].0) * w, lerp(current[2].1, next[2].1) * h)
        let bl = (lerp(current[3].0, next[3].0) * w, lerp(current[3].1, next[3].1) * h)

        var path = Path()

        // Start at top-left, after the curve
        path.move(to: CGPoint(x: tl.0, y: 0))

        // Top edge to top-right corner
        path.addLine(to: CGPoint(x: w - tr.0, y: 0))
        // Top-right corner curve
        path.addQuadCurve(
            to: CGPoint(x: w, y: tr.1),
            control: CGPoint(x: w, y: 0)
        )

        // Right edge to bottom-right corner
        path.addLine(to: CGPoint(x: w, y: h - br.1))
        // Bottom-right corner curve
        path.addQuadCurve(
            to: CGPoint(x: w - br.0, y: h),
            control: CGPoint(x: w, y: h)
        )

        // Bottom edge to bottom-left corner
        path.addLine(to: CGPoint(x: bl.0, y: h))
        // Bottom-left corner curve
        path.addQuadCurve(
            to: CGPoint(x: 0, y: h - bl.1),
            control: CGPoint(x: 0, y: h)
        )

        // Left edge to top-left corner
        path.addLine(to: CGPoint(x: 0, y: tl.1))
        // Top-left corner curve
        path.addQuadCurve(
            to: CGPoint(x: tl.0, y: 0),
            control: CGPoint(x: 0, y: 0)
        )

        path.closeSubpath()
        return path
    }
}

// MARK: - Recording Overlay
struct RecordingOverlay: View {
    let seconds: Int
    let onStop: () -> Void
    let onCancel: () -> Void

    @State private var waveHeights: [CGFloat] = Array(repeating: 20, count: 20)
    @State private var waveTimer: Timer?

    var body: some View {
        ZStack {
            Color.black.opacity(0.95)

            VStack(spacing: 50) {
                Spacer()

                Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                    .font(.system(size: 60, weight: .ultraLight, design: .monospaced))
                    .foregroundColor(.white.opacity(0.85))

                HStack(spacing: 3) {
                    ForEach(0..<20, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: "#ff6644"))
                            .frame(width: 4, height: waveHeights[i])
                    }
                }
                .frame(height: 55)

                Spacer()

                Button(action: onStop) {
                    ZStack {
                        Circle()
                            .stroke(Color(hex: "#ff5544").opacity(0.4), lineWidth: 2)
                            .frame(width: 80, height: 80)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(hex: "#ff5544"))
                            .frame(width: 28, height: 28)
                    }
                }
                .buttonStyle(.plain)

                Button(action: onCancel) {
                    Text("cancel")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.35))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 70)
            }
        }
        .onAppear {
            waveTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.1)) {
                    waveHeights = waveHeights.map { _ in CGFloat.random(in: 12...50) }
                }
            }
        }
        .onDisappear { waveTimer?.invalidate() }
    }
}

// MARK: - Mood Selector
struct MoodSelectorView: View {
    let onSelect: (Mood) -> Void
    @State private var appeared = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Warm dark background with subtle ember glow
                Color(hex: "#0d0a08").opacity(0.98)

                // Multiple ember glows scattered
                ForEach(0..<3, id: \.self) { i in
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#B43C14").opacity(0.2),
                                    Color(hex: "#B43C14").opacity(0.08),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(width: 350, height: 350)
                        .position(
                            x: geo.size.width * [0.2, 0.8, 0.5][i],
                            y: geo.size.height * [0.3, 0.7, 0.85][i]
                        )
                }

                // Floating ember particles
                MoodSelectorParticles()

                // Header at top
                VStack {
                    VStack(spacing: 10) {
                        BuddhaIcon()
                            .frame(width: 32, height: 32)
                            .foregroundColor(Color(hex: "#FFB496").opacity(0.6))

                        Text("how do you feel now?")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color(hex: "#FFB496").opacity(0.8))
                            .tracking(2)
                    }
                    .padding(.top, geo.safeAreaInsets.top + 60)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : -10)

                    Spacer()
                }

                // Scattered amoeba mood orbs
                ForEach(Array(Mood.allCases.enumerated()), id: \.element) { index, mood in
                    MoodAmoebaOrb(
                        mood: mood,
                        position: amoebaPosition(for: index, in: geo.size),
                        size: amoebaSize(for: index),
                        delay: Double(index) * 0.12,
                        onSelect: { onSelect(mood) }
                    )
                }
            }
            .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appeared = true
            }
        }
    }

    // Scattered positions for 5 mood orbs
    private func amoebaPosition(for index: Int, in size: CGSize) -> CGPoint {
        let positions: [(CGFloat, CGFloat)] = [
            (0.22, 0.32),  // Top left - Angry
            (0.78, 0.28),  // Top right - Stressed
            (0.50, 0.50),  // Center - Neutral
            (0.25, 0.68),  // Bottom left - Calm
            (0.75, 0.72),  // Bottom right - Happy
        ]
        let pos = positions[index % positions.count]
        return CGPoint(x: size.width * pos.0, y: size.height * pos.1)
    }

    // Varied sizes for organic feel
    private func amoebaSize(for index: Int) -> CGFloat {
        let sizes: [CGFloat] = [75, 70, 85, 72, 78]
        return sizes[index % sizes.count]
    }
}

// Amoeba-shaped mood orb that morphs organically
struct MoodAmoebaOrb: View {
    let mood: Mood
    let position: CGPoint
    let size: CGFloat
    let delay: Double
    let onSelect: () -> Void

    @State private var appeared = false
    @State private var isPressed = false
    @State private var morphPhase: CGFloat = 0
    @State private var glowPhase: CGFloat = 0.8
    @State private var floatOffset: CGSize = .zero

    private let haptics = HapticsManager.shared

    var body: some View {
        Button(action: {
            haptics.moodSelect()
            onSelect()
        }) {
            ZStack {
                // Outer haze glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                mood.color.opacity(0.35),
                                mood.color.opacity(0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.9
                        )
                    )
                    .frame(width: size * 1.8, height: size * 1.8)
                    .blur(radius: 25)
                    .opacity(glowPhase)

                // Inner glow pulse
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                mood.color.opacity(0.5),
                                mood.color.opacity(0.25),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.7
                        )
                    )
                    .frame(width: size * 1.4, height: size * 1.4)
                    .blur(radius: 15)
                    .scaleEffect(glowPhase)

                // Main amoeba body
                MoodAmoebaShape(phase: morphPhase)
                    .fill(
                        RadialGradient(
                            colors: [
                                mood.color.opacity(0.95),
                                mood.color,
                                mood.darkColor
                            ],
                            center: UnitPoint(x: 0.35, y: 0.35),
                            startRadius: 0,
                            endRadius: size * 0.5
                        )
                    )
                    .frame(width: size, height: size)
                    .shadow(color: mood.color.opacity(0.6), radius: 20)
                    .shadow(color: mood.color.opacity(0.4), radius: 35)

                // Inner highlight (specular)
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.5),
                                Color.white.opacity(0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.2
                        )
                    )
                    .frame(width: size * 0.35, height: size * 0.2)
                    .offset(x: -size * 0.15, y: -size * 0.22)
                    .rotationEffect(.degrees(-20))
                    .blur(radius: 8)

                // Mood label
                Text(mood.displayName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: mood.darkColor, radius: 4)
            }
            .scaleEffect(isPressed ? 0.85 : (appeared ? 1.0 : 0.3))
            .opacity(appeared ? 1 : 0)
        }
        .buttonStyle(.plain)
        .position(
            x: position.x + floatOffset.width,
            y: position.y + floatOffset.height
        )
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        withAnimation(.easeOut(duration: 0.1)) {
                            isPressed = true
                        }
                        haptics.lightTap()
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = false
                    }
                }
        )
        .onAppear {
            // Staggered entrance with spring
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay)) {
                appeared = true
            }

            // Morphing animation
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false).delay(delay)) {
                morphPhase = 1
            }

            // Glow pulse
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true).delay(delay)) {
                glowPhase = 1.0
            }

            // Gentle floating motion
            startFloating()
        }
    }

    private func startFloating() {
        let randomDelay = Double.random(in: 0...1)
        DispatchQueue.main.asyncAfter(deadline: .now() + randomDelay) {
            withAnimation(.easeInOut(duration: Double.random(in: 3...5)).repeatForever(autoreverses: true)) {
                floatOffset = CGSize(
                    width: CGFloat.random(in: -12...12),
                    height: CGFloat.random(in: -12...12)
                )
            }
        }
    }
}

// Organic amoeba shape for mood orbs
struct MoodAmoebaShape: Shape {
    var phase: CGFloat

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        // Different organic blob states
        let states: [[(CGFloat, CGFloat)]] = [
            [(0.58, 0.52), (0.42, 0.58), (0.55, 0.42), (0.48, 0.48)],
            [(0.48, 0.58), (0.52, 0.42), (0.42, 0.55), (0.58, 0.48)],
            [(0.55, 0.45), (0.48, 0.52), (0.58, 0.48), (0.42, 0.55)],
            [(0.42, 0.52), (0.58, 0.48), (0.48, 0.58), (0.52, 0.42)]
        ]

        let t = phase * 4
        let stateIndex = Int(t) % 4
        let nextIndex = (stateIndex + 1) % 4
        let localT = t - CGFloat(Int(t))

        func lerp(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * localT }

        let current = states[stateIndex]
        let next = states[nextIndex]

        let tl = (lerp(current[0].0, next[0].0) * w, lerp(current[0].1, next[0].1) * h)
        let tr = (lerp(current[1].0, next[1].0) * w, lerp(current[1].1, next[1].1) * h)
        let br = (lerp(current[2].0, next[2].0) * w, lerp(current[2].1, next[2].1) * h)
        let bl = (lerp(current[3].0, next[3].0) * w, lerp(current[3].1, next[3].1) * h)

        var path = Path()
        path.move(to: CGPoint(x: tl.0, y: 0))
        path.addLine(to: CGPoint(x: w - tr.0, y: 0))
        path.addQuadCurve(to: CGPoint(x: w, y: tr.1), control: CGPoint(x: w, y: 0))
        path.addLine(to: CGPoint(x: w, y: h - br.1))
        path.addQuadCurve(to: CGPoint(x: w - br.0, y: h), control: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: bl.0, y: h))
        path.addQuadCurve(to: CGPoint(x: 0, y: h - bl.1), control: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: tl.1))
        path.addQuadCurve(to: CGPoint(x: tl.0, y: 0), control: CGPoint(x: 0, y: 0))
        path.closeSubpath()
        return path
    }
}

// Simple lotus/meditation icon for mood selector header
struct BuddhaIcon: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w * 0.5

            // Simple meditating figure - just outline strokes

            // Head circle
            var head = Path()
            head.addEllipse(in: CGRect(x: cx - w * 0.12, y: h * 0.08, width: w * 0.24, height: h * 0.24))
            context.stroke(head, with: .foreground, lineWidth: 1.5)

            // Body - simple triangle/robe shape
            var body = Path()
            body.move(to: CGPoint(x: cx, y: h * 0.32))
            body.addLine(to: CGPoint(x: w * 0.15, y: h * 0.92))
            body.addQuadCurve(
                to: CGPoint(x: w * 0.85, y: h * 0.92),
                control: CGPoint(x: cx, y: h * 0.98)
            )
            body.closeSubpath()
            context.stroke(body, with: .foreground, lineWidth: 1.5)

            // Crossed legs line
            var legs = Path()
            legs.move(to: CGPoint(x: w * 0.18, y: h * 0.85))
            legs.addQuadCurve(
                to: CGPoint(x: w * 0.82, y: h * 0.85),
                control: CGPoint(x: cx, y: h * 0.72)
            )
            context.stroke(legs, with: .foreground, lineWidth: 1.5)
        }
    }
}

// Floating particles for mood selector
struct MoodSelectorParticles: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<15, id: \.self) { i in
                    MoodSelectorParticle(index: i, screenSize: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct MoodSelectorParticle: View {
    let index: Int
    let screenSize: CGSize
    @State private var phase: CGFloat = 0

    private let colors = ["#FF6B4A", "#FFB496", "#FF8B5A", "#B43C14"]

    private var baseX: CGFloat {
        let positions: [CGFloat] = [0.08, 0.18, 0.35, 0.48, 0.62, 0.78, 0.92, 0.12, 0.42, 0.55, 0.72, 0.85, 0.28, 0.65, 0.88]
        return positions[index % positions.count]
    }

    private var baseY: CGFloat {
        let positions: [CGFloat] = [0.15, 0.42, 0.22, 0.58, 0.35, 0.48, 0.25, 0.72, 0.82, 0.65, 0.78, 0.55, 0.88, 0.38, 0.92]
        return positions[index % positions.count]
    }

    private var size: CGFloat { CGFloat([2, 3, 2.5, 3.5, 2][index % 5]) }
    private var color: String { colors[index % colors.count] }

    var body: some View {
        Circle()
            .fill(Color(hex: color))
            .frame(width: size, height: size)
            .shadow(color: Color(hex: color).opacity(0.8), radius: 4)
            .position(
                x: screenSize.width * baseX + sin(Double(phase) * .pi * 2) * 15,
                y: screenSize.height * baseY + cos(Double(phase) * .pi * 2 + Double(index)) * 20
            )
            .opacity(0.3 + 0.4 * Double(phase))
            .onAppear {
                withAnimation(.easeInOut(duration: Double.random(in: 3...5)).repeatForever(autoreverses: true).delay(Double(index) * 0.15)) {
                    phase = 1
                }
            }
    }
}

// MARK: - Burn Animation
struct BurnAnimationView: View {
    let mood: Mood
    let onComplete: () -> Void

    @State private var phase: Int = 0
    @State private var orbScale: CGFloat = 1
    @State private var orbOpacity: Double = 1
    @State private var glowIntensity: CGFloat = 0.5
    @State private var quoteOpacity: Double = 0
    @State private var ashParticlesActive = false
    @State private var backgroundWarmth: CGFloat = 0

    private let quotes = [
        ("Peace comes from within.", "Buddha"),
        ("Letting go gives us freedom.", "Thich Nhat Hanh"),
        ("This too shall pass.", "Persian Proverb"),
        ("The wound is the place where the light enters you.", "Rumi"),
        ("What we resist, persists.", "Carl Jung"),
        ("Feelings are just visitors, let them come and go.", "Mooji"),
        ("In the middle of difficulty lies opportunity.", "Albert Einstein"),
        ("Be kind, for everyone you meet is fighting a hard battle.", "Plato")
    ]

    @State private var quote: (String, String) = ("", "")

    var body: some View {
        ZStack {
            // Warm background that transitions from dark to warm glow
            ZStack {
                Color(hex: "#0d0a08")

                // Warm radial glow that intensifies during burn
                RadialGradient(
                    colors: [
                        Color(hex: "#3a2218").opacity(backgroundWarmth * 0.8),
                        Color(hex: "#261812").opacity(backgroundWarmth * 0.5),
                        Color(hex: "#1a1410").opacity(backgroundWarmth * 0.3),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 400
                )

                // Bottom ember glow
                VStack {
                    Spacer()
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#B43C14").opacity(0.3 * backgroundWarmth),
                                    Color(hex: "#B43C14").opacity(0.15 * backgroundWarmth),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(height: 250)
                        .offset(y: 80)
                }
            }
            .ignoresSafeArea()

            // Rising ash/ember particles during burn
            if ashParticlesActive {
                BurnAshParticles(moodColor: mood.color)
            }

            // The burning orb
            ZStack {
                // Outer glow ring
                Circle()
                    .fill(mood.color.opacity(0.2 * glowIntensity))
                    .frame(width: 140, height: 140)
                    .blur(radius: 30)
                    .scaleEffect(orbScale)
                    .opacity(orbOpacity)

                // Mid glow
                Circle()
                    .fill(mood.color.opacity(0.35 * glowIntensity))
                    .frame(width: 110, height: 110)
                    .blur(radius: 20)
                    .scaleEffect(orbScale)
                    .opacity(orbOpacity)

                // Main orb
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                mood.color.opacity(0.95),
                                mood.color,
                                mood.darkColor
                            ],
                            center: UnitPoint(x: 0.35, y: 0.35),
                            startRadius: 0,
                            endRadius: 50
                        )
                    )
                    .frame(width: 90, height: 90)
                    .shadow(color: mood.color.opacity(0.6), radius: 25)
                    .shadow(color: mood.color.opacity(0.4), radius: 40)
                    .scaleEffect(orbScale)
                    .opacity(orbOpacity)

                // Inner highlight
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.5),
                                Color.white.opacity(0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 15
                        )
                    )
                    .frame(width: 30, height: 18)
                    .offset(x: -15, y: -22)
                    .rotationEffect(.degrees(-15))
                    .scaleEffect(orbScale)
                    .opacity(orbOpacity)
            }

            // Quote with warm styling
            VStack(spacing: 12) {
                Text("\"\(quote.0)\"")
                    .font(.system(size: 16, weight: .light))
                    .italic()
                    .foregroundColor(Color(hex: "#FFB496").opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 40)

                Text("— \(quote.1)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#FF8B5A").opacity(0.6))
            }
            .offset(y: 140)
            .opacity(quoteOpacity)
        }
        .onAppear {
            quote = quotes.randomElement()!
            runBurnSequence()
        }
    }

    private func runBurnSequence() {
        // Phase 1: Intensify glow (0-0.5s)
        withAnimation(.easeIn(duration: 0.5)) {
            glowIntensity = 1.2
            backgroundWarmth = 0.3
        }

        // Phase 2: Start ash particles (0.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            ashParticlesActive = true
            withAnimation(.easeInOut(duration: 1.5)) {
                backgroundWarmth = 1.0
            }
        }

        // Phase 3: Show quote (1s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.easeIn(duration: 0.8)) {
                quoteOpacity = 1
            }
        }

        // Phase 4: Orb expands and fades (burn) (1.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 2.5)) {
                orbScale = 3
                orbOpacity = 0
                glowIntensity = 0
            }
        }

        // Phase 5: Fade quote (4s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation(.easeOut(duration: 0.8)) {
                quoteOpacity = 0
                backgroundWarmth = 0
            }
        }

        // Phase 6: Complete (5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            onComplete()
        }
    }
}

// Rising ash particles during burn animation
struct BurnAshParticles: View {
    let moodColor: Color
    @State private var particles: [BurnParticle] = []

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .shadow(color: particle.color.opacity(0.8), radius: 4)
                        .position(particle.position)
                        .opacity(particle.opacity)
                }
            }
            .onAppear {
                // Create initial particles
                for i in 0..<25 {
                    let delay = Double(i) * 0.08
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        spawnParticle(in: geo.size)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func spawnParticle(in size: CGSize) {
        let colors: [Color] = [
            moodColor.opacity(0.8),
            Color(hex: "#FF6B4A").opacity(0.7),
            Color(hex: "#FFB496").opacity(0.6),
            Color(hex: "#B43C14").opacity(0.5)
        ]

        let startX = size.width / 2 + CGFloat.random(in: -60...60)
        let startY = size.height / 2 + CGFloat.random(in: -30...30)

        let particle = BurnParticle(
            id: UUID(),
            position: CGPoint(x: startX, y: startY),
            size: CGFloat.random(in: 2...5),
            color: colors.randomElement()!,
            opacity: 1.0
        )

        particles.append(particle)

        // Animate particle rising and fading
        let duration = Double.random(in: 2...3.5)
        let endX = startX + CGFloat.random(in: -80...80)
        let endY = startY - CGFloat.random(in: 150...250)

        withAnimation(.easeOut(duration: duration)) {
            if let index = particles.firstIndex(where: { $0.id == particle.id }) {
                particles[index].position = CGPoint(x: endX, y: endY)
                particles[index].opacity = 0
            }
        }

        // Remove particle after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            particles.removeAll { $0.id == particle.id }
        }
    }
}

struct BurnParticle: Identifiable {
    let id: UUID
    var position: CGPoint
    var size: CGFloat
    var color: Color
    var opacity: Double
}

#Preview {
    HomeView()
}
