import SwiftUI

/// "Label ........ [-] 175 cm [+]" row for numeric inputs. Buttons disable at the range limits.
struct StepperRow: View {
    let title: String
    @Binding var value: Double
    let step: Double
    let range: ClosedRange<Double>
    var unit: String = ""
    var fractionDigits: Int = 0

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(Typography.body)
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            stepButton("minus", delta: -step, label: "Decrease \(title)")
            Text("\(value.formatted(.number.precision(.fractionLength(fractionDigits)))) \(unit)")
                .font(Typography.cardTitle)
                .foregroundStyle(Theme.textPrimary)
                .monospacedDigit()
                .frame(minWidth: 84)
                .contentTransition(.numericText())
            stepButton("plus", delta: step, label: "Increase \(title)")
        }
        .sensoryFeedback(.impact(weight: .light), trigger: value)
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(value.formatted(.number.precision(.fractionLength(fractionDigits)))) \(unit)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: nudge(step)
            case .decrement: nudge(-step)
            @unknown default: break
            }
        }
    }

    private func stepButton(_ symbol: String, delta: Double, label: String) -> some View {
        let next = value + delta
        return Button { nudge(delta) } label: {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 36, height: 36)
                .background(Theme.line, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!range.contains(next))
        .opacity(range.contains(next) ? 1 : 0.35)
        .accessibilityLabel(label)
    }

    private func nudge(_ delta: Double) {
        value = min(max(value + delta, range.lowerBound), range.upperBound)
    }
}
