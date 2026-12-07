import SwiftUI

struct ListsView: View {
    @EnvironmentObject private var store: VocabularyStore
    @State private var showsAddListInfo = false
    @State private var showsNewBook = false
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Theme.paper.ignoresSafeArea()
                content
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationDestination(for: LibraryRoute.self) { route in
                destination(for: route)
            }
            .sheet(isPresented: $showsAddListInfo) {
                HowToAddListsView()
            }
            .sheet(isPresented: $showsNewBook) {
                NameEntrySheet(
                    title: "新建单词书",
                    placeholder: "例如：托福核心词汇"
                ) { title in
                    store.createBook(title: title)
                }
            }
            .tint(Theme.indigo)
        }
        .task {
            store.loadIfNeeded()
            openDebugListIfNeeded()
        }
    }

    @ViewBuilder
    private func destination(for route: LibraryRoute) -> some View {
        switch route {
        case let .book(bookID):
            BookDetailView(bookID: bookID)
        case let .list(bookID, listID):
            ListDetailView(bookID: bookID, listID: listID)
        case .starred:
            StarredWordsView()
        }
    }

    /// Lets a debug build open straight into a list for screenshots / QA.
    /// Example: `SIMCTL_CHILD_VOCABER_DEBUG_LIST=0 simctl launch … -listDisplayMode cards`
    private func openDebugListIfNeeded() {
        #if DEBUG
        guard
            path.isEmpty,
            let rawIndex = ProcessInfo.processInfo.environment["VOCABER_DEBUG_LIST"],
            let index = Int(rawIndex)
        else { return }

        let pairs = store.books.flatMap { book in
            book.lists.map { (book, $0) }
        }
        guard pairs.indices.contains(index) else { return }

        let (book, list) = pairs[index]
        path.append(LibraryRoute.book(book.id))
        path.append(LibraryRoute.list(bookID: book.id, listID: list.id))
        #endif
    }

    @ViewBuilder
    private var content: some View {
        if store.isLoading && store.books.isEmpty {
            ProgressView("正在读取词库…")
                .tint(Theme.indigo)
                .foregroundStyle(Theme.muted)
        } else if let errorMessage = store.errorMessage, store.books.isEmpty {
            errorState(message: errorMessage)
        } else {
            listContent
        }
    }

    private var listContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                if let message = store.errorMessage {
                    errorBanner(message: message)
                }
                summary
                starredSection
                booksSection
                addBookFooter
                addBuiltInFooter
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Circle()
                    .fill(Theme.green)
                    .frame(width: 7, height: 7)
                Text("TOEFL · 我的词库")
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundStyle(Theme.muted)
            }

            Text("Vocaber")
                .font(Typography.pageTitle)
                .foregroundStyle(Theme.ink)

            Text("按词书整理词表，把重点单词收进星标。")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
        }
        .padding(.top, 12)
    }

    private var summary: some View {
        HStack(spacing: 0) {
            stat(value: "\(store.books.count)", label: "词书")
            statDivider
            stat(value: "\(store.totalListCount)", label: "词表")
            statDivider
            stat(value: "\(store.totalWordCount)", label: "单词")
        }
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
    }

    private var statDivider: some View {
        Rectangle()
            .fill(Theme.line)
            .frame(width: 1, height: 30)
    }

    private func stat(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(.title2, design: .serif, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var starredSection: some View {
        NavigationLink(value: LibraryRoute.starred) {
            HStack(spacing: 14) {
                Image(systemName: store.starredWords.isEmpty ? "star" : "star.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(store.starredWords.isEmpty ? Theme.muted : Theme.gold)
                    .frame(width: 48, height: 48)
                    .background(
                        Circle()
                            .fill(store.starredWords.isEmpty ? Theme.surfaceMuted : Theme.gold.opacity(0.14))
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text("星标单词")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(
                        store.starredWords.isEmpty
                            ? "轻点单词旁的星标即可收藏"
                            : "\(store.starredWords.count) 个重点单词"
                    )
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted.opacity(0.7))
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
        .buttonStyle(PressableCardStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("星标单词，\(store.starredWords.count) 个")
    }

    private var booksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("单词书")
                    .font(Typography.sectionTitle)
                    .foregroundStyle(Theme.ink)

                Spacer()

                Text("\(store.books.count) 本")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }

            if store.books.isEmpty {
                Text("还没有单词书，先新建一本吧。")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .padding(.vertical, 8)
            } else {
                ForEach(store.books) { book in
                    NavigationLink(value: LibraryRoute.book(book.id)) {
                        BookRowView(book: book)
                    }
                    .buttonStyle(PressableCardStyle())
                }
            }
        }
    }

    private var addBookFooter: some View {
        Button {
            showsNewBook = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle")
                    .font(.title3)
                    .foregroundStyle(Theme.indigo)

                VStack(alignment: .leading, spacing: 2) {
                    Text("新建单词书")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text("为不同考试或主题建立自己的词书")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.muted.opacity(0.7))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.accentSoft.opacity(0.65))
            )
        }
        .buttonStyle(PressableCardStyle())
    }

    private var addBuiltInFooter: some View {
        Button {
            showsAddListInfo = true
        } label: {
            Label("如何添加内置词表", systemImage: "questionmark.circle")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }

    private func errorBanner(message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Theme.gold)
            VStack(alignment: .leading, spacing: 3) {
                Text("内置词表没有加载成功")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Theme.gold.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("词库加载失败")
                .font(.headline)
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("重试") { store.reload() }
                .buttonStyle(.borderedProminent)
        }
    }
}

private struct BookRowView: View {
    let book: WordBook

    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: book.coverSymbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.indigo)
                .frame(width: 52, height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .fill(Theme.accentSoft)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(book.title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)

                    if let subject = book.subject, !subject.isEmpty {
                        Text(subject)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Theme.indigo)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.accentSoft, in: Capsule())
                    }

                    if book.isCustom {
                        Text("自定义")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.surfaceMuted, in: Capsule())
                    }
                }

                Text(book.summary)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted.opacity(0.7))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(book.title)，\(book.summary)")
    }
}

struct ListRowView: View {
    let list: WordList

    var body: some View {
        HStack(spacing: 15) {
            Text(list.numberLabel)
                .font(.system(.headline, design: .rounded, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Theme.indigo)
                .frame(width: 50, height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Theme.accentSoft)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(list.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text("\(list.words.count) 个单词")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted.opacity(0.7))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(list.title)，\(list.words.count) 个单词")
    }
}
