import Foundation

enum InhalerConstants {
    // UserDefaults Keys
    static let schedulesKey = "InhalerSchedules"
    static let historyKey = "InhalerHistory"
    static let peakFlowKey = "PeakFlowHistory"
    static let syncWithHealthKitKey = "SyncWithHealthKit"
    static let hasSeenOnboardingKey = "HasSeenOnboarding"
    
    // Validation Limits
    static let maxReminderTimes = 6
    static let maxPeakFlowValue: Double = 1000.0
    static let minPeakFlowValue: Double = 1.0
    
    // UI Constants
    static let defaultCornerRadius: CGFloat = 16.0
    static let defaultPadding: CGFloat = 16.0
    
    // Notification identifiers are generated using "\(schedule.id)-\(index)"
}
