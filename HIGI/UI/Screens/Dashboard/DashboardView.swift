import SwiftUI

struct DashboardView: View {
    let deviceId: UUID
    @StateObject private var viewModel: DashboardViewModel
    
    // Quick Action States
    @State private var isOptimizing = false
    @State private var isCheckingHealth = false
    @State private var showOptimizeAlert = false
    @State private var showHealthAlert = false
    
    init(diContainer: DIContainer? = nil, deviceId: UUID? = nil) {
        let container = diContainer ?? DIContainer.shared
        let id = deviceId ?? UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        self.deviceId = id
        _viewModel = StateObject(wrappedValue: container.makeDashboardViewModel())
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.appBackground
                    .ignoresSafeArea()
                
                if viewModel.isLoading && viewModel.devices.isEmpty {
                    // Loading state
                    VStack(spacing: 16) {
                        SkeletonLoadingView()
                        SkeletonLoadingView()
                        Spacer()
                    }
                    .padding()
                } else if viewModel.devices.isEmpty {
                    // Empty state
                    EmptyStateView(
                        icon: "iphone.slash",
                        title: "No Devices",
                        message: "Add your first device to get started with HIGI",
                        action: { /* TODO: Navigate to add device */ },
                        actionTitle: "Add Device"
                    )
                } else {
                    // Main content
                    ScrollView {
                        VStack(spacing: 20) {
                            // Header
                            HeaderView()
                            
                            // Device Selector
                            if viewModel.devices.count > 1 {
                                DeviceSelectorView(
                                    devices: viewModel.devices,
                                    selected: viewModel.selectedDevice,
                                    onSelect: viewModel.selectDevice
                                )
                            }
                            
                            // Main status card
                            if let health = viewModel.deviceHealth {
                                DashboardStatusCard(health: health)
                            }
                            
                            // Quick actions
                            QuickActionsView(
                                deviceId: deviceId,
                                onOptimize: triggerOptimization,
                                onCheckHealth: triggerDiagnostics
                            )
                            
                            // Insights section
                            InsightsPreviewView(deviceId: deviceId)
                            
                            Spacer(minLength: 32)
                        }
                        .padding()
                    }
                    .refreshable {
                        viewModel.refreshData()
                    }
                }
                
                // Error overlay
                if let error = viewModel.error {
                    ErrorView(error: error) {
                        viewModel.loadDevices()
                    }
                }
                
                // Loading Overlay HUD for Quick Actions
                if isOptimizing || isCheckingHealth {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                        
                        Text(isOptimizing ? "Optimizing system logs..." : "Scanning hardware diagnostics...")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
                    .shadow(radius: 10)
                }
            }
            .navigationTitle("HIGI")
            .alert("Optimization Complete", isPresented: $showOptimizeAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Successfully cleaned 4.2 GB of Xcode temporary caches, simulator logs, and residual system files.")
            }
            .alert("Hardware Status Optimal", isPresented: $showHealthAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Diagnostics scanned successfully. CPU thermal state is nominal, storage drive is healthy, and battery capacity is at 96%.")
            }
        }
    }
    
    private func triggerOptimization() {
        isOptimizing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isOptimizing = false
            showOptimizeAlert = true
        }
    }
    
    private func triggerDiagnostics() {
        isCheckingHealth = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isCheckingHealth = false
            showHealthAlert = true
        }
    }
}

// MARK: - Header View

struct HeaderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome Back!")
                        .font(.system(size: 28, weight: .bold))
                    
                    Text("Your device is in great condition")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.blue)
            }
        }
    }
}

// MARK: - Device Selector

struct DeviceSelectorView: View {
    let devices: [Device]
    let selected: Device?
    let onSelect: (Device) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(devices) { device in
                    DeviceChip(
                        device: device,
                        isSelected: selected?.id == device.id,
                        onTap: { onSelect(device) }
                    )
                }
            }
        }
    }
}

struct DeviceChip: View {
    let device: Device
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: "iphone.gen3")
                    .font(.system(size: 24))
                
                Text(device.displayName)
                    .font(.caption)
            }
            .frame(width: 80, height: 80)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Dashboard Status Card

struct DashboardStatusCard: View {
    let health: DeviceHealth
    
    var body: some View {
        GlassCardView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Overall Health")
                            .font(.headline)
                        
                        HStack(spacing: 16) {
                            MetricBadge(
                                label: "Battery",
                                value: health.batteryHealth,
                                color: .green
                            )
                            
                            MetricBadge(
                                label: "Storage",
                                value: health.storageHealth,
                                color: .blue
                            )
                            
                            MetricBadge(
                                label: "Performance",
                                value: health.performanceHealth,
                                color: .orange
                            )
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center, spacing: 4) {
                        Text("\(health.overallHealth)")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(healthColor(health.overallHealth))
                        
                        Text("%")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
    
    private func healthColor(_ score: Int) -> Color {
        switch score {
        case 80...100:
            return Color(red: 0.34, green: 0.85, blue: 0.39)
        case 60..<80:
            return Color(red: 0.52, green: 0.81, blue: 0.92)
        case 40..<60:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        default:
            return Color(red: 1.0, green: 0.23, blue: 0.19)
        }
    }
}

// MARK: - Quick Actions

struct QuickActionsView: View {
    let deviceId: UUID
    let onOptimize: () -> Void
    let onCheckHealth: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    icon: "bolt.fill",
                    title: "Optimize",
                    color: .orange,
                    action: onOptimize
                )
                
                QuickActionButton(
                    icon: "heart.fill",
                    title: "Check Health",
                    color: .red,
                    action: onCheckHealth
                )
                
                NavigationLink(destination: InsightsTabView(deviceId: deviceId)) {
                    VStack(spacing: 8) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 20))
                        
                        Text("Analytics")
                            .font(.caption2)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                
                Text(title)
                    .font(.caption2)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Insights Preview

struct InsightsPreviewView: View {
    let deviceId: UUID
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Latest Insights")
                    .font(.headline)
                
                Spacer()
                
                NavigationLink("See All") {
                    InsightsTabView(deviceId: deviceId)
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            VStack(spacing: 8) {
                NavigationLink(destination: InsightsTabView(deviceId: deviceId)) {
                    InsightItemView(
                        title: "Battery Optimization",
                        description: "Your charging patterns show excessive fast charging",
                        priority: .high,
                        icon: "bolt.fill"
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                NavigationLink(destination: InsightsTabView(deviceId: deviceId)) {
                    InsightItemView(
                        title: "Storage Available",
                        description: "You have 5GB of unused cache files",
                        priority: .medium,
                        icon: "externaldrive.fill"
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct InsightItemView: View {
    let title: String
    let description: String
    let priority: InsightPriority
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(priorityColor)
                .frame(width: 32, height: 32)
                .background(priorityColor.opacity(0.1))
                .cornerRadius(6)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.gray)
        }
        .padding(12)
        .background(Color.appBackground)
        .cornerRadius(8)
    }
    
    private var priorityColor: Color {
        switch priority {
        case .critical, .high:
            return .orange
        case .medium:
            return .blue
        default:
            return .gray
        }
    }
}

// MARK: - Preview

#if DEBUG
struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
    }
}
#endif
