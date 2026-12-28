import Foundation

struct SelectedFile: Identifiable {
    let id: UUID
    let url: URL?
    let name: String
    let size: Int64

    init(
        id: UUID = UUID(),
        url: URL? = nil,
        name: String,
        size: Int64
    ) {
        self.id = id
        self.url = url
        self.name = name
        self.size = size
    }
}