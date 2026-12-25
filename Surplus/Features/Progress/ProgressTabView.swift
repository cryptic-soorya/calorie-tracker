import SwiftData
import SwiftUI

/// The Progress tab. For now the weight log (G4); charts and streaks arrive in task 7.1.
/// Named `ProgressTabView` because SwiftUI already has a `ProgressView`.
struct ProgressTabView: View {
    @Query(sort: \WeightEntry.date, order: .reverse) private var entries: [WeightEntry]
    @State private var editing: WeightSheet.Target?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Progress")
                    .font(Typography.screenTitle).headingTracking(size: 34)
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .staggeredAppear(index: 0)

                weightHeader.staggeredAppear(index: 1)

                if entries.isEmpty {
                    Text("No weigh-ins yet.")
                        .font(Typography.body)
                        .foregroundStyle(Theme.textSecondary)
                        .staggeredAppear(index: 2)
                } else {
                    weightList.staggeredAppear(index: 2)
                }
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(Theme.bg)
        .sheet(item: $editing) { WeightSheet(target: $0, entries: entries) }
    }

    private var weightHeader: some View {
        HStack {
            Text("Weight")
                .font(Typography.cardTitle)
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            // Grey, not white: the camera button is this screen's one solid-white action.
            Button("Log weight", systemImage: "plus") { editing = .new }
                .font(Typography.body)
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Theme.line, in: Capsule())
                .buttonStyle(.plain)
        }
    }

    private var weightList: some View {
        GlassCard(radius: 18) {
            LazyVStack(spacing: 6) {
                ForEach(Array(entries.enumerated()), id: \.element.persistentModelID) { index, entry in
                    // Newest first, so the earlier weigh-in is the next one in the array.
                    let previous = index + 1 < entries.count ? entries[index + 1] : nil
                    Button { editing = .edit(entry) } label: {
                        WeightRow(entry: entry, previousKg: previous?.kg)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Edit or delete")
                }
            }
        }
    }
}

#Preview {
    let container = try! SurplusSchema.makeContainer(inMemory: true)
    for (daysAgo, kg) in [(0, 64.8), (2, 64.5), (7, 64.1)] {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!
        container.mainContext.insert(WeightEntry(date: date, kg: kg))
    }
    return ProgressTabView().modelContainer(container)
}
