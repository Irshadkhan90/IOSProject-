import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(filter: #Predicate<Goal> { !$0.isArchived },
           sort: \Goal.createdAt)
    private var goals: [Goal]

    @State private var selectedCategory: GoalCategory = .exercise
    @State private var showAddGoal = false

    private var totalTarget: Int {
        goals.reduce(0) { $0 + $1.dailyTarget }
    }

    private var totalCompleted: Int {
        goals.reduce(0) { $0 + min($1.todayCount, $1.dailyTarget) }
    }

    private var percentage: Int {
        guard totalTarget > 0 else { return 0 }
        return min(Int(Double(totalCompleted) / Double(totalTarget) * 100), 100)
    }

    private var filteredGoals: [Goal] {
        goals.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Progress header
                    VStack(spacing: 8) {
                        ProgressView(value: Double(totalCompleted), total: Double(max(totalTarget, 1)))
                            .tint(percentage >= 100 ? .green : .blue)
                            .scaleEffect(y: 2)
                            .padding(.horizontal)

                        HStack {
                            Text("\(totalCompleted) / \(totalTarget)")
                                .font(.title.bold())
                            Spacer()
                            Text("\(percentage) %")
                                .font(.title.bold())
                                .foregroundStyle(percentage >= 100 ? .green : .primary)
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top)

                    // Category selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(GoalCategory.allCases) { category in
                                CategoryButton(
                                    category: category,
                                    isSelected: selectedCategory == category,
                                    count: goals.filter { $0.category == category }.count
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Check-in list for selected category
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(selectedCategory.rawValue)
                                .font(.title3.bold())
                            Spacer()
                            Button {
                                showAddGoal = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                            }
                        }
                        .padding(.horizontal)

                        if filteredGoals.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: selectedCategory.icon)
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                                Text("No \(selectedCategory.rawValue.lowercased()) goals yet")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Button("Add Goal") { showAddGoal = true }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.small)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 32)
                        } else {
                            ForEach(filteredGoals) { goal in
                                GoalRowView(goal: goal)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Check In")
            .sheet(isPresented: $showAddGoal) {
                AddGoalSheet(initialCategory: selectedCategory)
            }
        }
    }
}

private struct CategoryButton: View {
    let category: GoalCategory
    let isSelected: Bool
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundStyle(isSelected ? .white : Color(hex: category.colorHex))
                    .frame(width: 56, height: 56)
                    .background(isSelected ? Color(hex: category.colorHex) : Color(hex: category.colorHex).opacity(0.15))
                    .clipShape(Circle())

                Text(category.rawValue)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(isSelected ? Color(hex: category.colorHex) : .secondary)
            }
        }
    }
}
