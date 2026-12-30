import Foundation
import Observation

@Observable
@MainActor
final class SendViewModel {
    private let store: SelectedFileStore?

    var selectedFiles: [SelectedFile] = []
    var storageError: String?
    var fileRestoreError: String?

    var transferState: TransferState = .idle

    var discoveredDevices: [DiscoveredDevice] = []
    var selectedDevice: DiscoveredDevice?

    var canSend: Bool {
        !selectedFiles.isEmpty &&
        selectedDevice != nil &&
        selectedFiles.allSatisfy {
            $0.availability == .available
        }
    }

    func selectDevice(_ device: DiscoveredDevice) {
        selectedDevice = device
    }

    var selectedCount: Int {
        selectedFiles.count
    }

    var totalSize: Int64 {
        selectedFiles.reduce(0) { $0 + $1.size }
    }

    init() {
        do {
            let store = try SelectedFileStore()
            self.store = store

            do {
                selectedFiles = try store.load()
                restoreFiles()
            } catch {
                storageError = error.localizedDescription
            }
        } catch {
            self.store = nil
            storageError = error.localizedDescription
        }
    }

    func add(_ file: SelectedFile) {
        selectedFiles.append(file)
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

    private func containsFile(at url: URL) -> Bool {
        let targetPath = url.standardizedFileURL.path

        for file in selectedFiles {
            var existingURL: URL?

            if let savedURL = file.url {
                if (try? savedURL.checkResourceIsReachable()) == true {
                    existingURL = savedURL
                }
            }

            if existingURL == nil,
               let bookmarkData = file.bookmarkData {
                existingURL = try? resolveURL(
                    from: bookmarkData
                ).url
            }

            if existingURL == nil {
                existingURL = file.url
            }

            guard let existingURL else {
                continue
            }

            if existingURL.standardizedFileURL.path == targetPath {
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

    func remove(id: UUID) {
        selectedFiles.removeAll { $0.id == id }
        saveChanges()
    }

    func restoreFiles() {
        fileRestoreError = nil

        var errors: [String] = []

        for index in selectedFiles.indices {
            do {
                try restoreFile(at: index)
            } catch {
                selectedFiles[index].availability = .unavailable(
                    error.localizedDescription
                )

                errors.append(
                    "\(selectedFiles[index].name): \(error.localizedDescription)"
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
        let fileURL: URL
        var isStale = false

        if let bookmarkData = selectedFiles[index].bookmarkData {
            let result = try resolveURL(
                from: bookmarkData
            )

            fileURL = result.url
            isStale = result.isStale
        } else if let existingURL = selectedFiles[index].url {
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

        selectedFiles[index].url = fileURL

        let isReachable = try fileURL.checkResourceIsReachable()

        guard isReachable else {
            throw CocoaError(.fileReadNoSuchFile)
        }

        if isStale {
            let refreshedBookmark = try fileURL.bookmarkData(
                options: .minimalBookmark,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )

            selectedFiles[index].bookmarkData = refreshedBookmark
        }

        selectedFiles[index].availability = .available
    }

    private func saveChanges() {
        guard let store else {
            return
        }

        do {
            try store.save(selectedFiles)
            storageError = nil
        } catch {
            storageError = error.localizedDescription
        }
    }

    func prepareToSend() {
        guard canSend else {
            return
        }

        transferState = .preparing
    }
}