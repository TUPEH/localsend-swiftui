import Foundation

struct SelectedFile: Identifiable, Codable {
    let id: UUID
    var url: URL?
    var bookmarkData: Data?
    var name: String
    var size: Int64

    init(
        id: UUID = UUID(),
        url: URL? = nil,
        bookmarkData: Data? = nil,
        name: String,
        size: Int64
    ) {
        self.id = id
        self.url = url
        self.bookmarkData = bookmarkData
        self.name = name
        self.size = size
    }
}