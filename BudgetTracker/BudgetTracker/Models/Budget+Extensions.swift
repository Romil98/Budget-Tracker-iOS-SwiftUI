//
//  Budget+Extensions.swift
//  BudgetTracker
//
//  Convenience extensions on the Core Data Budget NSManagedObject.
//

import Foundation
import CoreData

extension Budget {
    /// Formatted budget amount string, e.g. "$2,000.00"
    var formattedAmount: String {
        amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
    }

    /// Display string for the budget month, e.g. "May 2026"
    var monthLabel: String {
        (month ?? Date()).formatted(.dateTime.month(.wide).year())
    }
}
