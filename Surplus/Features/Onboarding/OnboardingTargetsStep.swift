import SwiftUI

/// Screen 3: the calculated daily targets, all editable (G2).
struct OnboardingTargetsStep: View {
    @Bindable var vm: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Daily targets")
                .font(Typography.screenTitle).headingTracking(size: 34)
                .foregroundStyle(Theme.textPrimary)
                .staggeredAppear(index: 0)
            Text("Calculated from your stats. Change anything you like; you can edit these later too.")
                .font(Typography.body).foregroundStyle(Theme.textSecondary)
                .staggeredAppear(index: 1)

            GlassCard {
                VStack(spacing: 18) {
                    StepperRow(title: "Calories", value: $vm.kcal, step: 50, range: 1200...6000, unit: "kcal")
                    StepperRow(title: "Protein", value: $vm.proteinG, step: 5, range: 30...400, unit: "g")
                    StepperRow(title: "Carbs", value: $vm.carbsG, step: 5, range: 0...800, unit: "g")
                    StepperRow(title: "Fat", value: $vm.fatG, step: 5, range: 20...300, unit: "g")
                    StepperRow(title: "Water", value: $vm.waterMl, step: 250, range: 1000...6000, unit: "ml")
                }
            }
            .staggeredAppear(index: 2)
        }
    }
}
