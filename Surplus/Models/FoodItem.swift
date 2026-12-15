import Foundation
import SwiftData

/// One food line inside a meal (or inside a saved template).
@Model
final class FoodItem {
    enum CookingFat: String, Codable, CaseIterable { case none, light, normal, heavy }
    enum NutritionSource: String, Codable { case db, ai, manual, barcode }

    var name: String
    var localName: String?
    var portionText: String
    var grams: Double
    var kcal: Double
    var proteinG: Double
    var carbsG: Double
    var fatG: Double
    var fiberG: Double
    var cookingFat: CookingFat
    /// 0...1, from the AI. Manual items use 1.
    var confidence: Double
    var nutritionSource: NutritionSource
    var assumptions: String
    /// SwiftData doesn't preserve array order, so keep display order explicitly.
    var sortIndex: Int

    /// Set when the item belongs to a logged meal, nil for template items.
    var meal: MealEntry?
    /// Set when the item belongs to a saved "usual meal", nil for logged meals.
    var template: FoodTemplate?

    init(
        name: String,
        localName: String? = nil,
        portionText: String = "",
        grams: Double = 0,
        kcal: Double = 0,
        proteinG: Double = 0,
        carbsG: Double = 0,
        fatG: Double = 0,
        fiberG: Double = 0,
        cookingFat: CookingFat = .none,
        confidence: Double = 1,
        nutritionSource: NutritionSource = .manual,
        assumptions: String = "",
        sortIndex: Int = 0
    ) {
        self.name = name
        self.localName = localName
        self.portionText = portionText
        self.grams = grams
        self.kcal = kcal
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
        self.fiberG = fiberG
        self.cookingFat = cookingFat
        self.confidence = confidence
        self.nutritionSource = nutritionSource
        self.assumptions = assumptions
        self.sortIndex = sortIndex
    }
}
