//
//  AddExpenseView.swift
//  BudgetTracker
//

import SwiftUI
import CoreData

struct AddExpenseView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddExpenseViewModel()
    @FocusState private var amountFocused: Bool
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0D1117").ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // ── Amount Input ──────────────────────────────────
                        amountSection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(duration: 0.5).delay(0.05), value: appeared)

                        // ── Category Grid ─────────────────────────────────
                        categorySection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(duration: 0.5).delay(0.1), value: appeared)

                        // ── Date Picker ───────────────────────────────────
                        dateSection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(duration: 0.5).delay(0.15), value: appeared)

                        // ── Note ──────────────────────────────────────────
                        noteSection
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(duration: 0.5).delay(0.2), value: appeared)

                        // ── Error ─────────────────────────────────────────
                        if let error = viewModel.errorMessage {
                            Label(error, systemImage: "exclamationmark.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(Color(hex: "F5576C"))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // ── Save ──────────────────────────────────────────
                        saveButton
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(duration: 0.5).delay(0.25), value: appeared)

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(hex: "8B9DC3"))
                }
            }
            .onAppear {
                withAnimation { appeared = true }
                amountFocused = true
            }
            .onChange(of: viewModel.didSaveSuccessfully) { _, saved in
                if saved { dismiss() }
            }
        }
    }

    // MARK: - Amount
    private var amountSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Amount")
            HStack(alignment: .center, spacing: 8) {
                Text(Locale.current.currencySymbol ?? "$")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(Color(hex: "6E8EF5"))
                TextField("0.00", text: $viewModel.amountText)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .tint(Color(hex: "6E8EF5"))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(hex: "1E2A45").opacity(0.8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                amountFocused
                                    ? Color(hex: "6E8EF5").opacity(0.7)
                                    : Color.white.opacity(0.07),
                                lineWidth: 1.5
                            )
                    )
            )
        }
    }

    // MARK: - Category Grid
    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "Category")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                ForEach(AddExpenseViewModel.categories, id: \.self) { cat in
                    let isSelected = viewModel.category == cat
                    Button {
                        withAnimation(.spring(duration: 0.3)) { viewModel.category = cat }
                    } label: {
                        VStack(spacing: 6) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(
                                        isSelected
                                            ? LinearGradient(
                                                colors: CategoryStyle.gradient(for: cat),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                              )
                                            : LinearGradient(
                                                colors: [Color(hex: "1E2A45"), Color(hex: "1E2A45")],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                              )
                                    )
                                    .frame(height: 56)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(
                                                isSelected
                                                    ? CategoryStyle.gradient(for: cat).first!.opacity(0.5)
                                                    : Color.white.opacity(0.07),
                                                lineWidth: 1.5
                                            )
                                    )
                                    .scaleEffect(isSelected ? 1.05 : 1)
                                Image(systemName: CategoryStyle.icon(for: cat))
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(isSelected ? .white : Color(hex: "8B9DC3"))
                            }
                            Text(cat)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(isSelected ? .white : Color(hex: "8B9DC3"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Date
    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Date")
            DatePicker("", selection: $viewModel.date, in: ...Date(), displayedComponents: .date)
                .datePickerStyle(.compact)
                .tint(Color(hex: "6E8EF5"))
                .colorScheme(.dark)
                .labelsHidden()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(hex: "1E2A45").opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
        }
    }

    // MARK: - Note
    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Note  (optional)")
            TextField("What was this for?", text: $viewModel.note, axis: .vertical)
                .foregroundStyle(.white)
                .lineLimit(3, reservesSpace: false)
                .tint(Color(hex: "6E8EF5"))
                .padding(16)
                .background(Color(hex: "1E2A45").opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
        }
    }

    // MARK: - Save Button
    private var saveButton: some View {
        Button {
            amountFocused = false
            viewModel.save(context: viewContext)
        } label: {
            HStack(spacing: 10) {
                if viewModel.isSaving {
                    ProgressView().tint(.white)
                } else {
                    CategoryIcon(category: viewModel.category, size: 30, cornerRadius: 8)
                    Text("Save — \(viewModel.category)")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Group {
                    if viewModel.isValid {
                        LinearGradient(
                            colors: CategoryStyle.gradient(for: viewModel.category),
                            startPoint: .leading, endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            colors: [Color(hex: "3A3A5C"), Color(hex: "3A3A5C")],
                            startPoint: .leading, endPoint: .trailing
                        )
                    }
                }
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(
                color: viewModel.isValid
                    ? CategoryStyle.gradient(for: viewModel.category).first!.opacity(0.4)
                    : .clear,
                radius: 12, x: 0, y: 5
            )
        }
        .disabled(!viewModel.isValid || viewModel.isSaving)
        .animation(.spring(duration: 0.3), value: viewModel.category)
        .animation(.easeInOut(duration: 0.2), value: viewModel.isValid)
    }
}

// MARK: - Reusable Section Label
struct SectionLabel: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.caption.bold())
            .foregroundStyle(Color(hex: "8B9DC3"))
            .textCase(.uppercase)
            .tracking(0.8)
    }
}

#Preview {
    AddExpenseView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
