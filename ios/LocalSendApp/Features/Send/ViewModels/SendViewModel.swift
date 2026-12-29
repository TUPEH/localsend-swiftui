import Foundation
import Observation

@Observable
@MainActor
final class SendViewModel {
    var selectedFiles: [SelectedFile] = []

    var selectedCount: Int {
        selectedFiles.count
    }

    var totalSize: Int64 {
        selectedFiles.reduce(0) { $0 + $1.size }
    }

    func add(_ file: SelectedFile) {
        selectedFiles.append(file)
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
    }
}