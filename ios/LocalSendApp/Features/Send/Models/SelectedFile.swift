import Foundation

struct SelectedFile: Identifiable {
    let id: UUID
    let name: String
    let size: Int64

    init(
        id: UUID = UUID(),
        name: String,
        size: Int64
    ) {
        self.id = id
        self.name = name
        self.size = size
    }
}