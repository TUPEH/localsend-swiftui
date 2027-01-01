import Foundation

final class SelectedFileStore {
    private let fileURL: URL

    init() throws {
        guard let directory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first else {
            throw CocoaError(.fileNoSuchFile)
        }

        fileURL = directory.appendingPathComponent(
            "selected-files.json",
            isDirectory: false
        )
    }

    func save(_ files: [SelectedFile]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(files)

        try data.write(
            to: fileURL,
            options: [.atomic, .completeFileProtectionUnlessOpen]
        )
    }

    func load() throws -> [SelectedFile] {
        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            return []
        }

        let data = try Data(
            contentsOf: fileURL,
            options: [.mappedIfSafe]
        )

        let decoder = JSONDecoder()

        return try decoder.decode(
            [SelectedFile].self,
            from: data
        )
    }
}