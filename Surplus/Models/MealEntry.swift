import Foundation
import SwiftData

@Model
final class MealEntry {
    enum MealType: String, Codable, CaseIterable { case breakfast, lunch, snack, dinner }
    enum Source: String, Codable { case photo, text, manual, barcode, template }

    var id: UUID
    var date: Date
    var mealType: MealType
    /// File name only (not a path) inside the app's photos folder; the container path changes between installs.
    var photoFilename: String?
    var source: Source
    /// Which provider produced the analysis ("gemini", "onDevice"), nil for manual entries.
    var aiProvider: String?
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \FoodItem.meal)
    var items: [FoodItem] = []

    init(date: Date = .now, mealType: MealType, source: Source = .manual, photoFilename: String? = nil, aiProvider: String? = nil) {
        self.id = UUID()
        self.date = date
        self.mealType = mealType
        self.source = source
        self.photoFilename = photoFilename
        self.aiProvider = aiProvider
        self.createdAt = .now
    }

    // Totals are computed from items, never stored, so edits can't leave them out of sync.
    var kcal: Double { items.reduce(0) { $0 + $1.kcal } }
    var proteinG: Double { items.reduce(0) { $0 + $1.proteinG } }
    var carbsG: Double { items.reduce(0) { $0 + $1.carbsG } }
    var fatG: Double { items.reduce(0) { $0 + $1.fatG } }
}
