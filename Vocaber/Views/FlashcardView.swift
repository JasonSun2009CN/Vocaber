import SwiftUI

struct FlashcardView: View {
    let list: WordList
    let bookID: String
    let bookTitle: String
    @Binding var selectedIndex: Int

    @EnvironmentObject private var audio: AudioPlayer
    @EnvironmentObject private var store: VocabularyStore
    @State private var isRevealed: Bool
    @State private var dragOffset: CGFloat = 0
    @ScaledMetric(relativeTo: .largeTitle) private var wordFontSize: CGFloat = 44

    init(list: WordList, bookID: String, bookTitle: String, selectedIndex: Binding<Int>) {
        self.list = list
        self.bookID = bookID
        self.bookTitle = bookTitle
        self._selectedIndex = selectedIndex
        #if DEBUG
        let revealOnLaunch = ProcessInfo.processInfo.environment["VOCABER_DEBUG_REVEAL"] == "1"
        self._isRevealed = State(initialValue: revealOnLaunch)
        #else
        self._isRevealed = State(initialValue: false)
        #endif
    }

    private var safeIndex: Int {
        min(max(selectedIndex, 0), max(list.words.count - 1, 0))
    }

    private var word: Word {
        list.words[safeIndex]
    }

    private var isLast: Bool {
        safeIndex >= list.words.count - 1
    }

    private var isStarred: Bool {
        store.isStarred(listID: list.id, wordIndex: word.index)
    }

    private var progress: Double {
        guard !list.words.isEmpty else { return 0 }
        return Double(safeIndex + 1) / Double(list.words.count)
    }

    var body: some View {
        VStack(spacing: 14) {
            header
            progressBar
            card
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            controls
                .padding(.horizontal, 20)
                .padding(.bottom, 18)
        }
        .onChange(of: selectedIndex) { _, _ in
            isRevealed = false
        }
        .sensoryFeedback(.selection, trigger: selectedIndex)
        .sensoryFeedback(.impact(weight: .light), trigger: isRevealed)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("\(safeIndex + 1) / \(list.words.count)")
                .font(.footnote.monospacedDigit().weight(.medium))
                .foregroundStyle(Theme.muted)
            Spacer()
            starButton
            Text("左右滑动切换")
                .font(.caption2)
                .foregroundStyle(Theme.muted.opacity(0.8))
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
    }

    private var starButton: some View {
        Button {
            store.toggleStar(
                word: word,
                listID: list.id,
                listTitle: list.title,
                bookID: bookID,
                bookTitle: bookTitle
            )
        } label: {
            Image(systemName: isStarred ? "star.fill" : "star")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isStarred ? Theme.gold : Theme.muted)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(isStarred ? Theme.gold.opacity(0.14) : Theme.surfaceMuted)
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isStarred ? "取消星标" : "添加星标")
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.surfaceMuted)
                Capsule()
                    .fill(Theme.indigo)
                    .frame(width: proxy.size.width * progress)
                    .animation(.easeOut(duration: 0.25), value: progress)
            }
        }
        .frame(height: 4)
        .padding(.horizontal, 20)
    }

    private var card: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Theme.surface)
                .shadow(color: .black.opacity(0.07), radius: 24, y: 12)

            Group {
                if isRevealed {
                    backSide
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                } else {
                    frontSide
                        .transition(.opacity.combined(with: .scale(scale: 1.02)))
                }
            }
            .padding(24)
            .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .onTapGesture {
                toggleReveal()
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.9), value: isRevealed)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        }
        .overlay(alignment: .topTrailing) {
            if word.audioPath != nil {
                SpeakerButton(
                    isPlaying: audio.isPlaying(word: word, listID: list.id),
                    action: { audio.toggle(word: word, listID: list.id) },
                    size: 44
                )
                .padding(16)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .offset(x: dragOffset)
        .rotationEffect(.degrees(Double(dragOffset / 26)))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: dragOffset)
        .gesture(dragGesture)
        .accessibilityAction(named: isRevealed ? "收起释义" : "显示释义") {
            toggleReveal()
        }
    }

    private var frontSide: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 0)

            if !word.partOfSpeechLabel.isEmpty {
                PosBadge(text: word.partOfSpeechLabel)
            }

            Text(word.word)
                .font(.system(size: wordFontSize, weight: .semibold, design: .serif))
                .foregroundStyle(Theme.ink)
                .minimumScaleFactor(0.45)
                .lineLimit(3)
                .multilineTextAlignment(.center)

            Text("轻点查看释义")
                .font(.caption)
                .foregroundStyle(Theme.muted)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var backSide: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer(minLength: 0)

            Text(word.word)
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.trailing, 56)

            if !word.partOfSpeechLabel.isEmpty {
                PosBadge(text: word.partOfSpeechLabel)
            }

            if !word.definitionCN.isEmpty {
                Text(word.definitionCN)
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let definitionEN = word.definitionEN, !definitionEN.isEmpty {
                Text(definitionEN)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let example = word.example, !example.isEmpty {
                Rectangle()
                    .fill(Theme.line)
                    .frame(height: 1)
                    .padding(.vertical, 2)

                VStack(alignment: .leading, spacing: 6) {
                    Text("例句")
                        .font(.caption2.weight(.semibold))
                        .tracking(1)
                        .foregroundStyle(Theme.muted)
                    Text(example)
                        .font(.callout.italic())
                        .foregroundStyle(Theme.muted)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var controls: some View {
        HStack(spacing: 14) {
            Button(action: goBack) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(safeIndex == 0 ? Theme.muted.opacity(0.35) : Theme.ink)
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Theme.surface))
                    .overlay(Circle().stroke(Theme.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(safeIndex == 0)
            .accessibilityLabel("上一个单词")

            Button(action: advance) {
                HStack(spacing: 8) {
                    Text(isLast ? "回到开头" : "下一个")
                    Image(systemName: isLast ? "arrow.counterclockwise" : "arrow.right")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Theme.indigo, in: Capsule())
            }
            .buttonStyle(PressableCardStyle())
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                dragOffset = value.translation.width * 0.35
            }
            .onEnded { value in
                let threshold: CGFloat = 55
                if value.translation.width < -threshold {
                    advance()
                } else if value.translation.width > threshold {
                    goBack()
                }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    dragOffset = 0
                }
            }
    }

    private func toggleReveal() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isRevealed.toggle()
        }
    }

    private func advance() {
        guard !list.words.isEmpty else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            selectedIndex = isLast ? 0 : safeIndex + 1
        }
    }

    private func goBack() {
        guard safeIndex > 0 else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            selectedIndex = safeIndex - 1
        }
    }
}
