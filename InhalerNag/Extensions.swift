import Foundation

extension DateFormatter {
    static let mediumDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
    
    static let timeOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

extension Calendar {
    static let shared = Calendar.current
}

// MARK: - Data Validation Extensions
extension String {
    var trimmedAndNonEmpty: String? {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

extension Double {
    func isValidPeakFlow() -> Bool {
        return self >= InhalerConstants.minPeakFlowValue && self <= InhalerConstants.maxPeakFlowValue
    }
}

extension DateComponents {
    func safeTimeString() -> String? {
        guard let hour = self.hour, let minute = self.minute,
              hour >= 0, hour <= 23, minute >= 0, minute <= 59 else {
            return nil
        }
        return String(format: "%02d:%02d", hour, minute)
    }
}
