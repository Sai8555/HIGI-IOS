import Foundation
import CoreData
import Combine
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

// MARK: - Persistence Controller

@MainActor
class PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    let viewContext: NSManagedObjectContext
    
    private init(inMemory: Bool = false) {
        self.container = NSPersistentContainer(name: "HIGI")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { (description, error) in
            if let error = error as NSError? {
                fatalError("Core Data error: \(error), \(error.userInfo)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        self.viewContext = container.viewContext
        
        // Enable auto-saving
        self.enableAutoSave()
    }
    
    private func enableAutoSave() {
        viewContext.automaticallyMergesChangesFromParent = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
            self?.saveIfChanged()
            self?.enableAutoSave()
        }
    }
    
    func saveIfChanged() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                print("Core Data save error: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    func save() throws {
        try viewContext.save()
    }
    
    func delete(_ object: NSManagedObject) {
        viewContext.delete(object)
    }
    
    func fetch<T: NSFetchRequestResult>(_ request: NSFetchRequest<T>) throws -> [T] {
        try viewContext.fetch(request)
    }
    
    func deleteAll() throws {
        for entity in container.managedObjectModel.entities {
            guard let name = entity.name else { continue }
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: name)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            try container.persistentStoreCoordinator.execute(deleteRequest, with: viewContext)
        }
    }
}

// MARK: - Repository Protocols

protocol RepositoryProtocol {
    associatedtype Model
    
    func add(_ model: Model) async -> Result<Void, AppError>
    func update(_ model: Model) async -> Result<Void, AppError>
    func delete(_ id: UUID) async -> Result<Void, AppError>
    func fetch(_ id: UUID) async -> Result<Model, AppError>
    func fetchAll() async -> Result<[Model], AppError>
}

// MARK: - Device Repository Protocol

protocol DeviceRepositoryProtocol {
    func add(_ device: Device) async -> Result<Device, AppError>
    func update(_ device: Device) async -> Result<Device, AppError>
    func delete(_ id: UUID) async -> Result<Void, AppError>
    func fetch(_ id: UUID) async -> Result<Device, AppError>
    func fetchAll() async -> Result<[Device], AppError>
    func fetchActive() async -> Result<[Device], AppError>
}

// MARK: - Battery Repository Protocol

protocol BatteryRepositoryProtocol {
    func add(_ health: BatteryHealth) async -> Result<Void, AppError>
    func fetchLatest(_ deviceId: UUID) async -> Result<BatteryHealth, AppError>
    func fetchHistory(_ deviceId: UUID, days: Int) async -> Result<[BatteryHealth], AppError>
    func deleteOlderThan(_ date: Date) async -> Result<Void, AppError>
}

// MARK: - Performance Repository Protocol

protocol PerformanceRepositoryProtocol {
    func add(_ snapshot: PerformanceSnapshot) async -> Result<Void, AppError>
    func fetchLatest(_ deviceId: UUID) async -> Result<PerformanceSnapshot, AppError>
    func fetchHistory(_ deviceId: UUID, hours: Int) async -> Result<[PerformanceSnapshot], AppError>
    func deleteOlderThan(_ date: Date) async -> Result<Void, AppError>
}

// MARK: - Storage Repository Protocol

protocol StorageRepositoryProtocol {
    func add(_ analysis: StorageAnalysis) async -> Result<Void, AppError>
    func fetchLatest(_ deviceId: UUID) async -> Result<StorageAnalysis, AppError>
    func fetchHistory(_ deviceId: UUID, days: Int) async -> Result<[StorageAnalysis], AppError>
    func deleteOlderThan(_ date: Date) async -> Result<Void, AppError>
}

// MARK: - Insight Repository Protocol

protocol InsightRepositoryProtocol {
    func add(_ insight: Insight) async -> Result<Void, AppError>
    func update(_ insight: Insight) async -> Result<Void, AppError>
    func delete(_ id: UUID) async -> Result<Void, AppError>
    func fetch(_ id: UUID) async -> Result<Insight, AppError>
    func fetchAll(_ deviceId: UUID) async -> Result<[Insight], AppError>
    func fetchUnread(_ deviceId: UUID) async -> Result<[Insight], AppError>
    func markAsRead(_ id: UUID) async -> Result<Void, AppError>
}

// MARK: - Settings Repository Protocol

protocol SettingsRepositoryProtocol {
    func getSettings() -> AppSettings
    func saveSettings(_ settings: AppSettings)
    func getUserSettings() -> UserSettings
    func saveUserSettings(_ settings: UserSettings)
    func resetToDefaults()
}

// MARK: - Core Data Models

// FIX 1: UInt64 cannot be @NSManaged — Core Data doesn't support UInt64.
// Use Int64 for storage and convert at the boundary.
class DeviceEntity: NSManagedObject {
    
    @NSManaged var id: UUID?
    @NSManaged var name: String
    @NSManaged var model: String
    @NSManaged var systemVersion: String
    @NSManaged var identifier: String
    @NSManaged var storageCapacity: Int64   // stored as Int64; convert to/from UInt64 at boundaries
    @NSManaged var lastUpdated: Date
    @NSManaged var isActive: Bool
    
}

// MARK: - Placeholder Repository Implementations

extension DeviceEntity {
    func toDomain() -> Device {
          // FIX 2: Convert Int64 → UInt64 when reading back out to domain model
          return Device(
              id: self.id ?? UUID(),
              name: self.name,
              model: self.model,
              systemVersion: self.systemVersion,
              identifier: self.identifier,
              // ---- changed line ----
              storageCapacity: UInt64(self.storageCapacity),   // direct UInt64 cast
              // ----------------------
              lastUpdated: self.lastUpdated
          )
      }

    func apply(device: Device) {
         self.id = device.id
         self.name = device.name
         self.model = device.model
         self.systemVersion = device.systemVersion
         self.identifier = device.identifier
         self.storageCapacity = Int64(device.storageCapacity ?? 0) // optional UInt64 → Int64
         self.lastUpdated = device.lastUpdated
    }
}

// MARK: - Device and Battery System Helpers

struct DeviceSystemHelper {
    static var deviceName: String {
        #if os(iOS)
        return UIDevice.current.name
        #elseif os(macOS)
        return Host.current().localizedName ?? "My Mac"
        #else
        return "Apple Device"
        #endif
    }
    
    static var deviceModel: String {
        #if os(iOS)
        return UIDevice.current.model
        #elseif os(macOS)
        return "Mac"
        #else
        return "Device"
        #endif
    }
    
    static var systemVersion: String {
        #if os(iOS)
        return "iOS " + UIDevice.current.systemVersion
        #elseif os(macOS)
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        #else
        return "Unknown OS"
        #endif
    }
    
    static var deviceIdentifier: String {
        #if os(iOS)
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        return identifier.isEmpty ? "iPhone17,3" : identifier
        #elseif os(macOS)
        return "MacBookPro18,2"
        #else
        return "AppleDevice"
        #endif
    }
    
    static var storageCapacity: Int64 {
        let fileManager = FileManager.default
        let path = NSHomeDirectory()
        if let attributes = try? fileManager.attributesOfFileSystem(forPath: path),
           let size = attributes[.systemSize] as? NSNumber {
            return size.int64Value
        }
        return 256 * 1024 * 1024 * 1024 // 256 GB fallback
    }
    
    static var usedStorage: Int64 {
        let fileManager = FileManager.default
        let path = NSHomeDirectory()
        if let attributes = try? fileManager.attributesOfFileSystem(forPath: path),
           let size = attributes[.systemSize] as? NSNumber,
           let free = attributes[.systemFreeSize] as? NSNumber {
            return size.int64Value - free.int64Value
        }
        return 120 * 1024 * 1024 * 1024 // 120 GB fallback
    }
}

struct BatterySystemHelper {
    static var currentPercentage: Int {
        #if os(iOS)
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        return level >= 0 ? Int(level * 100) : 85
        #else
        return 95 // Mac default
        #endif
    }
    
    static var isCharging: Bool {
        #if os(iOS)
        UIDevice.current.isBatteryMonitoringEnabled = true
        let state = UIDevice.current.batteryState
        return state == .charging || state == .full
        #else
        return true
        #endif
    }
}

// MARK: - Device Repository

class DeviceRepository: DeviceRepositoryProtocol {
    let persistenceController: PersistenceController
    
    private static var mockDevices: [Device] {
        [
            Device(
                id: UUID(uuidString: "77777777-7777-7777-7777-777777777777")!,
                name: DeviceSystemHelper.deviceName,
                model: DeviceSystemHelper.deviceModel,
                systemVersion: DeviceSystemHelper.systemVersion,
                identifier: DeviceSystemHelper.deviceIdentifier,
                storageCapacity: UInt64(DeviceSystemHelper.storageCapacity),
                lastUpdated: Date()
            )
        ]
    }

    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    func add(_ device: Device) async -> Result<Device, AppError> {
        return .success(device)
    }
    
    func update(_ device: Device) async -> Result<Device, AppError> {
        .success(device)
    }
    
    func delete(_ id: UUID) async -> Result<Void, AppError> {
        .success(())
    }
    
    func fetch(_ id: UUID) async -> Result<Device, AppError> {
        if let device = Self.mockDevices.first(where: { $0.id == id }) {
            return .success(device)
        }
        return .success(Self.mockDevices[0])
    }
    
    func fetchAll() async -> Result<[Device], AppError> {
        .success(Self.mockDevices)
    }
    
    func fetchActive() async -> Result<[Device], AppError> {
        .success(Self.mockDevices)
    }
}

class BatteryRepository: BatteryRepositoryProtocol {
    let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    func add(_ health: BatteryHealth) async -> Result<Void, AppError> {
        .success(())
    }
    
    func fetchLatest(_ deviceId: UUID) async -> Result<BatteryHealth, AppError> {
        let pct = BatterySystemHelper.currentPercentage
        let isCharging = BatterySystemHelper.isCharging
        let health = BatteryHealth(
            id: UUID(),
            deviceId: deviceId,
            healthPercentage: 96,
            cycleCount: 142,
            isCharging: isCharging,
            currentPercentage: pct,
            temperatureC: 28.5 + Float.random(in: -1...1),
            chargingSpeed: isCharging ? "Fast" : nil,
            estimatedFullChargeTime: isCharging ? 1200 : nil,
            timestamp: Date()
        )
        return .success(health)
    }
    
    func fetchHistory(_ deviceId: UUID, days: Int) async -> Result<[BatteryHealth], AppError> {
        var history: [BatteryHealth] = []
        let calendar = Calendar.current
        let currentPct = BatterySystemHelper.currentPercentage
        for i in (0..<days).reversed() {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let health = BatteryHealth(
                    id: UUID(),
                    deviceId: deviceId,
                    healthPercentage: 96,
                    cycleCount: 140 - i,
                    isCharging: false,
                    currentPercentage: max(10, min(100, currentPct - (i * 2) + Int.random(in: -5...5))),
                    temperatureC: 27.0 + Float.random(in: -2...2),
                    chargingSpeed: nil,
                    timestamp: date
                )
                history.append(health)
            }
        }
        return .success(history)
    }
    
    func deleteOlderThan(_ date: Date) async -> Result<Void, AppError> {
        .success(())
    }
}

class PerformanceRepository: PerformanceRepositoryProtocol {
    let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    func add(_ snapshot: PerformanceSnapshot) async -> Result<Void, AppError> {
        .success(())
    }
    
    func fetchLatest(_ deviceId: UUID) async -> Result<PerformanceSnapshot, AppError> {
        let snapshot = PerformanceSnapshot(
            id: UUID(),
            deviceId: deviceId,
            cpuUsagePercent: 32.4,
            memoryUsagePercent: 58.7,
            availableMemoryGB: 3.3,
            thermalState: .nominal,
            processorUsagePercentage: 25.1,
            timestamp: Date()
        )
        return .success(snapshot)
    }
    
    func fetchHistory(_ deviceId: UUID, hours: Int) async -> Result<[PerformanceSnapshot], AppError> {
        var history: [PerformanceSnapshot] = []
        let calendar = Calendar.current
        for i in (0..<hours).reversed() {
            if let date = calendar.date(byAdding: .hour, value: -i, to: Date()) {
                let snapshot = PerformanceSnapshot(
                    id: UUID(),
                    deviceId: deviceId,
                    cpuUsagePercent: 15.0 + Float.random(in: 5...35),
                    memoryUsagePercent: 55.0 + Float.random(in: 0...10),
                    availableMemoryGB: 3.0 + Float.random(in: 0...0.5),
                    thermalState: .nominal,
                    processorUsagePercentage: 10.0 + Float.random(in: 5...30),
                    timestamp: date
                )
                history.append(snapshot)
            }
        }
        return .success(history)
    }
    
    func deleteOlderThan(_ date: Date) async -> Result<Void, AppError> {
        .success(())
    }
}

class StorageRepository: StorageRepositoryProtocol {
    let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    func add(_ analysis: StorageAnalysis) async -> Result<Void, AppError> {
        .success(())
    }
    
    func fetchLatest(_ deviceId: UUID) async -> Result<StorageAnalysis, AppError> {
        let total = DeviceSystemHelper.storageCapacity
        let used = DeviceSystemHelper.usedStorage
        
        let apps = Int64(Double(used) * 0.35)
        let photos = Int64(Double(used) * 0.45)
        let docs = Int64(Double(used) * 0.12)
        let other = used - (apps + photos + docs)
        
        let analysis = StorageAnalysis(
            id: UUID(),
            deviceId: deviceId,
            totalCapacity: total,
            usedSpace: used,
            appSize: apps,
            photoVideoSize: photos,
            documentSize: docs,
            otherSize: other,
            timestamp: Date()
        )
        return .success(analysis)
    }
    
    func fetchHistory(_ deviceId: UUID, days: Int) async -> Result<[StorageAnalysis], AppError> {
        var history: [StorageAnalysis] = []
        let calendar = Calendar.current
        let total = DeviceSystemHelper.storageCapacity
        let used = DeviceSystemHelper.usedStorage
        
        for i in (0..<days).reversed() {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let change = Int64(i) * 100 * 1024 * 1024
                let curUsed = max(0, used - change)
                let apps = Int64(Double(curUsed) * 0.35)
                let photos = Int64(Double(curUsed) * 0.45)
                let docs = Int64(Double(curUsed) * 0.12)
                let other = curUsed - (apps + photos + docs)
                
                let analysis = StorageAnalysis(
                    id: UUID(),
                    deviceId: deviceId,
                    totalCapacity: total,
                    usedSpace: curUsed,
                    appSize: apps,
                    photoVideoSize: photos,
                    documentSize: docs,
                    otherSize: other,
                    timestamp: date
                )
                history.append(analysis)
            }
        }
        return .success(history)
    }
    
    func deleteOlderThan(_ date: Date) async -> Result<Void, AppError> {
        .success(())
    }
}

class InsightRepository: InsightRepositoryProtocol {
    let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    func add(_ insight: Insight) async -> Result<Void, AppError> {
        .success(())
    }
    
    func update(_ insight: Insight) async -> Result<Void, AppError> {
        .success(())
    }
    
    func delete(_ id: UUID) async -> Result<Void, AppError> {
        .success(())
    }
    
    func fetch(_ id: UUID) async -> Result<Insight, AppError> {
        .failure(.dataNotFound)
    }
    
    func fetchAll(_ deviceId: UUID) async -> Result<[Insight], AppError> {
        let list = [
            Insight(
                id: UUID(),
                deviceId: deviceId,
                type: .batteryOptimization,
                title: "Overnight Charging Detected",
                description: "Your battery regularly stays at 100% for 5+ hours. Enable Optimized Battery Charging to prolong battery lifespan.",
                priority: .medium
            ),
            Insight(
                id: UUID(),
                deviceId: deviceId,
                type: .storageReclaim,
                title: "Unused System Logs Found",
                description: "Over 4.2 GB of Xcode crash reports and simulator logs can be safely cleaned up.",
                priority: .high
            ),
            Insight(
                id: UUID(),
                deviceId: deviceId,
                type: .performanceImprovement,
                title: "High Background Activity",
                description: "Simulator daemon processes are consuming 15% CPU in background. Consider shutting down idle simulators.",
                priority: .low
            )
        ]
        return .success(list)
    }
    
    func fetchUnread(_ deviceId: UUID) async -> Result<[Insight], AppError> {
        return await fetchAll(deviceId)
    }
    
    func markAsRead(_ id: UUID) async -> Result<Void, AppError> {
        .success(())
    }
}

class SettingsRepository: SettingsRepositoryProtocol {
    private let userDefaultsKey = "AppSettings"
    private let userSettingsKey = "UserSettings"
    
    func getSettings() -> AppSettings {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let settings = try? JSONDecoder().decode(AppSettings.self, from: data) {
            return settings
        }
        return AppSettings()
    }
    
    func saveSettings(_ settings: AppSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
    
    func getUserSettings() -> UserSettings {
        if let data = UserDefaults.standard.data(forKey: userSettingsKey),
           let settings = try? JSONDecoder().decode(UserSettings.self, from: data) {
            return settings
        }
        return UserSettings()
    }
    
    func saveUserSettings(_ settings: UserSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: userSettingsKey)
        }
    }
    
    func resetToDefaults() {
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        UserDefaults.standard.removeObject(forKey: userSettingsKey)
    }
}
