//
//  SetBudgetView.swift
//  BudgetTracker
//

import SwiftUI
import CoreData

struct SetBudgetView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SetBudgetViewModel()
    @FocusState private var amountFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1117").ignoresSafeArea()

                VStack(spacing: 24) {
                    // Month Badge
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundStyle(Color(hex: "6E8EF5"))
                        Text(viewModel.monthLabel)
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                        Spacer()
                        if viewModel.isEditing {
                            Label("Editing existing budget", systemImage: "pencil.circle.fill")
                                .font(.caption)
                                .foregroundStyle(Color(hex: "8B9DC3"))
                        }
                    }
                    .padding(16)
                    .background(Color(hex: "1E2A45").opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))

                    // Amount Input
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Monthly Budget Amount")
                            .font(.caption.bold())
                            .foregroundStyle(Color(hex: "8B9DC3"))
                            .textCase(.uppercase)
                            .tracking(0.8)

                        HStack(alignment: .center, spacing: 8) {
                            Text(Locale.current.currencySymbol ?? "$")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(Color(hex: "6E8EF5"))

                            TextField("0.00", text: $viewModel.amountText)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(.white)
                                .keyboardType(.decimalPad)
                                .focused($amountFocused)
                                .tint(Color(hex: "6E8EF5"))
                        }
                        .padding(20)
                        .background(Color(hex: "1E2A45").opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    amountFocused ? Color(hex: "6E8EF5").opacity(0.6) : Color.white.opacity(0.07),
                                    lineWidth: 1.5
                                )
                        )
                    }

                    // Error
                    if let error = viewModel.errorMessage {
                        Label(error, systemImage: "exclamationmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: "F5576C"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer()

                    // Save Button
                    Button {
                        amountFocused = false
                        viewModel.save(context: viewContext)
                    } label: {
                        HStack {
                            if viewModel.isSaving {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: viewModel.isEditing ? "pencil.circle.fill" : "checkmark.circle.fill")
                                Text(viewModel.isEditing ? "Update Budget" : "Set Budget")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: viewModel.isValid
                                    ? [Color(hex: "6E8EF5"), Color(hex: "A855F7")]
                                    : [Color(hex: "3A3A5C"), Color(hex: "3A3A5C")],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: viewModel.isValid ? Color(hex: "6E8EF5").opacity(0.4) : .clear,
                                radius: 10, x: 0, y: 4)
                        .animation(.easeInOut(duration: 0.2), value: viewModel.isValid)
                    }
                    .disabled(!viewModel.isValid || viewModel.isSaving)
                }
                .padding(20)
            }
            .navigationTitle(viewModel.isEditing ? "Edit Budget" : "Set Budget")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(hex: "8B9DC3"))
                }
            }
            .onAppear {
                viewModel.loadExisting(context: viewContext)
                amountFocused = true
            }
            .onChange(of: viewModel.didSave) { _, saved in
                if saved { dismiss() }
            }
        }
    }
}

#Preview {
    SetBudgetView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
