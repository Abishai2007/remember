import SwiftUI
import WidgetKit

struct LargeVerseView: View {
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
        VStack(spacing: 8) {
            // Source at top (smaller)
            if let source = verse.source, !source.isEmpty {
                Text(source)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }

            // Main content based on topicPreferred
            if entry.topicPreferred {
                // Topic prominent (middle), reference secondary (bottom)
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
                Text(verse.reference)
                .font(.title2)
                .foregroundColor(.white)
            } else {
                // Reference prominent (middle), topic secondary (bottom)
                Text(verse.reference)
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                    .font(.title2)
                    .foregroundColor(.white)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
    }

    private func backView(_ verse: VerseData) -> some View {
        Text(verse.passage)
            .font(.body)
            .foregroundColor(.white)
            .multilineTextAlignment(.leading)
            .lineLimit(16)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(16)
    }

    private var emptyStateView: some View {
        Text(entry.emptyMessage)
            .font(.body)
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(16)
    }
}
