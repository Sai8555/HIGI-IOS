import Foundation

// MARK: - Device Model

struct Device: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var model: String
    var systemVersion: String
    var identifier: String
    var storageCapacity: UInt64
    var lastUpdated: Date
    var isActive: Bool = true
    
    var displayName: String {
        return name.isEmpty ? model : name
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        model: String,
        systemVersion: String,
        identifier: String,
        storageCapacity: UInt64,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.model = model
        self.systemVersion = systemVersion
        self.identifier = identifier
        self.storageCapacity = storageCapacity
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Device Health Summary

struct DeviceHealth: Identifiable, Codable {
    let id: UUID
    var deviceId: UUID
    var batteryHealth: Int // 0-100
    var storageHealth: Int // 0-100
    var performanceHealth: Int // 0-100
    var overallHealth: Int { // 0-100
        (batteryHealth + storageHealth + performanceHealth) / 3
    }
    var lastUpdated: Date
    
    init(
        id: UUID = UUID(),
        deviceId: UUID,
        batteryHealth: Int = 100,
        storageHealth: Int = 100,
        performanceHealth: Int = 100,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.deviceId = deviceId
        self.batteryHealth = max(0, min(100, batteryHealth))
        self.storageHealth = max(0, min(100, storageHealth))
        self.performanceHealth = max(0, min(100, performanceHealth))
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Battery Health Record

struct BatteryHealth: Identifiable, Codable, Hashable {
    let id: UUID
    var deviceId: UUID
    var healthPercentage: Int // 0-100
    var cycleCount: Int
    var isCharging: Bool
    var currentPercentage: Int
    var temperatureC: Float
    var chargingSpeed: String? // "Slow", "Normal", "Fast"
    var estimatedFullChargeTime: TimeInterval?
    var timestamp: Date
    
    var healthStatus: HealthStatus {
        switch healthPercentage {
        case 90...100:
            return .excellent
        case 75..<90:
            return .good
        case 50..<75:
            return .fair
        case 0..<50:
            return .poor
        default:
            return .unknown
        }
    }
    
    init(
        id: UUID = UUID(),
        deviceId: UUID,
        healthPercentage: Int,
        cycleCount: Int,
        isCharging: Bool = false,
        currentPercentage: Int = 0,
        temperatureC: Float = 0,
        chargingSpeed: String? = nil,
        estimatedFullChargeTime: TimeInterval? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.deviceId = deviceId
        self.healthPercentage = max(0, min(100, healthPercentage))
        self.cycleCount = max(0, cycleCount)
        self.isCharging = isCharging
        self.currentPercentage = max(0, min(100, currentPercentage))
        self.temperatureC = temperatureC
        self.chargingSpeed = chargingSpeed
        self.estimatedFullChargeTime = estimatedFullChargeTime
        self.timestamp = timestamp
    }
}

enum HealthStatus: String, Codable {
    case excellent
    case good
    case fair
    case poor
    case unknown
}

// MARK: - Performance Snapshot

struct PerformanceSnapshot: Identifiable, Codable, Hashable {
    let id: UUID
    var deviceId: UUID
    var cpuUsagePercent: Float
    var memoryUsagePercent: Float
    var availableMemoryGB: Float
    var thermalState: ThermalState
    var processorUsagePercentage: Float
    var timestamp: Date
    
    var isHighLoad: Bool {
        cpuUsagePercent > 80 || memoryUsagePercent > 80
    }
    
    init(
        id: UUID = UUID(),
        deviceId: UUID,
        cpuUsagePercent: Float = 0,
        memoryUsagePercent: Float = 0,
        availableMemoryGB: Float = 0,
        thermalState: ThermalState = .nominal,
        processorUsagePercentage: Float = 0,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.deviceId = deviceId
        self.cpuUsagePercent = max(0, min(100, cpuUsagePercent))
        self.memoryUsagePercent = max(0, min(100, memoryUsagePercent))
        self.availableMemoryGB = max(0, availableMemoryGB)
        self.thermalState = thermalState
        self.processorUsagePercentage = max(0, min(100, processorUsagePercentage))
        self.timestamp = timestamp
    }
}

enum ThermalState: String, Codable, CaseIterable {
    case nominal = "Nominal"
    case fair = "Fair"
    case serious = "Serious"
    case critical = "Critical"
    
    var color: String {
        switch self {
        case .nominal:
            return "green"
        case .fair:
            return "yellow"
        case .serious:
            return "orange"
        case .critical:
            return "red"
        }
    }
}

// MARK: - Storage Analysis

struct StorageAnalysis: Identifiable, Codable, Hashable {
    let id: UUID
    var deviceId: UUID
    var totalCapacity: Int64
    var usedSpace: Int64
    var appSize: Int64
    var photoVideoSize: Int64
    var documentSize: Int64
    var otherSize: Int64
    var timestamp: Date
    
    var availableSpace: Int64 {
        totalCapacity - usedSpace
    }
    
    var usagePercentage: Float {
        guard totalCapacity > 0 else { return 0 }
        return Float(usedSpace) / Float(totalCapacity) * 100
    }
    
    var availablePercentage: Float {
        100 - usagePercentage
    }
    
    var storageHealth: Int {
        let percentage = usagePercentage
        if percentage < 75 {
            return 100
        } else if percentage < 85 {
            return 75
        } else if percentage < 95 {
            return 50
        } else {
            return max(0, Int(100 - (percentage - 95)))
        }
    }
    
    init(
        id: UUID = UUID(),
        deviceId: UUID,
        totalCapacity: Int64,
        usedSpace: Int64,
        appSize: Int64 = 0,
        photoVideoSize: Int64 = 0,
        documentSize: Int64 = 0,
        otherSize: Int64 = 0,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.deviceId = deviceId
        self.totalCapacity = max(0, totalCapacity)
        self.usedSpace = max(0, min(usedSpace, totalCapacity))
        self.appSize = max(0, appSize)
        self.photoVideoSize = max(0, photoVideoSize)
        self.documentSize = max(0, documentSize)
        self.otherSize = max(0, otherSize)
        self.timestamp = timestamp
    }
}

// MARK: - Insight/Recommendation

struct Insight: Identifiable, Codable, Hashable {
    let id: UUID
    var deviceId: UUID
    var type: InsightType
    var title: String
    var description: String
    var priority: InsightPriority
    var actionURL: String?
    var createdDate: Date
    var isRead: Bool = false
    var actionTaken: Bool = false
    
    init(
        id: UUID = UUID(),
        deviceId: UUID,
        type: InsightType,
        title: String,
        description: String,
        priority: InsightPriority = .info,
        actionURL: String? = nil,
        createdDate: Date = Date()
    ) {
        self.id = id
        self.deviceId = deviceId
        self.type = type
        self.title = title
        self.description = description
        self.priority = priority
        self.actionURL = actionURL
        self.createdDate = createdDate
    }
}

enum InsightType: String, Codable, CaseIterable {
    case batteryOptimization = "Battery Optimization"
    case storageReclaim = "Storage Reclaim"
    case performanceImprovement = "Performance Improvement"
    case securityAlert = "Security Alert"
    case updateAvailable = "Update Available"
    case chargingTip = "Charging Tip"
    case usagePattern = "Usage Pattern"
    case maintenanceSuggestion = "Maintenance Suggestion"
}

enum InsightPriority: String, Codable, CaseIterable {
    case critical = "Critical"
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    case info = "Info"
    
    var color: String {
        switch self {
        case .critical:
            return "red"
        case .high:
            return "orange"
        case .medium:
            return "yellow"
        case .low:
            return "blue"
        case .info:
            return "gray"
        }
    }
}

// MARK: - App Settings

struct AppSettings: Codable {
    var theme: AppTheme = .system
    var notificationsEnabled: Bool = true
    var batteryAlerts: Bool = true
    var storageAlerts: Bool = true
    var performanceAlerts: Bool = true
    var autoRefreshEnabled: Bool = true
    var autoRefreshInterval: TimeInterval = 300 // 5 minutes
    var privacyMode: Bool = false
    var analyticsEnabled: Bool = true
    var crashReportingEnabled: Bool = true
    var lastBackupDate: Date?
    var preferredLanguage: String = "en"
    
    // Battery Sound Alarm Settings
    var pluginSoundEnabled: Bool = true
    var targetSoundEnabled: Bool = true
    var targetChargeLimit: Int = 80
    var lowBatterySoundEnabled: Bool = true
    var lowBatteryThreshold: Int = 25
    
    // Live Performance Settings
    var showPerformanceOverlay: Bool = false
    var livePerformanceNotification: Bool = false
}

enum AppTheme: String, Codable, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
    
    var displayName: String {
        self.rawValue
    }
}

// MARK: - User Settings

struct UserSettings: Codable {
    var deviceNicknames: [UUID: String] = [:]
    var favoriteDevices: [UUID] = []
    var notificationThresholds: NotificationThresholds = NotificationThresholds()
    
    struct NotificationThresholds: Codable {
        var batteryHealthBelow: Int = 20
        var storageSpaceBelow: Int64 = 1 * 1024 * 1024 * 1024 // 1GB
        var thermalStateAbove: Int = 2 // Serious
        var memoryUsageAbove: Float = 80
    }
}
