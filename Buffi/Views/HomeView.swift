// Provides navigation for the original Buffi home screen

import SwiftUI

struct HomeView: View {
    // Builds the interface for home
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Welcome to Buffi, a personalized fitness tracker!")
                    .font(.system(size: 22, weight: .semibold))

                NavigationLink {
                    AddEditExerciseView()
                } label: {
                    menuCard(title: "Add / Edit Exercises", subtitle: "Manage your exercises", icon: "dumbbell.fill")
                }
                NavigationLink {
                    ExerciseListView()
                } label: {
                    menuCard(title: "Today's Exercises", subtitle: Date().formatted(date: .complete, time: .omitted), icon: "calendar")
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.top, 24)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    AddEditExerciseView()
                } label: {
                    Image(systemName: "plus")
                        .accessibilityLabel("Add Exercise")
                }
            }
        }
    }

    // Builds a navigation card for the original home screen
    private func menuCard(title: String, subtitle: String, icon: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 18, weight: .semibold))
                Text(subtitle).font(.system(size: 13)).foregroundStyle(.gray)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(minHeight: 90)
        .background(Color(white: 0.10), in: RoundedRectangle(cornerRadius: 14))
    }
}
