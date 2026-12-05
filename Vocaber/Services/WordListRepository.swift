import Foundation

/// The app-facing "port" for asking which lists are available.
///
/// The bundled implementation discovers `data/List*.json` at runtime, so adding a
/// new list is just dropping a file into `data/` (and its audio into `audio/`).
protocol WordListProviding {
    func fetchLists() throws -> [WordList]
}

enum WordListRepositoryError: LocalizedError {
    case dataDirectoryMissing
    case noListsFound
    case unreadableList(fileName: String, underlying: Error)

    var errorDescription: String? {
        switch self {
        case .dataDirectoryMissing:
            return "找不到内置的 data 目录。请确认 data 文件夹已加入 App 资源。"
        case .noListsFound:
            return "data 目录里没有找到词表。请放入 List01.json 这样的文件后重新构建。"
        case let .unreadableList(fileName, underlying):
            return "无法读取 \(fileName)：\(underlying.localizedDescription)"
        }
    }
}

struct BundledWordListRepository: WordListProviding {
    private let bundle: Bundle
    private let fileManager: FileManager

    init(bundle: Bundle = .main, fileManager: FileManager = .default) {
        self.bundle = bundle
        self.fileManager = fileManager
    }

    func fetchLists() throws -> [WordList] {
        guard let resourceURL = bundle.resourceURL else {
            throw WordListRepositoryError.dataDirectoryMissing
        }

        let dataURL = resourceURL.appendingPathComponent("data", isDirectory: true)
        guard fileManager.fileExists(atPath: dataURL.path) else {
            throw WordListRepositoryError.dataDirectoryMissing
        }

        let decoder = JSONDecoder()
        let listFiles = try listFileURLs(in: dataURL)

        if !listFiles.isEmpty {
            return try listFiles.map { url in
                do {
                    let file = try decoder.decode(WordListFile.self, from: Data(contentsOf: url))
                    return file.wordList
                } catch {
                    throw WordListRepositoryError.unreadableList(
                        fileName: url.lastPathComponent,
                        underlying: error
                    )
                }
            }
        }

        // Fallback for a bundle that only contains the aggregate export.
        let aggregateURL = dataURL.appendingPathComponent("toefl_advanced.json")
        if fileManager.fileExists(atPath: aggregateURL.path) {
            let book = try decoder.decode(VocabularyBookFile.self, from: Data(contentsOf: aggregateURL))
            if !book.lists.isEmpty {
                return book.lists.sorted { $0.id.localizedStandardCompare($1.id) == .orderedAscending }
            }
        }

        throw WordListRepositoryError.noListsFound
    }

    private func listFileURLs(in directory: URL) throws -> [URL] {
        try fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )
        .filter { url in
            url.pathExtension.lowercased() == "json"
                && url.deletingPathExtension().lastPathComponent.lowercased().hasPrefix("list")
        }
        .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }
}
