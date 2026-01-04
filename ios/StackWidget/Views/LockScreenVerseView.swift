import SwiftUI
import WidgetKit

@available(iOS 16.0, *)
struct LockScreenVerseView: View {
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
        VStack(alignment: .leading, spacing: 2) {
            if entry.topicPreferred {
                // Topic prominent, reference secondary
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.headline)
                        .widgetAccentable()
                }
                Text(verse.reference)
                    .font(.caption2)
                    .lineLimit(1)
            } else {
                // Reference prominent, topic secondary
                Text(verse.reference)
                    .font(.headline)
                    .widgetAccentable()
                if let topic = verse.topic, !topic.isEmpty {
                    Text(topic)
                        .font(.caption2)
                        .lineLimit(1)
                }
            }
        }
    }

    private func backView(_ verse: VerseData) -> some View {
        Text(verse.passage)
            .font(.caption2)
            .lineLimit(3)
    }

    private var emptyStateView: some View {
        Text(entry.emptyMessage)
            .font(.caption)
            .lineLimit(2)
    }
}
