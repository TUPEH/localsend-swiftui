import SwiftUI

struct TransferStatusView: View {
    let state: TransferState

    var body: some View {
        Group {
            switch state {
            case .idle:
                EmptyView()

            case .preparing:
                ProgressView("Preparing files...")

            case .waiting:
                ProgressView("Waiting for device...")

            case .transferring:
                ProgressView("Transferring...")

            case .completed:
                Label(
                    "Transfer Completed",
                    systemImage: "checkmark.circle.fill"
                )
                .foregroundStyle(.green)

            case .failed(let message):
                Label(
                    message,
                    systemImage: "exclamationmark.circle.fill"
                )
                .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity)
    }
}