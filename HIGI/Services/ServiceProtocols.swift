import Foundation
import Combine

// MARK: - Device Monitor Service Protocol

protocol DeviceMonitorServiceProtocol {
    func getDevices() async -> Result<[Device], AppError>
    func addDevice(name: String, model: String, systemVersion: String, identifier: String, storageCapacity: Int64) async -> Result<Device, AppError>
    func updateDevice(_ device: Device) async -> Result<Device, AppError>
    func deleteDevice(_ deviceId: UUID) async -> Result<Void, AppError>
    func getDeviceHealth(_ deviceId: UUID) async -> Result<DeviceHealth, AppError>
    func refreshDeviceMetrics(_ deviceId: UUID) async -> Result<Void, AppError>
}

// MARK: - Battery Service Protocol

protocol BatteryServiceProtocol {
    func getBatteryHealth(_ deviceId: UUID) async -> Result<BatteryHealth, AppError>
    func getBatteryHistory(_ deviceId: UUID, days: Int) async -> Result<[BatteryHealth], AppError>
    func calculateBatteryDegradation(_ deviceId: UUID) async -> Result<BatteryDegradationInfo, AppError>
    func getChargingRecommendations(_ deviceId: UUID) async -> Result<[String], AppError>
    func observeBatteryUpdates(_ deviceId: UUID) -> AnyPublisher<BatteryHealth, Never>
}

struct BatteryDegradationInfo: Codable {
    let currentHealth: Int
    let estimatedReplacementDate: Date?
    let degradationRate: Float
    let monthsSinceNewBattery: Int
}

// MARK: - Performance Service Protocol

protocol PerformanceServiceProtocol {
    func getCurrentPerformance(_ deviceId: UUID) async -> Result<PerformanceSnapshot, AppError>
    func getPerformanceHistory(_ deviceId: UUID, hours: Int) async -> Result<[PerformanceSnapshot], AppError>
    func analyzePerformanceTrends(_ deviceId: UUID, days: Int) async -> Result<PerformanceTrendAnalysis, AppError>
    func getHighLoadApps(_ deviceId: UUID) async -> Result<[AppPerformanceInfo], AppError>
    func observePerformanceUpdates(_ deviceId: UUID) -> AnyPublisher<PerformanceSnapshot, Never>
}

struct PerformanceTrendAnalysis: Codable {
    let averageCPU: Float
    let averageMemory: Float
    let peakCPU: Float
    let peakMemory: Float
    let thermalStateDistribution: [ThermalState: Int]
}

struct AppPerformanceInfo: Codable, Identifiable {
    let id: String
    let name: String
    let cpuUsage: Float
    let memoryUsage: Float
}

// MARK: - Storage Service Protocol

protocol StorageServiceProtocol {
    func getStorageAnalysis(_ deviceId: UUID) async -> Result<StorageAnalysis, AppError>
    func analyzeStorageTrends(_ deviceId: UUID, days: Int) async -> Result<[StorageAnalysis], AppError>
    func getLargeFiles(_ deviceId: UUID, limit: Int) async -> Result<[FileInfo], AppError>
    func detectDuplicates(_ deviceId: UUID) async -> Result<[DuplicateFileGroup], AppError>
    func getCleanupRecommendations(_ deviceId: UUID) async -> Result<[CleanupRecommendation], AppError>
    func observeStorageUpdates(_ deviceId: UUID) -> AnyPublisher<StorageAnalysis, Never>
}

struct FileInfo: Codable, Identifiable {
    let id: String
    let name: String
    let size: Int64
    let category: String
    let lastModified: Date
}

struct DuplicateFileGroup: Codable, Identifiable {
    let id: UUID
    let fileName: String
    let fileSize: Int64
    let count: Int
    let totalSize: Int64
}

struct CleanupRecommendation: Codable, Identifiable {
    let id: UUID
    let type: String
    let description: String
    let potentialSpace: Int64
    let priority: InsightPriority
}

// MARK: - Insight Service Protocol

protocol InsightServiceProtocol {
    func generateInsights(_ deviceId: UUID) async -> Result<[Insight], AppError>
    func getInsights(_ deviceId: UUID) async -> Result<[Insight], AppError>
    func markInsightAsRead(_ insightId: UUID) async -> Result<Void, AppError>
    func dismissInsight(_ insightId: UUID) async -> Result<Void, AppError>
    func getRecommendations(_ deviceId: UUID) async -> Result<[Recommendation], AppError>
}

struct Recommendation: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let category: String
    let priority: InsightPriority
    let estimatedSavings: String?
}

// MARK: - Analytics Service Protocol

protocol AnalyticsServiceProtocol {
    func trackEvent(_ name: String, parameters: [String: Any]?)
    func trackScreenView(_ screenName: String)
    func trackError(_ error: AppError, context: String?)
    func logUserAction(_ action: String)
}

// MARK: - Cloud Sync Service Protocol

protocol CloudSyncServiceProtocol {
    func syncData() async -> Result<Void, AppError>
    func uploadBackup() async -> Result<Void, AppError>
    func restoreBackup() async -> Result<Void, AppError>
    func observeSyncStatus() -> AnyPublisher<SyncStatus, Never>
}

enum SyncStatus: String {
    case idle
    case syncing
    case synced
    case error
}

// MARK: - Notification Service Protocol

protocol NotificationServiceProtocol {
    func requestPermissions() async -> Bool
    func sendLocalNotification(title: String, body: String, delay: TimeInterval)
    func scheduleAlert(for notification: AlertNotification) async -> Result<Void, AppError>
    func cancelAlert(_ alertId: UUID) async -> Result<Void, AppError>
}

struct AlertNotification: Codable {
    let id: UUID
    let title: String
    let body: String
    let type: AlertType
    let scheduledDate: Date
    let isActive: Bool
}

enum AlertType: String, Codable {
    case batteryHealth
    case storage
    case performance
    case security
    case maintenance
}
