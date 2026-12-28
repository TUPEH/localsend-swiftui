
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

            Divider()

            if viewModel.selectedFiles.isEmpty {
                ContentUnavailableView(
                    "No Files Selected",
                    systemImage: "doc",
                    description: Text("Selected files will appear here.")
                )
            } else {
                List {
                    ForEach(viewModel.selectedFiles) { file in
                        HStack {
                            Image(systemName: "doc")
                                .foregroundStyle(.secondary)

                            VStack(alignment: .leading) {
                                Text(file.name)
                                    .font(.body)

                                Text("\(file.size) bytes")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .padding()
        .navigationTitle("Send")
        .navigationBarTitleDisplayMode(.large)
    }
}
