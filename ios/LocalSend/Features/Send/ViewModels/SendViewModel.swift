import Foundation
import Observation

@Observable
@MainActor
final class SendViewModel {

    private var legacyStore: SelectedFileStore?
    private var sendItemStore: SendItemStore?

    /// Unified queue for all outgoing content.
    var sendItems: [SendItem] = []

    /// Compatibility view for the existing Send UI.
    var selectedFiles: [SelectedFile] {
        sendItems.compactMap { item in
            if case .file(let file) = item.content {
                return file
            }
            return nil
        }
    }

    var storageError: String?
    var fileRestoreError: String?
    var transferState: TransferState = .idle

    var discoveredDevices: [DiscoveredDevice] = []
    var selectedDevice: DiscoveredDevice?

    var canSend: Bool {
        !sendItems.isEmpty &&
        selectedDevice != nil &&
        sendItems.allSatisfy { item in
            if case .file(let file) = item.content {
                return file.availability == .available
            }
            return true
        }
    }

    var selectedCount: Int {
        sendItems.count
    }

    var totalSize: Int64 {
        sendItems.reduce(0) { $0 + $1.size }
    }

    init() {
        do {
            let legacy = try SelectedFileStore()
            let unified = try SendItemStore()

            legacyStore = legacy
            sendItemStore = unified

            if unified.exists {
                // Load the unified queue.
                sendItems = try unified.load()
            } else {
                // Migrate existing files without changing their IDs.
                let oldFiles = try legacy.load()

                sendItems = oldFiles.map { file in
                    SendItem(
                        id: file.id,
                        content: .file(file)
                    )
                }

                try unified.save(sendItems)
            }

            restoreFiles()

        } catch {
            storageError = error.localizedDescription
        }
    }

    // MARK: - Device selection

    func selectDevice(_ device: DiscoveredDevice) {
        selectedDevice = device
    }

    // MARK: - Adding content

    func add(_ file: SelectedFile) {
        guard !containsFile(at: file.url) else {
            return
        }

        sendItems.append(
            SendItem(
                id: file.id,
                content: .file(file)
            )
        )

        saveChanges()
    }

    func add(url: URL) throws {
        guard !containsFile(at: url) else {
            return
        }

        let hasAccess = url.startAccessingSecurityScopedResource()

        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let bookmarkData = try url.bookmarkData(
            options: .minimalBookmark,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )

        let values = try url.resourceValues(
            forKeys: [.fileSizeKey]
        )

        let file = SelectedFile(
            url: url,
            bookmarkData: bookmarkData,
            name: url.lastPathComponent,
            size: Int64(values.fileSize ?? 0),
            availability: .available
        )

        add(file)
    }

    func addText(_ value: String) {
        guard !value.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            return
        }

        sendItems.append(
            SendItem(content: .text(value))
        )

        saveChanges()
    }

    func addClipboardText(_ value: String) {
        guard !value.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            return
        }

        sendItems.append(
            SendItem(content: .clipboardText(value))
        )

        saveChanges()
    }

    func addImage(url: URL) throws {
        guard !containsFile(at: url) else {
            return
        }

        let hasAccess = url.startAccessingSecurityScopedResource()

        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let bookmarkData = try url.bookmarkData(
            options: .minimalBookmark,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )

        let values = try url.resourceValues(
            forKeys: [.fileSizeKey]
        )

        let media = StoredMedia(
            url: url,
            bookmarkData: bookmarkData,
            name: url.lastPathComponent,
            size: Int64(values.fileSize ?? 0)
        )

        sendItems.append(
            SendItem(content: .image(media))
        )

        saveChanges()
    }

    func addFolder(url: URL) throws {
        guard !containsFile(at: url) else {
            return
        }

        let hasAccess = url.startAccessingSecurityScopedResource()

        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let bookmarkData = try url.bookmarkData(
            options: .minimalBookmark,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )

        let folder = SelectedFolder(
            url: url,
            bookmarkData: bookmarkData,
            name: url.lastPathComponent
        )

        sendItems.append(
            SendItem(content: .folder(folder))
        )

        saveChanges()
    }

    // MARK: - Removing content

    func remove(id: UUID) {
        sendItems.removeAll { $0.id == id }
        saveChanges()
    }

    // MARK: - File restoration

    private func containsFile(at url: URL?) -> Bool {
        guard let url else {
            return false
        }

        let targetPath = url.standardizedFileURL.path

        for item in sendItems {
            let savedURL: URL?
            let bookmarkData: Data?

            switch item.content {
            case .file(let file):
                savedURL = file.url
                bookmarkData = file.bookmarkData

            case .image(let media), .clipboardImage(let media):
                savedURL = media.url
                bookmarkData = media.bookmarkData

            case .folder(let folder):
                savedURL = folder.url
                bookmarkData = folder.bookmarkData

            case .text, .clipboardText:
                continue
            }

            if let bookmarkData,
               let resolvedURL = try? resolveURL(
                   from: bookmarkData
               ).url,
               resolvedURL.standardizedFileURL.path == targetPath {
                return true
            }

            if let savedURL,
               savedURL.standardizedFileURL.path == targetPath {
                return true
            }
        }

        return false
    }

    func resolveURL(
        from bookmarkData: Data
    ) throws -> (url: URL, isStale: Bool) {
        var isStale = false

        let url = try URL(
            resolvingBookmarkData: bookmarkData,
            options: [],
            relativeTo: nil,
            bookmarkDataIsStale: &isStale
        )

        return (url, isStale)
    }

    func restoreFiles() {
        fileRestoreError = nil

        var errors: [String] = []

        for index in sendItems.indices {
            guard case .file = sendItems[index].content else {
                continue
            }

            do {
                try restoreFile(at: index)
            } catch {
                guard case .file(var file) = sendItems[index].content else {
                    continue
                }

                file.availability = .unavailable(
                    error.localizedDescription
                )

                sendItems[index].content = .file(file)

                errors.append(
                    "\(file.name): \(error.localizedDescription)"
                )
            }
        }

        if !errors.isEmpty {
            fileRestoreError = errors.joined(
                separator: "\n\n"
            )
        }

        saveChanges()
    }

    private func restoreFile(at index: Int) throws {
        guard case .file(var file) = sendItems[index].content else {
            return
        }

        let fileURL: URL
        var isStale = false

        if let bookmarkData = file.bookmarkData {
            let result = try resolveURL(
                from: bookmarkData
            )

            fileURL = result.url
            isStale = result.isStale

        } else if let existingURL = file.url {
            fileURL = existingURL

        } else {
            throw CocoaError(.fileReadNoSuchFile)
        }

        let hasAccess = fileURL.startAccessingSecurityScopedResource()

        defer {
            if hasAccess {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        file.url = fileURL

        let isReachable = try fileURL.checkResourceIsReachable()

        guard isReachable else {
            throw CocoaError(.fileReadNoSuchFile)
        }

        if isStale {
            file.bookmarkData = try fileURL.bookmarkData(
                options: .minimalBookmark,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
        }

        file.availability = .available
        sendItems[index].content = .file(file)
    }

    // MARK: - Persistence

    private func saveChanges() {
        do {
            try sendItemStore?.save(sendItems)

            // Keep the legacy file store compatible with the current app.
            try legacyStore?.save(selectedFiles)

            storageError = nil

        } catch {
            storageError = error.localizedDescription
        }
    }

    // MARK: - Transfer

    func prepareToSend() {
        guard canSend else {
            return
        }

        transferState = .preparing
    }
}