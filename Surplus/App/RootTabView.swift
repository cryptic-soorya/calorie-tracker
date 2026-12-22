import SwiftUI

/// App shell: the selected tab's screen with the floating glass bar pinned over the bottom.
struct RootTabView: View {
    @State private var selection: AppTab = .today
    @State private var showCamera = false

    var body: some View {
        Group {
            switch selection {
            case .today: TodayView()
            case .coach: TabPlaceholderView(title: "Coach", note: "Ask Surplus anything about your food. Arrives in Phase 4.")
            case .progress: TabPlaceholderView(title: "Progress", note: "Charts and streaks. Arrives in Phase 7.")
            case .stack: TabPlaceholderView(title: "Stack", note: "Supplements and reminders. Arrives in Phase 3.")
            }
        }
        // safeAreaInset makes scroll content stop above the bar instead of hiding behind it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FloatingTabBar(selection: $selection) { showCamera = true }
        }
        .background(Theme.bg)
        .sheet(isPresented: $showCamera) {
            TabPlaceholderView(title: "Log a meal", note: "Camera and photo picker arrive in task 2.5.")
                .presentationDetents([.medium])
        }
    }
}

#Preview {
    RootTabView()
        .modelContainer(try! SurplusSchema.makeContainer(inMemory: true))
}
