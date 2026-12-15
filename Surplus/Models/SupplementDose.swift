import Foundation
import SwiftData

/// One scheduled intake of a supplement, and whether it was taken.
@Model
final class SupplementDose {
    enum Status: String, Codable { case pending, taken, skipped, missed }

    var supplement: Supplement?
    var scheduledFor: Date
    var takenAt: Date?
    var status: Status

    init(supplement: Supplement?, scheduledFor: Date, status: Status = .pending) {
        self.supplement = supplement
        self.scheduledFor = scheduledFor
        self.status = status
    }
}
