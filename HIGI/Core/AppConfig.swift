import Foundation

// MARK: - App Configuration

struct AppConfig {
    // API Configuration
    static let apiTimeout: TimeInterval = 30.0
    static let networkRetryAttempts = 3
    static let networkRetryDelay: TimeInterval = 2.0
    
    // Cache Configuration
    static let cacheValidityDuration: TimeInterval = 300 // 5 minutes
    static let diskCacheSize: Int64 = 100 * 1024 * 1024 // 100 MB
    static let coreCacheRetentionDays: Int = 365
    
    // Background Task Configuration
    static let backgroundRefreshInterval: TimeInterval = 15 * 60 // 15 minutes
    static let minimumBatteryPercentForBackgroundRefresh: Float = 20.0
    
    // Analytics Configuration
    static let analyticsEnabled = true
    static let crashReportingEnabled = true
    
    // Feature Flags
    static let cloudSyncEnabled = true
    static let multiDeviceSupportEnabled = true
    static let aiInsightsEnabled = true
    
    // Limits
    static let maxDevicesAllowed = 10
    static let maxHistoryMonths = 12
    static let maxInsightsPerPage = 20
    
    // Thresholds
    static let criticalBatteryHealth: Int = 20
    static let warningBatteryHealth: Int = 40
    static let lowStorageThreshold: Int64 = 1 * 1024 * 1024 * 1024 // 1 GB
    static let criticalStorageThreshold: Int64 = 500 * 1024 * 1024 // 500 MB
    
    // Performance Monitoring
    static let memoryWarningThreshold: Float = 80.0 // 80%
    static let thermalWarningThreshold: Int = 2 // Nominal+
    
    // UI Configuration
    static let animationDuration: TimeInterval = 0.3
    static let hapticFeedbackEnabled = true
    
    // About
    static let appVersion = "1.0.0"
    static let appBuild = "1"
    static let shortAppName = "HIGI"
    static let longAppName = "HIGI - Health Intelligence & Growth Insights"
    
    // Privacy
    static let privacyPolicyURL = "https://higi.app/privacy"
    static let termsOfServiceURL = "https://higi.app/terms"
    static let supportURL = "https://higi.app/support"
}

// MARK: - String Constants

struct StringConstants {
    // Tab Names
    struct TabNames {
        static let dashboard = "Dashboard"
        static let battery = "Battery"
        static let performance = "Performance"
        static let storage = "Storage"
        static let timeline = "Timeline"
        static let insights = "Insights"
        static let devices = "Devices"
        static let settings = "Settings"
    }
    
    // Button Titles
    struct ButtonTitles {
        static let optimize = "Optimize"
        static let checkHealth = "Check Health"
        static let viewDetails = "View Details"
        static let cancel = "Cancel"
        static let confirm = "Confirm"
        static let save = "Save"
        static let delete = "Delete"
        static let refresh = "Refresh"
        static let share = "Share"
        static let export = "Export"
    }
    
    // Error Messages
    struct ErrorMessages {
        static let genericError = "Something went wrong"
        static let loadingFailed = "Failed to load data"
        static let saveFailed = "Failed to save changes"
        static let noData = "No data available"
    }
    
    // Success Messages
    struct SuccessMessages {
        static let saved = "Changes saved successfully"
        static let deleted = "Deleted successfully"
        static let shared = "Shared successfully"
    }
}

// MARK: - Numeric Constants

struct NumericConstants {
    static let zeroFloat: Float = 0.0
    static let hundredPercent: Float = 100.0
    static let batteryScoreMax: Int = 100
    static let healthScoreMax: Int = 100
}

// MARK: - Time Constants

struct TimeConstants {
    static let secondsPerMinute: Int = 60
    static let minutesPerHour: Int = 60
    static let hoursPerDay: Int = 24
    static let daysPerWeek: Int = 7
    static let monthsPerYear: Int = 12
    
    static let secondsPerHour = secondsPerMinute * minutesPerHour
    static let secondsPerDay = secondsPerHour * hoursPerDay
    static let secondsPerWeek = secondsPerDay * daysPerWeek
}

// MARK: - Size Constants

struct SizeConstants {
    static let bytesPerKB: Int64 = 1024
    static let bytesPerMB: Int64 = 1024 * bytesPerKB
    static let bytesPerGB: Int64 = 1024 * bytesPerMB
    static let bytesPerTB: Int64 = 1024 * bytesPerGB
}
