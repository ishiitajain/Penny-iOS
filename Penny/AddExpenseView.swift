//
//  AddExpenseView.swift
//  Penny
//

import SwiftData
import SwiftUI

struct AddExpenseView: View {
    // Access SwiftData's model context to insert the new expense.
    @Environment(\.modelContext) private var modelContext
    // Dismiss action provided by SwiftUI to close this sheet.
    @Environment(\.dismiss) private var dismiss

    // Local form state for the user's input.
    @State private var title = ""
    @State private var amountText = ""
    @State private var category: ExpenseCategory = .food
    @State private var date: Date = .now

    // Allows tapping anywhere inside the amount row to focus the numeric keyboard.
    @FocusState private var isAmountFocused: Bool

    // Adaptive grid: 2 roomy columns on iPhone, 3 columns on wider screens.
    private let categoryColumns = [
        GridItem(.adaptive(minimum: 145), spacing: 10)
    ]

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var parsedAmount: Double? {
        Double(amountText.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    // Only allow saving when the expense has a non-empty name and a positive amount.
    private var canSave: Bool {
        guard let amount = parsedAmount else { return false }
        return !trimmedTitle.isEmpty && amount > 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    detailsSection
                    categorySection
                    dateSection
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(PastelTheme.canvasBackground)
            .navigationTitle("New Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveExpense()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
        }
    }

    // MARK: - Form Sections

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Amount")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Text("₹")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundStyle(category.color)
                        .frame(width: 44, height: 44)
                        .background(category.pastelBackground)
                        .clipShape(Circle())

                    TextField("0", text: $amountText)
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .keyboardType(.decimalPad)
                        .focused($isAmountFocused)
                }
                .padding(.vertical, 4)
                .contentShape(Rectangle())
                .onTapGesture {
                    isAmountFocused = true
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Text("Name")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                TextField("e.g. Coffee, Groceries", text: $title)
                    .font(.body)
                    .textInputAutocapitalization(.words)
                    .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Category")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            LazyVGrid(columns: categoryColumns, spacing: 10) {
                ForEach(ExpenseCategory.allCases) { item in
                    let isSelected = item == category

                    Button {
                        withAnimation(.snappy(duration: 0.2)) {
                            category = item
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: item.iconName)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(item.color)
                                .frame(width: 26, height: 26)
                                .background(item.pastelBackground)
                                .clipShape(Circle())

                            Text(item.rawValue)
                                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                .foregroundStyle(isSelected ? item.color : .primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)

                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            isSelected
                                ? item.pastelBackground
                                : Color(UIColor.tertiarySystemGroupedBackground)
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? item.color.opacity(0.75) : Color.clear, lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(CategoryChipButtonStyle())
                }
            }
        }
        .padding(16)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
    }

    private var dateSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ExpenseCategory.transport.color)
                .frame(width: 34, height: 34)
                .background(PastelTheme.babyBlueBubble)
                .clipShape(Circle())

            DatePicker("Date", selection: $date, displayedComponents: .date)
                .font(.body.weight(.medium))
        }
        .padding(16)
        .background(PastelTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
    }

    // MARK: - Actions

    private func saveExpense() {
        guard let amount = parsedAmount, !trimmedTitle.isEmpty, amount > 0 else {
            return
        }

        let expense = Expense(
            title: trimmedTitle,
            amount: amount,
            category: category,
            date: date
        )

        modelContext.insert(expense)
        try? modelContext.save()
        dismiss()
    }
}

/// Subtle spring press feedback for category chips.
private struct CategoryChipButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(for: Expense.self, inMemory: true)
}
