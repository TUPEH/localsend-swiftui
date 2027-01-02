import Foundation

final class SendItemStore {

    private let fileURL: URL

    init() throws {
        guard let directory = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw CocoaError(.fileNoSuchFile)
        }

        let storageDirectory = directory.appendingPathComponent(
            "SendQueue",
            isDirectory: true
        )

        try FileManager.default.createDirectory(
            at: storageDirectory,
            withIntermediateDirectories: true
        )

        fileURL = storageDirectory.appendingPathComponent(
            "send-items.json",
            isDirectory: false
        )
    }

    var exists: Bool {
        FileManager.default.fileExists(
            atPath: fileURL.path
        )
    }

    func save(_ items: [SendItem]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(items)

        try data.write(
            to: fileURL,
            options: [.atomic, .completeFileProtectionUnlessOpen]
        )
    }

    func load() throws -> [SendItem] {
        guard exists else {
            return []
        }

        let data = try Data(
            contentsOf: fileURL,
            options: [.mappedIfSafe]
        )

        let decoder = JSONDecoder()

        return try decoder.decode(
            [SendItem].self,
            from: data
        )
    }
}