//
//  PennyApp.swift
//  Penny
//
//  Created by ishita jain on 29/11/26.
//

import SwiftData
import SwiftUI

@main
struct PennyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Attach the SwiftData container so all views can read and write Expense objects.
        .modelContainer(for: Expense.self)
    }
}
