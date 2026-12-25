import SwiftUI

/// One weigh-in: date, weight and the change since the one before.
struct WeightRow: View {
    let entry: WeightEntry
    let previousKg: Double?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year()))
                    .font(Typography.body)
                    .foregroundStyle(Theme.textPrimary)
                if let previousKg {
                    Text("\((entry.kg - previousKg).formatted(.number.precision(.fractionLength(1)).sign(strategy: .always(includingZero: false)))) kg")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(entry.kg.formatted(.number.precision(.fractionLength(1)))) kg")
                .font(Typography.cardTitle)
                .foregroundStyle(Theme.textPrimary)
            Image(systemName: "chevron.right")
                .font(Typography.caption)
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .monospacedDigit()
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
