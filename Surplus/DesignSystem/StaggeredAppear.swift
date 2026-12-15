import SwiftUI

/// Rise 16 pt + fade in, delayed by `index × 80 ms` (PRD §6.4).
/// With Reduce Motion on, it's a plain fade with no movement.
private struct StaggeredAppear: ViewModifier {
    let index: Int
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 16)
            .onAppear {
                let animation: Animation = reduceMotion
                    ? .easeIn(duration: 0.2)
                    : .spring(response: 0.5, dampingFraction: 0.85)
                withAnimation(animation.delay(Double(index) * 0.08)) { shown = true }
            }
    }
}

extension View {
    /// `.staggeredAppear(index: 2)`: third card in the stack.
    func staggeredAppear(index: Int) -> some View {
        modifier(StaggeredAppear(index: index))
    }
}
