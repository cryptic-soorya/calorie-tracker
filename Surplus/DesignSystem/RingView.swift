import SwiftUI

/// Progress ring. Draws itself from 0 on appear (1.3 s ease-out); Reduce Motion skips the draw.
/// `progress` is 0...1 (values above 1 are clamped for the stroke).
struct RingView: View {
    let progress: Double
    var color: Color = Theme.calories
    var lineWidth: CGFloat = 12
    /// Spoken by VoiceOver, e.g. "Calories".
    let label: String

    @State private var drawn: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().stroke(Theme.line, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(drawn, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .onAppear { update(animated: true) }
        .onChange(of: progress) { update(animated: true) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(progress.formatted(.percent.precision(.fractionLength(0))))
    }

    private func update(animated: Bool) {
        if reduceMotion || !animated {
            drawn = progress
        } else {
            withAnimation(.easeOut(duration: 1.3)) { drawn = progress }
        }
    }
}

#Preview {
    RingView(progress: 0.72, label: "Calories")
        .frame(width: 160, height: 160)
        .padding()
        .background(Theme.bg)
}
