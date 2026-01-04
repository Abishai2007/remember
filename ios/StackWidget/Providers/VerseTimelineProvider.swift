import WidgetKit

struct VerseTimelineProvider: TimelineProvider {

    // Placeholder shown while loading
    func placeholder(in context: Context) -> VerseEntry {
        VerseEntry.sample
    }

    // Snapshot for widget gallery preview
    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        if context.isPreview {
            completion(VerseEntry.sample)
        } else {
            let verses = VerseData.loadFromAppGroup()
            if let firstVerse = verses.first {
                completion(VerseEntry(
                    date: Date(),
                    verse: firstVerse,
                    emptyMessage: "",
                    box: VerseData.loadCurrentBox(),
                    topicPreferred: VerseData.loadTopicPreferred()
                ))
            } else {
                completion(VerseEntry.empty(message: VerseData.loadEmptyMessage()))
            }
        }
    }

    // Generate timeline with rotating verses
    func getTimeline(in context: Context, completion: @escaping (Timeline<VerseEntry>) -> Void) {
        let verses = VerseData.loadFromAppGroup()
        let emptyMessage = VerseData.loadEmptyMessage()
        let box = VerseData.loadCurrentBox()
        let topicPreferred = VerseData.loadTopicPreferred()

        var entries: [VerseEntry] = []
        let currentDate = Date()
        let calendar = Calendar.current

        if verses.isEmpty {
            // Empty state - single entry, refresh in 6 hours
            entries.append(VerseEntry.empty(message: emptyMessage))
            let refreshDate = calendar.date(byAdding: .hour, value: 6, to: currentDate)!
            let timeline = Timeline(entries: entries, policy: .after(refreshDate))
            completion(timeline)
            return
        }

        // Create entries for each verse, rotating every 2 hours
        // Limit to 12 verses (24 hours of content)
        let versesToShow = Array(verses.prefix(12))

        for (index, verse) in versesToShow.enumerated() {
            let entryDate = calendar.date(byAdding: .hour, value: index * 2, to: currentDate)!
            entries.append(VerseEntry(
                date: entryDate,
                verse: verse,
                emptyMessage: emptyMessage,
                box: box,
                topicPreferred: topicPreferred
            ))
        }

        // Refresh timeline at 2:01 AM to align with Android WorkManager
        let tomorrow = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: currentDate)!)
        let refreshDate = calendar.date(bySettingHour: 2, minute: 1, second: 0, of: tomorrow) ??
                          calendar.date(byAdding: .day, value: 1, to: currentDate)!

        let timeline = Timeline(entries: entries, policy: .after(refreshDate))
        completion(timeline)
    }
}
