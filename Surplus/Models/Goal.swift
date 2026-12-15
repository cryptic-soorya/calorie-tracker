import Foundation
import SwiftData

/// Daily targets. A new row is added whenever targets change, so old days keep their old targets:
/// the goal for a day is the latest `Goal` whose `effectiveFrom` is on or before that day.
@Model
final class Goal {
    var kcal: Double
    var proteinG: Double
    var carbsG: Double
    var fatG: Double
    var waterMl: Double
    var effectiveFrom: Date

    init(kcal: Double, proteinG: Double, carbsG: Double, fatG: Double, waterMl: Double = 3000, effectiveFrom: Date = .now) {
        self.kcal = kcal
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
        self.waterMl = waterMl
        self.effectiveFrom = effectiveFrom
    }
}
