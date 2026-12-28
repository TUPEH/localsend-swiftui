import SwiftUI

struct SendView: View {
    @State private var viewModel = SendViewModel()

    var body: some View {
        VStack(spacing: 16) {
            Text("Selected Files")
                .font(.headline)

            Text("Files: \(viewModel.selectedCount)")

            Text("Total Size: \(viewModel.totalSize) bytes")
                .foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle("Send")
        .navigationBarTitleDisplayMode(.large)
    }
}