import Combine
import Foundation

@MainActor
final class VocabularyStore: ObservableObject {
    @Published private(set) var bundledBooks: [WordBook] = []
    @Published private(set) var customBooks: [WordBook] = []
    @Published private(set) var starredWords: [StarredWord] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let repository: WordListProviding
    private let persistence: LibraryPersistence
    private var hasLoaded = false
    private var hasLoadedPersistedLibrary = false

    init(
        repository: WordListProviding = BundledWordListRepository(),
        persistence: LibraryPersistence = LibraryPersistence()
    ) {
        self.repository = repository
        self.persistence = persistence
    }

    var books: [WordBook] {
        bundledBooks + customBooks
    }

    var totalListCount: Int {
        books.reduce(0) { $0 + $1.lists.count }
    }

    var totalWordCount: Int {
        books.reduce(0) { $0 + $1.totalWordCount }
    }

    var customBookCount: Int {
        customBooks.count
    }

    func loadIfNeeded() {
        guard !hasLoaded else { return }
        reload()
    }

    func reload() {
        isLoading = true
        errorMessage = nil

        do {
            bundledBooks = try repository.fetchBooks()
            hasLoaded = true
        } catch {
            bundledBooks = []
            errorMessage = error.localizedDescription
        }

        loadPersistedLibraryIfNeeded()
        isLoading = false
    }

    // MARK: - Lookup

    func book(id: String) -> WordBook? {
        books.first { $0.id == id }
    }

    func list(bookID: String, listID: String) -> WordList? {
        book(id: bookID)?.lists.first { $0.id == listID }
    }

    func isCustomBook(id: String) -> Bool {
        book(id: id)?.isCustom == true
    }

    // MARK: - Books

    @discardableResult
    func createBook(title: String) -> WordBook? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let book = WordBook(
            id: "custom-book-\(UUID().uuidString)",
            title: trimmed,
            subject: nil,
            lists: [],
            isCustom: true
        )
        customBooks.append(book)
        persistCustomBooks()
        return book
    }

    func renameBook(id: String, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = customBooks.firstIndex(where: { $0.id == id })
        else { return }

        customBooks[index].title = trimmed
        persistCustomBooks()

        var starsChanged = false
        for starIndex in starredWords.indices where starredWords[starIndex].bookID == id {
            let old = starredWords[starIndex]
            starredWords[starIndex] = StarredWord(
                listID: old.listID,
                listTitle: old.listTitle,
                bookID: old.bookID,
                bookTitle: trimmed,
                word: old.word,
                starredAt: old.starredAt
            )
            starsChanged = true
        }
        if starsChanged {
            persistStarredWords()
        }
    }

    func deleteBook(id: String) {
        guard let index = customBooks.firstIndex(where: { $0.id == id }) else { return }

        let removed = customBooks.remove(at: index)
        let removedListIDs = Set(removed.lists.map(\.id))
        let changedStars = starredWords.contains { $0.bookID == id || removedListIDs.contains($0.listID) }
        if changedStars {
            starredWords.removeAll { $0.bookID == id || removedListIDs.contains($0.listID) }
            persistStarredWords()
        }

        persistCustomBooks()
    }

    // MARK: - Lists

    @discardableResult
    func createList(inBook bookID: String, title: String) -> WordList? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let bookIndex = customBooks.firstIndex(where: { $0.id == bookID })
        else { return nil }

        let list = WordList(
            id: "custom-list-\(UUID().uuidString)",
            title: trimmed,
            words: []
        )
        customBooks[bookIndex].lists.append(list)
        persistCustomBooks()
        return list
    }

    func renameList(inBook bookID: String, listID: String, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let bookIndex = customBooks.firstIndex(where: { $0.id == bookID }),
              let listIndex = customBooks[bookIndex].lists.firstIndex(where: { $0.id == listID })
        else { return }

        customBooks[bookIndex].lists[listIndex].title = trimmed
        persistCustomBooks()

        var starsChanged = false
        for starIndex in starredWords.indices where starredWords[starIndex].listID == listID {
            let old = starredWords[starIndex]
            starredWords[starIndex] = StarredWord(
                listID: old.listID,
                listTitle: trimmed,
                bookID: old.bookID,
                bookTitle: old.bookTitle,
                word: old.word,
                starredAt: old.starredAt
            )
            starsChanged = true
        }
        if starsChanged {
            persistStarredWords()
        }
    }

    func deleteList(inBook bookID: String, listID: String) {
        guard let bookIndex = customBooks.firstIndex(where: { $0.id == bookID }),
              let listIndex = customBooks[bookIndex].lists.firstIndex(where: { $0.id == listID })
        else { return }

        customBooks[bookIndex].lists.remove(at: listIndex)
        if starredWords.contains(where: { $0.listID == listID }) {
            starredWords.removeAll { $0.listID == listID }
            persistStarredWords()
        }
        persistCustomBooks()
    }

    // MARK: - Custom words

    func addWord(_ draft: WordDraft, toList listID: String, inBook bookID: String) {
        guard draft.isValid,
              let bookIndex = customBooks.firstIndex(where: { $0.id == bookID }),
              let listIndex = customBooks[bookIndex].lists.firstIndex(where: { $0.id == listID })
        else { return }

        let nextIndex = (customBooks[bookIndex].lists[listIndex].words.map(\.index).max() ?? 0) + 1
        customBooks[bookIndex].lists[listIndex].words.append(draft.makeWord(index: nextIndex))
        persistCustomBooks()
    }

    func updateWord(
        index: Int,
        inList listID: String,
        inBook bookID: String,
        with draft: WordDraft
    ) {
        guard draft.isValid,
              let bookIndex = customBooks.firstIndex(where: { $0.id == bookID }),
              let listIndex = customBooks[bookIndex].lists.firstIndex(where: { $0.id == listID }),
              let wordIndex = customBooks[bookIndex].lists[listIndex].words.firstIndex(where: { $0.index == index })
        else { return }

        let updatedWord = draft.makeWord(index: index)
        customBooks[bookIndex].lists[listIndex].words[wordIndex] = updatedWord
        persistCustomBooks()

        var starsChanged = false
        for starIndex in starredWords.indices
        where starredWords[starIndex].listID == listID && starredWords[starIndex].word.index == index {
            let old = starredWords[starIndex]
            starredWords[starIndex] = StarredWord(
                listID: old.listID,
                listTitle: old.listTitle,
                bookID: old.bookID,
                bookTitle: old.bookTitle,
                word: updatedWord,
                starredAt: old.starredAt
            )
            starsChanged = true
        }
        if starsChanged {
            persistStarredWords()
        }
    }

    func deleteWord(index: Int, fromList listID: String, inBook bookID: String) {
        guard let bookIndex = customBooks.firstIndex(where: { $0.id == bookID }),
              let listIndex = customBooks[bookIndex].lists.firstIndex(where: { $0.id == listID })
        else { return }

        customBooks[bookIndex].lists[listIndex].words.removeAll { $0.index == index }
        persistCustomBooks()

        let starID = "\(listID)#\(index)"
        if starredWords.contains(where: { $0.id == starID }) {
            starredWords.removeAll { $0.id == starID }
            persistStarredWords()
        }
    }

    // MARK: - Starred words

    func isStarred(listID: String, wordIndex: Int) -> Bool {
        starredWords.contains { $0.listID == listID && $0.word.index == wordIndex }
    }

    func toggleStar(
        word: Word,
        listID: String,
        listTitle: String,
        bookID: String,
        bookTitle: String
    ) {
        let starID = "\(listID)#\(word.index)"

        if let index = starredWords.firstIndex(where: { $0.id == starID }) {
            starredWords.remove(at: index)
        } else {
            starredWords.insert(
                StarredWord(
                    listID: listID,
                    listTitle: listTitle,
                    bookID: bookID,
                    bookTitle: bookTitle,
                    word: word,
                    starredAt: Date()
                ),
                at: 0
            )
        }

        persistStarredWords()
    }

    // MARK: - Persistence

    private func loadPersistedLibraryIfNeeded() {
        guard !hasLoadedPersistedLibrary else { return }
        hasLoadedPersistedLibrary = true

        if let storedBooks = persistence.load([WordBook].self, from: .customBooks) {
            customBooks = storedBooks.map { stored in
                var normalized = stored
                normalized.isCustom = true
                return normalized
            }
        } else {
            customBooks = [
                WordBook(
                    id: "custom-book-\(UUID().uuidString)",
                    title: LibraryDefaults.customBookTitle,
                    subject: nil,
                    lists: [],
                    isCustom: true
                )
            ]
            persistCustomBooks()
        }

        if let storedStars = persistence.load([StarredWord].self, from: .starredWords) {
            starredWords = storedStars.sorted { $0.starredAt > $1.starredAt }
        }
    }

    private func persistCustomBooks() {
        persistence.save(customBooks, to: .customBooks)
    }

    private func persistStarredWords() {
        persistence.save(starredWords, to: .starredWords)
    }
}
