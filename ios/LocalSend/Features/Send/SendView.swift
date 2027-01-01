import SwiftUI
import UniformTypeIdentifiers

struct SendView: View {
    @State private var viewModel = SendViewModel()
    @State private var isImporterPresented = false
    @State private var importError: String?
    @State private var activeError: ActiveError?

    private enum ActiveError: Identifiable {
        case importFile(String)
        case storage(String)
        case restore(String)

        var id: String {
            switch self {
            case .importFile:
                return "import"
            case .storage:
                return "storage"
            case .restore:
                return "restore"
            }
        }

        var title: String {
            switch self {
            case .importFile:
                return "Unable to Import File"
            case .storage:
                return "Storage Error"
            case .restore:
                return "Unable to Restore File"
            }
        }

        var message: String {
            switch self {
            case .importFile(let message),
                 .storage(let message),
                 .restore(let message):
                return message
            }
        }
    }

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

            Button {
                viewModel.prepareToSend()
            } label: {
                Label("Send Files", systemImage: "paperplane.fill")
            }
            .disabled(!viewModel.canSend)
            
            TransferStatusView(
                state: viewModel.transferState
            )

            DeviceSelectionView(
                devices: viewModel.discoveredDevices,
                selectedDevice: viewModel.selectedDevice,
                onSelect: { device in
                    viewModel.selectDevice(device)
                }
            )

            Divider()

            if viewModel.selectedFiles.isEmpty {
                ContentUnavailableView(
                    "No Files Selected",
                    systemImage: "doc",
                    description: Text(
                        "Selected files will appear here."
                    )
                )
            } else {
                if viewModel.selectedFiles.contains(where: {
                    if case .unavailable = $0.availability {
                        return true
                    }
                    return false
                }) {
                    Label {
                        Text(
                            "Some files are unavailable. Remove or reselect them before sending."
                        )
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill")
                    }
                    .font(.caption)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                List {
                    ForEach(viewModel.selectedFiles) { file in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: fileIcon(for: file))
                                .foregroundStyle(fileColor(for: file))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(file.name)
                                    .font(.body)

                                Text("\(file.size) bytes")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                availabilityView(for: file)
                            }

                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 4)
                        .swipeActions(
                            edge: .trailing,
                            allowsFullSwipe: true
                        ) {
                            Button(role: .destructive) {
                                viewModel.remove(id: file.id)
                            } label: {
                                Label(
                                    "Delete",
                                    systemImage: "trash"
                                )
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
                var errors: [String] = []

                for url in urls {
                    do {
                        try viewModel.add(url: url)
                    } catch {
                        errors.append(
                            "\(url.lastPathComponent): \(error.localizedDescription)"
                        )
                    }
                }

                if !errors.isEmpty {
                    importError = errors.joined(
                        separator: "\n\n"
                    )
                }

            case .failure(let error):
                importError = error.localizedDescription
            }
        }
        .onChange(of: importError) {
            if let importError {
                activeError = .importFile(importError)
            }
        }
        .onChange(of: viewModel.storageError) {
            if let error = viewModel.storageError {
                activeError = .storage(error)
            }
        }
        .onChange(of: viewModel.fileRestoreError) {
            if let error = viewModel.fileRestoreError {
                activeError = .restore(error)
            }
        }
        .onAppear {
            if let error = viewModel.storageError {
                activeError = .storage(error)
            } else if let error = viewModel.fileRestoreError {
                activeError = .restore(error)
            }
        }
        .alert(item: $activeError) { error in
            Alert(
                title: Text(error.title),
                message: Text(error.message),
                dismissButton: .default(Text("OK")) {
                    clearError(for: error)
                }
            )
        }
    }

    @ViewBuilder
    private func availabilityView(
        for file: SelectedFile
    ) -> some View {
        switch file.availability {
        case .available:
            Label(
                "Available",
                systemImage: "checkmark.circle.fill"
            )
            .font(.caption)
            .foregroundStyle(.green)

        case .unknown:
            Label(
                "Availability not verified",
                systemImage: "questionmark.circle.fill"
            )
            .font(.caption)
            .foregroundStyle(.orange)

        case .unavailable(let reason):
            VStack(alignment: .leading, spacing: 2) {
                Label(
                    "File unavailable",
                    systemImage: "exclamationmark.circle.fill"
                )
                .font(.caption)
                .foregroundStyle(.red)

                Text(reason)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func fileIcon(for file: SelectedFile) -> String {
        switch file.availability {
        case .available:
            return "doc"
        case .unknown:
            return "doc.questionmark"
        case .unavailable:
            return "doc.badge.exclamationmark"
        }
    }

    private func fileColor(for file: SelectedFile) -> Color {
        switch file.availability {
        case .available:
            return .secondary
        case .unknown:
            return .orange
        case .unavailable:
            return .red
        }
    }

    private func clearError(for error: ActiveError) {
        switch error {
        case .importFile:
            importError = nil

        case .storage:
            viewModel.storageError = nil

        case .restore:
            viewModel.fileRestoreError = nil
        }

        activeError = nil
    }
}
