//
//  DashboardView.swift
//  BudgetTracker
//

import SwiftUI
import CoreData

struct DashboardView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = DashboardViewModel()
    @State private var showingAddExpense = false
    @State private var showingHistory      = false
    @State private var showingSetBudget    = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color(hex: "0D1117"), Color(hex: "161B2E"), Color(hex: "0D1117")],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        headerSection
                        summaryCards
                        budgetProgressSection
                        SpendingChartView()
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                viewModel.configure(context: viewContext)
            }
            .onChange(of: showingAddExpense) { _, isShowing in
                if !isShowing { viewModel.loadData() }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(isPresented: $showingSetBudget) {
                SetBudgetView()
                    .environment(\.managedObjectContext, viewContext)
            }
            .onChange(of: showingSetBudget) { _, isShowing in
                if !isShowing { viewModel.loadData() }
            }
            .navigationDestination(isPresented: $showingHistory) {
                ExpenseHistoryView()
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Overview")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(viewModel.currentMonthLabel)
                    .font(.subheadline)
                    .foregroundStyle(Color(hex: "8B9DC3"))
            }
            Spacer()
            // Add Expense Button
            Button {
                showingAddExpense = true
            } label: {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [Color(hex: "6E8EF5"), Color(hex: "A855F7")],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 48, height: 48)
                        .shadow(color: Color(hex: "6E8EF5").opacity(0.5), radius: 8, x: 0, y: 4)
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(.top, 16)
    }

    // MARK: - Summary Cards
    private var summaryCards: some View {
        VStack(spacing: 16) {
            // Tappable budget card → opens SetBudgetView
            Button { showingSetBudget = true } label: {
                StatCard(
                    title: "Monthly Budget  ✏️",
                    amount: viewModel.budgetAmount,
                    icon: "calendar.badge.checkmark",
                    accentColors: [Color(hex: "6E8EF5"), Color(hex: "A855F7")],
                    isWide: true
                )
            }
            HStack(spacing: 16) {
                StatCard(
                    title: "Spent",
                    amount: viewModel.totalExpenses,
                    icon: "arrow.up.right.circle.fill",
                    accentColors: [Color(hex: "F5576C"), Color(hex: "F093FB")]
                )
                StatCard(
                    title: "Remaining",
                    amount: viewModel.remainingBalance,
                    icon: viewModel.isOverBudget ? "exclamationmark.triangle.fill" : "checkmark.circle.fill",
                    accentColors: viewModel.isOverBudget
                        ? [Color(hex: "F5576C"), Color(hex: "C0392B")]
                        : [Color(hex: "43E97B"), Color(hex: "38F9D7")]
                )
            }
        }
    }

    // MARK: - Progress
    private var budgetProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Budget Usage")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.white)

            VStack(spacing: 14) {
                HStack {
                    Label(
                        viewModel.isOverBudget ? "Over budget!" : "\((viewModel.spentPercentage * 100).safePercentageInt)% used",
                        systemImage: viewModel.isOverBudget ? "exclamationmark.circle.fill" : "chart.bar.fill"
                    )
                    .font(.subheadline)
                    .foregroundStyle(viewModel.isOverBudget ? Color(hex: "F5576C") : Color(hex: "8B9DC3"))

                    Spacer()

                    Text(viewModel.totalExpenses.formatted(.currency(code: viewModel.currencyCode)))
                        .font(.subheadline.bold()).foregroundStyle(.white)
                    Text("/ \(viewModel.budgetAmount.formatted(.currency(code: viewModel.currencyCode)))")
                        .font(.subheadline).foregroundStyle(Color(hex: "8B9DC3"))
                }
                BudgetProgressBar(progress: viewModel.spentPercentage, isOverBudget: viewModel.isOverBudget)
            }
            .padding(20)
            .background(Color(hex: "1E2A45").opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.07), lineWidth: 1))

            // View All button
            Button {
                showingHistory = true
            } label: {
                HStack {
                    Image(systemName: "list.bullet.rectangle")
                    Text("View All Expenses")
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                }
                .font(.subheadline)
                .foregroundStyle(Color(hex: "6E8EF5"))
                .padding(16)
                .background(Color(hex: "1E2A45").opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: "6E8EF5").opacity(0.25), lineWidth: 1))
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let amount: Double
    let icon: String
    let accentColors: [Color]
    var isWide: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: accentColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
                Spacer()
            }
            .padding(.bottom, 14)

            Text(title)
                .font(.caption).fontWeight(.medium)
                .foregroundStyle(Color(hex: "8B9DC3"))
                .textCase(.uppercase).tracking(0.8)
                .padding(.bottom, 6)

            Text(amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))
                .font(isWide ? .title.bold() : .title2.bold())
                .foregroundStyle(.white)
                .lineLimit(1).minimumScaleFactor(0.6)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                Color(hex: "1E2A45").opacity(0.8)
                LinearGradient(
                    colors: [accentColors[0].opacity(0.12), accentColors.last!.opacity(0.04)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(accentColors[0].opacity(0.25), lineWidth: 1))
        .shadow(color: accentColors[0].opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Progress Bar
struct BudgetProgressBar: View {
    let progress: Double
    let isOverBudget: Bool
    @State private var animated: Double = 0

    private var barColors: [Color] {
        isOverBudget ? [Color(hex: "F5576C"), Color(hex: "C0392B")]
                     : [Color(hex: "6E8EF5"), Color(hex: "43E97B")]
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "0D1117").opacity(0.6))
                    .frame(height: 12)
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: barColors, startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(geo.size.width * animated, 0), height: 12)
                    .shadow(color: barColors[0].opacity(0.6), radius: 4)
            }
        }
        .frame(height: 12)
        .onAppear {
            withAnimation(.spring(duration: 1.2, bounce: 0.15)) { animated = progress }
        }
        .onChange(of: progress) { _, newVal in
            withAnimation(.spring(duration: 0.8)) { animated = newVal }
        }
    }
}

#Preview {
    DashboardView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
