import SwiftUI

/// Label, thin bar that grows from the left, and "value / target g".
struct MacroBar: View {
    let title: String
    let value: Double
    let target: Double
    let color: Color

    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Typography.caption)
                .foregroundStyle(Theme.textSecondary)
            Capsule()
                .fill(Theme.line)
                .frame(height: 6)
                .overlay(alignment: .leading) {
                    GeometryReader { geo in
                        Capsule()
                            .fill(color)
                            .frame(width: geo.size.width * min(max(DaySummary.progress(value, of: target), 0), 1))
                            .scaleEffect(x: shown ? 1 : 0, anchor: .leading)
                    }
                }
            Text("\(value.formatted(.number.precision(.fractionLength(0)))) / \(target.formatted(.number.precision(.fractionLength(0)))) g")
                .font(Typography.caption)
                .foregroundStyle(Theme.textPrimary)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            if reduceMotion {
                shown = true
            } else {
                withAnimation(.easeOut(duration: 1.1).delay(0.5)) { shown = true }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
