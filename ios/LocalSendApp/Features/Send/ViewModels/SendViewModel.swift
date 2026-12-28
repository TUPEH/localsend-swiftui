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

    func remove(id: UUID) {
        selectedFiles.removeAll { $0.id == id }
    }
}