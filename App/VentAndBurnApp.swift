import SwiftUI
import SwiftData

@main
struct VentAndBurnApp: App {
    @State private var selectedTab: Tab = .home
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(selectedTab: $selectedTab)
                .preferredColorScheme(.dark)
                .onAppear {
                    // Request notification permission on first launch
                    NotificationManager.shared.requestPermission { granted in
                        if granted {
                            print("Notification permission granted")
                        }
                    }
                }
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        // Check for missed reminders when app becomes active
                        NotificationManager.shared.checkForMissedReminders()
                    }
                }
        }
        .modelContainer(for: VentSession.self)
    }
}

struct ContentView: View {
    @Binding var selectedTab: Tab

    var body: some View {
        ZStack {
            // Main content - full screen
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .calendar:
                    CalendarView()
                case .archive:
                    ArchiveView()
                case .insights:
                    InsightsView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Tab bar - overlaid at bottom so gradient shows through
            VStack {
                Spacer()
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
    }
}

#Preview {
    ContentView(selectedTab: .constant(.home))
}
