import Foundation
import SwiftData

/// Weight logging (G4). Keeps one rule: at most one weigh-in per calendar day.
struct WeightStore {
    let context: ModelContext
    var calendar: Calendar = .current

    static let validRange: ClosedRange<Double> = 20...300

    /// Typed text → kg, or nil if it isn't a believable body weight. Accepts a comma decimal.
    static func kg(from text: String) -> Double? {
        guard let value = ItemDraft.number(text), validRange.contains(value) else { return nil }
        return value
    }

    /// Saves a weigh-in. Pass `entry` to edit it. Any other entry on that day is replaced.
    func log(_ kg: Double, on date: Date, editing entry: WeightEntry? = nil) throws {
        var sameDay = try entries(on: date).filter { $0 !== entry }
        if let target = entry ?? sameDay.popLast() {
            target.kg = kg
            target.date = date
        } else {
            context.insert(WeightEntry(date: date, kg: kg))
        }
        sameDay.forEach(context.delete)
        try context.save()
    }

    func delete(_ entry: WeightEntry) throws {
        context.delete(entry)
        try context.save()
    }

    private func entries(on date: Date) throws -> [WeightEntry] {
        guard let day = calendar.dateInterval(of: .day, for: date) else { return [] }
        let start = day.start, end = day.end
        return try context.fetch(FetchDescriptor<WeightEntry>(
            predicate: #Predicate { $0.date >= start && $0.date < end },
            sortBy: [SortDescriptor(\.date)]
        ))
    }
}
