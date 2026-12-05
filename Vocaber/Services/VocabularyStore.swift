import Foundation
import Combine

@MainActor
final class VocabularyStore: ObservableObject {
    @Published private(set) var lists: [WordList] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let repository: WordListProviding
    private var hasLoaded = false

    init(repository: WordListProviding = BundledWordListRepository()) {
        self.repository = repository
    }

    var totalWordCount: Int {
        lists.reduce(0) { $0 + $1.words.count }
    }

    func loadIfNeeded() {
        guard !hasLoaded else { return }
        reload()
    }

    func reload() {
        isLoading = true
        errorMessage = nil

        do {
            lists = try repository.fetchLists()
            hasLoaded = true
        } catch {
            lists = []
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
