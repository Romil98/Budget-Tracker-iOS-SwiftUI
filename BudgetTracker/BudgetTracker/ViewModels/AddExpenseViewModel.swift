//
//  AddExpenseViewModel.swift
//  BudgetTracker
//

import Foundation
import CoreData
import Combine

@MainActor
final class AddExpenseViewModel: ObservableObject {

    // MARK: - Form State
    @Published var amountText: String = ""
    @Published var category:   String = AddExpenseViewModel.categories[0]
    @Published var date:       Date   = Date()
    @Published var note:       String = ""

    // MARK: - UI State
    @Published var isSaving:      Bool    = false
    @Published var errorMessage:  String? = nil
    @Published var didSaveSuccessfully: Bool = false

    // MARK: - Static Data
    static let categories = [
        "Food", "Transport", "Shopping",
        "Health", "Entertainment", "Bills", "Other"
    ]

    // MARK: - Validation
    var parsedAmount: Double? {
        guard let v = Double(amountText.replacingOccurrences(of: ",", with: "."))
        else { return nil }
        return v.isFinite ? v : nil   // reject "inf", "nan", etc.
    }
    var isValid: Bool { (parsedAmount ?? 0) > 0 }

    // MARK: - Save
    func save(context: NSManagedObjectContext) {
        guard let amount = parsedAmount, amount > 0 else {
            errorMessage = "Please enter a valid amount greater than 0."
            return
        }
        isSaving = true
        errorMessage = nil
        do {
            let service = ExpenseService(context: context)
            try service.addExpense(
                amount:   amount,
                category: category,
                date:     date,
                note:     note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note
            )
            didSaveSuccessfully = true
        } catch {
            errorMessage = error.localizedDescription
            print("[AddExpenseViewModel] \(error)")
        }
        isSaving = false
    }
}
