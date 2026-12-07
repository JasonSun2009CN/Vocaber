import Foundation

enum LibraryDefaults {
    static let bundledBookID = "book-toefl-advanced"
    static let bundledBookTitle = "托福进阶词3.0"
    static let customBookTitle = "我的词表"
}

/// A word book groups one or more lists. Bundled books come from `data/`,
/// while custom books and their lists are persisted in Application Support.
struct WordBook: Identifiable, Hashable, Codable {
    let id: String
    var title: String
    var subject: String?
    var lists: [WordList]
    var isCustom: Bool

    var totalWordCount: Int {
        lists.reduce(0) { $0 + $1.words.count }
    }

    var summary: String {
        "\(lists.count) 个词表 · \(totalWordCount) 个单词"
    }

    var coverSymbol: String {
        isCustom ? "books.vertical.fill" : "graduationcap.fill"
    }
}

/// A saved copy of a starred word. The word snapshot keeps the starred entry
/// readable even if the source list is later removed, and the source fields let
/// the app jump back to where the word came from.
struct StarredWord: Identifiable, Hashable, Codable {
    let listID: String
    let listTitle: String
    let bookID: String
    let bookTitle: String
    let word: Word
    let starredAt: Date

    var id: String { "\(listID)#\(word.index)" }

    var sourceLabel: String {
        "\(bookTitle) · \(listTitle)"
    }
}

enum LibraryRoute: Hashable {
    case book(String)
    case list(bookID: String, listID: String)
    case starred
}

/// Editable values for the add / edit word form. Drafts are converted into a
/// `Word` only when the user saves, so an unfinished form never reaches the store.
struct WordDraft {
    var word = ""
    var partOfSpeech = ""
    var definitionCN = ""
    var definitionEN = ""
    var example = ""

    init() {}

    init(word: Word) {
        self.word = word.word
        partOfSpeech = word.partOfSpeech
        definitionCN = word.definitionCN
        definitionEN = word.definitionEN ?? ""
        example = word.example ?? ""
    }

    var isValid: Bool {
        !word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func makeWord(index: Int) -> Word {
        let trimmedWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPOS = partOfSpeech.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCN = definitionCN.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEN = definitionEN.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedExample = example.trimmingCharacters(in: .whitespacesAndNewlines)

        let rawDefinition: String? = {
            guard !trimmedCN.isEmpty else { return nil }
            guard !trimmedPOS.isEmpty else { return trimmedCN }
            return "(\(trimmedPOS)) \(trimmedCN)"
        }()

        return Word(
            index: index,
            word: trimmedWord,
            partOfSpeech: trimmedPOS,
            definitionCN: trimmedCN,
            definitionCNRaw: rawDefinition,
            definitionEN: trimmedEN.isEmpty ? nil : trimmedEN,
            example: trimmedExample.isEmpty ? nil : trimmedExample,
            audioPath: nil
        )
    }
}
