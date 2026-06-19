import SwiftUI

struct TimelineTabView: View {
    let deviceId: UUID
    @StateObject private var viewModel: TimelineViewModel
    
    init(diContainer: DIContainer? = nil, deviceId: UUID? = nil) {
        let container = diContainer ?? DIContainer.shared
        let id = deviceId ?? UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        self.deviceId = id
        _viewModel = StateObject(wrappedValue: container.makeTimelineViewModel(deviceId: id))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Period Selector
                    GlassCardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("View Period")
                                .font(.headline)
                            
                            HStack(spacing: 8) {
                                ForEach(TimelineViewModel.TimePeriod.allCases, id: \.self) { period in
                                    Button(action: {
                                        viewModel.selectedPeriod = period
                                        viewModel.loadData()
                                    }) {
                                        Text(period.rawValue)
                                            .font(.caption)
                                            .frame(maxWidth: .infinity)
                                            .padding(8)
                                            .background(viewModel.selectedPeriod == period ? Color.blue : Color.gray.opacity(0.2))
                                            .foregroundColor(viewModel.selectedPeriod == period ? .white : .primary)
                                            .cornerRadius(6)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Battery History
                    if !viewModel.batteryHistory.isEmpty {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Battery Health Trend")
                                    .font(.headline)
                                
                                VStack(spacing: 4) {
                                    HStack(alignment: .bottom, spacing: 4) {
                                        ForEach(viewModel.batteryHistory, id: \.id) { record in
                                            VStack {
                                                RoundedRectangle(cornerRadius: 2)
                                                    .fill(Color.green.opacity(Double(record.healthPercentage) / 100))
                                                    .frame(height: CGFloat(record.healthPercentage) / 2)
                                                
                                                Text(record.timestamp.formatted(date: .abbreviated, time: .omitted))
                                                    .font(.caption2)
                                                    .lineLimit(1)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // Performance History
                    if !viewModel.performanceHistory.isEmpty {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Performance Trend")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    HStack {
                                        Text("Avg CPU")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        
                                        Spacer()
                                        
                                        Text(String(format: "%.1f%%", viewModel.performanceHistory.map { $0.cpuUsagePercent }.reduce(0, +) / Float(viewModel.performanceHistory.count)))
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                    }
                                    
                                    HStack {
                                        Text("Avg Memory")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        
                                        Spacer()
                                        
                                        Text(String(format: "%.1f%%", viewModel.performanceHistory.map { $0.memoryUsagePercent }.reduce(0, +) / Float(viewModel.performanceHistory.count)))
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Storage Trend
                    if !viewModel.storageHistory.isEmpty {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Storage Growth")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    ForEach(viewModel.storageHistory.prefix(5), id: \.id) { storage in
                                        HStack {
                                            Text(storage.timestamp.formatted(date: .abbreviated, time: .omitted))
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            
                                            Spacer()
                                            
                                            Text("\(storage.usedSpace / (1024 * 1024 * 1024))GB")
                                                .font(.caption)
                                                .fontWeight(.semibold)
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
            .navigationTitle("Timeline")
        }
    }
}

#if DEBUG
struct TimelineTabView_Previews: PreviewProvider {
    static var previews: some View {
        TimelineTabView()
    }
}
#endif
