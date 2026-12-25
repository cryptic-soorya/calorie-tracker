import Foundation
import SwiftData

/// Manual add, edit, move and delete of food items (F7, F11).
/// Keeps one rule: a meal with no items doesn't stay in the store.
struct MealStore {
    let context: ModelContext
    var calendar: Calendar = .current

    /// Adds a new item to that day's meal of the drafted type, creating the meal if needed.
    func add(_ draft: ItemDraft, on date: Date) throws {
        let meal = try meal(draft.mealType, on: date) ?? newMeal(draft.mealType, on: date)
        let item = FoodItem(name: draft.trimmedName, sortIndex: nextIndex(in: meal))
        draft.apply(to: item)
        meal.items.append(item)
        try context.save()
    }

    /// Saves the form onto `item`, moving it if the meal type changed.
    func update(_ item: FoodItem, with draft: ItemDraft) throws {
        draft.apply(to: item)
        if let source = item.meal, source.mealType != draft.mealType {
            try move(item, from: source, to: draft.mealType)
        }
        try context.save()
    }

    func delete(_ item: FoodItem) throws {
        let meal = item.meal
        meal?.items.removeAll { $0 === item }
        context.delete(item)
        if let meal, meal.items.isEmpty { context.delete(meal) }
        try context.save()
    }

    /// Meal type to preselect for a new item, going by the clock.
    static func suggestedType(at date: Date, calendar: Calendar = .current) -> MealEntry.MealType {
        switch calendar.component(.hour, from: date) {
        case ..<11: .breakfast
        case ..<16: .lunch
        case ..<19: .snack
        default: .dinner
        }
    }

    private func move(_ item: FoodItem, from source: MealEntry, to type: MealEntry.MealType) throws {
        if let target = try meal(type, on: source.date) {
            source.items.removeAll { $0 === item }
            item.sortIndex = nextIndex(in: target)
            target.items.append(item)
            if source.items.isEmpty { context.delete(source) }
        } else if source.items.count == 1 {
            // Relabel the meal, which keeps its time and photo.
            source.mealType = type
        } else {
            let target = newMeal(type, on: source.date)
            source.items.removeAll { $0 === item }
            item.sortIndex = 0
            target.items.append(item)
        }
    }

    /// The latest meal of `type` on the same calendar day as `date`.
    private func meal(_ type: MealEntry.MealType, on date: Date) throws -> MealEntry? {
        guard let day = calendar.dateInterval(of: .day, for: date) else { return nil }
        let start = day.start, end = day.end
        let sameDay = FetchDescriptor<MealEntry>(
            predicate: #Predicate { $0.date >= start && $0.date < end },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        // Filtered in Swift: #Predicate can't compare stored enum values.
        return try context.fetch(sameDay).first { $0.mealType == type }
    }

    private func newMeal(_ type: MealEntry.MealType, on date: Date) -> MealEntry {
        let meal = MealEntry(date: date, mealType: type)
        context.insert(meal)
        return meal
    }

    private func nextIndex(in meal: MealEntry) -> Int {
        (meal.items.map(\.sortIndex).max() ?? -1) + 1
    }
}
