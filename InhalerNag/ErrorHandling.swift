import Foundation

enum InhalerError: LocalizedError {
    case invalidInput(String)
    case healthKitUnavailable
    case healthKitAuthorizationFailed
    case dataCorruption(String)
    case networkError
    case unknownError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidInput(let message):
            return "Invalid input: \(message)"
        case .healthKitUnavailable:
            return "HealthKit is not available on this device"
        case .healthKitAuthorizationFailed:
            return "HealthKit authorization failed. Please check your settings."
        case .dataCorruption(let message):
            return "Data corruption detected: \(message)"
        case .networkError:
            return "Network connection error"
        case .unknownError(let error):
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
}

class ErrorLogger {
    static let shared = ErrorLogger()
    private init() {}
    
    func log(_ error: Error, context: String = "") {
        print("🔴 Error in \(context): \(error.localizedDescription)")
        
        #if DEBUG
        // In debug mode, provide more detailed logging
        print("🔍 Error details: \(error)")
        #endif
    }
    
    func logInfo(_ message: String, context: String = "") {
        print("ℹ️ Info in \(context): \(message)")
    }
}
