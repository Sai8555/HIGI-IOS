import SwiftUI
import Combine

struct FloatingPerformanceOverlayView: View {
    @State private var isVisible: Bool = false
    @State private var offset = CGSize(width: 40, height: 120) // initial position
    @State private var cpuUsage: Float = 24.5
    @State private var gpuUsage: Float = 12.0
    @State private var memoryUsage: Float = 55.4
    
    private let timer = Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()
    
    var body: some View {
        if isVisible {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "cpu")
                        .foregroundColor(.green)
                    Text("Performance HUD")
                        .font(.system(size: 10, weight: .bold))
                    Spacer()
                    Circle()
                        .fill(Color.green)
                        .frame(width: 6, height: 6)
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                VStack(spacing: 4) {
                    metricRow(label: "CPU", value: String(format: "%.1f%%", cpuUsage), percent: cpuUsage / 100.0, color: .blue)
                    metricRow(label: "GPU", value: String(format: "%.1f%%", gpuUsage), percent: gpuUsage / 100.0, color: .orange)
                    metricRow(label: "MEM", value: String(format: "%.1f%%", memoryUsage), percent: memoryUsage / 100.0, color: .purple)
                }
            }
            .padding(10)
            .frame(width: 160)
            .background(.ultraThinMaterial)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
            .position(x: offset.width + 80, y: offset.height + 60)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        offset = CGSize(
                            width: value.location.x - 80,
                            height: value.location.y - 60
                        )
                    }
            )
            .onAppear {
                updateVisibility()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("AppSettingsChanged"))) { _ in
                updateVisibility()
            }
            .onReceive(timer) { _ in
                withAnimation(.easeInOut(duration: 0.8)) {
                    cpuUsage = max(5, min(95, cpuUsage + Float.random(in: -6...6)))
                    gpuUsage = max(2, min(90, gpuUsage + Float.random(in: -4...4)))
                    memoryUsage = max(40, min(90, memoryUsage + Float.random(in: -1...1)))
                }
            }
        } else {
            EmptyView()
                .onAppear {
                    updateVisibility()
                }
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("AppSettingsChanged"))) { _ in
                    updateVisibility()
                }
        }
    }
    
    private func updateVisibility() {
        let settings = DIContainer.shared.settingsRepository.getSettings()
        isVisible = settings.showPerformanceOverlay
    }
    
    private func metricRow(label: String, value: String, percent: Float, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack {
                Text(label)
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundColor(.gray)
                Spacer()
                Text(value)
                    .font(.system(size: 8, weight: .bold))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                    Capsule()
                        .fill(color)
                        .frame(width: CGFloat(percent) * geo.size.width)
                }
            }
            .frame(height: 3)
        }
    }
}
