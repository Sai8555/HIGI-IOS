import Foundation
import Combine
import SwiftUI

// MARK: - Dependency Injection Container

@MainActor
class DIContainer: ObservableObject {
    // MARK: - Service Instances
    
    lazy var deviceMonitorService: DeviceMonitorServiceProtocol = {
        DeviceMonitorService(repository: self.deviceRepository)
    }()
    
    lazy var batteryService: BatteryServiceProtocol = {
        BatteryService(repository: self.batteryRepository)
    }()
    
    lazy var performanceService: PerformanceServiceProtocol = {
        PerformanceService(repository: self.performanceRepository)
    }()
    
    lazy var storageService: StorageServiceProtocol = {
        StorageService(repository: self.storageRepository)
    }()
    
    lazy var analyticsService: AnalyticsServiceProtocol = {
        AnalyticsService()
    }()
    
    lazy var insightService: InsightServiceProtocol = {
        InsightService(
            repository: self.insightRepository,
            batteryService: self.batteryService,
            storageService: self.storageService,
            performanceService: self.performanceService
        )
    }()
    
    lazy var cloudSyncService: CloudSyncServiceProtocol = {
        CloudSyncService(notificationService: self.notificationService)
    }()
    
    lazy var notificationService: NotificationServiceProtocol = {
        NotificationService()
    }()
    
    // MARK: - Repository Instances
    
    lazy var deviceRepository: DeviceRepositoryProtocol = {
        DeviceRepository(persistenceController: self.persistenceController)
    }()
    
    lazy var batteryRepository: BatteryRepositoryProtocol = {
        BatteryRepository(persistenceController: self.persistenceController)
    }()
    
    lazy var performanceRepository: PerformanceRepositoryProtocol = {
        PerformanceRepository(persistenceController: self.persistenceController)
    }()
    
    lazy var storageRepository: StorageRepositoryProtocol = {
        StorageRepository(persistenceController: self.persistenceController)
    }()
    
    lazy var insightRepository: InsightRepositoryProtocol = {
        InsightRepository(persistenceController: self.persistenceController)
    }()
    
    lazy var settingsRepository: SettingsRepositoryProtocol = {
        SettingsRepository()
    }()
    
    // MARK: - Persistence
    
    lazy var persistenceController: PersistenceController = {
        PersistenceController.shared
    }()
    
    // MARK: - Singleton
    
    static let shared = DIContainer()
    
    private init() {}
    
    // MARK: - Factory Methods
    
    func makeDashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(
            deviceService: deviceMonitorService,
            batteryService: batteryService,
            performanceService: performanceService,
            storageService: storageService,
            diContainer: self
        )
    }
    
    func makeBatteryViewModel(deviceId: UUID) -> BatteryViewModel {
        BatteryViewModel(
            deviceId: deviceId,
            batteryService: batteryService,
            diContainer: self
        )
    }
    
    func makePerformanceViewModel(deviceId: UUID) -> PerformanceViewModel {
        PerformanceViewModel(
            deviceId: deviceId,
            performanceService: performanceService,
            diContainer: self
        )
    }
    
    func makeStorageViewModel(deviceId: UUID) -> StorageViewModel {
        StorageViewModel(
            deviceId: deviceId,
            storageService: storageService,
            diContainer: self
        )
    }
    
    func makeTimelineViewModel(deviceId: UUID) -> TimelineViewModel {
        TimelineViewModel(
            deviceId: deviceId,
            batteryService: batteryService,
            performanceService: performanceService,
            storageService: storageService,
            diContainer: self
        )
    }
    
    func makeInsightsViewModel(deviceId: UUID) -> InsightsViewModel {
        InsightsViewModel(
            deviceId: deviceId,
            insightService: insightService,
            diContainer: self
        )
    }
    
    func makeDevicesViewModel() -> DevicesViewModel {
        DevicesViewModel(
            deviceService: deviceMonitorService,
            diContainer: self
        )
    }
    
    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            settingsRepository: settingsRepository,
            diContainer: self
        )
    }
}

@MainActor
class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppTheme = .system
    
    private init() {
        let settings = DIContainer.shared.settingsRepository.getSettings()
        self.currentTheme = settings.theme
    }
    
    func updateTheme(_ theme: AppTheme) {
        self.currentTheme = theme
    }
}

extension AppTheme {
    var colorScheme: ColorScheme? {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil
        }
    }
}
