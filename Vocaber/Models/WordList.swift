import Foundation

struct WordList: Identifiable, Hashable, Decodable {
    let id: String
    let title: String
    let words: [Word]

    init(id: String, title: String, words: [Word]) {
        self.id = id
        self.title = title
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case words
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? id
        words = try container.decodeIfPresent([Word].self, forKey: .words) ?? []
    }

    /// "List01" -> "01". Falls back to the raw id for custom naming.
    var numberLabel: String {
        let digits = id.filter(\.isNumber)
        guard !digits.isEmpty, let number = Int(digits) else { return id }
        return String(format: "%02d", number)
    }
}

/// Shape of each `data/ListNN.json` file.
struct WordListFile: Decodable {
    let source: String?
    let book: String?
    let subject: String?
    let list: String
    let title: String?
    let words: [Word]

    var wordList: WordList {
        WordList(id: list, title: title ?? list, words: words)
    }
}

/// Shape of the aggregate `data/toefl_advanced.json` file, used as a fallback.
struct VocabularyBookFile: Decodable {
    let book: String?
    let subject: String?
    let lists: [WordList]
}
