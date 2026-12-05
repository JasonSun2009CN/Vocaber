import SwiftUI

struct ListsView: View {
    @StateObject private var store = VocabularyStore()
    @State private var showsAddListInfo = false
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Theme.paper.ignoresSafeArea()
                content
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationDestination(for: WordList.self) { list in
                ListDetailView(list: list)
            }
            .sheet(isPresented: $showsAddListInfo) {
                HowToAddListsView()
            }
            .tint(Theme.indigo)
        }
        .task {
            store.loadIfNeeded()
            openDebugListIfNeeded()
        }
    }

    /// Lets a debug build open straight into a list for screenshots / QA.
    /// Example: `SIMCTL_CHILD_VOCABER_DEBUG_LIST=0 simctl launch … -listDisplayMode cards`
    private func openDebugListIfNeeded() {
        #if DEBUG
        guard
            path.isEmpty,
            let rawIndex = ProcessInfo.processInfo.environment["VOCABER_DEBUG_LIST"],
            let index = Int(rawIndex),
            store.lists.indices.contains(index)
        else { return }
        path.append(store.lists[index])
        #endif
    }

    @ViewBuilder
    private var content: some View {
        if store.isLoading {
            ProgressView("正在读取词表…")
                .tint(Theme.indigo)
                .foregroundStyle(Theme.muted)
        } else if let errorMessage = store.errorMessage {
            errorState(message: errorMessage)
        } else if store.lists.isEmpty {
            emptyState
        } else {
            listContent
        }
    }

    private var listContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                summary
                listsSection
                addListFooter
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
                Text("TOEFL · 进阶词汇")
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundStyle(Theme.muted)
            }

            Text("Vocaber")
                .font(Typography.pageTitle)
                .foregroundStyle(Theme.ink)

            Text("每天一点，把单词真正记住。")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
        }
        .padding(.top, 12)
    }

    private var summary: some View {
        HStack(spacing: 0) {
            stat(value: "\(store.lists.count)", label: "词表")
            statDivider
            stat(value: "\(store.totalWordCount)", label: "单词")
            statDivider
            stat(value: "2", label: "模式")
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

    private var listsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("词表")
                .font(Typography.sectionTitle)
                .foregroundStyle(Theme.ink)

            ForEach(store.lists) { list in
                NavigationLink(value: list) {
                    ListRowView(list: list)
                }
                .buttonStyle(PressableCardStyle())
            }
        }
    }

    private var addListFooter: some View {
        Button {
            showsAddListInfo = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle")
                    .font(.title3)
                    .foregroundStyle(Theme.indigo)

                VStack(alignment: .leading, spacing: 2) {
                    Text("添加新词表")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text("放入新的 List JSON 和音频，重建后自动出现")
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

    private func errorState(message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("词表加载失败")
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

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "books.vertical")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("还没有词表")
                .font(.headline)
                .foregroundStyle(Theme.ink)
            Text("把 List JSON 放进 data/ 后重新构建。")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
    }
}

private struct ListRowView: View {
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
