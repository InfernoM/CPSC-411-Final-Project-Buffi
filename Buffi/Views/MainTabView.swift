import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var selectedTab = 0
    @State private var showLibraryError = false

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
        .task {
            do {
                try ExerciseLibraryData.seedExercises(
                    context: modelContext
                )
            } catch {
                modelContext.rollback()
                showLibraryError = true
                print("Exercise library error: \(error)")
            }
        }
        .alert(
            "Exercise Library Error",
            isPresented: $showLibraryError
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The exercise library could not be initialized.")
        }
    }
}
