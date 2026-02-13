import SwiftUI

struct SettingsView: View {
    @State private var dailyReminderEnabled = true
    @State private var soundEnabled = true
    @State private var hapticEnabled = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Settings")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.ventTextPrimary)

                // Reminders Section
                SettingsSection(title: "Reminders") {
                    SettingRow(
                        icon: "bell.fill",
                        iconColor: .ventAccentOrange,
                        title: "Daily Reminder",
                        subtitle: "9:00 PM"
                    ) {
                        Toggle("", isOn: $dailyReminderEnabled)
                            .tint(.ventAccentOrange)
                    }
                }

                // Preferences Section
                SettingsSection(title: "Preferences") {
                    SettingRow(
                        icon: "speaker.wave.2.fill",
                        iconColor: .ventAccentOrange,
                        title: "Sound Effects"
                    ) {
                        Toggle("", isOn: $soundEnabled)
                            .tint(.ventAccentOrange)
                    }

                    SettingRow(
                        icon: "iphone.radiowaves.left.and.right",
                        iconColor: .ventAccentPurple,
                        title: "Haptic Feedback"
                    ) {
                        Toggle("", isOn: $hapticEnabled)
                            .tint(.ventAccentOrange)
                    }
                }

                // Data Section
                SettingsSection(title: "Data") {
                    SettingRow(
                        icon: "trash.fill",
                        iconColor: .ventDanger,
                        title: "Delete All Data",
                        isDanger: true
                    ) {
                        EmptyView()
                    }
                }

                // Support Section
                SettingsSection(title: "Support") {
                    SettingRow(
                        icon: "questionmark.circle.fill",
                        iconColor: .ventAccentBlue,
                        title: "FAQs",
                        showChevron: true
                    ) {
                        EmptyView()
                    }
                }

                // Legal Section
                SettingsSection(title: "Legal") {
                    SettingRow(
                        icon: "doc.text.fill",
                        iconColor: .ventTextTertiary,
                        title: "Terms & Conditions",
                        showChevron: true
                    ) {
                        EmptyView()
                    }

                    SettingRow(
                        icon: "lock.fill",
                        iconColor: .ventTextTertiary,
                        title: "Privacy Policy",
                        showChevron: true
                    ) {
                        EmptyView()
                    }
                }

                // About Section
                VStack(spacing: 12) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.ventFlame)

                    Text("Vent & Burn")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.ventTextPrimary)

                    Text("Version 1.0.0")
                        .font(.system(size: 12))
                        .foregroundColor(.ventTextTertiary)

                    Text("© 2025 BravioAI. All rights reserved.")
                        .font(.system(size: 11))
                        .foregroundColor(.ventTextTertiary.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
            .padding(20)
        }
        .background(
            ZStack {
                Color(hex: "#1a1410")
                // Subtle ember glow at bottom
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

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.ventTextTertiary)
                .tracking(1)

            VStack(spacing: 0) {
                content
            }
            .background(Color.ventSurface)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.ventBorder, lineWidth: 1)
            )
        }
    }
}

// MARK: - Setting Row
struct SettingRow<Accessory: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    var subtitle: String? = nil
    var isDanger: Bool = false
    var showChevron: Bool = false
    @ViewBuilder let accessory: Accessory

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(iconColor)
                .frame(width: 32, height: 32)
                .background(iconColor.opacity(0.2))
                .cornerRadius(8)

            // Title & Subtitle
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(isDanger ? .ventDanger : .ventTextPrimary)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.ventTextTertiary)
                }
            }

            Spacer()

            // Accessory
            accessory

            // Chevron
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.ventTextTertiary)
            }
        }
        .padding(14)
        .contentShape(Rectangle())
    }
}

// MARK: - Preview
#Preview {
    SettingsView()
}
