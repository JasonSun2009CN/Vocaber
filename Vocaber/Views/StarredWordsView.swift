import SwiftUI

struct StarredWordsView: View {
    @EnvironmentObject private var store: VocabularyStore

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            if store.starredWords.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        Text("共 \(store.starredWords.count) 个星标单词")
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                            .padding(.horizontal, 2)

                        ForEach(store.starredWords) { starred in
                            WordRowView(
                                word: starred.word,
                                bookID: starred.bookID,
                                bookTitle: starred.bookTitle,
                                listID: starred.listID,
                                listTitle: starred.listTitle,
                                sourceLabel: starred.sourceLabel
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("星标单词")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "star")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(Theme.muted.opacity(0.7))

            Text("还没有星标单词")
                .font(.headline)
                .foregroundStyle(Theme.ink)

            Text("在单词列表或卡片里轻点星标，重点单词就会收集到这里。")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
