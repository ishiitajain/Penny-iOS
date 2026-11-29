//
//  ContentView.swift
//  Penny
//

import SwiftData
import SwiftUI

struct ContentView: View {
    // Access SwiftData's model context to delete expenses.
    @Environment(\.modelContext) private var modelContext

    // Automatically fetch all expenses, sorted with the newest date first.
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    // Controls whether the Add Expense sheet is currently shown.
    @State private var showingAddExpense = false

    // Expenses belonging to the current calendar month.
    private var currentMonthExpenses: [Expense] {
        expenses.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }
    }

    // Sum of expenses recorded in the current calendar month.
    private var monthlyTotal: Double {
        currentMonthExpenses.reduce(0) { $0 + $1.amount }
    }

    // Totals grouped by category for the current month, sorted highest first.
    private var categoryBreakdown: [(category: ExpenseCategory, total: Double)] {
        ExpenseCategory.allCases.compactMap { category in
            let total = currentMonthExpenses
                .filter { $0.category == category }
                .reduce(0) { $0 + $1.amount }
            return total > 0 ? (category, total) : nil
        }
        .sorted { $0.total > $1.total }
    }

    var body: some View {
        NavigationStack {
            List {
                monthlySummaryCard
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                transactionCountCard
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                if !categoryBreakdown.isEmpty {
                    categoryBreakdownCard
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

                recentExpensesHeader
                    .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 2, trailing: 20))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                if expenses.isEmpty {
                    emptyStateCard
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 12, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(expenses) { expense in
                        ExpenseRow(expense: expense)
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: deleteExpenses)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(PastelTheme.canvasBackground)
            .animation(.snappy, value: expenses.count)
            .navigationTitle("Penny")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !expenses.isEmpty {
                        EditButton()
                    }
                }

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
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(Date.now.formatted(.dateTime.month(.wide).year()))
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

                Text(monthlyTotal.formatted(.currency(code: "INR")))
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
    }

    private var categoryBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Category Breakdown")
                    .font(.subheadline.weight(.semibold))

                Spacer()

                Text("This Month")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(PastelTheme.warmCreamBubble)
                    .clipShape(Capsule())
            }

            // Segmented pastel bar showing how monthly spending splits across categories.
            GeometryReader { proxy in
                let spacing: CGFloat = 3
                let totalSpacing = CGFloat(max(0, categoryBreakdown.count - 1)) * spacing
                let usableWidth = max(0, proxy.size.width - totalSpacing)

                HStack(spacing: spacing) {
                    ForEach(categoryBreakdown, id: \.category) { item in
                        let ratio = monthlyTotal > 0 ? item.total / monthlyTotal : 0
                        Capsule()
                            .fill(item.category.color.opacity(0.75))
                            .frame(width: max(8, usableWidth * ratio))
                    }
                }
            }
            .frame(height: 8)

            VStack(spacing: 8) {
                ForEach(categoryBreakdown, id: \.category) { item in
                    let percentage = monthlyTotal > 0 ? Int((item.total / monthlyTotal) * 100) : 0

                    HStack(spacing: 8) {
                        Image(systemName: item.category.iconName)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(item.category.color)
                            .frame(width: 24, height: 24)
                            .background(item.category.pastelBackground)
                            .clipShape(Circle())

                        Text(item.category.rawValue)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(item.category.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(item.category.pastelBackground)
                            .clipShape(Capsule())

                        Spacer()

                        Text("\(percentage)%")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()

                        Text(item.total.formatted(.currency(code: "INR")))
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                            .monospacedDigit()
                    }
                }
            }
        }
        .padding(14)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
    }

    private var recentExpensesHeader: some View {
        HStack {
            Text("Recent Expenses")
                .font(.headline)
            Spacer()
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
    }

    // MARK: - Actions

    private func deleteExpenses(at offsets: IndexSet) {
        withAnimation(.snappy) {
            for index in offsets {
                modelContext.delete(expenses[index])
            }
        }
    }
}

/// A rounded bubble row showing a circular category icon, pill badge, date, and amount.
private struct ExpenseRow: View {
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
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
