import SwiftUI

/// One logged meal: when, what, and its calories and protein.
struct MealCard: View {
    let meal: MealEntry

    var body: some View {
        GlassCard(radius: 18) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(meal.mealType.rawValue.capitalized) · \(meal.date.formatted(date: .omitted, time: .shortened))")
                        .sectionLabel()
                    Text(itemNames)
                        .font(Typography.body)
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(meal.kcal.formatted(.number.precision(.fractionLength(0))))
                        .font(Typography.cardTitle)
                        .foregroundStyle(Theme.calories)
                    Text("\(meal.proteinG.formatted(.number.precision(.fractionLength(0)))) g protein")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.protein)
                }
                .monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var itemNames: String {
        meal.items
            .sorted { $0.sortIndex < $1.sortIndex }
            .map(\.name)
            .joined(separator: ", ")
    }
}
