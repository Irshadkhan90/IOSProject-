import SwiftUI
import SwiftData

struct AddGoalSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var dailyTarget = 1
    @State private var unit = "times"
    @State private var selectedCategory: GoalCategory

    init(initialCategory: GoalCategory = .exercise) {
        _selectedCategory = State(initialValue: initialCategory)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Goal Details") {
                    TextField("Goal name", text: $name)
                    HStack {
                        Text("Daily target")
                        Spacer()
                        TextField("Target", value: $dailyTarget, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    TextField("Unit (e.g. reps, pages, minutes)", text: $unit)
                }

                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(GoalCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                }
            }
            .navigationTitle("New Goal")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveGoal()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || dailyTarget < 1)
                }
            }
        }
    }

    private func saveGoal() {
        let goal = Goal(
            name: name.trimmingCharacters(in: .whitespaces),
            icon: selectedCategory.icon,
            dailyTarget: max(1, dailyTarget),
            unit: unit.isEmpty ? "times" : unit,
            colorHex: selectedCategory.colorHex,
            category: selectedCategory
        )
        context.insert(goal)
        try? context.save()
    }
}
