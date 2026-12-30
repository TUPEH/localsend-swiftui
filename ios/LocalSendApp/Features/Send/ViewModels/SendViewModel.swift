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
        selectedDevice != nil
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
            size: Int64(values.fileSize ?? 0)
        )

        add(file)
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
            guard let bookmarkData = selectedFiles[index].bookmarkData else {
                continue
            }

            do {
                let result = try resolveURL(
                    from: bookmarkData
                )

                selectedFiles[index].url = result.url

                if result.isStale {
                    let hasAccess = result.url
                        .startAccessingSecurityScopedResource()

                    defer {
                        if hasAccess {
                            result.url.stopAccessingSecurityScopedResource()
                        }
                    }

                    let refreshedBookmark = try result.url.bookmarkData(
                        options: .minimalBookmark,
                        includingResourceValuesForKeys: nil,
                        relativeTo: nil
                    )

                    selectedFiles[index].bookmarkData = refreshedBookmark
                }
            } catch {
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