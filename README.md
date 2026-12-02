# Penny — Personal Expense Tracker for iOS

**Penny** is a native iOS expense-tracking application built using Swift and SwiftUI. It is designed to help users manage everyday expenses, organize transactions and understand their spending habits through a simple and intuitive interface.

The project focuses on native iOS development, local data persistence and a clean user experience.

---

## 1. Overview

| Detail | Description |
|---|---|
| Project | Penny |
| Platform | iOS |
| Language | Swift |
| UI Framework | SwiftUI |
| Data Persistence | SwiftData |
| Development Environment | Xcode |
| Architecture | SwiftUI-based application |

## 2. Features

### Expense Management
- Add expenses with a title, amount, category and date.
- Organize transactions into different expense categories.
- Delete existing transactions.
- Store expense records locally.

### Dashboard
- View monthly spending summaries.
- Monitor transaction activity.
- Access recent expenses.

### Transaction History
- View previously recorded expenses.
- Manage transaction records.
- Access expense information in one place.

### Spending Insights
- Dedicated screen for spending analytics.
- Visualize expenditure patterns.
- Explore category-wise spending.
- Compare spending across different periods.

*The exact analytics and comparison features depend on the current implementation.*

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Swift | Application logic |
| SwiftUI | User interface |
| SwiftData | Local data persistence |
| Xcode | Development and testing |
| XCTest | Application testing |

## 4. Project Structure

```text
Penny/
│
├── Penny/
│   │
│   ├── Assets.xcassets/
│   │   ├── AccentColor.colorset/
│   │   └── AppIcon.appiconset/
│   │
│   ├── AddExpenseView.swift
│   ├── ContentView.swift
│   ├── Expense.swift
│   ├── HistoryView.swift
│   ├── InsightsView.swift
│   └── PennyApp.swift
│
├── Penny.xcodeproj/
│
├── PennyTests/
│   └── PennyTests.swift
│
├── PennyUITests/
│   ├── PennyUITests.swift
│   └── PennyUITestsLaunchTests.swift
│
└── .gitignore
```

### Core Components

| File | Responsibility |
|---|---|
| `PennyApp.swift` | Application entry point and app configuration |
| `Expense.swift` | Expense data model and category definitions |
| `ContentView.swift` | Main dashboard |
| `AddExpenseView.swift` | Expense creation interface |
| `HistoryView.swift` | Transaction history |
| `InsightsView.swift` | Spending analytics and comparisons |

## 5. Data Management

Penny uses SwiftData for local data persistence.

Expense records are stored on the device, allowing users to access their transaction history without requiring an external database or account.

The application uses SwiftUI and SwiftData to connect stored expense information with the user interface.

## 6. User Interface

Penny follows Apple's native iOS design principles.

Design considerations include:

- Pastel-inspired colour palette.
- Rounded cards and category icons.
- Clear typography and visual hierarchy.
- Intuitive navigation.
- Minimal and user-friendly layouts.

## 7. Installation and Setup

### Prerequisites
- macOS
- Xcode
- Compatible iOS simulator or iPhone

### Steps

**1. Clone the repository**

```bash
git clone https://github.com/ishiitajain/Penny-iOS.git
```

**2. Open the project**

Open `Penny.xcodeproj` in Xcode.

**3. Select a simulator**

Choose an available iOS simulator.

**4. Run the application**

Press `Cmd + R` to build and launch Penny.

## 8. Testing

The project includes separate testing targets:

- **PennyTests:** Unit testing of application functionality and data operations.
- **PennyUITests:** UI automation and application interaction testing.

## 9. Future Enhancements

Potential areas of improvement include:

- Custom monthly budgets.
- Spending alerts and budget limits.
- Advanced expense filtering.
- Expense export and downloadable reports.
- Enhanced financial analytics.
- Cloud synchronisation and backup.

## 10. Author

**Ishita Jain**

GitHub: [@ishiitajain](https://github.com/ishiitajain)

**Repository:** [Penny-iOS](https://github.com/ishiitajain/Penny-iOS)

---

*Built with Swift and SwiftUI, with a focus on simplicity, usability and native iOS development.*
