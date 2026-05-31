//
//  SpendingChartView.swift
//  BudgetTracker
//
//  Donut chart showing spending by category for the current month.
//  Requires iOS 17+ (SectorMark).
//

import SwiftUI
import Charts
import CoreData

// MARK: - Data Model
struct CategorySpend: Identifiable, Equatable {
    let id = UUID()
    let category: String
    let total: Double
    let percentage: Double
    let color: Color

    static func == (lhs: CategorySpend, rhs: CategorySpend) -> Bool {
        lhs.category == rhs.category && lhs.total == rhs.total && lhs.percentage == rhs.percentage
    }
}

// MARK: - View
struct SpendingChartView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Expense.date, ascending: false)]
    )
    private var allExpenses: FetchedResults<Expense>

    @State private var selectedCategory: String? = nil

    // Group current-month expenses by category
    private var data: [CategorySpend] {
        let now = Date()
        // Only include finite, positive amounts to prevent NaN in chart math
        let monthExpenses = allExpenses.filter {
            DateHelpers.isSameMonth($0.date ?? Date(), now)
            && $0.amount.isFinite && $0.amount > 0
        }
        let grandTotal = monthExpenses.reduce(0.0) { $0 + $1.amount }
        guard grandTotal.isFinite, grandTotal > 0 else { return [] }

        let grouped = Dictionary(grouping: monthExpenses, by: { $0.category ?? "Other" })
        return grouped
            .map { cat, items in
                let total = items.reduce(0.0) { $0 + $1.amount }
                let pct   = (total / grandTotal * 100)
                return CategorySpend(
                    category: cat,
                    total: total,
                    percentage: pct.isFinite ? pct : 0,
                    color: CategoryStyle.color(for: cat)
                )
            }
            .sorted { $0.total > $1.total }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending Breakdown")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.white)

            if data.isEmpty {
                emptyState
            } else {
                VStack(spacing: 20) {
                    // Donut Chart
                    ZStack {
                        Chart(data) { item in
                            SectorMark(
                                angle: .value("Amount", item.total),
                                innerRadius: .ratio(0.55),
                                angularInset: data.count > 1 ? 2.5 : 0
                            )
                            .foregroundStyle(item.color)
                            .cornerRadius(data.count > 1 ? 5 : 0)
                            .opacity(selectedCategory == nil || selectedCategory == item.category ? 1 : 0.3)
                        }
                        .frame(height: 220)
                        .animation(nil, value: data)

                        // Center label
                        if let selected = selectedCategory,
                           let item = data.first(where: { $0.category == selected }) {
                            VStack(spacing: 4) {
                                Text(item.category)
                                    .font(.caption.bold())
                                    .foregroundStyle(Color(hex: "8B9DC3"))
                                Text("\(item.percentage.safePercentageInt)%")
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)
                                Text(item.total.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "8B9DC3"))
                            }
                        } else {
                            VStack(spacing: 4) {
                                Text("Total")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "8B9DC3"))
                                Text(data.reduce(0.0) { $0 + $1.total }
                                    .formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                    }

                    // Legend
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(data) { item in
                            Button {
                                withAnimation(.spring(duration: 0.3)) {
                                    selectedCategory = selectedCategory == item.category ? nil : item.category
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(item.color)
                                        .frame(width: 12, height: 12)
                                    Text(item.category)
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(item.percentage.safePercentageInt)%")
                                        .font(.caption)
                                        .foregroundStyle(Color(hex: "8B9DC3"))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    selectedCategory == item.category
                                        ? item.color.opacity(0.15)
                                        : Color(hex: "0D1117").opacity(0.4)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(
                                            selectedCategory == item.category
                                                ? item.color.opacity(0.5)
                                                : Color.clear,
                                            lineWidth: 1
                                        )
                                )
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Color(hex: "1E2A45").opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    // MARK: - Empty State
    private var emptyState: some View {
        HStack {
            Spacer()
            VStack(spacing: 10) {
                Image(systemName: "chart.pie")
                    .font(.system(size: 36))
                    .foregroundStyle(Color(hex: "8B9DC3"))
                Text("No expenses this month")
                    .font(.subheadline)
                    .foregroundStyle(Color(hex: "8B9DC3"))
            }
            .padding(.vertical, 24)
            Spacer()
        }
    }

}

#Preview {
    ZStack {
        Color(hex: "0D1117").ignoresSafeArea()
        SpendingChartView()
            .padding(20)
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
