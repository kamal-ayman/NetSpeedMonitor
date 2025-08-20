import Foundation

// MARK: - Network Monitoring Errors

enum NetworkError: LocalizedError {
    case connectionUnavailable
    case dataRetrievalFailed
    case interfaceNotFound
    case permissionDenied
    
    var errorDescription: String? {
        switch self {
        case .connectionUnavailable:
            return "Network connection is not available"
        case .dataRetrievalFailed:
            return "Failed to retrieve network statistics"
        case .interfaceNotFound:
            return "Network interface not found"
        case .permissionDenied:
            return "Permission denied to access network statistics"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .connectionUnavailable:
            return "Please check your network connection and try again."
        case .dataRetrievalFailed:
            return "Try restarting the application or check system permissions."
        case .interfaceNotFound:
            return "Make sure you have an active network connection."
        case .permissionDenied:
            return "The app needs permission to monitor network usage. Please check system preferences."
        }
    }
}
