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
    let list: WordList

    @EnvironmentObject private var audio: AudioPlayer
    @AppStorage("listDisplayMode") private var modeRaw = DisplayMode.list.rawValue
    @State private var selectedIndex: Int

    init(list: WordList) {
        self.list = list
        let stored = UserDefaults.standard.integer(forKey: "cardIndex.\(list.id)")
        let upperBound = max(list.words.count - 1, 0)
        _selectedIndex = State(initialValue: min(max(stored, 0), upperBound))
    }

    private var mode: DisplayMode {
        get { DisplayMode(rawValue: modeRaw) ?? .list }
        nonmutating set { modeRaw = newValue.rawValue }
    }

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            VStack(spacing: 0) {
                modePicker

                if list.words.isEmpty {
                    emptyState
                } else {
                    Group {
                        switch mode {
                        case .list:
                            WordListView(list: list)
                        case .cards:
                            FlashcardView(list: list, selectedIndex: $selectedIndex)
                        }
                    }
                    .transition(.opacity)
                }
            }
        }
        .navigationTitle(list.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text(list.title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(list.words.count) 个单词")
                        .font(.caption2)
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .onChange(of: selectedIndex) { _, newValue in
            UserDefaults.standard.set(newValue, forKey: "cardIndex.\(list.id)")
        }
        .onDisappear {
            audio.stop()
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

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "text.book.closed")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("这个词表还没有单词")
                .font(.headline)
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
