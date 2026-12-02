//
//  Expense.swift
//  Penny
//

import Foundation
import SwiftData
import SwiftUI
import UIKit

/// Soft pastel palette that adapts automatically between light and dark mode.
enum PastelTheme {
    static let canvasBackground = Color(
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? .systemGroupedBackground
                : UIColor(red: 0.985, green: 0.969, blue: 0.945, alpha: 1.0) // Warm cream
        }
    )

    static let cardSurface = Color(UIColor.secondarySystemGroupedBackground)

    static let lavenderBubble = adaptive(
        light: (0.925, 0.902, 0.992),
        dark: (0.20, 0.17, 0.30)
    )

    static let blushPinkBubble = adaptive(
        light: (0.992, 0.906, 0.937),
        dark: (0.30, 0.18, 0.23)
    )

    static let babyBlueBubble = adaptive(
        light: (0.894, 0.945, 0.996),
        dark: (0.15, 0.24, 0.33)
    )

    static let mintGreenBubble = adaptive(
        light: (0.890, 0.965, 0.933),
        dark: (0.15, 0.28, 0.23)
    )

    static let peachBubble = adaptive(
        light: (0.996, 0.925, 0.886),
        dark: (0.31, 0.21, 0.16)
    )

    static let warmCreamBubble = adaptive(
        light: (0.969, 0.937, 0.886),
        dark: (0.27, 0.24, 0.19)
    )

    static func adaptive(
        light: (CGFloat, CGFloat, CGFloat),
        dark: (CGFloat, CGFloat, CGFloat)
    ) -> Color {
        Color(
            UIColor { traits in
                let rgb = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(red: rgb.0, green: rgb.1, blue: rgb.2, alpha: 1.0)
            }
        )
    }
}

/// Categories for classifying personal expenses.
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case health = "Health"
    case entertainment = "Entertainment"
    case other = "Other"

    var id: String { rawValue }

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
            return PastelTheme.adaptive(light: (0.945, 0.894, 0.976), dark: (0.26, 0.18, 0.30))
        case .other:
            return PastelTheme.warmCreamBubble
        }
    }

    /// Readable icon and label color paired with each pastel background.
    var color: Color {
        switch self {
        case .food:
            return PastelTheme.adaptive(light: (0.82, 0.41, 0.20), dark: (0.98, 0.70, 0.52))
        case .transport:
            return PastelTheme.adaptive(light: (0.18, 0.47, 0.78), dark: (0.58, 0.80, 1.00))
        case .shopping:
            return PastelTheme.adaptive(light: (0.78, 0.28, 0.47), dark: (0.98, 0.64, 0.77))
        case .bills:
            return PastelTheme.adaptive(light: (0.42, 0.30, 0.78), dark: (0.77, 0.69, 1.00))
        case .health:
            return PastelTheme.adaptive(light: (0.14, 0.54, 0.39), dark: (0.52, 0.88, 0.72))
        case .entertainment:
            return PastelTheme.adaptive(light: (0.58, 0.30, 0.72), dark: (0.86, 0.67, 0.96))
        case .other:
            return PastelTheme.adaptive(light: (0.52, 0.42, 0.28), dark: (0.86, 0.78, 0.65))
        }
    }
}

/// SwiftData model representing a single expense stored locally on the device.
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

    var id: String { rawValue }
}

/// One day's total spending for Swift Charts.
struct DailySpendingPoint: Identifiable {
    let date: Date
    let amount: Double

    var id: Date { date }
}

/// Spending summary for a single expense category.
struct CategorySpendingSummary: Identifiable {
    let category: ExpenseCategory
    let total: Double
    let percentage: Double

    var id: ExpenseCategory { category }
}

/// Pure helper functions that compute summaries and chart data from saved Expense records.
enum ExpenseAnalytics {
    static func expenses(
        from allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [Expense] {
        allExpenses.filter { calendar.isDate($0.date, equalTo: referenceDate, toGranularity: .month) }
    }

    static func total(
        for allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Double {
        expenses(from: allExpenses, inMonthOf: referenceDate, calendar: calendar)
            .reduce(0) { $0 + $1.amount }
    }

    static func previousMonthDate(
        relativeTo referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Date {
        calendar.date(byAdding: .month, value: -1, to: referenceDate) ?? referenceDate
    }

    /// Returns percentage change from the previous month, or nil when previous month spending is zero.
    static func monthOverMonthPercentage(current: Double, previous: Double) -> Double? {
        guard previous > 0 else { return nil }
        return ((current - previous) / previous) * 100
    }

    static func dailySpending(
        for allExpenses: [Expense],
        period: SpendingChartPeriod,
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [DailySpendingPoint] {
        // Group all expenses by calendar day first for quick lookup.
        var totalsByDay: [Date: Double] = [:]
        for expense in allExpenses {
            let day = calendar.startOfDay(for: expense.date)
            totalsByDay[day, default: 0] += expense.amount
        }

        let today = calendar.startOfDay(for: referenceDate)

        switch period {
        case .weekly:
            return (-6...0).compactMap { offset in
                guard let day = calendar.date(byAdding: .day, value: offset, to: today) else {
                    return nil
                }
                return DailySpendingPoint(date: day, amount: totalsByDay[day] ?? 0)
            }

        case .monthly:
            guard
                let monthInterval = calendar.dateInterval(of: .month, for: referenceDate),
                let dayRange = calendar.range(of: .day, in: .month, for: referenceDate)
            else {
                return []
            }

            let monthStart = calendar.startOfDay(for: monthInterval.start)
            return dayRange.compactMap { dayNumber in
                guard let day = calendar.date(byAdding: .day, value: dayNumber - 1, to: monthStart) else {
                    return nil
                }
                return DailySpendingPoint(date: day, amount: totalsByDay[day] ?? 0)
            }
        }
    }

    static func categoryBreakdown(
        for allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        includeZeroCategories: Bool = false,
        calendar: Calendar = .current
    ) -> [CategorySpendingSummary] {
        let monthExpenses = expenses(from: allExpenses, inMonthOf: referenceDate, calendar: calendar)
        let monthTotal = monthExpenses.reduce(0) { $0 + $1.amount }

        let summaries: [CategorySpendingSummary] = ExpenseCategory.allCases.compactMap { category in
            let total = monthExpenses
                .filter { $0.category == category }
                .reduce(0) { $0 + $1.amount }

            if !includeZeroCategories && total <= 0 {
                return nil
            }

            let percentage = monthTotal > 0 ? (total / monthTotal) * 100 : 0
            return CategorySpendingSummary(category: category, total: total, percentage: percentage)
        }

        return summaries.sorted { $0.total > $1.total }
    }

    static func averageDailySpending(
        for allExpenses: [Expense],
        inMonthOf referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Double {
        let elapsedDays = max(1, calendar.component(.day, from: referenceDate))
        let monthTotal = total(for: allExpenses, inMonthOf: referenceDate, calendar: calendar)
        return monthTotal / Double(elapsedDays)
    }
}
