import SwiftData
import SwiftUI

/// Today's water (W1, W2): segmented bar, litres readout, quick add and undo.
struct WaterCard: View {
    private let day: Date
    private let target: Double
    @Query private var entries: [WaterEntry]
    @State private var saveFailed = false
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(day: Date, target: Double) {
        self.day = day
        self.target = target
        let start = Calendar.current.startOfDay(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? start
        _entries = Query(filter: #Predicate<WaterEntry> { $0.date >= start && $0.date < end })
    }

    private var total: Double { WaterStore.total(entries) }

    var body: some View {
        GlassCard(radius: 18) {
            VStack(alignment: .leading, spacing: 12) {
                header
                bar
                buttons
                if saveFailed {
                    Text("Couldn't save. Try again.")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.textPrimary)
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: total)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Water").sectionLabel()
            Spacer()
            Text("\(litres(total)) / \(litres(target)) L")
                .font(Typography.cardTitle)
                .foregroundStyle(Theme.textPrimary)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Water")
        .accessibilityValue("\(litres(total)) of \(litres(target)) litres")
    }

    private var bar: some View {
        let filled = WaterStore.filledSegments(total: total, target: target)
        return HStack(spacing: 3) {
            ForEach(0..<WaterStore.segmentCount(target: target), id: \.self) { index in
                Capsule()
                    .fill(index < filled ? Theme.textPrimary : Theme.line)
                    .frame(height: 22)
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.7), value: filled)
        .accessibilityHidden(true)
    }

    private var buttons: some View {
        HStack(spacing: 10) {
            addButton(250, name: "glass")
            addButton(500, name: "bottle")
            Spacer()
            Button("Undo last water", systemImage: "arrow.uturn.backward") {
                save { try $0.undoLast(on: day) }
            }
            .labelStyle(.iconOnly)
            .frame(width: 44, height: 44)
            .background(Theme.line, in: Circle())
            .foregroundStyle(entries.isEmpty ? Theme.muted : Theme.textPrimary)
            .disabled(entries.isEmpty)
        }
        .buttonStyle(.plain)
    }

    private func addButton(_ ml: Double, name: String) -> some View {
        Button {
            save { try $0.add(ml) }
        } label: {
            Text("+\(ml.formatted(.number.precision(.fractionLength(0)))) ml")
                .font(Typography.body)
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(Theme.line, in: Capsule())
        }
        .accessibilityLabel("Add a \(name), \(Int(ml)) millilitres")
    }

    private func save(_ change: (WaterStore) throws -> Void) {
        do {
            try withAnimation(reduceMotion ? nil : .default) {
                try change(WaterStore(context: context))
            }
            saveFailed = false
        } catch {
            saveFailed = true
        }
    }

    private func litres(_ ml: Double) -> String {
        (ml / 1000).formatted(.number.precision(.fractionLength(1...2)))
    }
}

#Preview {
    WaterCard(day: .now, target: 3000)
        .padding()
        .background(Theme.bg)
        .modelContainer(try! SurplusSchema.makeContainer(inMemory: true))
}
