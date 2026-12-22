import Foundation

/// One day's totals against that day's targets (G3). Computed on the fly, never stored.
struct DaySummary {
    /// The day's meals, ordered breakfast → dinner, then by time.
    let meals: [MealEntry]
    let goal: Goal?

    init(meals: [MealEntry], goal: Goal?) {
        let order = MealEntry.MealType.allCases
        self.meals = meals.sorted {
            let a = order.firstIndex(of: $0.mealType) ?? 0
            let b = order.firstIndex(of: $1.mealType) ?? 0
            return a == b ? $0.date < $1.date : a < b
        }
        self.goal = goal
    }

    var kcal: Double { meals.reduce(0) { $0 + $1.kcal } }
    var proteinG: Double { meals.reduce(0) { $0 + $1.proteinG } }
    var carbsG: Double { meals.reduce(0) { $0 + $1.carbsG } }
    var fatG: Double { meals.reduce(0) { $0 + $1.fatG } }

    /// Negative once the target is passed.
    var kcalRemaining: Double { (goal?.kcal ?? 0) - kcal }

    /// 0 when there is no target, so rings never divide by zero.
    static func progress(_ value: Double, of target: Double) -> Double {
        target > 0 ? value / target : 0
    }

    /// The latest goal that had taken effect by the end of `day`, so old days keep old targets.
    static func goal(for day: Date, in goals: [Goal], calendar: Calendar = .current) -> Goal? {
        guard let end = calendar.dateInterval(of: .day, for: day)?.end else { return nil }
        return goals
            .filter { $0.effectiveFrom < end }
            .max { $0.effectiveFrom < $1.effectiveFrom }
    }
}
