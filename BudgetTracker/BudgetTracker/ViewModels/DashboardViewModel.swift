//
//  DashboardViewModel.swift
//  BudgetTracker
//

import Foundation
import CoreData
import Combine

@MainActor
final class DashboardViewModel: ObservableObject {

    // MARK: - Published
    @Published var budgetAmount:   Double = 0 {
        didSet { if !budgetAmount.isFinite { budgetAmount = 0 } }
    }
    @Published var totalExpenses:  Double = 0 {
        didSet { if !totalExpenses.isFinite { totalExpenses = 0 } }
    }
    @Published var isLoading:      Bool   = false
    @Published var errorMessage:   String? = nil

    // MARK: - Computed
    var remainingBalance:  Double {
        let diff = budgetAmount - totalExpenses
        return diff.isFinite ? diff : 0
    }
    var isOverBudget:      Bool   { remainingBalance < 0 }
    var spentPercentage: Double {
        guard budgetAmount.isFinite, budgetAmount > 0,
              totalExpenses.isFinite else { return 0 }
        return min(max(totalExpenses / budgetAmount, 0), 1.0)
    }
    var currentMonthLabel: String { DateHelpers.monthYearString() }
    var currencyCode:      String { Locale.current.currency?.identifier ?? "USD" }

    // MARK: - Private
    private var context: NSManagedObjectContext?

    // MARK: - Setup
    /// Inject context from `.onAppear` (avoids @Environment init limitation).
    func configure(context: NSManagedObjectContext) {
        self.context = context
        loadData()
    }

    // MARK: - Load
    func loadData() {
        guard let context else { return }
        isLoading = true
        errorMessage = nil
        do {
            let expenseService = ExpenseService(context: context)
            let budgetService  = BudgetService(context: context)
            let now = Date()
            // Always assign — so deleting all records correctly shows $0
            budgetAmount  = try budgetService.budgetAmount(for: now)
            totalExpenses = try expenseService.totalSpent(for: now)
        } catch {
            errorMessage = error.localizedDescription
            print("[DashboardViewModel] \(error)")
        }
        isLoading = false
    }
}
