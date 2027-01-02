import Foundation
import Observation

@Observable
@MainActor
final class SendViewModel {

    private var legacyStore: SelectedFileStore?
    private var sendItemStore: SendItemStore?

    /// IDs of items whose external URLs could not be restored.
    private var unavailableItemIDs: Set<UUID> = []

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
        unavailableItemIDs.isEmpty &&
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
                sendItems = try unified.load()
            } else {
                let oldFiles = try legacy.load()

                sendItems = oldFiles.map { file in
                    SendItem(
                        id: file.id,
                        content: .file(file)
                    )
                }

                try unified.save(sendItems)
            }

            restoreItems()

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
        unavailableItemIDs.remove(id)
        saveChanges()
    }

    // MARK: - URL restoration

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

    private func restoreURL(
        bookmarkData: Data?,
        existingURL: URL?
    ) throws -> (url: URL, bookmarkData: Data) {

        let url: URL
        var isStale = false

        if let bookmarkData {
            let result = try resolveURL(from: bookmarkData)
            url = result.url
            isStale = result.isStale

        } else if let existingURL {
            url = existingURL

        } else {
            throw CocoaError(.fileReadNoSuchFile)
        }

        let hasAccess = url.startAccessingSecurityScopedResource()

        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard try url.checkResourceIsReachable() else {
            throw CocoaError(.fileReadNoSuchFile)
        }

        let updatedBookmark: Data

        if isStale || bookmarkData == nil {
            updatedBookmark = try url.bookmarkData(
                options: .minimalBookmark,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
        } else {
            updatedBookmark = bookmarkData!
        }

        return (url, updatedBookmark)
    }

    func restoreItems() {
        fileRestoreError = nil
        unavailableItemIDs.removeAll()

        var errors: [String] = []

        for index in sendItems.indices {
            let itemID = sendItems[index].id
            let itemName = sendItems[index].displayName

            do {
                switch sendItems[index].content {

                case .file(var file):
                    let restored = try restoreURL(
                        bookmarkData: file.bookmarkData,
                        existingURL: file.url
                    )

                    file.url = restored.url
                    file.bookmarkData = restored.bookmarkData
                    file.availability = .available

                    sendItems[index].content = .file(file)

                case .image(var media):
                    let restored = try restoreURL(
                        bookmarkData: media.bookmarkData,
                        existingURL: media.url
                    )

                    media.url = restored.url
                    media.bookmarkData = restored.bookmarkData

                    sendItems[index].content = .image(media)

                case .clipboardImage(var media):
                    let restored = try restoreURL(
                        bookmarkData: media.bookmarkData,
                        existingURL: media.url
                    )

                    media.url = restored.url
                    media.bookmarkData = restored.bookmarkData

                    sendItems[index].content = .clipboardImage(media)

                case .folder(var folder):
                    let restored = try restoreURL(
                        bookmarkData: folder.bookmarkData,
                        existingURL: folder.url
                    )

                    folder.url = restored.url
                    folder.bookmarkData = restored.bookmarkData

                    sendItems[index].content = .folder(folder)

                case .text, .clipboardText:
                    break
                }

            } catch {
                unavailableItemIDs.insert(itemID)

                if case .file(var file) = sendItems[index].content {
                    file.availability = .unavailable(
                        error.localizedDescription
                    )
                    sendItems[index].content = .file(file)
                }

                errors.append(
                    "\(itemName): \(error.localizedDescription)"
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

    // MARK: - Persistence

    private func saveChanges() {
        do {
            try sendItemStore?.save(sendItems)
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