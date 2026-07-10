# BudgetWise Pro - AI-Powered Budgeting & Savings App

A modern, premium-quality budgeting and financial planning mobile application built with Flutter. Features a clean Material 3 UI, smooth animations, responsive layouts, and professional financial dashboards.

## Features

- **Authentication**: Welcome screen, Login, Register, Guest access
- **Home Dashboard**: Total balance, income/expense summary, spending charts, quick actions, recent transactions
- **Expense & Income Tracking**: Add transactions with categories, payment methods, wallets, and notes
- **Savings Goals**: Create goals for purchases (phones, laptops, vacations, etc.) with progress tracking and recommendations
- **Smart Budget Planner**: Monthly budgets with progress bars, overspending alerts
- **Reports & Analytics**: Financial health score, income vs expenses charts, spending by category, savings trends
- **Wallet Accounts**: Multiple accounts (Cash, GCash, Maya, Bank, Credit Card, PayPal)
- **Achievements**: Unlock badges for financial milestones
- **Dark Mode & Light Mode**: Full theme support
- **Local Storage**: All data persisted locally using Hive

## Getting Started with FlutLab.io

1. Go to [FlutLab.io](https://flutlab.io) and create a new project
2. Choose **"Flutter 3.x"** as the Flutter version
3. Copy all files from this project into your FlutLab project:
   - Replace `pubspec.yaml` with the provided one
   - Copy all files from `lib/` folder to your project's `lib/` folder
4. Click **"Get Packages"** to install dependencies
5. Run the app!

## Dependencies

- `flutter_riverpod` - State management
- `fl_chart` - Charts and graphs
- `hive` & `hive_flutter` - Local storage
- `google_fonts` - Typography
- `intl` - Date formatting
- `uuid` - Unique ID generation
- `flutter_slidable` - Swipe actions

## Architecture

```
lib/
├── main.dart              # Entry point
├── models/                # Data models (User, Transaction, Goal, Budget, Wallet, etc.)
├── providers/             # Riverpod state management
├── services/              # Local storage (Hive) & data seeding
├── screens/               # All app screens
│   ├── auth/              # Welcome, Login, Register
│   ├── dashboard/         # Home screen
│   ├── expense/           # Transactions, Add Expense/Income
│   ├── goals/             # Savings goals
│   ├── budget/            # Budget planner
│   ├── reports/           # Analytics & charts
│   ├── wallet/            # Wallet accounts
│   ├── settings/          # App settings
│   ├── achievements/      # Achievement badges
│   └── notifications/     # Notification center
├── widgets/               # Reusable UI components
└── utils/                 # Theme, colors, constants
```

## Color Palette

- **Primary**: Emerald Green (#00B894)
- **Secondary**: Royal Blue (#3B82F6)
- **Accent**: Orange (#F59E0B)
- **Success**: Green (#10B981)
- **Danger**: Red (#EF4444)

## License

This project is for educational purposes.
