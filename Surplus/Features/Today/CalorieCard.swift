import SwiftUI

/// Calorie ring (outer) and protein ring (inner), remaining kcal, and the other macros.
struct CalorieCard: View {
    let summary: DaySummary

    @State private var shownKcal: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Side by side normally; stacked at accessibility text sizes so nothing gets squeezed.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 18))
            : AnyLayout(HStackLayout(spacing: 18))

        GlassCard(radius: 28) {
            VStack(spacing: 20) {
                layout {
                    rings
                    figures.frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack(spacing: 12) {
                    MacroBar(title: "Carbs", value: summary.carbsG, target: summary.goal?.carbsG ?? 0, color: Theme.textPrimary)
                    MacroBar(title: "Fat", value: summary.fatG, target: summary.goal?.fatG ?? 0, color: Theme.textSecondary)
                }
            }
            .padding(4)
        }
        .onAppear { countUp() }
        .onChange(of: summary.kcal) { countUp() }
    }

    private var rings: some View {
        ZStack {
            RingView(progress: DaySummary.progress(summary.kcal, of: summary.goal?.kcal ?? 0),
                     lineWidth: 14, label: "Calories")
            RingView(progress: DaySummary.progress(summary.proteinG, of: summary.goal?.proteinG ?? 0),
                     color: Theme.protein, lineWidth: 10, label: "Protein")
                .padding(20)
            VStack(spacing: 0) {
                CountUpText(value: shownKcal)
                    .font(Typography.ringNumber)
                    .foregroundStyle(Theme.calories)
                Text("of \(whole(summary.goal?.kcal ?? 0)) kcal")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(36)
        }
        .frame(width: 180, height: 180)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calories and protein")
        .accessibilityValue("\(whole(summary.kcal)) of \(whole(summary.goal?.kcal ?? 0)) kilocalories, \(whole(summary.proteinG)) of \(whole(summary.goal?.proteinG ?? 0)) grams of protein")
    }

    private var figures: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(summary.kcalRemaining >= 0 ? "To go" : "Over").sectionLabel()
                Text(whole(abs(summary.kcalRemaining)))
                    .font(Typography.cardTitle)
                    .foregroundStyle(Theme.textPrimary)
                    .contentTransition(.numericText())
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Protein").sectionLabel()
                Text("\(whole(summary.proteinG)) / \(whole(summary.goal?.proteinG ?? 0)) g")
                    .font(Typography.cardTitle)
                    .foregroundStyle(Theme.protein)
            }
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    private func whole(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }

    private func countUp() {
        if reduceMotion {
            shownKcal = summary.kcal
        } else {
            withAnimation(.easeOut(duration: 1.3)) { shownKcal = summary.kcal }
        }
    }
}
