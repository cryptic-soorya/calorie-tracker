import SwiftData
import SwiftUI

/// The Today tab (G3): date header, then the day's rings and meals.
struct TodayView: View {
    @State private var now = Date.now
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header.staggeredAppear(index: 0)
                DayContentView(day: now)
                    // A new day is a new identity, which rebuilds the @Query inside.
                    .id(Calendar.current.startOfDay(for: now))
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(Theme.bg)
        .onChange(of: scenePhase) { if scenePhase == .active { now = .now } }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            now = .now
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(now.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)))
                .sectionLabel()
            Text("Today")
                .font(Typography.screenTitle).headingTracking(size: 34)
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

#Preview("Empty") {
    TodayView()
        .modelContainer(try! SurplusSchema.makeContainer(inMemory: true))
}

#Preview("With meals") {
    let container = try! SurplusSchema.makeContainer(inMemory: true)
    container.mainContext.insert(Goal(kcal: 3000, proteinG: 140, carbsG: 380, fatG: 90))
    let meal = MealEntry(mealType: .breakfast)
    meal.items = [
        FoodItem(name: "Puttu", kcal: 320, proteinG: 7, carbsG: 68, fatG: 3),
        FoodItem(name: "Kadala curry", kcal: 210, proteinG: 11, carbsG: 27, fatG: 7, sortIndex: 1),
    ]
    container.mainContext.insert(meal)
    return TodayView().modelContainer(container)
}
