import SwiftData
import SwiftUI

/// Log a weigh-in, or edit or delete an earlier one.
struct WeightSheet: View {
    enum Target: Identifiable {
        case new
        case edit(WeightEntry)

        var id: AnyHashable {
            switch self {
            case .new: "new"
            case .edit(let entry): entry.persistentModelID
            }
        }
    }

    private let target: Target
    private let entries: [WeightEntry]
    @State private var text: String
    @State private var date: Date
    @State private var confirmDelete = false
    @State private var errorMessage: String?
    @FocusState private var typing: Bool
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    init(target: Target, entries: [WeightEntry]) {
        self.target = target
        self.entries = entries
        switch target {
        case .new:
            _text = State(initialValue: "")
            _date = State(initialValue: .now)
        case .edit(let entry):
            _text = State(initialValue: entry.kg.formatted(.number.precision(.fractionLength(0...2)).grouping(.never)))
            _date = State(initialValue: entry.date)
        }
    }

    private var edited: WeightEntry? {
        if case .edit(let entry) = target { entry } else { nil }
    }

    /// Another weigh-in on the picked day, which saving would replace.
    private var replaced: WeightEntry? {
        entries.first { $0 !== edited && Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Weight") {
                        HStack(spacing: 6) {
                            TextField(entries.first.map { $0.kg.formatted(.number.precision(.fractionLength(1))) } ?? "0", text: $text)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .focused($typing)
                                .accessibilityLabel("Weight, kg")
                            Text("kg")
                                .foregroundStyle(Theme.textSecondary)
                                .accessibilityHidden(true)
                        }
                    }
                    DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                } footer: {
                    if let replaced {
                        Text("Replaces the \(replaced.kg.formatted(.number.precision(.fractionLength(1)))) kg logged that day.")
                    }
                }
                .listRowBackground(Theme.surface)

                if let edited {
                    Button("Delete weigh-in", systemImage: "trash") { confirmDelete = true }
                        .foregroundStyle(Theme.textSecondary)
                        .listRowBackground(Theme.surface)
                        // No destructive role: system red is reserved for missed goals.
                        .confirmationDialog("Delete this weigh-in?", isPresented: $confirmDelete, titleVisibility: .visible) {
                            Button("Delete") { commit { try $0.delete(edited) } }
                        }
                }
            }
            .font(Typography.body)
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .safeAreaInset(edge: .bottom) { saveButton }
            .navigationTitle(edited == nil ? "Log weight" : "Edit weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .tint(Theme.textPrimary)
            .onAppear { typing = edited == nil }
            .alert("Couldn't save", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var saveButton: some View {
        let kg = WeightStore.kg(from: text)
        return Button("Save") {
            if let kg { commit { try $0.log(kg, on: date, editing: edited) } }
        }
        .buttonStyle(.primary)
        .disabled(kg == nil)
        .opacity(kg == nil ? 0.35 : 1)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func commit(_ change: (WeightStore) throws -> Void) {
        do {
            try change(WeightStore(context: context))
            Haptics.success()
            dismiss()
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    WeightSheet(target: .new, entries: [])
        .modelContainer(try! SurplusSchema.makeContainer(inMemory: true))
}
