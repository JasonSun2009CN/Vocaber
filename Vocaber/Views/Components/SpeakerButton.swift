import SwiftUI

struct SpeakerButton: View {
    enum Style {
        case soft
        case solid
    }

    let isPlaying: Bool
    let action: () -> Void
    var size: CGFloat = 40
    var style: Style = .soft

    var body: some View {
        Button(action: action) {
            Image(systemName: isPlaying ? "speaker.wave.2.fill" : "speaker.wave.2")
                .font(.system(size: size * 0.4, weight: .semibold))
                .symbolEffect(.variableColor.iterative, isActive: isPlaying)
                .foregroundStyle(foreground)
                .frame(width: size, height: size)
                .background(background, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isPlaying ? "暂停发音" : "播放发音")
        .accessibilityHint("播放这个单词的音频")
    }

    private var foreground: Color {
        switch style {
        case .soft: return Theme.indigo
        case .solid: return .white
        }
    }

    private var background: Color {
        switch style {
        case .soft: return Theme.accentSoft
        case .solid: return Theme.indigo
        }
    }
}

struct PosBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.indigo)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Theme.accentSoft, in: Capsule())
    }
}
