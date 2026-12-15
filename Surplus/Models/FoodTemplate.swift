import Foundation
import SwiftData

/// A saved "usual meal" (e.g. "Usual breakfast") that can be re-logged in one tap.
@Model
final class FoodTemplate {
    var name: String
    var useCount: Int
    var lastUsed: Date?

    @Relationship(deleteRule: .cascade, inverse: \FoodItem.template)
    var items: [FoodItem] = []

    init(name: String) {
        self.name = name
        self.useCount = 0
    }
}
