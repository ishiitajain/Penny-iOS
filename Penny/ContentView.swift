//
//  ContentView.swift
//  Penny
//

import Charts
import SwiftData
import SwiftUI

enum AppTab: Hashable {
    case home
    case insights
    case history
}

struct ContentView: View {
    // Tracks which bottom tab is currently active.
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.pie.fill")
                }
                .tag(AppTab.insights)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(AppTab.history)
        }
    }
}

private struct HomeView: View {
    // Gives us access to SwiftData so we can delete expenses.
    @Environment(\.modelContext) private var modelContext

    // Automatically loads all saved expenses, sorted newest first.
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    // Connected to ContentView so "See All" can switch to the History tab.
    @Binding var selectedTab: AppTab

    @State private var showingAddExpense = false
    @State private var chartPeriod: SpendingChartPeriod = .weekly

    private var monthlyTotal: Double {
        ExpenseAnalytics.total(for: expenses, inMonthOf: .now)
    }

    private var dailySpending: [DailySpendingPoint] {
        ExpenseAnalytics.dailySpending(for: expenses, period: chartPeriod, referenceDate: .now)
    }

    private var chartPeriodTotal: Double {
        var total = 0.0
        for point in dailySpending {
            total += point.amount
        }
        return total
    }

    private var recentExpenses: [Expense] {
        Array(expenses.prefix(5))
    }

    var body: some View {
        NavigationStack {
            List {
                monthlySummaryCard
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                spendingChartCard
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                transactionCountCard
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                recentExpensesHeader
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 2, trailing: 20))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                if expenses.isEmpty {
                    emptyStateCard
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 12, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(recentExpenses) { expense in
                        ExpenseRow(expense: expense)
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: deleteRecentExpenses)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(PastelTheme.canvasBackground)
            .navigationTitle("Penny")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Add Expense")
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
                    .presentationCornerRadius(28)
            }
        }
    }

    // MARK: - Dashboard Cards

    private var monthlySummaryCard: some View {
        let monthTitle = Date.now.formatted(.dateTime.month(.wide).year())
        let formattedTotal = monthlyTotal.formatted(.currency(code: "INR"))

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(monthTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ExpenseCategory.bills.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(PastelTheme.cardSurface.opacity(0.85))
                    .clipShape(Capsule())

                Spacer()

                Image(systemName: "indianrupeesign")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(ExpenseCategory.bills.color)
                    .frame(width: 34, height: 34)
                    .background(PastelTheme.cardSurface.opacity(0.85))
                    .clipShape(Circle())
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Spent This Month")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                Text(formattedTotal)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(.primary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PastelTheme.lavenderBubble)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
    }

    private var spendingChartCard: some View {
        let formattedPeriodTotal = chartPeriodTotal.formatted(.currency(code: "INR"))
        let periodSubtitle = chartPeriod == .weekly
            ? "Last 7 days: \(formattedPeriodTotal)"
            : "This month: \(formattedPeriodTotal)"
        let barCornerRadius: CGFloat = chartPeriod == .weekly ? 6 : 3

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily Spending")
                        .font(.subheadline.weight(.semibold))

                    Text(periodSubtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                Spacer()

                Picker("Period", selection: $chartPeriod) {
                    ForEach(SpendingChartPeriod.allCases) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 156)
            }

            Chart(dailySpending) { point in
                BarMark(
                    x: .value("Day", point.date, unit: .day),
                    y: .value("Amount", point.amount)
                )
                .foregroundStyle(ExpenseCategory.bills.color.opacity(0.68))
                .cornerRadius(barCornerRadius)
            }
            .frame(height: 150)
            .chartXAxis {
                if chartPeriod == .weekly {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                            .font(.caption2)
                    }
                } else {
                    AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                        AxisValueLabel(format: .dateTime.day(), centered: true)
                            .font(.caption2)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                    AxisGridLine()
                        .foregroundStyle(Color.primary.opacity(0.06))

                    if let amount = value.as(Double.self) {
                        AxisValueLabel {
                            Text(amount.formatted(.currency(code: "INR").precision(.fractionLength(0))))
                                .font(.caption2)
                        }
                    }
                }
            }
            .overlay {
                if chartPeriodTotal == 0 {
                    Text("No spending recorded for this period")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
    }

    private var transactionCountCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "list.bullet.rectangle.portrait.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ExpenseCategory.transport.color)
                .frame(width: 36, height: 36)
                .background(PastelTheme.babyBlueBubble)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("Total Transactions")
                    .font(.subheadline.weight(.semibold))
                Text("Saved on this device")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(expenses.count)")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(ExpenseCategory.health.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(PastelTheme.mintGreenBubble)
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
    }

    private var recentExpensesHeader: some View {
        HStack {
            Text("Recent Expenses")
                .font(.headline)

            Spacer()

            if expenses.count > recentExpenses.count {
                Button("See All") {
                    selectedTab = .history
                }
                .font(.subheadline.weight(.medium))
            }
        }
    }

    private var emptyStateCard: some View {
        ContentUnavailableView {
            Label("No Expenses Yet", systemImage: "indianrupeesign.circle")
        } description: {
            Text("Tap + to record your first expense.")
        } actions: {
            Button {
                showingAddExpense = true
            } label: {
                Text("Add Expense")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(Capsule())
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
    }

    // MARK: - Actions

    private func deleteRecentExpenses(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(recentExpenses[index])
            }
            try? modelContext.save()
        }
    }
}

/// A rounded bubble row showing a circular category icon, pill badge, date, and amount.
struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: expense.category.iconName)
                .font(.body.weight(.semibold))
                .foregroundStyle(expense.category.color)
                .frame(width: 44, height: 44)
                .background(expense.category.pastelBackground)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 5) {
                Text(expense.title)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(expense.category.rawValue)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(expense.category.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(expense.category.pastelBackground)
                        .clipShape(Capsule())

                    Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 8)

            Text(expense.amount.formatted(.currency(code: "INR")))
                .font(.system(.body, design: .rounded, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
