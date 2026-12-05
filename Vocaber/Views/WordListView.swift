import SwiftUI

struct WordListView: View {
    let list: WordList

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(list.words) { word in
                    WordRowView(word: word, listID: list.id)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
    }
}

private struct WordRowView: View {
    let word: Word
    let listID: String

    @EnvironmentObject private var audio: AudioPlayer

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(String(format: "%02d", word.index))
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
            }

            Spacer(minLength: 4)

            if word.audioPath != nil {
                SpeakerButton(
                    isPlaying: audio.isPlaying(word: word, listID: listID),
                    action: { audio.toggle(word: word, listID: listID) },
                    size: 38
                )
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
}
