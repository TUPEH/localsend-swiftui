
import Foundation

enum FileAvailability: Codable, Equatable {
    case unknown
    case available
    case unavailable(String)
}

struct SelectedFile: Identifiable, Codable {
    let id: UUID
    var url: URL?
    var bookmarkData: Data?
    var name: String
    var size: Int64
    var availability: FileAvailability

    init(
        id: UUID = UUID(),
        url: URL? = nil,
        bookmarkData: Data? = nil,
        name: String,
        size: Int64,
        availability: FileAvailability = .unknown
    ) {
        self.id = id
        self.url = url
        self.bookmarkData = bookmarkData
        self.name = name
        self.size = size
        self.availability = availability
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case url
        case bookmarkData
        case name
        case size
        case availability
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        id = try container.decode(UUID.self, forKey: .id)
        url = try container.decodeIfPresent(URL.self, forKey: .url)
        bookmarkData = try container.decodeIfPresent(
            Data.self,
            forKey: .bookmarkData
        )
        name = try container.decode(String.self, forKey: .name)
        size = try container.decode(Int64.self, forKey: .size)

        availability = try container.decodeIfPresent(
            FileAvailability.self,
            forKey: .availability
        ) ?? .unknown
    }
}
