import Foundation

enum LibraryPersistenceFile: String {
    case customBooks = "custom_books.json"
    case starredWords = "starred_words.json"
}

/// Small JSON file store for user-created books, lists and starred words.
///
/// The bundled vocabulary stays read-only inside the app bundle; everything the
/// user creates or marks lives in Application Support so it survives launches
/// and app updates.
struct LibraryPersistence {
    private let directory: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager

        let baseDirectory = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory

        directory = baseDirectory.appendingPathComponent("Vocaber", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    func load<T: Decodable>(_ type: T.Type, from file: LibraryPersistenceFile) -> T? {
        let url = directory.appendingPathComponent(file.rawValue)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    func save<T: Encodable>(_ value: T, to file: LibraryPersistenceFile) {
        let url = directory.appendingPathComponent(file.rawValue)
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
