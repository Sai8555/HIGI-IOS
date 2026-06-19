import SwiftUI

struct SettingsTabView: View {
    @StateObject private var viewModel: SettingsViewModel
    
    init(diContainer: DIContainer? = nil) {
        let container = diContainer ?? DIContainer.shared
        _viewModel = StateObject(wrappedValue: container.makeSettingsViewModel())
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // App Info Section
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("About HIGI")
                                .font(.headline)
                            
                            HStack {
                                Text("Version")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(AppConfig.appVersion)
                                    .fontWeight(.semibold)
                            }
                            
                            Divider()
                            
                            HStack {
                                Text("Build")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(AppConfig.appBuild)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                    
                    // Notification Settings
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Notifications")
                                .font(.headline)
                            
                            Toggle("Enable Notifications", isOn: $viewModel.appSettings.notificationsEnabled)
                                .onChange(of: viewModel.appSettings.notificationsEnabled) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.notificationsEnabled = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                            
                            Divider()
                            
                            Toggle("Battery Alerts", isOn: $viewModel.appSettings.batteryAlerts)
                                .onChange(of: viewModel.appSettings.batteryAlerts) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.batteryAlerts = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                            
                            Toggle("Storage Alerts", isOn: $viewModel.appSettings.storageAlerts)
                                .onChange(of: viewModel.appSettings.storageAlerts) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.storageAlerts = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                            
                            Toggle("Performance Alerts", isOn: $viewModel.appSettings.performanceAlerts)
                                .onChange(of: viewModel.appSettings.performanceAlerts) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.performanceAlerts = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                        }
                    }
                    
                    // Battery Sound Alarms Settings
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Battery Sound Alarms")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "bell.badge.fill")
                                    .foregroundColor(.blue)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                // 1. Plug-in Connection Chime
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Plug-in Connection Chime")
                                                .font(.body)
                                                .fontWeight(.medium)
                                            Text("Plays a sound when charger is connected")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                        Toggle("", isOn: $viewModel.appSettings.pluginSoundEnabled)
                                            .labelsHidden()
                                            .onChange(of: viewModel.appSettings.pluginSoundEnabled) { newValue in
                                                var updated = viewModel.appSettings
                                                updated.pluginSoundEnabled = newValue
                                                viewModel.saveAppSettings(updated)
                                            }
                                    }
                                    Button(action: { SoundManager.shared.playPlugInSound() }) {
                                        Label("Test Chime", systemImage: "play.circle.fill")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.borderless)
                                }
                                
                                Divider()
                                
                                // 2. Charge Target Alarm
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Charge Target Alarm")
                                                .font(.body)
                                                .fontWeight(.medium)
                                            Text("Alerts when battery reaches limit (\(viewModel.appSettings.targetChargeLimit)%)")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                        Toggle("", isOn: $viewModel.appSettings.targetSoundEnabled)
                                            .labelsHidden()
                                            .onChange(of: viewModel.appSettings.targetSoundEnabled) { newValue in
                                                var updated = viewModel.appSettings
                                                updated.targetSoundEnabled = newValue
                                                viewModel.saveAppSettings(updated)
                                            }
                                    }
                                    
                                    if viewModel.appSettings.targetSoundEnabled {
                                        HStack {
                                            Text("Limit:")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            Slider(value: Binding(
                                                get: { Double(viewModel.appSettings.targetChargeLimit) },
                                                set: { viewModel.appSettings.targetChargeLimit = Int($0) }
                                            ), in: 50...100, step: 5) { _ in
                                                viewModel.saveAppSettings(viewModel.appSettings)
                                            }
                                            Text("\(viewModel.appSettings.targetChargeLimit)%")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .frame(width: 40)
                                        }
                                    }
                                    
                                    Button(action: { SoundManager.shared.playTargetReachedSound() }) {
                                        Label("Test Target Alarm", systemImage: "play.circle.fill")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.borderless)
                                }
                                
                                Divider()
                                
                                // 3. Low Battery Reminder
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Low Battery Warning")
                                                .font(.body)
                                                .fontWeight(.medium)
                                            Text("Alerts when battery falls below limit (\(viewModel.appSettings.lowBatteryThreshold)%)")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                        Toggle("", isOn: $viewModel.appSettings.lowBatterySoundEnabled)
                                            .labelsHidden()
                                            .onChange(of: viewModel.appSettings.lowBatterySoundEnabled) { newValue in
                                                var updated = viewModel.appSettings
                                                updated.lowBatterySoundEnabled = newValue
                                                viewModel.saveAppSettings(updated)
                                            }
                                    }
                                    
                                    if viewModel.appSettings.lowBatterySoundEnabled {
                                        HStack {
                                            Text("Threshold:")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            Slider(value: Binding(
                                                get: { Double(viewModel.appSettings.lowBatteryThreshold) },
                                                set: { viewModel.appSettings.lowBatteryThreshold = Int($0) }
                                            ), in: 10...40, step: 5) { _ in
                                                viewModel.saveAppSettings(viewModel.appSettings)
                                            }
                                            Text("\(viewModel.appSettings.lowBatteryThreshold)%")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .frame(width: 40)
                                        }
                                    }
                                    
                                    Button(action: { SoundManager.shared.playLowBatterySound() }) {
                                        Label("Test Warning Chime", systemImage: "play.circle.fill")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                        }
                    }
                    
                    // Simulator & Device Testing Panel
                    GlassCardView {
                        SimulatorTestingView()
                    }
                    
                    // Links Section
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Resources")
                                .font(.headline)
                            
                            Link(destination: URL(string: AppConfig.privacyPolicyURL)!) {
                                HStack {
                                    Text("Privacy Policy")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                            }
                            
                            Divider()
                            
                            Link(destination: URL(string: AppConfig.supportURL)!) {
                                HStack {
                                    Text("Help & Support")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    
                    // Display Settings
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Display")
                                .font(.headline)
                            
                            Picker("Theme", selection: $viewModel.appSettings.theme) {
                                ForEach(AppTheme.allCases, id: \.self) { theme in
                                    Text(theme.displayName).tag(theme)
                                }
                            }
                            .onChange(of: viewModel.appSettings.theme) { newValue in
                                var updated = viewModel.appSettings
                                updated.theme = newValue
                                viewModel.saveAppSettings(updated)
                            }
                        }
                    }
                    
                    // Privacy & Data
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Privacy & Data")
                                .font(.headline)
                            
                            Toggle("Analytics", isOn: $viewModel.appSettings.analyticsEnabled)
                                .onChange(of: viewModel.appSettings.analyticsEnabled) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.analyticsEnabled = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                            
                            Text("Help us improve by sharing usage data (no personal information is collected)")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                            
                            Toggle("Show Live Performance HUD", isOn: $viewModel.appSettings.showPerformanceOverlay)
                                .onChange(of: viewModel.appSettings.showPerformanceOverlay) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.showPerformanceOverlay = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                            
                            Text("Displays a draggable, transparent overlay showing real-time CPU/GPU/Memory usage.")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                            
                            Toggle("Live Notification Alerts", isOn: $viewModel.appSettings.livePerformanceNotification)
                                .onChange(of: viewModel.appSettings.livePerformanceNotification) { newValue in
                                    var updated = viewModel.appSettings
                                    updated.livePerformanceNotification = newValue
                                    viewModel.saveAppSettings(updated)
                                }
                            
                            Text("Dispatches simulation hardware alerts in the system notification tray.")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    // Danger Zone
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Reset")
                                .font(.headline)
                                .foregroundColor(.red)
                            
                            Button(action: {
                                viewModel.resetToDefaults()
                            }) {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    
                                    Text("Reset All Settings to Default")
                                        .foregroundColor(.red)
                                    
                                    Spacer()
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 32)
                }
                .padding()
            }
            .navigationTitle("Settings")
        }
    }
}

#if DEBUG
struct SettingsTabView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsTabView()
    }
}
#endif

struct SimulatorTestingView: View {
    @State private var simLevel: Double = 80
    @State private var simIsCharging: Bool = true
    @State private var logs: [String] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Simulator & Device Testing")
                    .font(.headline)
                Spacer()
                Image(systemName: "terminal.fill")
                    .foregroundColor(.green)
            }
            
            Text("Simulate battery changes to verify the alarm audio triggers instantly.")
                .font(.caption)
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                HStack {
                    Text("State:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Spacer()
                    Toggle(simIsCharging ? "Plugged In" : "Discharging", isOn: $simIsCharging)
                        .font(.caption)
                }
                
                HStack {
                    Text("Level:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Slider(value: $simLevel, in: 0...100, step: 1)
                    Text("\(Int(simLevel))%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .frame(width: 40)
                }
            }
            .padding(8)
            .background(Color.black.opacity(0.15))
            .cornerRadius(8)
            
            HStack {
                Button(action: {
                    BatteryAlarmManager.shared.simulateStatus(level: Int(simLevel), isCharging: simIsCharging)
                }) {
                    Text("Send Simulated Update")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                }
                
                Spacer()
                
                Button(action: { logs.removeAll() }) {
                    Text("Clear Logs")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Divider()
            
            Text("Alarm Event Log:")
                .font(.caption)
                .foregroundColor(.gray)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    if logs.isEmpty {
                        Text("No events logged. Send an update above.")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.gray)
                    } else {
                        ForEach(logs.reversed(), id: \.self) { log in
                            Text(log)
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(.green)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
            .frame(height: 80)
            .padding(8)
            .background(Color.black.opacity(0.3))
            .cornerRadius(8)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("BatteryAlarmEvent"))) { notification in
            if let msg = notification.userInfo?["message"] as? String {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm:ss"
                let time = formatter.string(from: Date())
                logs.append("[\(time)] \(msg)")
            }
        }
    }
}
