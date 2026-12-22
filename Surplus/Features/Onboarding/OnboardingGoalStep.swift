import SwiftUI

/// Screen 2: activity level, goal mode, weekly pace (G1).
struct OnboardingGoalStep: View {
    @Bindable var vm: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your goal")
                .font(Typography.screenTitle).headingTracking(size: 34)
                .foregroundStyle(Theme.textPrimary)
                .staggeredAppear(index: 0)

            Text("Goal").sectionLabel().staggeredAppear(index: 1)
            ForEach(Array(UserProfile.GoalMode.allCases.enumerated()), id: \.element) { index, mode in
                SelectableRow(title: mode.label, detail: mode.detail, isSelected: vm.goalMode == mode) {
                    vm.goalMode = mode
                }
                .staggeredAppear(index: 2 + index)
            }

            if vm.goalMode != .maintain {
                Text("Pace per week").sectionLabel().padding(.top, 6)
                Picker("Pace", selection: $vm.weeklyPaceKg) {
                    Text("0.25 kg").tag(0.25)
                    Text("0.5 kg").tag(0.5)
                    Text("0.75 kg").tag(0.75)
                }
                .pickerStyle(.segmented)
            }

            Text("Activity").sectionLabel().padding(.top, 6)
            ForEach(UserProfile.ActivityLevel.allCases, id: \.self) { level in
                SelectableRow(title: level.label, detail: level.detail, isSelected: vm.activityLevel == level) {
                    vm.activityLevel = level
                }
            }
        }
    }
}
