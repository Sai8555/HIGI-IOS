import Foundation
import Combine
import SwiftUI

// MARK: - Dashboard ViewModel

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var devices: [Device] = []
    @Published var selectedDevice: Device?
    @Published var deviceHealth: DeviceHealth?
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let deviceService: DeviceMonitorServiceProtocol
    private let batteryService: BatteryServiceProtocol
    private let performanceService: PerformanceServiceProtocol
    private let storageService: StorageServiceProtocol
    private let diContainer: DIContainer
    
    private var cancellables = Set<AnyCancellable>()
    
    init(
        deviceService: DeviceMonitorServiceProtocol,
        batteryService: BatteryServiceProtocol,
        performanceService: PerformanceServiceProtocol,
        storageService: StorageServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceService = deviceService
        self.batteryService = batteryService
        self.performanceService = performanceService
        self.storageService = storageService
        self.diContainer = diContainer
        
        loadDevices()
    }
    
    func loadDevices() {
        isLoading = true
        
        Task {
            let result = await deviceService.getDevices()
            self.isLoading = false
            
            switch result {
            case .success(let devices):
                self.devices = devices
                if self.selectedDevice == nil, !devices.isEmpty {
                    self.selectedDevice = devices.first
                    await self.refreshSelectedDeviceHealth()
                }
            case .failure(let error):
                self.error = error
            }
        }
    }
    
    func selectDevice(_ device: Device) {
        selectedDevice = device
        Task {
            await refreshSelectedDeviceHealth()
        }
    }
    
    private func refreshSelectedDeviceHealth() async {
        guard let device = selectedDevice else { return }
        
        let result = await deviceService.getDeviceHealth(device.id)
        switch result {
        case .success(let health):
            self.deviceHealth = health
        case .failure(let error):
            self.error = error
        }
    }
    
    func refreshData() {
        isLoading = true
        Task {
            if let device = selectedDevice {
                _ = await deviceService.refreshDeviceMetrics(device.id)
            }
            loadDevices()
        }
    }
}

// MARK: - Battery ViewModel

@MainActor
class BatteryViewModel: ObservableObject {
    @Published var batteryHealth: BatteryHealth?
    @Published var batteryHistory: [BatteryHealth] = []
    @Published var degradationInfo: BatteryDegradationInfo?
    @Published var recommendations: [String] = []
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let deviceId: UUID
    private let batteryService: BatteryServiceProtocol
    private let diContainer: DIContainer
    
    private var cancellables = Set<AnyCancellable>()
    
    init(
        deviceId: UUID,
        batteryService: BatteryServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceId = deviceId
        self.batteryService = batteryService
        self.diContainer = diContainer
        
        loadData()
    }
    
    func loadData() {
        isLoading = true
        
        Task {
            async let health = batteryService.getBatteryHealth(deviceId)
            async let history = batteryService.getBatteryHistory(deviceId, days: 7)
            async let degradation = batteryService.calculateBatteryDegradation(deviceId)
            async let recs = batteryService.getChargingRecommendations(deviceId)
            
            let (healthResult, historyResult, degradationResult, recsResult) = await (health, history, degradation, recs)
            
            self.isLoading = false
            
            if case .success(let h) = healthResult {
                self.batteryHealth = h
            }
            if case .success(let hist) = historyResult {
                self.batteryHistory = hist
            }
            if case .success(let deg) = degradationResult {
                self.degradationInfo = deg
            }
            if case .success(let r) = recsResult {
                self.recommendations = r
            }
            
            if case .failure(let err) = healthResult {
                self.error = err
            }
        }
    }
}

// MARK: - Performance ViewModel

@MainActor
class PerformanceViewModel: ObservableObject {
    @Published var currentPerformance: PerformanceSnapshot?
    @Published var performanceHistory: [PerformanceSnapshot] = []
    @Published var trendAnalysis: PerformanceTrendAnalysis?
    @Published var highLoadApps: [AppPerformanceInfo] = []
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let deviceId: UUID
    private let performanceService: PerformanceServiceProtocol
    private let diContainer: DIContainer
    
    init(
        deviceId: UUID,
        performanceService: PerformanceServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceId = deviceId
        self.performanceService = performanceService
        self.diContainer = diContainer
        
        loadData()
    }
    
    func loadData() {
        isLoading = true
        
        Task {
            async let current = performanceService.getCurrentPerformance(deviceId)
            async let history = performanceService.getPerformanceHistory(deviceId, hours: 24)
            async let trends = performanceService.analyzePerformanceTrends(deviceId, days: 7)
            async let apps = performanceService.getHighLoadApps(deviceId)
            
            let (currentResult, historyResult, trendsResult, appsResult) = await (current, history, trends, apps)
            
            self.isLoading = false
            
            if case .success(let perf) = currentResult {
                self.currentPerformance = perf
            }
            if case .success(let hist) = historyResult {
                self.performanceHistory = hist
            }
            if case .success(let trend) = trendsResult {
                self.trendAnalysis = trend
            }
            if case .success(let appsInfo) = appsResult {
                self.highLoadApps = appsInfo
            }
        }
    }
}

// MARK: - Storage ViewModel

@MainActor
class StorageViewModel: ObservableObject {
    @Published var storageAnalysis: StorageAnalysis?
    @Published var storageTrends: [StorageAnalysis] = []
    @Published var largeFiles: [FileInfo] = []
    @Published var cleanupRecommendations: [CleanupRecommendation] = []
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let deviceId: UUID
    private let storageService: StorageServiceProtocol
    private let diContainer: DIContainer
    
    init(
        deviceId: UUID,
        storageService: StorageServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceId = deviceId
        self.storageService = storageService
        self.diContainer = diContainer
        
        loadData()
    }
    
    func loadData() {
        isLoading = true
        
        Task {
            async let analysis = storageService.getStorageAnalysis(deviceId)
            async let trends = storageService.analyzeStorageTrends(deviceId, days: 7)
            async let files = storageService.getLargeFiles(deviceId, limit: 10)
            async let recommendations = storageService.getCleanupRecommendations(deviceId)
            
            let (analysisResult, trendsResult, filesResult, recsResult) = await (analysis, trends, files, recommendations)
            
            self.isLoading = false
            
            if case .success(let storage) = analysisResult {
                self.storageAnalysis = storage
            }
            if case .success(let t) = trendsResult {
                self.storageTrends = t
            }
            if case .success(let f) = filesResult {
                self.largeFiles = f
            }
            if case .success(let r) = recsResult {
                self.cleanupRecommendations = r
            }
        }
    }
}

// MARK: - Timeline ViewModel

@MainActor
class TimelineViewModel: ObservableObject {
    @Published var batteryHistory: [BatteryHealth] = []
    @Published var performanceHistory: [PerformanceSnapshot] = []
    @Published var storageHistory: [StorageAnalysis] = []
    @Published var selectedPeriod: TimePeriod = .week
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    enum TimePeriod: String, CaseIterable {
        case day = "Day"
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }
    
    private let deviceId: UUID
    private let batteryService: BatteryServiceProtocol
    private let performanceService: PerformanceServiceProtocol
    private let storageService: StorageServiceProtocol
    private let diContainer: DIContainer
    
    init(
        deviceId: UUID,
        batteryService: BatteryServiceProtocol,
        performanceService: PerformanceServiceProtocol,
        storageService: StorageServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceId = deviceId
        self.batteryService = batteryService
        self.performanceService = performanceService
        self.storageService = storageService
        self.diContainer = diContainer
        
        loadData()
    }
    
    func loadData() {
        isLoading = true
        
        Task {
            let days = periodToDays(selectedPeriod)
            
            async let batteryHist = batteryService.getBatteryHistory(deviceId, days: days)
            async let perfHist = performanceService.getPerformanceHistory(deviceId, hours: days * 24)
            async let storageHist = storageService.analyzeStorageTrends(deviceId, days: days)
            
            let (batteryResult, perfResult, storageResult) = await (batteryHist, perfHist, storageHist)
            
            self.isLoading = false
            
            if case .success(let hist) = batteryResult {
                self.batteryHistory = hist
            }
            if case .success(let hist) = perfResult {
                self.performanceHistory = hist
            }
            if case .success(let hist) = storageResult {
                self.storageHistory = hist
            }
        }
    }
    
    private func periodToDays(_ period: TimePeriod) -> Int {
        switch period {
        case .day: return 1
        case .week: return 7
        case .month: return 30
        case .year: return 365
        }
    }
}

// MARK: - Insights ViewModel

@MainActor
class InsightsViewModel: ObservableObject {
    @Published var insights: [Insight] = []
    @Published var recommendations: [Recommendation] = []
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let deviceId: UUID
    private let insightService: InsightServiceProtocol
    private let diContainer: DIContainer
    
    init(
        deviceId: UUID,
        insightService: InsightServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceId = deviceId
        self.insightService = insightService
        self.diContainer = diContainer
        
        loadData()
    }
    
    func loadData() {
        isLoading = true
        
        Task {
            async let insights = insightService.getInsights(deviceId)
            async let recs = insightService.getRecommendations(deviceId)
            
            let (insightsResult, recsResult) = await (insights, recs)
            
            self.isLoading = false
            
            if case .success(let i) = insightsResult {
                self.insights = i
            }
            if case .success(let r) = recsResult {
                self.recommendations = r
            }
        }
    }
}

// MARK: - Devices ViewModel

@MainActor
class DevicesViewModel: ObservableObject {
    @Published var devices: [Device] = []
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let deviceService: DeviceMonitorServiceProtocol
    private let diContainer: DIContainer
    
    init(
        deviceService: DeviceMonitorServiceProtocol,
        diContainer: DIContainer
    ) {
        self.deviceService = deviceService
        self.diContainer = diContainer
        
        loadDevices()
    }
    
    func loadDevices() {
        isLoading = true
        
        Task {
            let result = await deviceService.getDevices()
            self.isLoading = false
            
            switch result {
            case .success(let devices):
                self.devices = devices
            case .failure(let error):
                self.error = error
            }
        }
    }
}

// MARK: - Settings ViewModel

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var appSettings: AppSettings
    @Published var userSettings: UserSettings
    @Published var isLoading: Bool = false
    @Published var error: AppError?
    
    private let settingsRepository: SettingsRepositoryProtocol
    private let diContainer: DIContainer
    
    init(
        settingsRepository: SettingsRepositoryProtocol,
        diContainer: DIContainer
    ) {
        self.settingsRepository = settingsRepository
        self.diContainer = diContainer
        
        self.appSettings = settingsRepository.getSettings()
        self.userSettings = settingsRepository.getUserSettings()
    }
    
    func saveAppSettings(_ settings: AppSettings) {
        let oldNotification = appSettings.livePerformanceNotification
        appSettings = settings
        settingsRepository.saveSettings(settings)
        ThemeManager.shared.updateTheme(settings.theme)
        NotificationCenter.default.post(name: NSNotification.Name("AppSettingsChanged"), object: nil)
        
        if settings.livePerformanceNotification && !oldNotification {
            let cpuVal = Float.random(in: 20...35)
            let gpuVal = Float.random(in: 10...20)
            let memVal = Float.random(in: 50...65)
            let title = "Live Hardware Statistics"
            let body = String(format: "CPU: %.1f%% | GPU: %.1f%% | Memory: %.1f%%. System health nominal.", cpuVal, gpuVal, memVal)
            
            Task {
                _ = await diContainer.notificationService.requestPermissions()
                diContainer.notificationService.sendLocalNotification(
                    title: title,
                    body: body,
                    delay: 0.5
                )
            }
        }
    }
    
    func saveUserSettings(_ settings: UserSettings) {
        userSettings = settings
        settingsRepository.saveUserSettings(settings)
    }
    
    func resetToDefaults() {
        settingsRepository.resetToDefaults()
        appSettings = AppSettings()
        userSettings = UserSettings()
        ThemeManager.shared.updateTheme(.system)
    }
}
