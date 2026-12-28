
import SwiftUI
import UniformTypeIdentifiers

struct SendView: View {
    @State private var viewModel = SendViewModel()
    @State private var isImporterPresented = false
    @State private var importError: String?

    var body: some View {
        VStack(spacing: 16) {
            Text("Selected Files")
                .font(.headline)

            Text("Files: \(viewModel.selectedCount)")

            Text("Total Size: \(viewModel.totalSize) bytes")
                .foregroundStyle(.secondary)

            Button {
                isImporterPresented = true
            } label: {
                Label("Select Files", systemImage: "plus")
            }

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
                        .swipeActions(
                            edge: .trailing,
                            allowsFullSwipe: true
                        ) {
                            Button(role: .destructive) {
                                viewModel.remove(id: file.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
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
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                for url in urls {
                    do {
                        try viewModel.add(url: url)
                    } catch {
                        importError = error.localizedDescription
                    }
                }

            case .failure(let error):
                importError = error.localizedDescription
            }
        }
        .alert(
            "Unable to Import File",
            isPresented: Binding(
                get: { importError != nil },
                set: { if !$0 { importError = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                importError = nil
            }
        } message: {
            Text(importError ?? "Unknown error")
        }
    }
}
