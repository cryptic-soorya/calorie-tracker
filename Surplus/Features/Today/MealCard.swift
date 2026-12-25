import SwiftUI

/// One logged meal: when, its totals, and each food as a tappable row.
struct MealCard: View {
    let meal: MealEntry
    let onSelect: (FoodItem) -> Void

    var body: some View {
        GlassCard(radius: 18) {
            VStack(alignment: .leading, spacing: 6) {
                header
                ForEach(meal.items.sorted { $0.sortIndex < $1.sortIndex }) { item in
                    Button { onSelect(item) } label: { row(item) }
                        .buttonStyle(.plain)
                        .accessibilityHint("Edit, move or delete")
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("\(meal.mealType.rawValue.capitalized) · \(meal.date.formatted(date: .omitted, time: .shortened))")
                .sectionLabel()
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(whole(meal.kcal))
                    .font(Typography.cardTitle)
                    .foregroundStyle(Theme.calories)
                Text("\(whole(meal.proteinG)) g protein")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.protein)
            }
            .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    private func row(_ item: FoodItem) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(Typography.body)
                    .foregroundStyle(Theme.textPrimary)
                if !item.portionText.isEmpty {
                    Text(item.portionText)
                        .font(Typography.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(whole(item.kcal)) kcal")
                .font(Typography.caption)
                .foregroundStyle(Theme.textSecondary)
                .monospacedDigit()
            Image(systemName: "chevron.right")
                .font(Typography.caption)
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func whole(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }
}
