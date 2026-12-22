import SwiftData
import SwiftUI

/// Hosts the 3 onboarding screens with a progress bar and Back / Continue footer.
struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var vm = OnboardingViewModel()
    @State private var saveError: String?

    var body: some View {
        VStack(spacing: 0) {
            progressBar
            ScrollView {
                Group {
                    switch vm.step {
                    case .body: OnboardingBodyStep(vm: vm)
                    case .goal: OnboardingGoalStep(vm: vm)
                    case .targets: OnboardingTargetsStep(vm: vm)
                    }
                }
                .id(vm.step) // new identity per step, so each screen re-runs its rise-in
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            footer
        }
        .background(Theme.bg)
        .alert("Couldn't save", isPresented: Binding(get: { saveError != nil }, set: { if !$0 { saveError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveError ?? "")
        }
    }

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(OnboardingViewModel.Step.allCases, id: \.self) { step in
                Capsule()
                    .fill(step.rawValue <= vm.step.rawValue ? Theme.textPrimary : Theme.line)
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(vm.step.rawValue + 1) of \(OnboardingViewModel.Step.allCases.count)")
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Button(vm.isLastStep ? "Start tracking" : "Continue") {
                advance()
            }
            .buttonStyle(.primary)

            // Keeps the layout stable on step 1, where there is nothing to go back to.
            Button("Back") { move { vm.back() } }
                .font(Typography.body)
                .foregroundStyle(Theme.textSecondary)
                .frame(minHeight: 44)
                .opacity(vm.isFirstStep ? 0 : 1)
                .disabled(vm.isFirstStep)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .sensoryFeedback(.selection, trigger: vm.step)
    }

    private func advance() {
        guard vm.isLastStep else { return move { vm.next() } }
        do {
            try vm.save(in: context)
            Haptics.success()
            // AppRootView watches @Query<UserProfile>, so it swaps to the app by itself.
        } catch {
            saveError = error.localizedDescription
        }
    }

    private func move(_ change: () -> Void) {
        if reduceMotion { change() } else { withAnimation(.easeInOut(duration: 0.25)) { change() } }
    }
}

#Preview {
    OnboardingView()
        .modelContainer(try! SurplusSchema.makeContainer(inMemory: true))
}
