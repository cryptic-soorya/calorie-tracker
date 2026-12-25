import SwiftData
import SwiftUI

/// Add a food by hand, or edit, move or delete an existing one.
struct ItemEditorSheet: View {
    enum Target: Identifiable {
        case new
        case edit(FoodItem)

        var id: AnyHashable {
            switch self {
            case .new: "new"
            case .edit(let item): item.persistentModelID
            }
        }
    }

    private let target: Target
    @State private var draft: ItemDraft
    @State private var confirmDelete = false
    @State private var errorMessage: String?
    @FocusState private var typing: Bool
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    init(target: Target) {
        self.target = target
        switch target {
        case .new: _draft = State(initialValue: ItemDraft(mealType: MealStore.suggestedType(at: .now)))
        case .edit(let item): _draft = State(initialValue: ItemDraft(item: item))
        }
    }

    private var isNew: Bool {
        if case .new = target { true } else { false }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Food") {
                    TextField("Name, e.g. Puttu", text: $draft.name).focused($typing)
                    TextField("Portion, e.g. 2 pieces", text: $draft.portionText).focused($typing)
                    Picker("Meal", selection: $draft.mealType) {
                        ForEach(MealEntry.MealType.allCases, id: \.self) { type in
                            Text(type.rawValue.capitalized).tag(type)
                        }
                    }
                }
                .listRowBackground(Theme.surface)

                Section("Nutrition for this portion") {
                    numberRow("Calories", $draft.kcal, unit: "kcal")
                    numberRow("Protein", $draft.proteinG, unit: "g")
                    numberRow("Carbs", $draft.carbsG, unit: "g")
                    numberRow("Fat", $draft.fatG, unit: "g")
                    numberRow("Fibre", $draft.fiberG, unit: "g")
                    numberRow("Weight", $draft.grams, unit: "g")
                }
                .listRowBackground(Theme.surface)

                if case .edit(let item) = target {
                    Button("Delete food", systemImage: "trash") { confirmDelete = true }
                        .foregroundStyle(Theme.textSecondary)
                        .listRowBackground(Theme.surface)
                        // No destructive role: system red is reserved for missed goals.
                        .confirmationDialog("Delete this food?", isPresented: $confirmDelete, titleVisibility: .visible) {
                            Button("Delete") { commit { try $0.delete(item) } }
                        }
                }
            }
            .font(Typography.body)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.bg)
            .safeAreaInset(edge: .bottom) { saveButton }
            .navigationTitle(isNew ? "Add food" : "Edit food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { typing = false }
                }
            }
            .tint(Theme.textPrimary)
            .alert("Couldn't save", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var saveButton: some View {
        Button(isNew ? "Add" : "Save") {
            switch target {
            case .new: commit { try $0.add(draft, on: .now) }
            case .edit(let item): commit { try $0.update(item, with: draft) }
            }
        }
        .buttonStyle(.primary)
        .disabled(!draft.isValid)
        .opacity(draft.isValid ? 1 : 0.35)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func numberRow(_ title: String, _ text: Binding<String>, unit: String) -> some View {
        LabeledContent(title) {
            HStack(spacing: 6) {
                TextField("0", text: text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($typing)
                    .accessibilityLabel("\(title), \(unit)")
                Text(unit)
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityHidden(true)
            }
        }
    }

    private func commit(_ change: (MealStore) throws -> Void) {
        do {
            try change(MealStore(context: context))
            Haptics.success()
            dismiss()
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    ItemEditorSheet(target: .new)
        .modelContainer(try! SurplusSchema.makeContainer(inMemory: true))
}
