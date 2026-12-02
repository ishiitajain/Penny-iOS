//
//  PennyTests.swift
//  PennyTests
//

import Foundation
import SwiftData
import Testing
@testable import Penny

struct PennyTests {

    @MainActor
    @Test func insertFetchAndDeleteExpense() throws {
        // Use an in-memory SwiftData container so tests do not affect app data.
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Expense.self, configurations: configuration)
        let context = container.mainContext

        let coffee = Expense(title: "Coffee", amount: 180, category: .food, date: .now)
        let metro = Expense(title: "Metro Card", amount: 500, category: .transport, date: .now.addingTimeInterval(-3600))

        context.insert(coffee)
        context.insert(metro)
        try context.save()

        let descriptor = FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let fetched = try context.fetch(descriptor)

        #expect(fetched.count == 2)
        #expect(fetched.first?.title == "Coffee")
        #expect(fetched.first?.category == .food)
        #expect(fetched.first?.amount == 180)

        context.delete(coffee)
        try context.save()

        let remaining = try context.fetch(descriptor)
        #expect(remaining.count == 1)
        #expect(remaining.first?.title == "Metro Card")
    }

    @MainActor
    @Test func persistsExpensesAcrossContainerReopen() throws {
        let storeURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("penny-test-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: storeURL) }

        let config = ModelConfiguration(url: storeURL)
        do {
            let firstContainer = try ModelContainer(for: Expense.self, configurations: config)
            let context = firstContainer.mainContext
            context.insert(Expense(title: "Groceries", amount: 950, category: .food, date: .now))
            try context.save()
        }

        let reopenedContainer = try ModelContainer(for: Expense.self, configurations: config)
        let fetched = try reopenedContainer.mainContext.fetch(FetchDescriptor<Expense>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.title == "Groceries")
        #expect(fetched.first?.amount == 950)
    }

    @Test func analyticsComputesChartsComparisonsAndAverages() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current

        let referenceDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 12)))
        let dec10 = referenceDate
        let dec05 = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 5, hour: 10)))
        let nov15 = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 15, hour: 14)))

        let expenses = [
            Expense(title: "Lunch", amount: 400, category: .food, date: dec10),
            Expense(title: "Cab", amount: 200, category: .transport, date: dec10),
            Expense(title: "Shoes", amount: 1400, category: .shopping, date: dec05),
            Expense(title: "Internet", amount: 1000, category: .bills, date: nov15)
        ]

        // Monthly totals and month-on-month comparison: 2000 vs 1000 = +100%
        let decTotal = ExpenseAnalytics.total(for: expenses, inMonthOf: referenceDate, calendar: calendar)
        let prevDate = ExpenseAnalytics.previousMonthDate(relativeTo: referenceDate, calendar: calendar)
        let novTotal = ExpenseAnalytics.total(for: expenses, inMonthOf: prevDate, calendar: calendar)
        let change = ExpenseAnalytics.monthOverMonthPercentage(current: decTotal, previous: novTotal)

        #expect(decTotal == 2000)
        #expect(novTotal == 1000)
        #expect(change == 100)
        #expect(ExpenseAnalytics.monthOverMonthPercentage(current: 500, previous: 0) == nil)

        // Average daily spending across 10 elapsed days in December: 2000 / 10 = 200
        let dailyAverage = ExpenseAnalytics.averageDailySpending(for: expenses, inMonthOf: referenceDate, calendar: calendar)
        #expect(dailyAverage == 200)

        // Weekly daily chart has 7 points and Dec 10 has 400 + 200 = 600
        let weeklyPoints = ExpenseAnalytics.dailySpending(
            for: expenses,
            period: .weekly,
            referenceDate: referenceDate,
            calendar: calendar
        )
        #expect(weeklyPoints.count == 7)
        #expect(weeklyPoints.last?.amount == 600)

        // Monthly daily chart for December has 31 points
        let monthlyPoints = ExpenseAnalytics.dailySpending(
            for: expenses,
            period: .monthly,
            referenceDate: referenceDate,
            calendar: calendar
        )
        #expect(monthlyPoints.count == 31)

        // Category distribution with all 7 categories included, highest first (Shopping = 1400)
        let allCategories = ExpenseAnalytics.categoryBreakdown(
            for: expenses,
            inMonthOf: referenceDate,
            includeZeroCategories: true,
            calendar: calendar
        )
        #expect(allCategories.count == ExpenseCategory.allCases.count)
        #expect(allCategories.first?.category == .shopping)
        #expect(allCategories.first?.total == 1400)
        #expect(allCategories.first?.percentage == 70)
    }
}
