import Foundation
import SwiftData

/// A custom quick-add button, e.g. "Gym bottle" 750 ml (W3).
@Model
final class WaterContainer {
    var name: String
    var ml: Double
    var sortOrder: Int

    init(name: String, ml: Double, sortOrder: Int = 0) {
        self.name = name
        self.ml = ml
        self.sortOrder = sortOrder
    }
}
