import SwiftUI

struct StorageTabView: View {
    let deviceId: UUID
    @StateObject private var viewModel: StorageViewModel
    
    init(diContainer: DIContainer? = nil, deviceId: UUID? = nil) {
        let container = diContainer ?? DIContainer.shared
        let id = deviceId ?? UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        self.deviceId = id
        _viewModel = StateObject(wrappedValue: container.makeStorageViewModel(deviceId: id))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Storage Overview
                    if let storage = viewModel.storageAnalysis {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Storage")
                                            .font(.headline)
                                        Text("\(storage.usedSpace / (1024 * 1024 * 1024))GB / \(storage.totalCapacity / (1024 * 1024 * 1024))GB used")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 4) {
                                        HealthScoreIndicator(
                                            score: storage.storageHealth,
                                            title: "Health",
                                            animated: true
                                        )
                                    }
                                }
                                
                                LinearProgressView(
                                    progress: storage.usagePercentage / 100,
                                    height: 12,
                                    backgroundColor: Color.gray.opacity(0.2),
                                    progressColor: storageHealthColor(storage.storageHealth)
                                )
                                
                                Text("\(String(format: "%.1f", storage.usagePercentage))% used • \(storage.availableSpace / (1024 * 1024 * 1024))GB available")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    } else if viewModel.isLoading {
                        SkeletonLoadingView()
                    }
                    
                    // Storage Breakdown
                    if let storage = viewModel.storageAnalysis {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Storage Breakdown")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    StorageBreakdownRow(
                                        label: "Apps",
                                        size: storage.appSize,
                                        total: storage.totalCapacity,
                                        color: .blue
                                    )
                                    
                                    StorageBreakdownRow(
                                        label: "Photos & Videos",
                                        size: storage.photoVideoSize,
                                        total: storage.totalCapacity,
                                        color: .green
                                    )
                                    
                                    StorageBreakdownRow(
                                        label: "Documents",
                                        size: storage.documentSize,
                                        total: storage.totalCapacity,
                                        color: .orange
                                    )
                                    
                                    StorageBreakdownRow(
                                        label: "Other",
                                        size: storage.otherSize,
                                        total: storage.totalCapacity,
                                        color: .gray
                                    )
                                }
                            }
                        }
                    }
                    
                    // Cleanup Recommendations
                    if !viewModel.cleanupRecommendations.isEmpty {
                        GlassCardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Cleanup Recommendations")
                                    .font(.headline)
                                
                                VStack(spacing: 8) {
                                    ForEach(viewModel.cleanupRecommendations.prefix(3)) { rec in
                                        HStack(alignment: .top, spacing: 8) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(rec.description)
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                Text("Free up: \(rec.potentialSpace / (1024 * 1024))MB")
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
            .navigationTitle("Storage")
        }
    }
    
    private func storageHealthColor(_ score: Int) -> Color {
        switch score {
        case 80...100:
            return .green
        case 50..<80:
            return .yellow
        default:
            return .red
        }
    }
}

struct StorageBreakdownRow: View {
    let label: String
    let size: Int64
    let total: Int64
    let color: Color
    
    var percentage: Float {
        Float(size) / Float(total) * 100
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text("\(size / (1024 * 1024 * 1024))GB")
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            
            LinearProgressView(
                progress: percentage / 100,
                height: 6,
                backgroundColor: Color.gray.opacity(0.2),
                progressColor: color
            )
        }
    }
}

#if DEBUG
struct StorageTabView_Previews: PreviewProvider {
    static var previews: some View {
        StorageTabView()
    }
}
#endif
