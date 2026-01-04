import WidgetKit

struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: VerseData?
    let emptyMessage: String
    let box: String
    let topicPreferred: Bool

    // Sample entry for widget gallery preview
    static var sample: VerseEntry {
        VerseEntry(
            date: Date(),
            verse: VerseData(
                id: 0,
                reference: "John 3:16",
                passage: "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life.",
                source: "NIV",
                topic: "Salvation",
                box: "DUE"
            ),
            emptyMessage: "",
            box: "DUE",
            topicPreferred: false
        )
    }

    // Empty state entry
    static func empty(message: String) -> VerseEntry {
        VerseEntry(date: Date(), verse: nil, emptyMessage: message, box: "", topicPreferred: false)
    }

    // Check if this is an empty state
    var isEmpty: Bool {
        verse == nil
    }
}
