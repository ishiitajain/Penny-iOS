//
//  InsightsView.swift
//  Penny
//

import Charts
import SwiftData
import SwiftUI

struct InsightsView: View {
    // Automatically stay in sync with all saved SwiftData expenses.
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    private var currentMonthTotal: Double {
        ExpenseAnalytics.total(for: expenses, inMonthOf: .now)
    }

    private var previousMonthDate: Date {
        ExpenseAnalytics.previousMonthDate(relativeTo: .now)
    }

    private var previousMonthTotal: Double {
        ExpenseAnalytics.total(for: expenses, inMonthOf: previousMonthDate)
    }

    private var monthChangePercentage: Double? {
        ExpenseAnalytics.monthOverMonthPercentage(
            current: currentMonthTotal,
            previous: previousMonthTotal
        )
    }

    private var allCategorySummaries: [CategorySpendingSummary] {
        ExpenseAnalytics.categoryBreakdown(
            for: expenses,
            inMonthOf: .now,
            includeZeroCategories: true
        )
    }

    private var activeCategorySummaries: [CategorySpendingSummary] {
        allCategorySummaries.filter { $0.total > 0 }
    }

    private var highestCategory: CategorySpendingSummary? {
        activeCategorySummaries.first
    }

    private var averageDailySpending: Double {
        ExpenseAnalytics.averageDailySpending(for: expenses, inMonthOf: .now)
    }

    private var elapsedDaysThisMonth: Int {
        max(1, Calendar.current.component(.day, from: .now))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthComparisonCard
                    highlightsRow
                    categoryDistributionCard
                }
                .padding(16)
            }
            .background(PastelTheme.canvasBackground)
            .animation(.snappy, value: expenses.count)
            .navigationTitle("Insights")
        }
    }

    // MARK: - Month-on-Month Comparison

    private var monthComparisonCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Month-on-Month")
                    .font(.headline)

                Spacer()

                comparisonBadge
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Date.now.formatted(.dateTime.month(.wide)))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(currentMonthTotal.formatted(.currency(code: "INR")))
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PastelTheme.lavenderBubble)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(previousMonthDate.formatted(.dateTime.month(.wide)))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(previousMonthTotal.formatted(.currency(code: "INR")))
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PastelTheme.warmCreamBubble)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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

    @ViewBuilder
    private var comparisonBadge: some View {
        if let change = monthChangePercentage {
            if change > 0.05 {
                Label("\(String(format: "%.1f", change))% more", systemImage: "arrow.up.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ExpenseCategory.shopping.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PastelTheme.blushPinkBubble)
                    .clipShape(Capsule())
            } else if change < -0.05 {
                Label("\(String(format: "%.1f", abs(change)))% less", systemImage: "arrow.down.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ExpenseCategory.health.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PastelTheme.mintGreenBubble)
                    .clipShape(Capsule())
            } else {
                Text("Same as last month")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PastelTheme.warmCreamBubble)
                    .clipShape(Capsule())
            }
        } else {
            Text(currentMonthTotal > 0 ? "No prior month data" : "No spending yet")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(PastelTheme.warmCreamBubble)
                .clipShape(Capsule())
        }
    }

    // MARK: - Highlights Row

    private var highlightsRow: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: highestCategory?.category.iconName ?? "crown.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(highestCategory?.category.color ?? ExpenseCategory.bills.color)
                    .frame(width: 36, height: 36)
                    .background(highestCategory?.category.pastelBackground ?? PastelTheme.lavenderBubble)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Top Category")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)

                    if let highestCategory {
                        Text(highestCategory.category.rawValue)
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .lineLimit(1)

                        Text(highestCategory.total.formatted(.currency(code: "INR")))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(highestCategory.category.color)
                            .monospacedDigit()
                    } else {
                        Text("None yet")
                            .font(.system(.headline, design: .rounded, weight: .bold))

                        Text("Add an expense")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(PastelTheme.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.primary.opacity(0.05), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)

            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "calendar.day.timeline.left")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ExpenseCategory.transport.color)
                    .frame(width: 36, height: 36)
                    .background(PastelTheme.babyBlueBubble)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Daily Average")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)

                    Text(averageDailySpending.formatted(.currency(code: "INR")))
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Text("Across \(elapsedDaysThisMonth) \(elapsedDaysThisMonth == 1 ? "day" : "days")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(PastelTheme.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.primary.opacity(0.05), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
        }
    }

    // MARK: - Category Donut Chart & Breakdown

    private var categoryDistributionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Category Distribution")
                    .font(.headline)

                Spacer()

                Text("This Month")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(PastelTheme.warmCreamBubble)
                    .clipShape(Capsule())
            }

            if activeCategorySummaries.isEmpty {
                ContentUnavailableView(
                    "No Monthly Spending",
                    systemImage: "chart.pie",
                    description: Text("Add an expense this month to see your category chart.")
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else {
                Chart(activeCategorySummaries) { item in
                    SectorMark(
                        angle: .value("Amount", item.total),
                        innerRadius: .ratio(0.62),
                        angularInset: 2
                    )
                    .cornerRadius(6)
                    .foregroundStyle(item.category.color.opacity(0.82))
                }
                .frame(height: 220)
                .chartBackground { _ in
                    VStack(spacing: 2) {
                        Text("Total")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)

                        Text(currentMonthTotal.formatted(.currency(code: "INR")))
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .padding(.horizontal, 36)
                }
            }

            Divider()

            VStack(spacing: 10) {
                ForEach(allCategorySummaries) { item in
                    HStack(spacing: 10) {
                        Image(systemName: item.category.iconName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(item.category.color)
                            .frame(width: 30, height: 30)
                            .background(item.category.pastelBackground)
                            .clipShape(Circle())

                        Text(item.category.rawValue)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(item.category.color)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(item.category.pastelBackground)
                            .clipShape(Capsule())

                        Spacer()

                        Text("\(Int(item.percentage.rounded()))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()

                        Text(item.total.formatted(.currency(code: "INR")))
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(item.total > 0 ? .primary : .secondary)
                    }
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
}

#Preview {
    InsightsView()
        .modelContainer(for: Expense.self, inMemory: true)
}
