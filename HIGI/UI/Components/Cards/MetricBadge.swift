import SwiftUI

// MARK: - Metric Badge Component

struct MetricBadge: View {
    let label: String
    let value: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
            
            Text("\(value)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

#if DEBUG
struct MetricBadge_Previews: PreviewProvider {
    static var previews: some View {
        MetricBadge(label: "Battery", value: 87, color: .green)
    }
}
#endif
