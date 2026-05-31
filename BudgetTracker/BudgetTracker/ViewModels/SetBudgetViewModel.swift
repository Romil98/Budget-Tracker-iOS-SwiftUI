//
//  SetBudgetViewModel.swift
//  BudgetTracker
//

import Foundation
import CoreData
import Combine

@MainActor
final class SetBudgetViewModel: ObservableObject {

    // MARK: - Form State
    @Published var amountText:    String  = ""
    @Published var isSaving:      Bool    = false
    @Published var errorMessage:  String? = nil
    @Published var didSave:       Bool    = false

    // MARK: - Read-only
    private(set) var existingBudget: Budget? = nil
    var isEditing: Bool { existingBudget != nil }
    var monthLabel: String { DateHelpers.monthYearString() }
    var parsedAmount: Double? {
        guard let v = Double(amountText.replacingOccurrences(of: ",", with: "."))
        else { return nil }
        return v.isFinite ? v : nil
    }
    var isValid: Bool { (parsedAmount ?? 0) > 0 }

    // MARK: - Load existing budget for current month
    func loadExisting(context: NSManagedObjectContext) {
        do {
            let service = BudgetService(context: context)
            if let budget = try service.fetchBudget(for: Date()) {
                existingBudget = budget
                amountText = String(format: "%.2f", budget.amount)
            }
        } catch {
            print("[SetBudgetViewModel] load error: \(error)")
        }
    }

    // MARK: - Save (upsert via BudgetService)
    func save(context: NSManagedObjectContext) {
        guard let amount = parsedAmount, amount > 0 else {
            errorMessage = "Please enter a valid budget amount."
            return
        }
        isSaving = true
        errorMessage = nil
        do {
            try BudgetService(context: context).setBudget(amount: amount, month: Date())
            didSave = true
        } catch {
            errorMessage = error.localizedDescription
            print("[SetBudgetViewModel] save error: \(error)")
        }
        isSaving = false
    }
}
