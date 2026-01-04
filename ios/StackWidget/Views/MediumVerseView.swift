import SwiftUI
import WidgetKit

struct MediumVerseView: View {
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
        VStack(spacing: 4) {
            // Source at top (smaller)
            if let source = verse.source, !source.isEmpty {
                Text(source)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }

            // Main content based on topicPreferred
            if entry.topicPreferred {
                // Topic prominent, reference secondary
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
                Text(verse.reference)
                    .font(.headline)
                    .fontWeight(.regular)
                    .foregroundColor(.white)
            } else {
                // Reference prominent, topic secondary
                Text(verse.reference)
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.headline)
                        .fontWeight(.regular)
                        .foregroundColor(.white)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
    }

    private func backView(_ verse: VerseData) -> some View {
        Text(verse.passage)
            .font(.subheadline)
            .foregroundColor(.white)
            .multilineTextAlignment(.leading)
            .lineLimit(8)
            .minimumScaleFactor(0.75)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(16)
    }

    private var emptyStateView: some View {
        Text(entry.emptyMessage)
            .font(.subheadline)
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(16)
    }
}
