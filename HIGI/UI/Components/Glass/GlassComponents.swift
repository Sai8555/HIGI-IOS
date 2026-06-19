import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Glass Morphism View

struct GlassView<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 16
    var blur: CGFloat = 8
    
    init(cornerRadius: CGFloat = 16, blur: CGFloat = 8, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.blur = blur
        self.content = content()
    }
    
    var body: some View {
        content
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.2),
                                Color.white.opacity(0.05)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Glass Card View

struct GlassCardView<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 12
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        GlassView(cornerRadius: cornerRadius) {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
    }
}

// MARK: - Metric Card Component

struct MetricCardView: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String?
    let backgroundColor: Color
    let isLoading: Bool
    
    init(
        title: String,
        value: String,
        subtitle: String? = nil,
        icon: String? = nil,
        backgroundColor: Color = .blue,
        isLoading: Bool = false
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.backgroundColor = backgroundColor
        self.isLoading = isLoading
    }
    
    var body: some View {
        GlassCardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        HStack(alignment: .center, spacing: 8) {
                            if isLoading {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else {
                                Text(value)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.primary)
                            }
                            
                            if let subtitle = subtitle {
                                Text(subtitle)
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(backgroundColor)
                    }
                }
            }
        }
    }
}

// MARK: - Health Score Indicator

struct HealthScoreIndicator: View {
    let score: Int
    let title: String
    let animated: Bool
    
    var scoreColor: Color {
        switch score {
        case 90...100: return Color(red: 0.34, green: 0.85, blue: 0.39)
        case 70..<90:  return Color(red: 0.52, green: 0.81, blue: 0.92)
        case 50..<70:  return Color(red: 1.0,  green: 0.84, blue: 0.0)
        default:       return Color(red: 1.0,  green: 0.23, blue: 0.19)
        }
    }
    
    var statusText: String {
        switch score {
        case 90...100: return "Excellent"
        case 70..<90:  return "Good"
        case 50..<70:  return "Fair"
        default:       return "Poor"
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 15)
                
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100.0)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [scoreColor, scoreColor.opacity(0.7)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 15, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: animated ? 1.5 : 0), value: score)
                
                VStack(spacing: 4) {
                    Text("\(score)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("%")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .frame(height: 120)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(statusText)
                    .font(.headline)
                    .foregroundColor(scoreColor)
            }
        }
        .padding()
    }
}

// MARK: - Progress Bar View

struct LinearProgressView: View {
    let progress: Float
    let height: CGFloat
    let backgroundColor: Color
    let progressColor: Color
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: height / 2)
                .fill(backgroundColor)
            
            RoundedRectangle(cornerRadius: height / 2)
                .fill(progressColor)
                .frame(width: CGFloat(progress) * 300)
                .animation(.easeInOut(duration: 0.3), value: progress)
        }
        .frame(height: height)
    }
}

// MARK: - Loading Skeleton

struct SkeletonLoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(height: 20)
            
            VStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 40)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 60)
            }
        }
        .padding()
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let action: (() -> Void)?
    let actionTitle: String?
    
    init(
        icon: String,
        title: String,
        message: String,
        action: (() -> Void)? = nil,
        actionTitle: String? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.action = action
        self.actionTitle = actionTitle
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .light))
                .foregroundColor(.gray)
            
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(message)
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            if let action = action, let actionTitle = actionTitle {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color.blue)
                        .cornerRadius(8)
                }
                .padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Error View

struct ErrorView: View {
    let error: AppError
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            
            Text("Something Went Wrong")
                .font(.headline)
            
            Text(error.errorDescription ?? "An unknown error occurred")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Button(action: retryAction) {
                Text("Try Again")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
            
            if let suggestion = error.recoverySuggestion {
                Text(suggestion)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Preview Provider

#if DEBUG
struct GlassComponents_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            MetricCardView(
                title: "Battery Health",
                value: "87%",
                subtitle: "Excellent",
                icon: "battery.100",
                backgroundColor: .green
            )
            
            HealthScoreIndicator(
                score: 87,
                title: "Overall Health",
                animated: true
            )
            
            LinearProgressView(
                progress: 0.75,
                height: 8,
                backgroundColor: Color.gray.opacity(0.2),
                progressColor: .blue
            )
            
            Spacer()
        }
        .padding()
        // FIX: Color(.systemBackground) replaces Color(UIColor.systemBackground)
        // SwiftUI's Color init accepts UIKit system colors via this bridging initializer,
        // so UIColor does not need to be referenced directly.
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #elseif canImport(AppKit)
        .background(Color(nsColor: .windowBackgroundColor))
        #else
        .background(Color.clear)
        #endif
    }
}
#endif
