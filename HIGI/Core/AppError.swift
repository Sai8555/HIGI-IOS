import Foundation

// MARK: - App Error Hierarchy

enum AppError: LocalizedError {
    // Network errors
    case networkUnavailable
    case requestTimeout
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError(String)
    
    // Data errors
    case dataNotFound
    case invalidData(String)
    case corruptedData
    
    // System errors
    case permissionDenied
    case deviceNotSupported
    case systemUnavailable
    
    // Storage errors
    case storageQuotaExceeded
    case writeOperationFailed
    
    // CloudKit errors
    case cloudKitError(String)
    case syncConflict
    
    // Generic
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "No internet connection available"
        case .requestTimeout:
            return "Request timed out"
        case .invalidResponse:
            return "Invalid server response"
        case .serverError(let code):
            return "Server error: \(code)"
        case .decodingError(let msg):
            return "Failed to decode data: \(msg)"
        case .dataNotFound:
            return "Data not found"
        case .invalidData(let msg):
            return "Invalid data: \(msg)"
        case .corruptedData:
            return "Data appears to be corrupted"
        case .permissionDenied:
            return "Permission denied"
        case .deviceNotSupported:
            return "Feature not supported on this device"
        case .systemUnavailable:
            return "System service unavailable"
        case .storageQuotaExceeded:
            return "Storage quota exceeded"
        case .writeOperationFailed:
            return "Failed to write data"
        case .cloudKitError(let msg):
            return "CloudKit error: \(msg)"
        case .syncConflict:
            return "Sync conflict detected"
        case .unknown(let msg):
            return "Unknown error: \(msg)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkUnavailable:
            return "Please check your internet connection"
        case .requestTimeout:
            return "Please try again"
        case .serverError:
            return "The server is experiencing issues. Please try again later"
        case .permissionDenied:
            return "Please check app permissions in Settings"
        case .deviceNotSupported:
            return "This feature requires a newer iOS version"
        default:
            return "Please try again"
        }
    }
}

// MARK: - Result Type Extension

extension Result {
    var value: Success? {
        guard case .success(let value) = self else { return nil }
        return value
    }
    
    var error: Failure? {
        guard case .failure(let error) = self else { return nil }
        return error
    }
}
