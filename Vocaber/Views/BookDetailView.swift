import SwiftUI

struct BookDetailView: View {
    let bookID: String

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VocabularyStore

    @State private var activeSheet: BookSheet?
    @State private var showsDeleteConfirm = false

    private var book: WordBook? {
        store.book(id: bookID)
    }

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            if let book {
                content(book)
            } else {
                missingState
            }
        }
        .navigationTitle(book?.title ?? "单词书")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let book, book.isCustom {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        activeSheet = .newList
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("新建词表")

                    Menu {
                        Button {
                            activeSheet = .rename
                        } label: {
                            Label("重命名词书", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            showsDeleteConfirm = true
                        } label: {
                            Label("删除词书", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .newList:
                NameEntrySheet(title: "新建词表", placeholder: "词表名称") { title in
                    store.createList(inBook: bookID, title: title)
                }
            case .rename:
                NameEntrySheet(
                    title: "重命名词书",
                    placeholder: "词书名称",
                    initialValue: book?.title ?? ""
                ) { title in
                    store.renameBook(id: bookID, title: title)
                }
            }
        }
        .confirmationDialog(
            "删除这本词书？",
            isPresented: $showsDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("删除词书", role: .destructive) {
                store.deleteBook(id: bookID)
                dismiss()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("词书里的词表和星标会一起删除。")
        }
    }

    private func content(_ book: WordBook) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerCard(book)

                if book.lists.isEmpty {
                    emptyState(book)
                } else {
                    VStack(spacing: 12) {
                        ForEach(book.lists) { list in
                            NavigationLink(
                                value: LibraryRoute.list(bookID: book.id, listID: list.id)
                            ) {
                                ListRowView(list: list)
                            }
                            .buttonStyle(PressableCardStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
    }

    private func headerCard(_ book: WordBook) -> some View {
        HStack(spacing: 14) {
            Image(systemName: book.coverSymbol)
                .font(.system(size: 23, weight: .semibold))
                .foregroundStyle(Theme.indigo)
                .frame(width: 60, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Theme.accentSoft)
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(book.title)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink)

                Text(book.summary)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)

                Text(
                    book.isCustom
                        ? "自定义词书，可以自由添加词表和单词。"
                        : "内置词书，词表来自 App 的 data 文件夹。"
                )
                .font(.caption)
                .foregroundStyle(Theme.muted.opacity(0.85))
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
    }

    private func emptyState(_ book: WordBook) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "text.book.closed")
                .font(.title)
                .foregroundStyle(Theme.muted)

            Text("这本词书还没有词表")
                .font(.headline)
                .foregroundStyle(Theme.ink)

            if book.isCustom {
                Text("新建词表后，就可以往里面添加自己的单词了。")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)

                Button {
                    activeSheet = .newList
                } label: {
                    Label("新建词表", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
    }

    private var missingState: some View {
        VStack(spacing: 10) {
            Image(systemName: "books.vertical")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("这本单词书不存在")
                .font(.headline)
                .foregroundStyle(Theme.ink)
        }
    }
}

private enum BookSheet: String, Identifiable {
    case newList
    case rename

    var id: String { rawValue }
}
