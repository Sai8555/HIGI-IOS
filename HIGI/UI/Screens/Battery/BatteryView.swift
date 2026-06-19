import SwiftUI

struct BatteryTabView: View {
    let deviceId: UUID
    @StateObject private var viewModel: BatteryViewModel
    
    init(diContainer: DIContainer? = nil, deviceId: UUID? = nil) {
        let container = diContainer ?? DIContainer.shared
        let id = deviceId ?? UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        self.deviceId = id
        _viewModel = StateObject(wrappedValue: container.makeBatteryViewModel(deviceId: id))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Battery Health Card
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Battery Health")
                                .font(.headline)
                            
                            if let battery = viewModel.batteryHealth {
                                HStack(spacing: 20) {
                                    HealthScoreIndicator(
                                        score: battery.healthPercentage,
                                        title: "Health",
                                        animated: true
                                    )
                                    
                                    VStack(alignment: .leading, spacing: 8) {
                                        MetricBadge(
                                            label: "Cycles",
                                            value: battery.cycleCount,
                                            color: .blue
                                        )
                                        
                                        MetricBadge(
                                            label: "Current",
                                            value: battery.currentPercentage,
                                            color: .green
                                        )
                                    }
                                }
                            } else if viewModel.isLoading {
                                SkeletonLoadingView()
                            }
                        }
                    }
                    
                    // Charging Status
                    if let battery = viewModel.batteryHealth {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Charging Status")
                                    .font(.headline)
                                
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Status")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Text(battery.isCharging ? "Charging" : "Unplugged")
                                            .font(.headline)
                                    }
                                    
                                    Spacer()
                                    
                                    if let speed = battery.chargingSpeed {
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("Speed")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            Text(speed)
                                                .font(.headline)
                                        }
                                    }
                                }
                                
                                if let timeToFull = battery.estimatedFullChargeTime {
                                    Divider()
                                    Text("Time to full: \(timeToFull.formatted())")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    
                    // Battery History
                    if !viewModel.batteryHistory.isEmpty {
                        GlassCardView {
                            DailyUsageChartView(history: viewModel.batteryHistory)
                        }
                    }
                    
                    // Recommendations
                    if !viewModel.recommendations.isEmpty {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recommendations")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    ForEach(viewModel.recommendations, id: \.self) { rec in
                                        HStack(alignment: .top, spacing: 8) {
                                            Image(systemName: "star.fill")
                                                .foregroundColor(.yellow)
                                            Text(rec)
                                                .font(.caption)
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
            .navigationTitle("Battery")
        }
    }
}

#if DEBUG
struct BatteryTabView_Previews: PreviewProvider {
    static var previews: some View {
        BatteryTabView()
    }
}
#endif
