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

        let values = try url.resourceValues(
            forKeys: [.fileSizeKey]
        )

        let file = SelectedFile(
            url: url,
            name: url.lastPathComponent,
            size: Int64(values.fileSize ?? 0)
        )

        add(file)
    }

    func remove(id: UUID) {
        selectedFiles.removeAll { $0.id == id }
    }
}