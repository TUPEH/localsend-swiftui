import SwiftUI

struct DeviceSelectionView: View {
    let devices: [DiscoveredDevice]
    let selectedDevice: DiscoveredDevice?
    let onSelect: (DiscoveredDevice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nearby Devices")
                .font(.headline)

            if devices.isEmpty {
                ContentUnavailableView(
                    "No Devices Found",
                    systemImage: "iphone.radiowaves.left.and.right",
                    description: Text(
                        "Nearby devices will appear here."
                    )
                )
            } else {
                ForEach(devices) { device in
                    Button {
                        onSelect(device)
                    } label: {
                        HStack {
                            Image(systemName: "iphone")

                            VStack(alignment: .leading) {
                                Text(device.alias)
                                    .font(.body)

                                Text(device.ipAddress)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if selectedDevice?.id == device.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}