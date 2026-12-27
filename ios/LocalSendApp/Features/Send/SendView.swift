import SwiftUI

struct SendView: View {
    var body: some View {
        ContentUnavailableView(
            "Ready to send",
            systemImage: "paperplane",
            description: Text("The file selection interface will be added in the next step.")
        )
        .navigationTitle("Send")
        .navigationBarTitleDisplayMode(.large)
    }
}
