import Foundation

/// The kind of content that can be added to the send queue.
enum SendItemKind: String, Codable {
    case image
    case text
    case clipboard
    case file
    case folder
}

/// A locally stored image or clipboard image.
struct StoredMedia: Codable, Equatable {
    var url: URL
    var bookmarkData: Data?
    var name: String
    var size: Int64
}

/// A selected folder.
struct SelectedFolder: Codable, Equatable {
    var url: URL
    var bookmarkData: Data?
    var name: String
}

/// The actual content represented by a send item.
enum SendItemContent: Codable {
    case image(StoredMedia)
    case text(String)
    case clipboardText(String)
    case clipboardImage(StoredMedia)
    case file(SelectedFile)
    case folder(SelectedFolder)
}

/// Unified model for all outgoing content.
struct SendItem: Identifiable, Codable {
    let id: UUID
    var content: SendItemContent

    var kind: SendItemKind {
        switch content {
        case .image:
            return .image
        case .text:
            return .text
        case .clipboardText, .clipboardImage:
            return .clipboard
        case .file:
            return .file
        case .folder:
            return .folder
        }
    }

    var displayName: String {
        switch content {
        case .image(let media):
            return media.name
        case .text:
            return "Text"
        case .clipboardText:
            return "Clipboard Text"
        case .clipboardImage(let media):
            return media.name
        case .file(let file):
            return file.name
        case .folder(let folder):
            return folder.name
        }
    }

    var size: Int64 {
        switch content {
        case .image(let media), .clipboardImage(let media):
            return media.size
        case .text(let value), .clipboardText(let value):
            return Int64(value.lengthOfBytes(using: .utf8))
        case .file(let file):
            return file.size
        case .folder:
            return 0
        }
    }

    init(
        id: UUID = UUID(),
        content: SendItemContent
    ) {
        self.id = id
        self.content = content
    }
}