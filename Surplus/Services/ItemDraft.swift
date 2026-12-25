import Foundation

/// The editor's working copy of one food item. Numbers are held as typed text,
/// so nothing touches SwiftData until Save.
struct ItemDraft {
    var name = ""
    var portionText = ""
    var grams = ""
    var kcal = ""
    var proteinG = ""
    var carbsG = ""
    var fatG = ""
    var fiberG = ""
    var mealType: MealEntry.MealType

    init(mealType: MealEntry.MealType) {
        self.mealType = mealType
    }

    init(item: FoodItem) {
        name = item.name
        portionText = item.portionText
        grams = Self.text(item.grams)
        kcal = Self.text(item.kcal)
        proteinG = Self.text(item.proteinG)
        carbsG = Self.text(item.carbsG)
        fatG = Self.text(item.fatG)
        fiberG = Self.text(item.fiberG)
        mealType = item.meal?.mealType ?? .snack
    }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// A name, and every number field either blank or a number ≥ 0.
    var isValid: Bool {
        !trimmedName.isEmpty
            && [grams, kcal, proteinG, carbsG, fatG, fiberG].allSatisfy { Self.number($0) != nil }
    }

    /// Copies the form onto `item`. Changed nutrition counts as hand-entered from then on.
    func apply(to item: FoodItem) {
        let before = [item.grams, item.kcal, item.proteinG, item.carbsG, item.fatG, item.fiberG].map(Self.text)

        item.name = trimmedName
        item.portionText = portionText.trimmingCharacters(in: .whitespacesAndNewlines)
        item.grams = Self.number(grams) ?? 0
        item.kcal = Self.number(kcal) ?? 0
        item.proteinG = Self.number(proteinG) ?? 0
        item.carbsG = Self.number(carbsG) ?? 0
        item.fatG = Self.number(fatG) ?? 0
        item.fiberG = Self.number(fiberG) ?? 0

        let after = [item.grams, item.kcal, item.proteinG, item.carbsG, item.fatG, item.fiberG].map(Self.text)
        if before != after {
            item.nutritionSource = .manual
            item.confidence = 1
        }
    }

    /// Blank means 0. Accepts "," or "." as the decimal mark. Nil for anything else.
    static func number(_ text: String) -> Double? {
        let cleaned = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        if cleaned.isEmpty { return 0 }
        guard let value = Double(cleaned), value.isFinite, value >= 0 else { return nil }
        return value
    }

    /// Zero shows as an empty field. No grouping separators, so `number` can read it back.
    static func text(_ value: Double) -> String {
        value == 0 ? "" : value.formatted(.number.grouping(.never).precision(.fractionLength(0...2)))
    }
}
