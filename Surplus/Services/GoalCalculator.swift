import Foundation

/// Turns body stats + goal mode into daily targets (PRD G2, W4).
/// Pure value-in / value-out: no SwiftData, no clock, so it is trivial to unit test.
enum GoalCalculator {
    struct Input: Sendable, Equatable {
        var weightKg: Double
        var heightCm: Double
        var age: Int
        var sex: UserProfile.Sex
        var activityLevel: UserProfile.ActivityLevel
        var goalMode: UserProfile.GoalMode
        /// Magnitude of weekly change in kg. The sign is decided by `goalMode`.
        var weeklyPaceKg: Double
    }

    struct Targets: Sendable, Equatable {
        var kcal: Double
        var proteinG: Double
        var carbsG: Double
        var fatG: Double
        var waterMl: Double
    }

    /// Roughly 7700 kcal per kg of body weight change.
    static let kcalPerKg = 7700.0
    static let fatShareOfCalories = 0.25

    /// Mifflin-St Jeor resting energy, kcal/day. `.other` uses the midpoint of the two constants.
    static func bmr(weightKg: Double, heightCm: Double, age: Int, sex: UserProfile.Sex) -> Double {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age)
        switch sex {
        case .male: return base + 5
        case .female: return base - 161
        case .other: return base - 78
        }
    }

    static func activityFactor(_ level: UserProfile.ActivityLevel) -> Double {
        switch level {
        case .sedentary: 1.2
        case .light: 1.375
        case .moderate: 1.55
        case .active: 1.725
        case .veryActive: 1.9
        }
    }

    /// Protein per kg of body weight. Higher when cutting to protect muscle.
    static func proteinPerKg(_ mode: UserProfile.GoalMode) -> Double {
        switch mode {
        case .gain: 1.8
        case .maintain: 1.6
        case .lose: 2.0
        }
    }

    /// Daily kcal adjustment from the weekly pace. Gain adds, lose subtracts, maintain is zero.
    static func dailyAdjustment(mode: UserProfile.GoalMode, weeklyPaceKg: Double) -> Double {
        let perDay = abs(weeklyPaceKg) * kcalPerKg / 7
        switch mode {
        case .gain: return perDay
        case .maintain: return 0
        case .lose: return -perDay
        }
    }

    /// W4: 35 ml/kg, +500 ml on training days, rounded to 0.25 L, minimum 2.5 L.
    static func waterTargetMl(weightKg: Double, trainingDay: Bool = false) -> Double {
        let raw = 35 * weightKg + (trainingDay ? 500 : 0)
        let rounded = (raw / 250).rounded() * 250
        return max(2500, rounded)
    }

    static func targets(for input: Input) -> Targets {
        let bmr = bmr(weightKg: input.weightKg, heightCm: input.heightCm, age: input.age, sex: input.sex)
        let tdee = bmr * activityFactor(input.activityLevel)
        let kcal = roundTo(tdee + dailyAdjustment(mode: input.goalMode, weeklyPaceKg: input.weeklyPaceKg), step: 10)

        let proteinG = roundTo(proteinPerKg(input.goalMode) * input.weightKg, step: 5)
        let fatG = roundTo(kcal * fatShareOfCalories / 9, step: 5)
        // Carbs fill whatever calories protein (4 kcal/g) and fat (9 kcal/g) leave.
        let carbsG = max(0, roundTo((kcal - proteinG * 4 - fatG * 9) / 4, step: 5))

        return Targets(
            kcal: kcal,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            waterMl: waterTargetMl(weightKg: input.weightKg)
        )
    }

    private static func roundTo(_ value: Double, step: Double) -> Double {
        (value / step).rounded() * step
    }
}
