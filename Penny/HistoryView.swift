//
//  HistoryView.swift
//  Penny
//

import SwiftData
import SwiftUI

struct HistoryView: View {
    // Gives us access to SwiftData so we can delete expenses.
    @Environment(\.modelContext) private var modelContext

    // Automatically loads all saved expenses, sorted newest first.
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    private var transactionCountText: String {
        if expenses.count == 1 {
            return "1 Transaction"
        } else {
            return "\(expenses.count) Transactions"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if expenses.isEmpty {
                    ContentUnavailableView(
                        "No Transaction History",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Expenses you add on the Home tab will appear here.")
                    )
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
                    .background(PastelTheme.cardSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.primary.opacity(0.05), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
                    .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                } else {
                    HStack {
                        Text(transactionCountText)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text("Swipe to delete")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 4, trailing: 20))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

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
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !expenses.isEmpty {
                        EditButton()
                    }
                }
            }
        }
    }

    private func deleteExpenses(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(expenses[index])
            }
            try? modelContext.save()
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: Expense.self, inMemory: true)
}
