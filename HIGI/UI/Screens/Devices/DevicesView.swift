import SwiftUI

struct DevicesTabView: View {
    @StateObject private var viewModel: DevicesViewModel
    
    init(diContainer: DIContainer? = nil) {
        let container = diContainer ?? DIContainer.shared
        _viewModel = StateObject(wrappedValue: container.makeDevicesViewModel())
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.isLoading && viewModel.devices.isEmpty {
                        SkeletonLoadingView()
                        SkeletonLoadingView()
                    } else if viewModel.devices.isEmpty {
                        EmptyStateView(
                            icon: "iphone.slash",
                            title: "No Devices",
                            message: "No devices found. Add your first device to get started.",
                            action: viewModel.loadDevices,
                            actionTitle: "Reload"
                        )
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your Devices")
                                .font(.headline)
                            
                            VStack(spacing: 8) {
                                ForEach(viewModel.devices) { device in
                                    DeviceListItemView(device: device)
                                }
                            }
                        }
                        .padding()
                    }
                    
                    Spacer(minLength: 32)
                }
            }
            .navigationTitle("Devices")
            .refreshable {
                viewModel.loadDevices()
            }
        }
    }
}

struct DeviceListItemView: View {
    let device: Device
    
    var body: some View {
        GlassCardView {
            HStack(spacing: 12) {
                VStack(alignment: .center) {
                    Image(systemName: deviceIcon)
                        .font(.system(size: 24))
                        .frame(width: 40, height: 40)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(device.displayName)
                        .font(.headline)
                    
                    Text(device.model)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 8) {
                        Label(device.systemVersion, systemImage: "info.circle")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if device.isActive {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                            
                            Text("Active")
                                .font(.caption2)
                                .foregroundColor(.green)
                        }
                    } else {
                        Text("Inactive")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    
                    Text(device.lastUpdated, style: .time)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
        }
    }
    
    private var deviceIcon: String {
        if device.model.contains("iPad") {
            return "ipad"
        } else if device.model.contains("Mac") {
            return "macbook"
        } else {
            return "iphone"
        }
    }
}

#if DEBUG
struct DevicesTabView_Previews: PreviewProvider {
    static var previews: some View {
        DevicesTabView()
    }
}
#endif
