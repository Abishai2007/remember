import Foundation

struct VerseData: Codable, Identifiable {
    let id: Int
    let reference: String
    let passage: String
    let source: String?
    let topic: String?
    let box: String?

    // Map from Flutter JSON keys
    enum CodingKeys: String, CodingKey {
        case id
        case reference
        case passage
        case source
        case topic
        case box
    }

    // Computed property for deep link URL
    var deepLinkURL: URL? {
        URL(string: "https://web.remem.me/verses/\(id)")
    }
}

// Extension to parse JSON from UserDefaults
extension VerseData {
    private static let appGroupId = "group.me.remem.app"

    static func loadFromAppGroup() -> [VerseData] {
        guard let defaults = UserDefaults(suiteName: appGroupId),
              let jsonString = defaults.string(forKey: "verses"),
              let jsonData = jsonString.data(using: .utf8) else {
            print("StackWidget: No verses data found in App Group")
            return []
        }

        do {
            let verses = try JSONDecoder().decode([VerseData].self, from: jsonData)
            print("StackWidget: Loaded \(verses.count) verses from App Group")
            return verses
        } catch {
            print("StackWidget: Failed to decode verses: \(error)")
            return []
        }
    }

    static func loadEmptyMessage() -> String {
        let defaults = UserDefaults(suiteName: appGroupId)
        return defaults?.string(forKey: "empty") ?? "..."
    }

    static func loadCurrentBox() -> String {
        let defaults = UserDefaults(suiteName: appGroupId)
        return defaults?.string(forKey: "box") ?? "DUE"
    }

    static func loadTopicPreferred() -> Bool {
        let defaults = UserDefaults(suiteName: appGroupId)
        return defaults?.bool(forKey: "topicPreferred") ?? false
    }
}
