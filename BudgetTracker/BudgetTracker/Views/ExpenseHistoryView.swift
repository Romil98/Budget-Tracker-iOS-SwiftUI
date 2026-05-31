//
//  ExpenseHistoryView.swift
//  BudgetTracker
//

import SwiftUI
import CoreData

struct ExpenseHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Expense.date, ascending: false)]
    )
    private var allExpenses: FetchedResults<Expense>

    @State private var selectedCategory: String = "All"
    @State private var selectedMonth: Date = Date()
    @State private var appeared = false

    private var filteredExpenses: [Expense] {
        allExpenses.filter { expense in
            let matchesCategory = selectedCategory == "All" || expense.category == selectedCategory
            let matchesMonth    = DateHelpers.isSameMonth(expense.date ?? Date(), selectedMonth)
            return matchesCategory && matchesMonth
        }
    }

    private let categories = ["All"] + AddExpenseViewModel.categories

    var body: some View {
        ZStack {
            Color(hex: "0D1117").ignoresSafeArea()

            VStack(spacing: 0) {
                filterBar
                Divider().background(Color.white.opacity(0.06))

                if filteredExpenses.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 10) {
                            ForEach(Array(filteredExpenses.enumerated()), id: \.element.id) { index, expense in
                                ExpenseRow(expense: expense)
                                    .opacity(appeared ? 1 : 0)
                                    .offset(x: appeared ? 0 : 40)
                                    .animation(
                                        .spring(duration: 0.45, bounce: 0.1)
                                        .delay(Double(index) * 0.04),
                                        value: appeared
                                    )
                                    .contextMenu {
                                        Button(role: .destructive) { delete(expense) } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                }
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("\(filteredExpenses.count) expense\(filteredExpenses.count == 1 ? "" : "s")")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    Text(filteredExpenses.reduce(0.0) { $0 + $1.amount }
                        .formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))
                        .font(.caption2)
                        .foregroundStyle(Color(hex: "8B9DC3"))
                }
            }
        }
        .onAppear {
            withAnimation { appeared = true }
        }
        .onChange(of: selectedCategory) { _, _ in resetAnimation() }
        .onChange(of: selectedMonth)    { _, _ in resetAnimation() }
    }

    // MARK: - Filter Bar
    private var filterBar: some View {
        VStack(spacing: 14) {
            // Month Navigator
            HStack(spacing: 16) {
                Button { changeMonth(by: -1) } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(hex: "6E8EF5"))
                        .frame(width: 34, height: 34)
                        .background(Color(hex: "1E2A45"))
                        .clipShape(Circle())
                }

                Text(DateHelpers.monthYearString(selectedMonth))
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(.white)
                    .frame(minWidth: 130)

                Button { changeMonth(by: 1) } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(canGoForward ? Color(hex: "6E8EF5") : Color(hex: "2E3A55"))
                        .frame(width: 34, height: 34)
                        .background(Color(hex: "1E2A45"))
                        .clipShape(Circle())
                }
                .disabled(!canGoForward)
            }

            // Category Pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { cat in
                        CategoryPill(title: cat, icon: cat == "All" ? nil : CategoryStyle.icon(for: cat),
                                     color: cat == "All" ? Color(hex: "6E8EF5") : CategoryStyle.color(for: cat),
                                     isSelected: selectedCategory == cat) {
                            withAnimation(.spring(duration: 0.3)) { selectedCategory = cat }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.vertical, 14)
        .background(Color(hex: "0D1117"))
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color(hex: "1E2A45"))
                    .frame(width: 90, height: 90)
                Image(systemName: selectedCategory == "All" ? "tray" : CategoryStyle.icon(for: selectedCategory))
                    .font(.system(size: 36))
                    .foregroundStyle(
                        selectedCategory == "All"
                            ? Color(hex: "8B9DC3")
                            : CategoryStyle.color(for: selectedCategory)
                    )
            }
            VStack(spacing: 8) {
                Text("No Expenses Found")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Text(
                    selectedCategory == "All"
                        ? "You haven't added any expenses for \(DateHelpers.monthYearString(selectedMonth))."
                        : "No \(selectedCategory) expenses for \(DateHelpers.monthYearString(selectedMonth))."
                )
                .font(.subheadline)
                .foregroundStyle(Color(hex: "8B9DC3"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            }
            Spacer()
        }
    }

    // MARK: - Helpers
    private var canGoForward: Bool {
        let next = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth)!
        return next <= Date()
    }

    private func changeMonth(by value: Int) {
        withAnimation(.spring(duration: 0.3)) {
            selectedMonth = Calendar.current.date(byAdding: .month, value: value, to: selectedMonth)!
        }
    }

    private func resetAnimation() {
        appeared = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation { appeared = true }
        }
    }

    private func delete(_ expense: Expense) {
        try? ExpenseService(context: viewContext).deleteExpense(expense)
    }
}

// MARK: - Category Pill
struct CategoryPill: View {
    let title: String
    let icon: String?
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .semibold))
                }
                Text(title)
                    .font(.caption.bold())
                    .tracking(0.2)
            }
            .foregroundStyle(isSelected ? .white : Color(hex: "8B9DC3"))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                isSelected
                    ? AnyView(color.opacity(0.25).clipShape(Capsule()))
                    : AnyView(Color(hex: "1E2A45").clipShape(Capsule()))
            )
            .overlay(
                Capsule().stroke(
                    isSelected ? color.opacity(0.6) : Color.white.opacity(0.08),
                    lineWidth: 1
                )
            )
        }
        .animation(.spring(duration: 0.25), value: isSelected)
    }
}

// MARK: - Expense Row
struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            CategoryIcon(category: expense.category ?? "Other")

            VStack(alignment: .leading, spacing: 3) {
                Text(expense.category ?? "Other")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                if let note = expense.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(Color(hex: "8B9DC3"))
                        .lineLimit(1)
                }
                Text(expense.formattedDate)
                    .font(.caption)
                    .foregroundStyle(Color(hex: "8B9DC3"))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(expense.formattedAmount)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(hex: "F5576C"))
            }
        }
        .padding(14)
        .background(Color(hex: "1E2A45").opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }
}

#Preview {
    NavigationStack {
        ExpenseHistoryView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
