//
//  ContentView.swift
//  BudgetTracker
//
//  Root view — delegates all UI to DashboardView.
//

import SwiftUI
import CoreData

struct ContentView: View {
    var body: some View {
        DashboardView()
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
