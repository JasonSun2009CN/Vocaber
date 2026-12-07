import SwiftUI

enum DisplayMode: String, CaseIterable, Identifiable {
    case list
    case cards

    var id: String { rawValue }

    var title: String {
        switch self {
        case .list: return "列表"
        case .cards: return "卡片"
        }
    }

    var icon: String {
        switch self {
        case .list: return "list.bullet"
        case .cards: return "rectangle.portrait"
        }
    }
}

struct ListDetailView: View {
    let bookID: String
    let listID: String

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VocabularyStore
    @EnvironmentObject private var audio: AudioPlayer
    @AppStorage("listDisplayMode") private var modeRaw = DisplayMode.list.rawValue
    @State private var selectedIndex: Int
    @State private var activeSheet: ListSheet?
    @State private var editorTarget: WordEditorTarget?
    @State private var showsDeleteConfirm = false

    init(bookID: String, listID: String) {
        self.bookID = bookID
        self.listID = listID
        _selectedIndex = State(
            initialValue: UserDefaults.standard.integer(forKey: "cardIndex.\(listID)")
        )
    }

    private var list: WordList? {
        store.list(bookID: bookID, listID: listID)
    }

    private var book: WordBook? {
        store.book(id: bookID)
    }

    private var mode: DisplayMode {
        get { DisplayMode(rawValue: modeRaw) ?? .list }
        nonmutating set { modeRaw = newValue.rawValue }
    }

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            if let list, let book {
                detail(list, book: book)
            } else {
                missingState
            }
        }
        .navigationTitle(list?.title ?? "词表")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text(list?.title ?? "词表")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text("\(list?.words.count ?? 0) 个单词")
                        .font(.caption2)
                        .foregroundStyle(Theme.muted)
                }
            }

            if book?.isCustom == true {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        editorTarget = WordEditorTarget(word: nil)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("添加单词")

                    Menu {
                        Button {
                            activeSheet = .rename
                        } label: {
                            Label("重命名词表", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            showsDeleteConfirm = true
                        } label: {
                            Label("删除词表", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .rename:
                NameEntrySheet(
                    title: "重命名词表",
                    placeholder: "词表名称",
                    initialValue: list?.title ?? ""
                ) { title in
                    store.renameList(inBook: bookID, listID: listID, title: title)
                }
            }
        }
        .sheet(item: $editorTarget) { target in
            WordEditorSheet(word: target.word) { draft in
                if let existing = target.word {
                    store.updateWord(
                        index: existing.index,
                        inList: listID,
                        inBook: bookID,
                        with: draft
                    )
                } else {
                    store.addWord(draft, toList: listID, inBook: bookID)
                }
            }
        }
        .confirmationDialog(
            "删除这个词表？",
            isPresented: $showsDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("删除词表", role: .destructive) {
                store.deleteList(inBook: bookID, listID: listID)
                dismiss()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("词表里的自定义单词和星标会一起删除。")
        }
        .onChange(of: selectedIndex) { _, newValue in
            UserDefaults.standard.set(newValue, forKey: "cardIndex.\(listID)")
        }
        .onDisappear {
            audio.stop()
        }
    }

    private func detail(_ list: WordList, book: WordBook) -> some View {
        VStack(spacing: 0) {
            modePicker

            if list.words.isEmpty {
                emptyState(isCustom: book.isCustom)
            } else {
                Group {
                    switch mode {
                    case .list:
                        WordListView(
                            bookID: book.id,
                            bookTitle: book.title,
                            list: list,
                            onEditWord: book.isCustom ? { word in
                                editorTarget = WordEditorTarget(word: word)
                            } : nil,
                            onDeleteWord: book.isCustom ? { word in
                                store.deleteWord(
                                    index: word.index,
                                    fromList: list.id,
                                    inBook: book.id
                                )
                            } : nil
                        )
                    case .cards:
                        FlashcardView(
                            list: list,
                            bookID: book.id,
                            bookTitle: book.title,
                            selectedIndex: $selectedIndex
                        )
                    }
                }
                .transition(.opacity)
            }
        }
    }

    private var modePicker: some View {
        HStack(spacing: 4) {
            ForEach(DisplayMode.allCases) { item in
                Button {
                    withAnimation(.easeOut(duration: 0.18)) {
                        mode = item
                    }
                } label: {
                    Label(item.title, systemImage: item.icon)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(mode == item ? Theme.ink : Theme.muted)
                        .background {
                            if mode == item {
                                Capsule()
                                    .fill(Theme.surface)
                                    .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("mode.\(item.rawValue)")
                .accessibilityAddTraits(mode == item ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Theme.surfaceMuted, in: Capsule())
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private func emptyState(isCustom: Bool) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "text.book.closed")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("这个词表还没有单词")
                .font(.headline)
                .foregroundStyle(Theme.ink)

            if isCustom {
                Text("添加第一个单词，开始建立自己的词表。")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)

                Button {
                    editorTarget = WordEditorTarget(word: nil)
                } label: {
                    Label("添加单词", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var missingState: some View {
        VStack(spacing: 10) {
            Image(systemName: "text.book.closed")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("这个词表不存在")
                .font(.headline)
                .foregroundStyle(Theme.ink)
        }
    }
}

private enum ListSheet: String, Identifiable {
    case rename

    var id: String { rawValue }
}

private struct WordEditorTarget: Identifiable {
    let id = UUID()
    let word: Word?
}
