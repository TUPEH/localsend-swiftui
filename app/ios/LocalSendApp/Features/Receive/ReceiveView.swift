import SwiftUI

struct ReceiveView: View {
    var body: some View {
        ContentUnavailableView(
            "Ready to receive",
            systemImage: "tray.and.arrow.down",
            description: Text("Nearby device discovery and incoming transfers will be added later.")
        )
        .navigationTitle("Receive")
        .navigationBarTitleDisplayMode(.large)
    }
}
