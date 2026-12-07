import SwiftUI

struct WordListView: View {
    let bookID: String
    let bookTitle: String
    let list: WordList
    var onEditWord: ((Word) -> Void)? = nil
    var onDeleteWord: ((Word) -> Void)? = nil

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(list.words) { word in
                    WordRowView(
                        word: word,
                        bookID: bookID,
                        bookTitle: bookTitle,
                        listID: list.id,
                        listTitle: list.title,
                        displayIndex: list.words.firstIndex(of: word).map { $0 + 1 },
                        onEdit: onEditWord == nil ? nil : { onEditWord?(word) },
                        onDelete: onDeleteWord == nil ? nil : { onDeleteWord?(word) }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
    }
}

struct WordRowView: View {
    let word: Word
    let bookID: String
    let bookTitle: String
    let listID: String
    let listTitle: String
    var displayIndex: Int? = nil
    var sourceLabel: String? = nil
    var onEdit: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil

    @EnvironmentObject private var audio: AudioPlayer
    @EnvironmentObject private var store: VocabularyStore

    private var isStarred: Bool {
        store.isStarred(listID: listID, wordIndex: word.index)
    }

    private var hasActions: Bool {
        onEdit != nil || onDelete != nil
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(String(format: "%02d", displayIndex ?? word.index))
                        .font(.caption2.monospacedDigit().weight(.medium))
                        .foregroundStyle(Theme.muted.opacity(0.8))

                    Text(word.word)
                        .font(Typography.listWord)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)

                    if !word.partOfSpeechLabel.isEmpty {
                        PosBadge(text: word.partOfSpeechLabel)
                    }
                }

                if !word.definitionCN.isEmpty {
                    Text(word.definitionCN)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let definitionEN = word.definitionEN, !definitionEN.isEmpty {
                    Text(definitionEN)
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let example = word.example, !example.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Capsule()
                            .fill(Theme.indigo.opacity(0.3))
                            .frame(width: 2)
                        Text(example)
                            .font(.callout.italic())
                            .foregroundStyle(Theme.muted)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 2)
                }

                if let sourceLabel {
                    Text(sourceLabel)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Theme.muted.opacity(0.8))
                        .padding(.top, 2)
                }
            }

            Spacer(minLength: 4)

            VStack(spacing: 6) {
                starButton

                if word.audioPath != nil {
                    SpeakerButton(
                        isPlaying: audio.isPlaying(word: word, listID: listID),
                        action: { audio.toggle(word: word, listID: listID) },
                        size: 38
                    )
                }

                if hasActions {
                    optionsMenu
                }
            }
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

    private var starButton: some View {
        Button {
            store.toggleStar(
                word: word,
                listID: listID,
                listTitle: listTitle,
                bookID: bookID,
                bookTitle: bookTitle
            )
        } label: {
            Image(systemName: isStarred ? "star.fill" : "star")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isStarred ? Theme.gold : Theme.muted)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(isStarred ? Theme.gold.opacity(0.14) : Theme.surfaceMuted)
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isStarred ? "取消星标" : "添加星标")
    }

    private var optionsMenu: some View {
        Menu {
            if let onEdit {
                Button {
                    onEdit()
                } label: {
                    Label("编辑", systemImage: "pencil")
                }
            }

            if let onDelete {
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("删除", systemImage: "trash")
                }
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: 40, height: 40)
                .background(Theme.surfaceMuted, in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel("更多操作")
    }
}
