import Foundation
import SwiftData
import Testing
@testable import Surplus

struct WeightStoreTests {
    private let container: ModelContainer
    private let store: WeightStore
    private let noon = Calendar.current.startOfDay(for: .now).addingTimeInterval(12 * 3600)

    init() throws {
        container = try SurplusSchema.makeContainer(inMemory: true)
        store = WeightStore(context: ModelContext(container))
    }

    private var yesterday: Date { Calendar.current.date(byAdding: .day, value: -1, to: noon)! }

    private func entries() throws -> [WeightEntry] {
        try store.context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date)]))
    }

    @Test func secondLogOnADayReplacesTheFirst() throws {
        try store.log(64, on: noon)
        try store.log(64.4, on: noon.addingTimeInterval(3600))
        #expect(try entries().map(\.kg) == [64.4])
    }

    @Test func differentDaysAreKept() throws {
        try store.log(64, on: yesterday)
        try store.log(64.4, on: noon)
        #expect(try entries().map(\.kg) == [64, 64.4])
    }

    @Test func movingAnEntryOntoAnotherDayReplacesIt() throws {
        try store.log(64, on: yesterday)
        try store.log(65, on: noon)
        let today = try #require(try entries().last)

        try store.log(65.5, on: yesterday, editing: today)

        #expect(try entries().map(\.kg) == [65.5])
    }

    @Test func deleting() throws {
        try store.log(64, on: noon)
        try store.delete(try #require(try entries().first))
        #expect(try entries().isEmpty)
    }

    @Test func parsing() {
        #expect(WeightStore.kg(from: "64,5") == 64.5)
        #expect(WeightStore.kg(from: "") == nil)
        #expect(WeightStore.kg(from: "6.4") == nil)
        #expect(WeightStore.kg(from: "640") == nil)
        #expect(WeightStore.kg(from: "abc") == nil)
    }
}
