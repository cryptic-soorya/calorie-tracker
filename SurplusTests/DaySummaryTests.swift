import Foundation
import SwiftData
import Testing
@testable import Surplus

struct DaySummaryTests {
    @Test func totalsRemainingAndOrder() throws {
        let container = try SurplusSchema.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let dinner = MealEntry(mealType: .dinner)
        let breakfast = MealEntry(mealType: .breakfast)
        context.insert(dinner)
        context.insert(breakfast)
        dinner.items = [FoodItem(name: "Chapati", kcal: 300, proteinG: 9)]
        breakfast.items = [FoodItem(name: "Puttu", kcal: 200, proteinG: 4)]

        let summary = DaySummary(meals: [dinner, breakfast],
                                 goal: Goal(kcal: 400, proteinG: 100, carbsG: 0, fatG: 0))

        #expect(summary.kcal == 500)
        #expect(summary.proteinG == 13)
        #expect(summary.kcalRemaining == -100)
        #expect(summary.meals.map(\.mealType) == [.breakfast, .dinner])
    }

    @Test func progressWithoutTargetIsZero() {
        #expect(DaySummary.progress(500, of: 0) == 0)
        #expect(DaySummary.progress(500, of: 2000) == 0.25)
    }

    @Test func eachDayUsesTheGoalInForceThen() throws {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let yesterday = try #require(calendar.date(byAdding: .day, value: -1, to: today))
        let old = Goal(kcal: 2500, proteinG: 100, carbsG: 0, fatG: 0, effectiveFrom: yesterday)
        let new = Goal(kcal: 3000, proteinG: 120, carbsG: 0, fatG: 0,
                       effectiveFrom: today.addingTimeInterval(3600))

        #expect(DaySummary.goal(for: yesterday, in: [new, old])?.kcal == 2500)
        #expect(DaySummary.goal(for: today, in: [new, old])?.kcal == 3000)
    }
}
