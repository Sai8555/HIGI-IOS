import SwiftUI

struct DailyUsageChartView: View {
    let history: [BatteryHealth]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Battery Level")
                        .font(.headline)
                    Text("Last 7 Days charge levels")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                Image(systemName: "battery.100")
                    .foregroundColor(.green)
            }
            
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(history) { record in
                    VStack(spacing: 8) {
                        GeometryReader { geometry in
                            VStack(spacing: 0) {
                                Spacer(minLength: 0)
                                
                                ZStack(alignment: .bottom) {
                                    Capsule()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 16)
                                    
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 0.34, green: 0.85, blue: 0.39),
                                                    Color(red: 0.18, green: 0.69, blue: 0.25)
                                                ]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 16, height: CGFloat(record.currentPercentage) / 100.0 * geometry.size.height)
                                }
                            }
                        }
                        .frame(height: 120)
                        
                        Text("\(record.currentPercentage)%")
                            .font(.system(size: 9, weight: .bold))
                        
                        Text(dayAbbreviation(from: record.timestamp))
                            .font(.system(size: 9))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 8)
        }
    }
    
    private func dayAbbreviation(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter.string(from: date)
    }
}
