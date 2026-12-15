import SwiftUI

/// A number that counts up from 0 when it appears (PRD §6.4).
/// SwiftUI can interpolate any `Double` listed in `animatableData`, so changing `value`
/// inside `withAnimation` makes the displayed digits tick through every intermediate value.
struct CountUpText: View, Animatable {
    var value: Double
    var format: FloatingPointFormatStyle<Double> = .number.precision(.fractionLength(0))

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(value.formatted(format))
            .monospacedDigit()
    }
}
