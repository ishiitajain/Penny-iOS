//
//  Expense.swift
//  Penny
//

import Foundation
import SwiftData
import SwiftUI
import UIKit

/// Soft pastel colors that automatically adapt between light and dark mode.
enum PastelTheme {
    static let canvasBackground = adaptive(
        light: Color(red: 0.985, green: 0.969, blue: 0.945),
        dark: Color(UIColor.systemGroupedBackground)
    )

    static let cardSurface = Color(UIColor.secondarySystemGroupedBackground)

    static let lavenderBubble = adaptive(
        light: Color(red: 0.925, green: 0.902, blue: 0.992),
        dark: Color(red: 0.20, green: 0.17, blue: 0.30)
    )

    static let blushPinkBubble = adaptive(
        light: Color(red: 0.992, green: 0.906, blue: 0.937),
        dark: Color(red: 0.30, green: 0.18, blue: 0.23)
    )

    static let babyBlueBubble = adaptive(
        light: Color(red: 0.894, green: 0.945, blue: 0.996),
        dark: Color(red: 0.15, green: 0.24, blue: 0.33)
    )

    static let mintGreenBubble = adaptive(
        light: Color(red: 0.890, green: 0.965, blue: 0.933),
        dark: Color(red: 0.15, green: 0.28, blue: 0.23)
    )

    static let peachBubble = adaptive(
        light: Color(red: 0.996, green: 0.925, blue: 0.886),
        dark: Color(red: 0.31, green: 0.21, blue: 0.16)
    )

    static let lilacBubble = adaptive(
        light: Color(red: 0.945, green: 0.894, blue: 0.976),
        dark: Color(red: 0.26, green: 0.18, blue: 0.30)
    )

    static let warmCreamBubble = adaptive(
        light: Color(red: 0.969, green: 0.937, blue: 0.886),
        dark: Color(red: 0.27, green: 0.24, blue: 0.19)
    )

    // Checks whether the iPhone is in Light or Dark Mode and returns the matching color.
    static func adaptive(light: Color, dark: Color) -> Color {
        Color(UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(dark)
            } else {
                return UIColor(light)
            }
        })
    }
}

/// Categories for classifying personal expenses.
/// - String: gives each case a text name (e.g. "Food").
/// - Codable: lets SwiftData save the category.
/// - CaseIterable: lets us loop through all categories with ExpenseCategory.allCases.
/// - Identifiable: lets SwiftUI ForEach uniquely identify each category.
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case health = "Health"
    case entertainment = "Entertainment"
    case other = "Other"

    var id: String {
        return rawValue
    }

    /// SF Symbol name representing each category.
    var iconName: String {
        switch self {
        case .food:
            return "fork.knife"
        case .transport:
            return "car.fill"
        case .shopping:
            return "bag.fill"
        case .bills:
            return "doc.text.fill"
        case .health:
            return "heart.fill"
        case .entertainment:
            return "tv.fill"
        case .other:
            return "sparkles"
        }
    }

    /// Soft pastel background color for circular icon bubbles and category pills.
    var pastelBackground: Color {
        switch self {
        case .food:
            return PastelTheme.peachBubble
        case .transport:
            return PastelTheme.babyBlueBubble
        case .shopping:
            return PastelTheme.blushPinkBubble
        case .bills:
            return PastelTheme.lavenderBubble
        case .health:
            return PastelTheme.mintGreenBubble
        case .entertainment:
            return PastelTheme.lilacBubble
        case .other:
            return PastelTheme.warmCreamBubble
        }
    }

    /// Readable icon and label color paired with each pastel background.
    var color: Color {
        switch self {
        case .food:
            return PastelTheme.adaptive(
                light: Color(red: 0.82, green: 0.41, blue: 0.20),
                dark: Color(red: 0.98, green: 0.70, blue: 0.52)
            )
        case .transport:
            return PastelTheme.adaptive(
                light: Color(red: 0.18, green: 0.47, blue: 0.78),
                dark: Color(red: 0.58, green: 0.80, blue: 1.00)
            )
        case .shopping:
            return PastelTheme.adaptive(
                light: Color(red: 0.78, green: 0.28, blue: 0.47),
                dark: Color(red: 0.98, green: 0.64, blue: 0.77)
            )
        case .bills:
            return PastelTheme.adaptive(
                light: Color(red: 0.42, green: 0.30, blue: 0.78),
                dark: Color(red: 0.77, green: 0.69, blue: 1.00)
            )
        case .health:
            return PastelTheme.adaptive(
                light: Color(red: 0.14, green: 0.54, blue: 0.39),
                dark: Color(red: 0.52, green: 0.88, blue: 0.72)
            )
        case .entertainment:
            return PastelTheme.adaptive(
                light: Color(red: 0.58, green: 0.30, blue: 0.72),
                dark: Color(red: 0.86, green: 0.67, blue: 0.96)
            )
        case .other:
            return PastelTheme.adaptive(
                light: Color(red: 0.52, green: 0.42, blue: 0.28),
                dark: Color(red: 0.86, green: 0.78, blue: 0.65)
            )
        }
    }
}

/// SwiftData model representing a single expense stored locally on the device.
/// @Model tells SwiftData to save instances of this class in the local database.
@Model
final class Expense {
    var title: String
    var amount: Double
    var category: ExpenseCategory
    var date: Date

    init(title: String, amount: Double, category: ExpenseCategory, date: Date = .now) {
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
    }
}

/// Time range options for the home spending bar chart.
enum SpendingChartPeriod: String, CaseIterable, Identifiable {
    case weekly = "Weekly"
    case monthly = "Monthly"

    var id: String {
        return rawValue
    }
}

/// One day's total spending for Swift Charts.
struct DailySpendingPoint: Identifiable {
    let date: Date
    let amount: Double

    var id: Date {
        return date
    }
}

/// Spending summary for a single expense category.
struct CategorySpendingSummary: Identifiable {
    let category: ExpenseCategory
    let total: Double
    let percentage: Double

    var id: ExpenseCategory {
        return category
    }
}

/// Helper functions that calculate totals, chart points, and comparisons from saved expenses.
/// Using an enum with no cases prevents creating instances; we only call its static functions.
enum ExpenseAnalytics {
    /// Returns only the expenses that fall in the same month and year as `referenceDate`.
    static func expenses(
        from allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [Expense] {
        var matchingExpenses: [Expense] = []
        for expense in allExpenses {
            if calendar.isDate(expense.date, equalTo: referenceDate, toGranularity: .month) {
                matchingExpenses.append(expense)
            }
        }
        return matchingExpenses
    }

    /// Sums the total amount spent in the month of `referenceDate`.
    static func total(
        for allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Double {
        let monthExpenses = expenses(from: allExpenses, inMonthOf: referenceDate, calendar: calendar)
        var sum = 0.0
        for expense in monthExpenses {
            sum += expense.amount
        }
        return sum
    }

    /// Returns a date in the month before `referenceDate`.
    static func previousMonthDate(
        relativeTo referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Date {
        if let earlierDate = calendar.date(byAdding: .month, value: -1, to: referenceDate) {
            return earlierDate
        }
        return referenceDate
    }

    /// Returns percentage change from the previous month, or nil when previous month spending is zero.
    static func monthOverMonthPercentage(current: Double, previous: Double) -> Double? {
        if previous <= 0 {
            return nil
        }
        return ((current - previous) / previous) * 100
    }

    /// Builds daily spending totals for either the last 7 days (weekly) or the full current month.
    static func dailySpending(
        for allExpenses: [Expense],
        period: SpendingChartPeriod,
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [DailySpendingPoint] {
        // Step 1: Add up expenses for each calendar day into a dictionary.
        var totalsByDay: [Date: Double] = [:]
        for expense in allExpenses {
            let day = calendar.startOfDay(for: expense.date)
            if let existingTotal = totalsByDay[day] {
                totalsByDay[day] = existingTotal + expense.amount
            } else {
                totalsByDay[day] = expense.amount
            }
        }

        // Step 2: Create one chart point for every day in the selected period.
        var points: [DailySpendingPoint] = []
        let today = calendar.startOfDay(for: referenceDate)

        switch period {
        case .weekly:
            // -6 means 6 days ago, and 0 means today (7 days total).
            for offset in -6...0 {
                if let day = calendar.date(byAdding: .day, value: offset, to: today) {
                    let amount = totalsByDay[day] ?? 0
                    points.append(DailySpendingPoint(date: day, amount: amount))
                }
            }

        case .monthly:
            if let monthInterval = calendar.dateInterval(of: .month, for: referenceDate),
               let dayRange = calendar.range(of: .day, in: .month, for: referenceDate) {
                let monthStart = calendar.startOfDay(for: monthInterval.start)
                for dayNumber in dayRange {
                    if let day = calendar.date(byAdding: .day, value: dayNumber - 1, to: monthStart) {
                        let amount = totalsByDay[day] ?? 0
                        points.append(DailySpendingPoint(date: day, amount: amount))
                    }
                }
            }
        }

        return points
    }

    /// Calculates total spending and percentage share for each category in the given month.
    static func categoryBreakdown(
        for allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        includeZeroCategories: Bool = false,
        calendar: Calendar = .current
    ) -> [CategorySpendingSummary] {
        let monthExpenses = expenses(from: allExpenses, inMonthOf: referenceDate, calendar: calendar)
        var monthTotal = 0.0
        for expense in monthExpenses {
            monthTotal += expense.amount
        }

        var summaries: [CategorySpendingSummary] = []

        for category in ExpenseCategory.allCases {
            var categoryTotal = 0.0
            for expense in monthExpenses {
                if expense.category == category {
                    categoryTotal += expense.amount
                }
            }

            if includeZeroCategories || categoryTotal > 0 {
                var percentage = 0.0
                if monthTotal > 0 {
                    percentage = (categoryTotal / monthTotal) * 100
                }

                let summary = CategorySpendingSummary(
                    category: category,
                    total: categoryTotal,
                    percentage: percentage
                )
                summaries.append(summary)
            }
        }

        // Sort from highest spending category to lowest.
        return summaries.sorted { first, second in
            first.total > second.total
        }
    }

    /// Divides this month's total spending by the number of days passed so far this month.
    static func averageDailySpending(
        for allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Double {
        let dayOfMonth = calendar.component(.day, from: referenceDate)
        let elapsedDays = max(1, dayOfMonth)
        let monthTotal = total(for: allExpenses, inMonthOf: referenceDate, calendar: calendar)
        return monthTotal / Double(elapsedDays)
    }
}
