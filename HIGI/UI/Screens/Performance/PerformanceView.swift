import SwiftUI

struct PerformanceTabView: View {
    let deviceId: UUID
    @StateObject private var viewModel: PerformanceViewModel
    
    init(diContainer: DIContainer? = nil, deviceId: UUID? = nil) {
        let container = diContainer ?? DIContainer.shared
        let id = deviceId ?? UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        self.deviceId = id
        _viewModel = StateObject(wrappedValue: container.makePerformanceViewModel(deviceId: id))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Current Performance
                    if let current = viewModel.currentPerformance {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Current Performance")
                                    .font(.headline)
                                
                                VStack(spacing: 12) {
                                    PerformanceMetricRow(
                                        label: "CPU Usage",
                                        value: current.cpuUsagePercent,
                                        color: .blue
                                    )
                                    
                                    PerformanceMetricRow(
                                        label: "Memory Usage",
                                        value: current.memoryUsagePercent,
                                        color: .orange
                                    )
                                    
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Thermal State")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            
                                            HStack(spacing: 8) {
                                                Circle()
                                                    .fill(thermalStateColor(current.thermalState))
                                                    .frame(width: 12, height: 12)
                                                
                                                Text(current.thermalState.rawValue)
                                                    .font(.headline)
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("Available RAM")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            Text("\(String(format: "%.1f", current.availableMemoryGB))GB")
                                                .font(.headline)
                                        }
                                    }
                                }
                            }
                        }
                    } else if viewModel.isLoading {
                        SkeletonLoadingView()
                    }
                    
                    // Performance Trends
                    if let trends = viewModel.trendAnalysis {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("7-Day Trends")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    TrendMetricRow(
                                        label: "Avg CPU",
                                        value: trends.averageCPU,
                                        peak: trends.peakCPU,
                                        color: .blue
                                    )
                                    
                                    Divider()
                                    
                                    TrendMetricRow(
                                        label: "Avg Memory",
                                        value: trends.averageMemory,
                                        peak: trends.peakMemory,
                                        color: .orange
                                    )
                                }
                            }
                        }
                    }
                    
                    // High Load Apps
                    if !viewModel.highLoadApps.isEmpty {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Apps Using Most CPU")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    ForEach(viewModel.highLoadApps.prefix(3)) { app in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(app.name)
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                Text("CPU: \(String(format: "%.1f", app.cpuUsage))% | Memory: \(String(format: "%.1f", app.memoryUsage))%")
                                                    .font(.caption2)
                                                    .foregroundColor(.gray)
                                            }
                                            Spacer()
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 32)
                }
                .padding()
            }
            .navigationTitle("Performance")
        }
    }
    
    private func thermalStateColor(_ state: ThermalState) -> Color {
        switch state {
        case .nominal:
            return .green
        case .fair:
            return .yellow
        case .serious:
            return .orange
        case .critical:
            return .red
        }
    }
}

struct PerformanceMetricRow: View {
    let label: String
    let value: Float
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text("\(String(format: "%.1f", value))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
            
            LinearProgressView(
                progress: value / 100,
                height: 6,
                backgroundColor: Color.gray.opacity(0.2),
                progressColor: color
            )
        }
    }
}

struct TrendMetricRow: View {
    let label: String
    let value: Float
    let peak: Float
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("\(String(format: "%.1f", value))%")
                    .font(.headline)
                    .foregroundColor(color)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Peak")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("\(String(format: "%.1f", peak))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
        }
    }
}

#if DEBUG
struct PerformanceTabView_Previews: PreviewProvider {
    static var previews: some View {
        PerformanceTabView()
    }
}
#endif
