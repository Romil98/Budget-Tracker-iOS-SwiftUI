//
//  Persistence.swift
//  BudgetTracker
//
//  Core Data stack. Single entry point for the persistent container.
//

import CoreData
import os.log

private let logger = Logger(subsystem: "BudgetTracker", category: "Persistence")

struct PersistenceController {

    // MARK: - Shared Instance
    static let shared = PersistenceController()

    // MARK: - Preview (in-memory, seeded)
    @MainActor
    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext

        // Seed one Expense
        let expense = Expense(context: context)
        expense.id = UUID()
        expense.amount = 49.99
        expense.category = "Food"
        expense.date = Date()
        expense.note = "Lunch at café"

        // Seed one Budget for current month
        let budget = Budget(context: context)
        budget.id = UUID()
        budget.amount = 2000.00
        budget.month = Date()

        try? context.save()
        return controller
    }()

    // MARK: - Container
    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "BudgetTracker")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                logger.error("❌ Core Data store failed to load: \(error), \(error.userInfo)")
                fatalError("Core Data store failed to load: \(error), \(error.userInfo)")
            } else {
                logger.info("✅ Core Data store loaded: \(storeDescription.url?.absoluteString ?? "unknown")")
            }
        }

        // Automatically merge background saves into the view context.
        container.viewContext.automaticallyMergesChangesFromParent = true
        // Object-level wins over store-level on conflict.
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
