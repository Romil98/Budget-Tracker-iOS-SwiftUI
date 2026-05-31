//
//  pracgetmeeApp.swift
//  pracgetmee
//
//  Created by Romil Dhanani on 19/05/26.
//

import SwiftUI
import CoreData

@main
struct BudgetTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
