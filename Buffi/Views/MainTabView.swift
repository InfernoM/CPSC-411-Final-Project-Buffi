import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                TodayView(selectedTab: $selectedTab)
            }
            .tabItem {
                Label("Today", systemImage: "house.fill")
            }
            .tag(0)

            NavigationStack {
                RoutineView()
            }
            .tabItem {
                Label("Routine", systemImage: "calendar")
            }
            .tag(1)

            NavigationStack {
                ExerciseLibraryView()
            }
            .tabItem {
                Label("Exercises", systemImage: "dumbbell.fill")
            }
            .tag(2)

            NavigationStack {
                StatsView()
            }
            .tabItem {
                Label("Stats", systemImage: "chart.bar.fill")
            }
            .tag(3)
        }
        .tint(.blue)
    }
}
