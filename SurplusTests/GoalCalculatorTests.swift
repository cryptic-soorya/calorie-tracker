import Testing
@testable import Surplus

struct GoalCalculatorTests {
    private func input(
        weight: Double = 60, height: Double = 175, age: Int = 23,
        sex: UserProfile.Sex = .male, activity: UserProfile.ActivityLevel = .moderate,
        mode: UserProfile.GoalMode = .gain, pace: Double = 0.25
    ) -> GoalCalculator.Input {
        .init(weightKg: weight, heightCm: height, age: age, sex: sex,
              activityLevel: activity, goalMode: mode, weeklyPaceKg: pace)
    }

    @Test func mifflinStJeorMale() {
        // 10*60 + 6.25*175 - 5*23 + 5 = 1583.75
        #expect(GoalCalculator.bmr(weightKg: 60, heightCm: 175, age: 23, sex: .male) == 1583.75)
    }

    @Test func mifflinStJeorFemale() {
        // 10*60 + 6.25*165 - 5*30 - 161 = 1320.25
        #expect(GoalCalculator.bmr(weightKg: 60, heightCm: 165, age: 30, sex: .female) == 1320.25)
    }

    @Test func gainAddsSurplusLoseSubtractsMaintainIsZero() {
        // 0.25 kg/week * 7700 / 7 = 275 kcal/day
        #expect(GoalCalculator.dailyAdjustment(mode: .gain, weeklyPaceKg: 0.25) == 275)
        #expect(GoalCalculator.dailyAdjustment(mode: .lose, weeklyPaceKg: 0.25) == -275)
        #expect(GoalCalculator.dailyAdjustment(mode: .maintain, weeklyPaceKg: 0.25) == 0)
        // The sign of the stored pace must not flip the direction.
        #expect(GoalCalculator.dailyAdjustment(mode: .gain, weeklyPaceKg: -0.25) == 275)
    }

    @Test func gainTargetsForTypicalUser() {
        let t = GoalCalculator.targets(for: input())
        // TDEE = 1583.75 * 1.55 = 2454.8; + 275 = 2729.8 -> 2730
        #expect(t.kcal == 2730)
        #expect(t.proteinG == 110)   // 1.8 * 60 = 108 -> 110
        #expect(t.fatG == 75)        // 2730 * 0.25 / 9 = 75.8 -> 75
        // (2730 - 440 - 675) / 4 = 403.75 -> 405
        #expect(t.carbsG == 405)
    }

    @Test func gainIsHigherThanMaintainIsHigherThanLose() {
        let gain = GoalCalculator.targets(for: input(mode: .gain)).kcal
        let maintain = GoalCalculator.targets(for: input(mode: .maintain)).kcal
        let lose = GoalCalculator.targets(for: input(mode: .lose)).kcal
        #expect(gain > maintain)
        #expect(maintain > lose)
    }

    @Test func macrosRoughlyAddUpToCalories() {
        let t = GoalCalculator.targets(for: input(weight: 72, activity: .active))
        let fromMacros = t.proteinG * 4 + t.carbsG * 4 + t.fatG * 9
        #expect(abs(fromMacros - t.kcal) <= 40) // rounding to 5 g steps
    }

    @Test func waterTargetRules() {
        #expect(GoalCalculator.waterTargetMl(weightKg: 60) == 2500)          // 2100 -> min 2500
        #expect(GoalCalculator.waterTargetMl(weightKg: 80) == 2750)          // 2800 -> nearest 250 = 2750
        #expect(GoalCalculator.waterTargetMl(weightKg: 80, trainingDay: true) == 3250) // 3300 -> 3250
        #expect(GoalCalculator.waterTargetMl(weightKg: 100) == 3500)
    }

    @Test func carbsNeverNegative() {
        // Absurd input: tiny kcal, huge weight -> protein + fat exceed calories.
        let t = GoalCalculator.targets(for: input(weight: 150, height: 120, age: 90, sex: .female, activity: .sedentary, mode: .lose, pace: 1))
        #expect(t.carbsG >= 0)
    }
}
