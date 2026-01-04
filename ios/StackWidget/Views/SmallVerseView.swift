import SwiftUI
import WidgetKit

struct SmallVerseView: View {
    let entry: VerseEntry

    var body: some View {
        if let verse = entry.verse {
            verseContent(verse)
                .widgetURL(verse.deepLinkURL)
        } else {
            emptyStateView
        }
    }

    private func verseContent(_ verse: VerseData) -> some View {
        Group {
            if entry.box == "KNOWN" {
                // BACK of card - show passage only
                backView(verse)
            } else {
                // FRONT of card - show reference/topic
                frontView(verse)
            }
        }
    }

    private func frontView(_ verse: VerseData) -> some View {
        // Centered vertical stack matching Android gravity="center"
        VStack(spacing: 2) {
            // Source at top (smaller)
            if let source = verse.source, !source.isEmpty {
                Text(source)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }

            // Main content based on topicPreferred
            if entry.topicPreferred {
                // Topic prominent, reference secondary
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
                Text(verse.reference)
                    .font(.caption2)
                    .foregroundColor(.white)
            } else {
                // Reference prominent, topic secondary
                Text(verse.reference)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.caption2)
                        .foregroundColor(.white)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(8)
    }

    private func backView(_ verse: VerseData) -> some View {
        Text(verse.passage)
            .font(.caption2)
            .foregroundColor(.white)
            .multilineTextAlignment(.leading)
            .lineLimit(8)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(8)
    }

    private var emptyStateView: some View {
        Text(entry.emptyMessage)
            .font(.caption2)
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(8)
    }
}
