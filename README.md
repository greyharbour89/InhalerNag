InhalerNag
InhalerNag is a SwiftUI-based iOS app designed to help users manage their inhaler schedules, track usage, and sync data with Apple's HealthKit. The app provides reminders for scheduled doses, supports as-required inhalers, and maintains a history of doses taken.

## Recent Improvements (v1.3)

### Code Quality & Stability
- **Fixed Critical Bugs**: Resolved force unwrapping issues that could cause crashes during duplicate time checking
- **Enhanced Error Handling**: Implemented comprehensive error logging and handling throughout the app
- **Input Validation**: Added robust validation for peak flow readings and inhaler schedule inputs
- **Code Organization**: Added Constants file and utility extensions for better maintainability

### User Experience Enhancements
- **Improved UI**: Updated deprecated navigation APIs and enhanced accessibility
- **Better Validation**: Real-time input validation in text fields with proper trimming
- **Enhanced Peak Flow**: Added upper/lower limits and better number formatting
- **Streamlined HealthKit**: Improved HealthKit authorization flow and sync behavior

### Performance & Reliability
- **Optimized Data Loading**: Better error handling for JSON encoding/decoding operations
- **Memory Management**: Improved ViewModel lifecycle and data persistence
- **Input Sanitization**: Added automatic text trimming and validation across all input fields
- **Constants Management**: Centralized app constants for easier maintenance
Features

Inhaler Management: Add, edit, or delete inhaler schedules with name, dosage, and reminder times.
Reminders: Set multiple daily reminders for scheduled inhalers using local notifications.
As-Required Inhalers: Log doses for inhalers taken as needed without fixed schedules.
History Tracking: View a detailed history of doses taken for each inhaler.
HealthKit Integration: Sync inhaler usage data with the Health app (optional).
Onboarding: Guided introduction for first-time users.
Accessibility: Includes accessibility labels and dynamic type support for better usability.

Requirements

iOS 16.0 or later
Xcode 14.0 or later
Swift 5.7 or later
HealthKit-enabled device (for HealthKit integration)

Installation

Clone the repository:git clone https://github.com/yourusername/InhalerNag.git


Open InhalerNag.xcodeproj in Xcode.
Configure code signing with your Apple Developer account.
Build and run the app on a simulator or physical iOS device.

Setup

Entitlements: Ensure the InhalerNag.entitlements file is included in the project with HealthKit and background delivery enabled.
Info.plist: Verify permissions for HealthKit (NSHealthShareUsageDescription, NSHealthUpdateUsageDescription) and notifications (NSUserNotificationUsageDescription).
HealthKit: The app requests authorization to read/write inhaler usage data. Users can enable/disable HealthKit sync in Settings.
Notifications: The app requests permission to send reminders. Ensure notifications are enabled in device settings for reminders to work.

Project Structure

InhalerNagApp.swift: Entry point, handles onboarding and main content view.
ContentView.swift: Main screen displaying the list of inhalers with options to add or edit.
AddInhalerView.swift: Interface for adding or editing inhaler schedules.
TakeInhalerView.swift: Screen to log doses and mark scheduled doses as taken.
HistoryView.swift: Displays dose history for a specific inhaler.
SettingsView.swift: Manages HealthKit sync settings.
OnboardingView.swift: Welcome screen for first-time users.
InhalerViewModel.swift: Core logic for managing schedules, history, and HealthKit integration.
InhalerSchedule.swift: Data model for inhaler schedules.
InhalerHistory.swift: Data model for dose history.
NotificationManager.swift: Handles scheduling and removing local notifications.
InhalerNag.entitlements: Configures HealthKit capabilities.
Info.plist: Defines app permissions and background modes.

Usage

Onboarding: First-time users see an onboarding screen. Tap "Get Started" to proceed.
Add Inhaler: Tap the "+" button on the main screen to add an inhaler. Enter name, dosage, and times (or mark as as-required).
Log Doses: Navigate to an inhaler to mark scheduled doses as taken or log as-required doses.
View History: Access the history for each inhaler to see past doses.
Settings: Toggle HealthKit sync to share data with the Health app.
Reminders: Receive notifications for scheduled doses. Tap to open the app and log the dose.

Technical Details

SwiftUI: Used for the entire user interface, leveraging modern iOS design patterns.
MVVM Architecture: InhalerViewModel manages data and business logic, keeping views lightweight.
HealthKit: Integrates with HKHealthStore to read/write inhaler usage data (HKQuantityType.inhalerUsage).
UserNotifications: Uses UNUserNotificationCenter for scheduling reminders with repeating triggers.
Persistence: Stores schedules and history in UserDefaults with JSON encoding/decoding.
Accessibility: Implements accessibilityLabel and supports dynamic type for inclusivity.
Error Handling: Includes alerts for duplicate reminder times, HealthKit authorization issues, and destructive actions.

Limitations

HealthKit is optional and requires user authorization. Without it, data sync with the Health app is disabled.
Reminders require notification permissions. If denied, users must manually track doses.
The app assumes dosage input includes a number (e.g., "2 puffs") for puff counting. Invalid formats default to 1 puff.
No cloud syncing; data is stored locally in UserDefaults.

Contributing

Fork the repository.
Create a feature branch (git checkout -b feature/YourFeature).
Commit changes (git commit -m "Add your feature").
Push to the branch (git push origin feature/YourFeature).
Open a pull request.

License
This project is licensed under the MIT License. See the LICENSE file for details.
Contact
For questions or feedback, open an issue on GitHub or contact [your email or preferred contact method].
