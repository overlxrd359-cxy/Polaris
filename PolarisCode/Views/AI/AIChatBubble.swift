import SwiftUI

// MARK: - AI Chat Bubble
// Message bubble with glass styling, supports markdown-like rendering

struct AIChatBubble: View {
    var message: AIChatMessage
    var isStreaming: Bool = false

    private var l10n: L10n { L10n() }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            // Avatar
            avatarView

            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(message.role == .assistant ? l10n.polarisAI : l10n.you)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(message.role == .assistant ? .accentPrimary : .accentCyan)

                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.textTertiary)

                    if isStreaming {
                        HStack(spacing: 2) {
                            ForEach(0..<3) { i in
                                Circle()
                                    .fill(Color.accentPrimary)
                                    .frame(width: 3, height: 3)
                                    .opacity(streamingDotOpacity(i))
                            }
                        }
                        .padding(.leading, 4)
                    }
                }

                // Message text with basic markdown
                MarkdownTextView(text: message.content)
                    .font(.callout)
                    .foregroundColor(.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(message.role == .assistant
                        ? Color.accentPrimary.opacity(0.06)
                        : Color.white.opacity(0.04))
                    .overlay(alignment: .leading) {
                        if message.role == .assistant {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.accentPrimary.opacity(0.15), lineWidth: 0.5)
                        }
                    }
            }
            .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)

            if message.role == .user {
                userAvatar
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Avatar

    private var avatarView: some View {
        Group {
            if message.role == .assistant {
                ZStack {
                    Circle()
                        .fill(Color.accentPrimary.opacity(0.15))
                        .frame(width: 28, height: 28)
                    Image(systemName: "sparkle")
                        .font(.caption2)
                        .foregroundColor(.accentPrimary)
                }
            } else {
                Spacer().frame(width: 28)
            }
        }
    }

    private var userAvatar: some View {
        ZStack {
            Circle()
                .fill(Color.accentCyan.opacity(0.15))
                .frame(width: 28, height: 28)
            Image(systemName: "person.fill")
                .font(.caption2)
                .foregroundColor(.accentCyan)
        }
    }

    private func streamingDotOpacity(_ index: Int) -> Double {
        // Simple phase-shifted opacity
        let base = Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 1.2) / 1.2
        let shifted = (base + Double(index) * 0.3).truncatingRemainder(dividingBy: 1)
        return shifted < 0.5 ? shifted * 2 : (1 - shifted) * 2
    }
}

// MARK: - Simple Markdown Text View

struct MarkdownTextView: View {
    var text: String

    var body: some View {
        let segments = parseMarkdown(text)
        Group {
            if segments.isEmpty {
                Text(text)
            } else {
                segments.reduce(Text("")) { result, segment in
                    switch segment.style {
                    case .normal:
                        return result + Text(segment.text)
                    case .bold:
                        return result + Text(segment.text).bold()
                    case .italic:
                        return result + Text(segment.text).italic()
                    case .code:
                        return result + Text(segment.text)
                            .font(.system(.callout, design: .monospaced))
                            .foregroundColor(.accentCyan)
                    case .listItem:
                        return result + Text("\n• " + segment.text)
                    case .heading:
                        return result + Text(segment.text)
                            .font(.headline.weight(.bold))
                            .foregroundColor(.accentPrimary)
                    }
                }
            }
        }
    }

    private func parseMarkdown(_ text: String) -> [MarkdownSegment] {
        var segments: [MarkdownSegment] = []
        var remaining = text

        while !remaining.isEmpty {
            if let match = remaining.firstMatch(of: #/\*\*(.+?)\*\*/#) {
                if remaining.startIndex < match.range.lowerBound {
                    let before = String(remaining[remaining.startIndex..<match.range.lowerBound])
                    segments.append(MarkdownSegment(text: before, style: .normal))
                }
                segments.append(MarkdownSegment(text: String(match.1), style: .bold))
                remaining = String(remaining[match.range.upperBound...])
            } else if let match = remaining.firstMatch(of: #/\*(.+?)\*/#) {
                if remaining.startIndex < match.range.lowerBound {
                    let before = String(remaining[remaining.startIndex..<match.range.lowerBound])
                    segments.append(MarkdownSegment(text: before, style: .normal))
                }
                segments.append(MarkdownSegment(text: String(match.1), style: .italic))
                remaining = String(remaining[match.range.upperBound...])
            } else if let match = remaining.firstMatch(of: #/`(.+?)`/#) {
                if remaining.startIndex < match.range.lowerBound {
                    let before = String(remaining[remaining.startIndex..<match.range.lowerBound])
                    segments.append(MarkdownSegment(text: before, style: .normal))
                }
                segments.append(MarkdownSegment(text: String(match.1), style: .code))
                remaining = String(remaining[match.range.upperBound...])
            } else if let match = remaining.firstMatch(of: #/^# (.+)/#.anchorsMatchLineEndings()) {
                segments.append(MarkdownSegment(text: String(match.1), style: .heading))
                if let lineEnd = remaining.firstIndex(of: "\n") {
                    remaining = String(remaining[remaining.index(after: lineEnd)...])
                } else {
                    remaining = ""
                }
            } else {
                segments.append(MarkdownSegment(text: remaining, style: .normal))
                remaining = ""
            }
        }
        return segments
    }
}

struct MarkdownSegment {
    var text: String
    var style: MarkdownStyle
}

enum MarkdownStyle {
    case normal, bold, italic, code, listItem, heading
}

// MARK: - Preview
#if DEBUG
struct AIChatBubble_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            VStack(spacing: 16) {
                AIChatBubble(message: AIChatMessage(
                    role: .assistant,
                    content: "Hi! I'm your **Planer** assistant. Let me help you with:\n\n• Task breakdown\n• Progress review\n• Next steps\n\nHow can I help today?"
                ))
                AIChatBubble(message: AIChatMessage(
                    role: .user,
                    content: "What should I work on today? I'm feeling a bit stuck."
                ))
                AIChatBubble(message: AIChatMessage(
                    role: .assistant,
                    content: "Let me check your plan..."
                ), isStreaming: true)
            }
            .padding(20)
        }
        .frame(width: 500, height: 450)
    }
}
#endif
