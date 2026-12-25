import SwiftData
import SwiftUI

/// Everything below the header for one day. The `@Query` is limited to that day's meals.
struct DayContentView: View {
    private let day: Date
    @Query private var meals: [MealEntry]
    @Query private var goals: [Goal]
    @State private var editing: ItemEditorSheet.Target?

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

        WaterCard(day: day, target: summary.goal?.waterMl ?? 3000)
            .staggeredAppear(index: 2)

        mealsHeader
            .staggeredAppear(index: 3)

        if summary.meals.isEmpty {
            emptyState.staggeredAppear(index: 4)
        } else {
            ForEach(Array(summary.meals.enumerated()), id: \.element.id) { index, meal in
                MealCard(meal: meal) { editing = .edit($0) }
                    .staggeredAppear(index: 4 + index)
            }
        }
    }

    private var mealsHeader: some View {
        HStack {
            Text("Meals")
                .font(Typography.cardTitle)
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button("Add food", systemImage: "plus") { editing = .new }
                .font(Typography.body)
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Theme.line, in: Capsule())
                .buttonStyle(.plain)
        }
        .padding(.top, 4)
        // Attached here because the header is always present, whatever the meals do.
        .sheet(item: $editing) { ItemEditorSheet(target: $0) }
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
