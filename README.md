# Habit Tracker

## About the App
Habit Tracker is a simple iOS app for building daily habits. You create the habits you want to keep, check them off each day, and watch your streaks grow. If you forget to log a day, you can go back and fill it in from the calendar, and you can add a short note to any habit on any day.

## Platform
- iOS 17 or later
- Built with Swift and SwiftUI
- SwiftData for saving data on the device
- Swift Charts for the stats
- MVVM structure

## Main Features
- **Today screen:** check habits off for the day, with a progress ring and streak counts
- **Calendar:** see each month at a glance, and tap any past day to check habits off or add notes
- **Notes:** add a comment to any habit for any day
- **Habits list:** search, filter by category, edit, and delete habits
- **Habit details:** current streak, best streak, total check-ins, a 28-day history, and all notes
- **Stats:** completion rate chart you can switch between week, month, and year, plus a per-habit breakdown
- **Saved data:** everything is stored on the device and stays after closing the app
- **Empty states and validation:** helpful messages when there is no data or a name is left blank

## Setup and How to Run
1. Clone this repository.
2. Open `HabitTracker.xcodeproj` in Xcode 15 or later.
3. Choose an iPhone simulator running iOS 17 or later.
4. Press **Run** (Cmd+R).

No extra packages, accounts, or API keys are needed. To run the unit tests, press Cmd+U.

## Project Structure
- `Models/` – SwiftData models (habits, completions, notes)
- `ViewModels/` – `HabitViewModel` handles adding, editing, deleting, and toggling habits
- `Views/` – all screens and reusable components
- `Utilities/` – streak calculation logic

## Credits
Created by Danny Muñoz. Built with Apple's SwiftUI, SwiftData, Swift Charts, and SF Symbols. Google Gemini used for brainstorming and styling.
