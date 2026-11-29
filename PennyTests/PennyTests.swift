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
}
