//
//  BudgetService.swift
//  BudgetTracker
//
//  Service layer for Budget Core Data operations.
//  One Budget record is maintained per calendar month.
//

import CoreData
import os.log

private let budgetLogger = Logger(subsystem: "BudgetTracker", category: "BudgetService")

struct BudgetService {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    // MARK: - Set (upsert)

    /// Creates a budget for the month if one doesn't exist; updates it if it does.
    @discardableResult
    func setBudget(amount: Double, month: Date) throws -> Budget {
        if let existing = try fetchBudget(for: month) {
            budgetLogger.info("✏️ Updating budget for \(DateHelpers.monthYearString(month)): \(existing.amount) → \(amount)")
            existing.amount = amount
            try context.save()
            return existing
        }
        budgetLogger.info("➕ Creating budget for \(DateHelpers.monthYearString(month)): \(amount)")
        let budget = Budget(context: context)
        budget.id     = UUID()
        budget.amount = amount
        budget.month  = Self.startOfMonth(month)
        try context.save()
        return budget
    }

    // MARK: - Fetch

    /// Returns the Budget for the given month, or nil if none has been set.
    func fetchBudget(for month: Date) throws -> Budget? {
        let start = Self.startOfMonth(month)
        let end   = Calendar.current.date(byAdding: .month, value: 1, to: start)!

        let request: NSFetchRequest<Budget> = Budget.fetchRequest()
        request.predicate   = NSPredicate(
            format: "month >= %@ AND month < %@",
            start as NSDate,
            end   as NSDate
        )
        request.fetchLimit  = 1
        let result = try context.fetch(request).first
        budgetLogger.debug("🔍 fetchBudget for \(DateHelpers.monthYearString(month)): \(result?.amount ?? 0)")
        return result
    }

    /// Convenience: budget amount for the month, defaulting to 0 if unset.
    func budgetAmount(for month: Date) throws -> Double {
        let val = try fetchBudget(for: month)?.amount ?? 0
        return val.isFinite ? val : 0
    }

    // MARK: - Update

    /// Explicit update when you already hold the managed object.
    func updateBudget(_ budget: Budget, amount: Double) throws {
        budget.amount = amount
        try context.save()
    }

    // MARK: - Delete

    func deleteBudget(_ budget: Budget) throws {
        context.delete(budget)
        try context.save()
    }

    // MARK: - Private Helpers

    private static func startOfMonth(_ date: Date) -> Date {
        let cal = Calendar.current
        return cal.date(from: cal.dateComponents([.year, .month], from: date))!
    }
}
