//
//  PennyUITests.swift
//  PennyUITests
//

import XCTest

final class PennyUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddPersistNavigateTabsAndDeleteExpense() throws {
        let app = XCUIApplication()
        app.launch()

        // 1. Open Add Expense from Home
        let addButton = app.buttons["Add Expense"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // 2. Enter amount and expense name
        let amountField = app.textFields["0"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 5))
        amountField.tap()
        amountField.typeText("250")

        let nameField = app.textFields["e.g. Coffee, Groceries"]
        XCTAssertTrue(nameField.exists)
        nameField.tap()
        let uniqueTitle = "UI Test Coffee"
        nameField.typeText(uniqueTitle)

        // Select Shopping category chip
        let shoppingChip = app.buttons["Shopping"]
        if shoppingChip.exists {
            shoppingChip.tap()
        }

        // Save expense
        app.buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[uniqueTitle].waitForExistence(timeout: 5))

        // 3. Switch spending graph between Weekly and Monthly
        let monthlyToggle = app.buttons["Monthly"]
        if monthlyToggle.exists {
            monthlyToggle.tap()
        }
        let weeklyToggle = app.buttons["Weekly"]
        if weeklyToggle.exists {
            weeklyToggle.tap()
        }

        // 4. Restart the app and confirm SwiftData persisted the expense
        app.terminate()
        app.launch()
        if !app.staticTexts[uniqueTitle].waitForExistence(timeout: 3) {
            app.swipeUp()
        }
        XCTAssertTrue(app.staticTexts[uniqueTitle].waitForExistence(timeout: 5))

        // 5. Check Insights tab
        app.tabBars.buttons["Insights"].tap()
        XCTAssertTrue(app.staticTexts["Month-on-Month"].waitForExistence(timeout: 5))
        if !app.staticTexts["Category Distribution"].exists {
            app.swipeUp()
        }
        XCTAssertTrue(app.staticTexts["Category Distribution"].waitForExistence(timeout: 3))

        // 6. Check History tab and delete the test expense
        app.tabBars.buttons["History"].tap()
        let savedRowText = app.staticTexts[uniqueTitle].firstMatch
        XCTAssertTrue(savedRowText.waitForExistence(timeout: 5))

        savedRowText.swipeLeft()
        let deleteButton = app.buttons["Delete"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3))
        deleteButton.tap()

        XCTAssertFalse(app.staticTexts[uniqueTitle].waitForExistence(timeout: 2))
    }
}
