import Foundation
import SwiftData

/// Water logging (W1, W2). Each drink is its own entry; the day's total is computed, never stored.
struct WaterStore {
    let context: ModelContext
    var calendar: Calendar = .current

    static let segmentMl: Double = 250

    static func total(_ entries: [WaterEntry]) -> Double {
        entries.reduce(0) { $0 + $1.ml }
    }

    /// One segment per 250 ml of target, so a 2.5 L target shows 10.
    static func segmentCount(target: Double) -> Int {
        max(Int((target / segmentMl).rounded(.up)), 1)
    }

    /// Whole segments drunk, capped at the number shown.
    static func filledSegments(total: Double, target: Double) -> Int {
        min(Int(total / segmentMl), segmentCount(target: target))
    }

    func add(_ ml: Double, at date: Date = .now) throws {
        context.insert(WaterEntry(date: date, ml: ml))
        try context.save()
    }

    /// Removes the latest entry on `day`. Earlier days are never touched.
    func undoLast(on day: Date) throws {
        guard let interval = calendar.dateInterval(of: .day, for: day) else { return }
        let start = interval.start, end = interval.end
        var latest = FetchDescriptor<WaterEntry>(
            predicate: #Predicate { $0.date >= start && $0.date < end },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        latest.fetchLimit = 1
        guard let entry = try context.fetch(latest).first else { return }
        context.delete(entry)
        try context.save()
    }
}
