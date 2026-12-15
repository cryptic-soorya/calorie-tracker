import SwiftUI

/// Temporary design-system showcase. Replaced by RootTabView in task 1.5.
struct PlaceholderView: View {
    @State private var kcal: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Surplus")
                .font(Typography.screenTitle)
                .headingTracking(size: 34)
                .foregroundStyle(Theme.textPrimary)
                .staggeredAppear(index: 0)

            GlassCard {
                HStack(spacing: 20) {
                    ZStack {
                        RingView(progress: 0.72, label: "Calories")
                        CountUpText(value: kcal)
                            .font(Typography.ringNumber)
                            .foregroundStyle(Theme.calories)
                    }
                    .frame(width: 130, height: 130)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Calories").sectionLabel()
                        Text("1,800 left").font(Typography.cardTitle).foregroundStyle(Theme.textPrimary)
                    }
                }
            }
            .staggeredAppear(index: 1)

            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.bg)
        .onAppear {
            if reduceMotion { kcal = 2160 } else { withAnimation(.easeOut(duration: 1.3)) { kcal = 2160 } }
        }
    }
}

#Preview { PlaceholderView() }
