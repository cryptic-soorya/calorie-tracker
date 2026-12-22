import SwiftUI

/// Screen 1: height, weight, age, sex (G1).
struct OnboardingBodyStep: View {
    @Bindable var vm: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("About you")
                .font(Typography.screenTitle).headingTracking(size: 34)
                .foregroundStyle(Theme.textPrimary)
                .staggeredAppear(index: 0)
            Text("Used once to work out your daily targets. It never leaves this phone.")
                .font(Typography.body).foregroundStyle(Theme.textSecondary)
                .staggeredAppear(index: 1)

            GlassCard {
                VStack(spacing: 18) {
                    StepperRow(title: "Height", value: $vm.heightCm, step: 1, range: 120...230, unit: "cm")
                    StepperRow(title: "Weight", value: $vm.weightKg, step: 0.5, range: 30...200, unit: "kg", fractionDigits: 1)
                    StepperRow(title: "Age", value: ageBinding, step: 1, range: 14...90, unit: "yrs")
                    Picker("Sex", selection: $vm.sex) {
                        ForEach(UserProfile.Sex.allCases, id: \.self) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .staggeredAppear(index: 2)
        }
    }

    /// `age` is an Int in the model; StepperRow works in Double.
    private var ageBinding: Binding<Double> {
        Binding(get: { Double(vm.age) }, set: { vm.age = Int($0) })
    }
}
