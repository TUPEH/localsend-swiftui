import SwiftUI

struct ReceiveView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                receiveHeader

                receiveStatus

                receiveInstructions

                receiveFeatures
            }
            .padding()
        }
        .navigationTitle("Receive")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Header

    private var receiveHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray.and.arrow.down.fill")
                .font(.system(size: 48, weight: .medium))
                .foregroundStyle(.tint)
                .frame(width: 104, height: 104)
                .background(
                    .tint.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 28)
                )

            Text("Receive Files")
                .font(.title2.bold())

            Text("Receive files from nearby devices quickly and securely.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Status

    private var receiveStatus: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "wifi")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Device discovery")
                        .font(.headline)

                    Text("Not connected")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Circle()
                    .fill(.secondary.opacity(0.5))
                    .frame(width: 10, height: 10)
            }

            Divider()

            Label(
                "Receiving service is not available yet.",
                systemImage: "info.circle"
            )
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(
            .regularMaterial,
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - Instructions

    private var receiveInstructions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How to receive")
                .font(.headline)

            instructionRow(
                number: "1",
                title: "Connect to the same network",
                description: "Make sure both devices are connected to the same local network."
            )

            instructionRow(
                number: "2",
                title: "Keep LocalSend open",
                description: "Your device will become discoverable when receiving is enabled."
            )

            instructionRow(
                number: "3",
                title: "Accept incoming files",
                description: "Review incoming files before accepting a transfer."
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func instructionRow(
        number: String,
        title: String,
        description: String
    ) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.subheadline.bold())
                .foregroundStyle(.tint)
                .frame(width: 30, height: 30)
                .background(
                    .tint.opacity(0.12),
                    in: Circle()
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))

                Text(description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Features

    private var receiveFeatures: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Coming next")
                .font(.headline)

            featureRow(
                icon: "antenna.radiowaves.left.and.right",
                title: "Nearby device discovery"
            )

            featureRow(
                icon: "arrow.down.doc",
                title: "Incoming file requests"
            )

            featureRow(
                icon: "checkmark.shield",
                title: "Transfer approval and security"
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            Color.secondary.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    private func featureRow(
        icon: String,
        title: String
    ) -> some View {
        Label(title, systemImage: icon)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}