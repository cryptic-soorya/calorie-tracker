import Foundation
import SwiftData

@Model
final class Supplement {
    var name: String
    var dose: Double
    var unit: String
    /// Times of day as hour/minute components, e.g. 8:00 and 21:00.
    var scheduleTimes: [DateComponents]
    /// Calendar weekdays (1 = Sunday ... 7 = Saturday). Empty means every day.
    var weekdays: [Int]
    var isActive: Bool
    /// SF Symbol name. The design is monochrome, so the icon is what tells supplements apart.
    var symbolName: String

    @Relationship(deleteRule: .cascade, inverse: \SupplementDose.supplement)
    var doses: [SupplementDose] = []

    init(
        name: String,
        dose: Double,
        unit: String,
        scheduleTimes: [DateComponents] = [],
        weekdays: [Int] = [],
        isActive: Bool = true,
        symbolName: String = "pills"
    ) {
        self.name = name
        self.dose = dose
        self.unit = unit
        self.scheduleTimes = scheduleTimes
        self.weekdays = weekdays
        self.isActive = isActive
        self.symbolName = symbolName
    }
}
