import Foundation
import SwiftData
import Testing
@testable import Surplus

struct ModelsTests {
    @Test func containerOpensInMemory() throws {
        _ = try SurplusSchema.makeContainer(inMemory: true)
    }

    @Test func mealTotalsAreComputedFromItems() throws {
        let container = try SurplusSchema.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let meal = MealEntry(mealType: .breakfast)
        meal.items = [
            FoodItem(name: "Puttu", kcal: 200, proteinG: 4),
            FoodItem(name: "Kadala curry", kcal: 150, proteinG: 8),
        ]
        context.insert(meal)
        try context.save()

        #expect(meal.kcal == 350)
        #expect(meal.proteinG == 12)
        // SwiftData doesn't keep array order, so remove by name rather than "last".
        meal.items.removeAll { $0.name == "Kadala curry" }
        #expect(meal.kcal == 200)
    }

    @Test func deletingMealDeletesItsItems() throws {
        let container = try SurplusSchema.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let meal = MealEntry(mealType: .lunch)
        meal.items = [FoodItem(name: "Rice")]
        context.insert(meal)
        try context.save()

        context.delete(meal)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<FoodItem>()).isEmpty)
    }
}
