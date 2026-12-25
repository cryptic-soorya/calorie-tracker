import Foundation
import SwiftData
import Testing
@testable import Surplus

struct MealStoreTests {
    private let container: ModelContainer
    private let store: MealStore
    private let noon = Calendar.current.startOfDay(for: .now).addingTimeInterval(12 * 3600)

    init() throws {
        container = try SurplusSchema.makeContainer(inMemory: true)
        store = MealStore(context: ModelContext(container))
    }

    private func draft(_ name: String, _ type: MealEntry.MealType, kcal: String = "100") -> ItemDraft {
        var draft = ItemDraft(mealType: type)
        draft.name = name
        draft.kcal = kcal
        return draft
    }

    private func meals() throws -> [MealEntry] {
        try store.context.fetch(FetchDescriptor<MealEntry>())
    }

    @Test func addingReusesTheSameMeal() throws {
        try store.add(draft("Puttu", .breakfast), on: noon)
        try store.add(draft("Kadala", .breakfast), on: noon)

        let meal = try #require(try meals().first)
        #expect(try meals().count == 1)
        #expect(meal.kcal == 200)
        #expect(meal.items.map(\.sortIndex).sorted() == [0, 1])
    }

    @Test func movingSplitsThenMergesMeals() throws {
        try store.add(draft("Puttu", .breakfast), on: noon)
        try store.add(draft("Tea", .breakfast), on: noon)
        let tea = try #require(try meals().first?.items.first { $0.name == "Tea" })

        try store.update(tea, with: draft("Tea", .snack))
        #expect(try meals().count == 2)
        #expect(tea.meal?.mealType == .snack)

        try store.update(tea, with: draft("Tea", .breakfast))
        #expect(try meals().count == 1)
        #expect(tea.meal?.items.count == 2)
    }

    @Test func movingTheOnlyItemKeepsTheMeal() throws {
        try store.add(draft("Rice", .lunch), on: noon)
        let meal = try #require(try meals().first)
        let id = meal.id

        try store.update(try #require(meal.items.first), with: draft("Rice", .dinner))

        #expect(try meals().map(\.id) == [id])
        #expect(meal.mealType == .dinner)
    }

    @Test func deletingTheLastItemRemovesTheMeal() throws {
        try store.add(draft("Rice", .lunch), on: noon)
        let item = try #require(try meals().first?.items.first)

        try store.delete(item)

        #expect(try meals().isEmpty)
        #expect(try store.context.fetch(FetchDescriptor<FoodItem>()).isEmpty)
    }

    @Test func numberParsingAndValidation() {
        #expect(ItemDraft.number("") == 0)
        #expect(ItemDraft.number("12,5") == 12.5)
        #expect(ItemDraft.number("-3") == nil)
        #expect(ItemDraft.number("1.2.3") == nil)
        #expect(!draft("  ", .lunch).isValid)
        #expect(!draft("Rice", .lunch, kcal: "abc").isValid)
    }

    @Test func onlyChangedNutritionBecomesManual() {
        let item = FoodItem(name: "Dosa", kcal: 120, confidence: 0.5, nutritionSource: .ai)
        var edit = ItemDraft(item: item)
        edit.name = "Masala dosa"
        edit.apply(to: item)
        #expect(item.nutritionSource == .ai)

        edit.kcal = "250"
        edit.apply(to: item)
        #expect(item.nutritionSource == .manual)
        #expect(item.confidence == 1)
    }
}
