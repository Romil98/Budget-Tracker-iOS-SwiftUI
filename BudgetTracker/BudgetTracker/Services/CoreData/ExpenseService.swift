//
//  ExpenseService.swift
//  BudgetTracker
//
//  Service layer for all Expense Core Data operations.
//  Inject NSManagedObjectContext (from SwiftUI @Environment) at the call site.
//

import CoreData
import os.log

private let expenseLogger = Logger(subsystem: "BudgetTracker", category: "ExpenseService")

struct ExpenseService {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    // MARK: - Add

    /// Creates and persists a new Expense. Returns the saved object.
    @discardableResult
    func addExpense(
        amount: Double,
        category: String,
        date: Date,
        note: String? = nil
    ) throws -> Expense {
        let expense = Expense(context: context)
        expense.id = UUID()
        expense.amount = amount
        expense.category = category
        expense.date = date
        expense.note = note
        try context.save()
        expenseLogger.info("➕ Added expense — category: \(category), amount: \(amount), date: \(date)")
        return expense
    }

    // MARK: - Fetch

    /// Fetch all expenses, sorted by date descending by default.
    func fetchExpenses(
        sortedBy keyPath: String = "date",
        ascending: Bool = false
    ) throws -> [Expense] {
        let request: NSFetchRequest<Expense> = Expense.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: keyPath, ascending: ascending)]
        return try context.fetch(request).filter { $0.amount.isFinite }
    }

    /// Fetch expenses that fall within a given calendar month.
    func fetchExpenses(for month: Date) throws -> [Expense] {
        let (start, end) = Self.monthBounds(for: month)
        let request: NSFetchRequest<Expense> = Expense.fetchRequest()
        request.predicate = NSPredicate(
            format: "date >= %@ AND date < %@",
            start as NSDate,
            end as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        return try context.fetch(request).filter { $0.amount.isFinite }
    }

    /// Total amount of all expenses in a given month.
    func totalSpent(for month: Date) throws -> Double {
        let total = try fetchExpenses(for: month).reduce(0.0) { $0 + $1.amount }
        expenseLogger.debug("💰 totalSpent for \(DateHelpers.monthYearString(month)): \(total)")
        return total
    }

    // MARK: - Update

    /// Update any combination of fields on an existing Expense.
    func updateExpense(
        _ expense: Expense,
        amount: Double? = nil,
        category: String? = nil,
        date: Date? = nil,
        note: String? = nil
    ) throws {
        if let amount   = amount   { expense.amount   = amount   }
        if let category = category { expense.category = category }
        if let date     = date     { expense.date     = date     }
        if let note     = note     { expense.note     = note     }
        try context.save()
    }

    // MARK: - Delete

    /// Delete a single expense and persist.
    func deleteExpense(_ expense: Expense) throws {
        expenseLogger.info("🗑️ Deleting expense — category: \(expense.category ?? ""), amount: \(expense.amount)")
        context.delete(expense)
        try context.save()
    }

    /// Delete a set of expenses (e.g. from SwiftUI onDelete offsets).
    func deleteExpenses(at offsets: IndexSet, in expenses: [Expense]) throws {
        offsets.map { expenses[$0] }.forEach { context.delete($0) }
        try context.save()
    }

    // MARK: - Private Helpers

    private static func monthBounds(for date: Date) -> (start: Date, end: Date) {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year, .month], from: date))!
        let end   = cal.date(byAdding: .month, value: 1, to: start)!
        return (start, end)
    }
}
