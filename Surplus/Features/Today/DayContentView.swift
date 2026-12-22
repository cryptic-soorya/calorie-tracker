import SwiftData
import SwiftUI

/// Everything below the header for one day. The `@Query` is limited to that day's meals.
struct DayContentView: View {
    private let day: Date
    @Query private var meals: [MealEntry]
    @Query private var goals: [Goal]

    init(day: Date) {
        self.day = day
        let start = Calendar.current.startOfDay(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? start
        _meals = Query(filter: #Predicate<MealEntry> { $0.date >= start && $0.date < end })
    }

    var body: some View {
        let summary = DaySummary(meals: meals, goal: DaySummary.goal(for: day, in: goals))

        CalorieCard(summary: summary)
            .staggeredAppear(index: 1)

        Text("Meals")
            .font(Typography.cardTitle)
            .foregroundStyle(Theme.textPrimary)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 4)
            .staggeredAppear(index: 2)

        if summary.meals.isEmpty {
            emptyState.staggeredAppear(index: 3)
        } else {
            ForEach(Array(summary.meals.enumerated()), id: \.element.id) { index, meal in
                MealCard(meal: meal)
                    .staggeredAppear(index: 3 + index)
            }
        }
    }

    private var emptyState: some View {
        Text("Nothing logged yet. Breakfast first.")
            .font(Typography.body)
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity, minHeight: 72)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: 1, dash: [5]))
            )
    }
}
