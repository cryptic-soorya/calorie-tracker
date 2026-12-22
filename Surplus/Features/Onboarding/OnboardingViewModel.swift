import Foundation
import Observation
import SwiftData

/// Form state for the 3 onboarding screens. Holds no UI; targets come from `GoalCalculator`.
@MainActor @Observable
final class OnboardingViewModel {
    enum Step: Int, CaseIterable { case body, goal, targets }

    var step: Step = .body

    // Screen 1: body
    var heightCm = 175.0
    var weightKg = 60.0
    var age = 22
    var sex: UserProfile.Sex = .male

    // Screen 2: goal
    var activityLevel: UserProfile.ActivityLevel = .moderate
    var goalMode: UserProfile.GoalMode = .gain
    /// Always positive here; the sign is applied from `goalMode` when saving.
    var weeklyPaceKg = 0.25

    // Screen 3: targets (calculated, then editable)
    var kcal = 0.0
    var proteinG = 0.0
    var carbsG = 0.0
    var fatG = 0.0
    var waterMl = 0.0

    var isFirstStep: Bool { step == .body }
    var isLastStep: Bool { step == .targets }

    var calculatorInput: GoalCalculator.Input {
        .init(weightKg: weightKg, heightCm: heightCm, age: age, sex: sex,
              activityLevel: activityLevel, goalMode: goalMode, weeklyPaceKg: weeklyPaceKg)
    }

    func applyCalculatedTargets() {
        let t = GoalCalculator.targets(for: calculatorInput)
        kcal = t.kcal
        proteinG = t.proteinG
        carbsG = t.carbsG
        fatG = t.fatG
        waterMl = t.waterMl
    }

    func next() {
        guard let following = Step(rawValue: step.rawValue + 1) else { return }
        // Entering the targets screen recalculates, so going back and changing stats is reflected.
        if following == .targets { applyCalculatedTargets() }
        step = following
    }

    func back() {
        if let previous = Step(rawValue: step.rawValue - 1) { step = previous }
    }

    /// Creates the profile, first goal and first weight entry. Called once, from the last screen.
    func save(in context: ModelContext, now: Date = .now, calendar: Calendar = .current) throws {
        let signedPace: Double = switch goalMode {
        case .gain: abs(weeklyPaceKg)
        case .lose: -abs(weeklyPaceKg)
        case .maintain: 0
        }
        context.insert(UserProfile(
            heightCm: heightCm, sex: sex,
            birthYear: calendar.component(.year, from: now) - age,
            activityLevel: activityLevel, goalMode: goalMode, weeklyPaceKg: signedPace
        ))
        context.insert(Goal(kcal: kcal, proteinG: proteinG, carbsG: carbsG, fatG: fatG,
                            waterMl: waterMl, effectiveFrom: now))
        context.insert(WeightEntry(date: now, kg: weightKg))
        try context.save()
    }
}
