import Foundation
import Combine
#if os(iOS)
import UIKit
#endif

@MainActor
class BatteryAlarmManager: ObservableObject {
    static let shared = BatteryAlarmManager()
    
    private var cancellables = Set<AnyCancellable>()
    private var lastLevel: Int = -1
    private var lastIsCharging: Bool = false
    private var isInitialized = false
    
    private init() {
        #if os(iOS)
        UIDevice.current.isBatteryMonitoringEnabled = true
        
        // Listen to battery change events
        NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.evaluateBatteryStatus()
                }
            }
            .store(in: &cancellables)
            
        NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.evaluateBatteryStatus()
                }
            }
            .store(in: &cancellables)
        #endif
    }
    
    func start() {
        guard !isInitialized else { return }
        isInitialized = true
        
        #if os(iOS)
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = Int(UIDevice.current.batteryLevel * 100)
        let state = UIDevice.current.batteryState
        lastLevel = level >= 0 ? level : 85
        lastIsCharging = (state == .charging || state == .full)
        #else
        lastLevel = 95
        lastIsCharging = true
        #endif
        
        // Request notifications permissions on startup
        Task {
            _ = await DIContainer.shared.notificationService.requestPermissions()
        }
        
        print("BatteryAlarmManager started. Level: \(lastLevel)%, Charging: \(lastIsCharging)")
    }
    
    func evaluateBatteryStatus() {
        let settings = DIContainer.shared.settingsRepository.getSettings()
        
        #if os(iOS)
        let currentLevel = Int(UIDevice.current.batteryLevel * 100)
        let currentState = UIDevice.current.batteryState
        let isCharging = (currentState == .charging || currentState == .full)
        let level = currentLevel >= 0 ? currentLevel : 85
        #else
        let level = 95
        let isCharging = true
        #endif
        
        evaluate(level: level, isCharging: isCharging, settings: settings)
    }
    
    func simulateStatus(level: Int, isCharging: Bool) {
        let settings = DIContainer.shared.settingsRepository.getSettings()
        evaluate(level: level, isCharging: isCharging, settings: settings, isSimulation: true)
    }
    
    private func evaluate(level: Int, isCharging: Bool, settings: AppSettings, isSimulation: Bool = false) {
        let simPrefix = isSimulation ? "[Simulated] " : ""
        
        // 1. Connection Alarm (Plug-in sound)
        if isCharging && !lastIsCharging {
            if settings.pluginSoundEnabled {
                SoundManager.shared.playPlugInSound()
                NotificationCenter.default.post(
                    name: NSNotification.Name("BatteryAlarmEvent"),
                    object: nil,
                    userInfo: ["message": "\(simPrefix)Charger Connected (Chime Played)"]
                )
            }
        }
        
        // 2. Target Charge Alarm
        let targetLimit = settings.targetChargeLimit
        if isCharging && level >= targetLimit && lastLevel < targetLimit {
            if settings.targetSoundEnabled {
                SoundManager.shared.playTargetReachedSound()
                if settings.notificationsEnabled {
                    DIContainer.shared.notificationService.sendLocalNotification(
                        title: "\(simPrefix)Battery Charged",
                        body: "Device reached your target limit of \(level)%.",
                        delay: 0
                    )
                }
                NotificationCenter.default.post(
                    name: NSNotification.Name("BatteryAlarmEvent"),
                    object: nil,
                    userInfo: ["message": "\(simPrefix)Target Charge Reached (\(level)%) - Alarm Played"]
                )
            }
        }
        
        // 3. Discharge Low Warning
        let lowThreshold = settings.lowBatteryThreshold
        if !isCharging && level <= lowThreshold && lastLevel > lowThreshold {
            if settings.lowBatterySoundEnabled {
                SoundManager.shared.playLowBatterySound()
                if settings.notificationsEnabled {
                    DIContainer.shared.notificationService.sendLocalNotification(
                        title: "\(simPrefix)Low Battery Alert",
                        body: "Battery is at \(level)%. Please plug in your charger.",
                        delay: 0
                    )
                }
                NotificationCenter.default.post(
                    name: NSNotification.Name("BatteryAlarmEvent"),
                    object: nil,
                    userInfo: ["message": "\(simPrefix)Low Battery Warning (\(level)%) - Alarm Played"]
                )
            }
        }
        
        lastLevel = level
        lastIsCharging = isCharging
    }
}
