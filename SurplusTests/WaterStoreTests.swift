import Foundation
import SwiftData
import Testing
@testable import Surplus

struct WaterStoreTests {
    private let container: ModelContainer
    private let store: WaterStore
    private let noon = Calendar.current.startOfDay(for: .now).addingTimeInterval(12 * 3600)

    init() throws {
        container = try SurplusSchema.makeContainer(inMemory: true)
        store = WaterStore(context: ModelContext(container))
    }

    private func entries() throws -> [WaterEntry] {
        try store.context.fetch(FetchDescriptor<WaterEntry>(sortBy: [SortDescriptor(\.date)]))
    }

    @Test func addingSumsUp() throws {
        try store.add(250, at: noon)
        try store.add(500, at: noon.addingTimeInterval(60))
        #expect(WaterStore.total(try entries()) == 750)
    }

    @Test func undoRemovesOnlyTheLatest() throws {
        try store.add(250, at: noon)
        try store.add(500, at: noon.addingTimeInterval(60))
        try store.undoLast(on: noon)
        #expect(try entries().map(\.ml) == [250])
    }

    @Test func undoLeavesOtherDaysAlone() throws {
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: noon))
        try store.add(250, at: yesterday)
        try store.undoLast(on: noon)
        #expect(try entries().count == 1)
    }

    @Test func segments() {
        #expect(WaterStore.segmentCount(target: 3000) == 12)
        #expect(WaterStore.segmentCount(target: 2500) == 10)
        #expect(WaterStore.filledSegments(total: 1750, target: 3000) == 7)
        #expect(WaterStore.filledSegments(total: 4000, target: 3000) == 12)
    }
}
