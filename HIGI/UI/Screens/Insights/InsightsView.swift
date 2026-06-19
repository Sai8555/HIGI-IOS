import SwiftUI

struct InsightsTabView: View {
    let deviceId: UUID
    @StateObject private var viewModel: InsightsViewModel
    
    init(diContainer: DIContainer? = nil, deviceId: UUID? = nil) {
        let container = diContainer ?? DIContainer.shared
        let id = deviceId ?? UUID(uuidString: "77777777-7777-7777-7777-777777777777")!
        self.deviceId = id
        _viewModel = StateObject(wrappedValue: container.makeInsightsViewModel(deviceId: id))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if viewModel.isLoading && viewModel.insights.isEmpty {
                    SkeletonLoadingView()
                    SkeletonLoadingView()
                } else if viewModel.insights.isEmpty {
                    EmptyStateView(
                        icon: "lightbulb.slash",
                        title: "No Insights Yet",
                        message: "Insights will appear as we monitor your device",
                        action: viewModel.loadData,
                        actionTitle: "Refresh"
                    )
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("AI Insights")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 8) {
                            ForEach(viewModel.insights.prefix(10)) { insight in
                                InsightCardView(insight: insight)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Recommendations
                if !viewModel.recommendations.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Personalized Recommendations")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 8) {
                            ForEach(viewModel.recommendations.prefix(5)) { rec in
                                RecommendationCardView(recommendation: rec)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer(minLength: 32)
            }
            .padding(.vertical)
        }
        .navigationTitle("Insights")
    }
}

struct InsightCardView: View {
    let insight: Insight
    
    var body: some View {
        GlassCardView {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(insight.type.rawValue)
                            .font(.caption)
                            .foregroundColor(priorityColor)
                            .fontWeight(.semibold)
                        
                        Text(insight.title)
                            .font(.headline)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                }
                
                Text(insight.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
        }
    }
    
    private var priorityColor: Color {
        switch insight.priority {
        case .critical, .high:
            return .orange
        case .medium:
            return .blue
        default:
            return .gray
        }
    }
}

struct RecommendationCardView: View {
    let recommendation: Recommendation
    
    var body: some View {
        GlassCardView {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(recommendation.title)
                        .font(.headline)
                    
                    Spacer()
                    
                    if let savings = recommendation.estimatedSavings {
                        Text(savings)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                }
                
                Text(recommendation.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                if recommendation.priority != .info {
                    HStack {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                        
                        Text(recommendation.priority.rawValue)
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
            }
        }
    }
}

#if DEBUG
struct InsightsTabView_Previews: PreviewProvider {
    static var previews: some View {
        InsightsTabView()
    }
}
#endif
