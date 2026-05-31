//
//  Expense+Extensions.swift
//  BudgetTracker
//
//  Convenience extensions on the Core Data Expense NSManagedObject.
//

import Foundation
import CoreData

extension Expense {
    /// Formatted amount string, e.g. "$49.99"
    var formattedAmount: String {
        amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
    }

    /// Formatted date string, e.g. "May 19, 2026"
    var formattedDate: String {
        (date ?? Date()).formatted(date: .long, time: .omitted)
    }

    /// Note text, falling back to an empty string if nil.
    var noteText: String { note ?? "" }
}
