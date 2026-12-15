import Foundation
import SwiftData

@Model
final class WaterEntry {
    var date: Date
    var ml: Double
    var containerName: String?

    init(date: Date = .now, ml: Double, containerName: String? = nil) {
        self.date = date
        self.ml = ml
        self.containerName = containerName
    }
}
