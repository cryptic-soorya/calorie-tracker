import SwiftData

/// The single list of stored models, used by the app, previews and tests.
/// Adding a model here is a safe (lightweight) migration; renaming or removing stored properties is not (CLAUDE.md rule 8).
enum SurplusSchema {
    static var models: [any PersistentModel.Type] {
        [
            UserProfile.self, Goal.self, MealEntry.self, FoodItem.self, FoodTemplate.self,
            Supplement.self, SupplementDose.self, WeightEntry.self, WaterEntry.self,
            WaterContainer.self, ChatMessage.self,
        ]
    }

    /// `inMemory: true` for previews and tests, so nothing touches the real store.
    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(models)
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [config])
    }
}
