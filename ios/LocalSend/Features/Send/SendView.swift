
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum SendMode: String, CaseIterable, Identifiable {
    case image = "Image"
    case text = "Text"
    case clipboard = "Clipboard"
    case file = "File"
    case folder = "Folder"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .image: return "photo.on.rectangle"
        case .text: return "text.alignleft"
        case .clipboard: return "doc.on.clipboard"
        case .file: return "doc.fill"
        case .folder: return "folder.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .image: return "Photos and videos"
        case .text: return "Share a message"
        case .clipboard: return "Pasteboard content"
        case .file: return "Choose documents"
        case .folder: return "Choose a folder"
        }
    }
}

struct SendView: View {
    @State private var viewModel = SendViewModel()
    @State private var selectedMode: SendMode = .file
    @State private var message = ""
    @State private var showDevicePicker = false
    @State private var isImporterPresented = false
    @State private var importMode: SendMode = .file
    @State private var activeError: ActiveError?

    private enum ActiveError: Identifiable {
        case importContent(String)
        case storage(String)
        case restore(String)

        var id: String {
            switch self {
            case .importContent: return "import"
            case .storage: return "storage"
            case .restore: return "restore"
            }
        }

        var title: String {
            switch self {
            case .importContent: return "Unable to Add Content"
            case .storage: return "Storage Error"
            case .restore: return "Unable to Restore Content"
            }
        }

        var message: String {
            switch self {
            case .importContent(let message),
                 .storage(let message),
                 .restore(let message):
                return message
            }
        }
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var importerContentTypes: [UTType] {
        switch importMode {
        case .image:
            return [.image]
        case .folder:
            return [.folder]
        case .file:
            return [.item]
        case .text, .clipboard:
            return [.item]
        }
    }

    private var canStartSend: Bool {
        if selectedMode == .text {
            return !message.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty && viewModel.selectedDevice != nil
        }

        return viewModel.canSend
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Send")
                            .font(.largeTitle.bold())

                        Text("Share files with devices nearby.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Transfer modes
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(SendMode.allCases) { mode in
                            modeCard(mode)
                        }
                    }

                    // Text editor
                    if selectedMode == .text {
                        VStack(alignment: .leading, spacing: 12) {
                            sectionTitle("Your message")

                            TextEditor(text: $message)
                                .frame(height: 120)
                                .padding(8)
                                .scrollContentBackground(.hidden)
                                .background(
                                    Color(uiColor: .secondarySystemBackground),
                                    in: RoundedRectangle(cornerRadius: 18)
                                )
                        }
                    }

                    // Device selection
                    VStack(alignment: .leading, spacing: 14) {
                        sectionTitle("Send to")

                        Button {
                            showDevicePicker = true
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "iphone.gen3")
                                    .font(.title2)
                                    .foregroundStyle(.blue)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        .blue.opacity(0.12),
                                        in: RoundedRectangle(cornerRadius: 14)
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(
                                        viewModel.selectedDevice?.alias
                                        ?? "No device selected"
                                    )
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                    Text("Tap to select a device")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(16)
                            .background(
                                .regularMaterial,
                                in: RoundedRectangle(cornerRadius: 22)
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // Selected items
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            sectionTitle("Selected items")
                            Spacer()

                            Text("\(viewModel.sendItems.count) items")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if viewModel.sendItems.isEmpty {
                            HStack(spacing: 12) {
                                Image(systemName: "tray")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Nothing selected yet")
                                        .font(.subheadline.weight(.medium))

                                    Text("Choose something to get started.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                Color(uiColor: .secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 20)
                            )
                        } else {
                            VStack(spacing: 10) {
                                ForEach(viewModel.sendItems) { item in
                                    HStack(spacing: 12) {
                                        Image(systemName: itemIcon(item))
                                            .font(.title2)
                                            .foregroundStyle(.blue)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(item.displayName)
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(.primary)

                                            Text(itemDescription(item))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Button {
                                            viewModel.remove(id: item.id)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.secondary)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(18)
                                    .frame(
                                        maxWidth: .infinity,
                                        alignment: .leading
                                    )
                                    .background(
                                        Color(uiColor: .secondarySystemBackground),
                                        in: RoundedRectangle(cornerRadius: 20)
                                    )
                                }
                            }
                        }

                        TransferStatusView(state: viewModel.transferState)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 20)
            }
            .background(Color(uiColor: .systemBackground))
            .safeAreaInset(edge: .bottom) {
                sendButton
            }
            .confirmationDialog(
                "Select a device",
                isPresented: $showDevicePicker,
                titleVisibility: .visible
            ) {
                if viewModel.discoveredDevices.isEmpty {
                    Button("No devices found") {}
                        .disabled(true)
                } else {
                    ForEach(viewModel.discoveredDevices) { device in
                        Button(device.alias) {
                            viewModel.selectDevice(device)
                        }
                    }
                }

                Button("Cancel", role: .cancel) {}
            }
            .fileImporter(
                isPresented: $isImporterPresented,
                allowedContentTypes: importerContentTypes,
                allowsMultipleSelection: importMode != .folder
            ) { result in
                handleImport(result)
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
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
    }

    private func modeCard(_ mode: SendMode) -> some View {
        let isSelected = selectedMode == mode

        return Button {
            withAnimation(.snappy(duration: 0.25)) {
                selectedMode = mode
            }

            switch mode {
            case .image, .file, .folder:
                importMode = mode
                isImporterPresented = true

            case .text:
                break

            case .clipboard:
                if let clipboardText = UIPasteboard.general.string,
                   !clipboardText.trimmingCharacters(
                       in: .whitespacesAndNewlines
                   ).isEmpty {
                    viewModel.addClipboardText(clipboardText)
                } else {
                    activeError = .importContent(
                        "No text content was found in the clipboard."
                    )
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: mode.icon)
                        .font(.title2)
                        .foregroundStyle(
                            isSelected ? .blue : .primary
                        )

                    Spacer()

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.blue)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.rawValue)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(mode.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(16)
            .frame(
                maxWidth: .infinity,
                minHeight: 104,
                alignment: .leading
            )
            .background(
                isSelected
                ? Color.blue.opacity(0.10)
                : Color(uiColor: .secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 20)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(
                        isSelected
                        ? Color.blue.opacity(0.7)
                        : .clear,
                        lineWidth: 1.5
                    )
            }
        }
        .buttonStyle(.plain)
    }

    private var sendButton: some View {
        Button {
            if selectedMode == .text {
                viewModel.addText(message)
            }

            viewModel.prepareToSend()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "paperplane.fill")

                Text("Send Files")
                    .fontWeight(.semibold)
            }
            .font(.body)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                .blue.gradient,
                in: Capsule()
            )
        }
        .disabled(!canStartSend)
        .opacity(canStartSend ? 1 : 0.5)
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            var errors: [String] = []

            for url in urls {
                do {
                    switch importMode {
                    case .image:
                        try viewModel.addImage(url: url)

                    case .file:
                        try viewModel.add(url: url)

                    case .folder:
                        try viewModel.addFolder(url: url)

                    case .text, .clipboard:
                        break
                    }
                } catch {
                    errors.append(
                        "\(url.lastPathComponent): \(error.localizedDescription)"
                    )
                }
            }

            if !errors.isEmpty {
                activeError = .importContent(
                    errors.joined(separator: "\n\n")
                )
            }

        case .failure(let error):
            activeError = .importContent(
                error.localizedDescription
            )
        }
    }

    private func itemIcon(_ item: SendItem) -> String {
        switch item.kind {
        case .image:
            return "photo"
        case .text:
            return "text.alignleft"
        case .clipboard:
            return "doc.on.clipboard"
        case .file:
            return "doc.fill"
        case .folder:
            return "folder.fill"
        }
    }

    private func itemDescription(_ item: SendItem) -> String {
        if item.kind == .folder {
            return "Folder"
        }

        return ByteCountFormatter.string(
            fromByteCount: item.size,
            countStyle: .file
        )
    }

    private func clearError(for error: ActiveError) {
        switch error {
        case .importContent:
            break

        case .storage:
            viewModel.storageError = nil

        case .restore:
            viewModel.fileRestoreError = nil
        }

        activeError = nil
    }
}