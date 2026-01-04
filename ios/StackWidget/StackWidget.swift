//
//  StackWidget.swift
//  StackWidget
//
//  Created by pes on 04.01.2026.
//

import WidgetKit
import SwiftUI

struct StackWidget: Widget {
    let kind: String = "StackWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: VerseTimelineProvider()) { entry in
            if #available(iOS 17.0, *) {
                StackWidgetEntryView(entry: entry)
                    .containerBackground(for: .widget) {
                        gradientBackground
                    }
            } else {
                StackWidgetEntryView(entry: entry)
                    .background(gradientBackground)
            }
        }
        .supportedFamilies(supportedFamilies)
    }

    private var gradientBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.7, green: 0, blue: 0),       // #b30000
                Color(red: 0.87, green: 0.07, blue: 0.2), // #dd1133
                Color(red: 0.53, green: 0, blue: 0.2)     // #880033
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var supportedFamilies: [WidgetFamily] {
        var families: [WidgetFamily] = [
            .systemSmall,
            .systemMedium,
            .systemLarge
        ]

        if #available(iOS 16.0, *) {
            families.append(.accessoryRectangular)
        }

        return families
    }
}

struct StackWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: VerseEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallVerseView(entry: entry)
        case .systemMedium:
            MediumVerseView(entry: entry)
        case .systemLarge:
            LargeVerseView(entry: entry)
        case .accessoryRectangular:
            if #available(iOS 16.0, *) {
                LockScreenVerseView(entry: entry)
            } else {
                EmptyView()
            }
        default:
            MediumVerseView(entry: entry)
        }
    }
}

@available(iOS 17.0, *)
#Preview("Small", as: .systemSmall) {
    StackWidget()
} timeline: {
    VerseEntry.sample
}

@available(iOS 17.0, *)
#Preview("Medium", as: .systemMedium) {
    StackWidget()
} timeline: {
    VerseEntry.sample
}

@available(iOS 17.0, *)
#Preview("Large", as: .systemLarge) {
    StackWidget()
} timeline: {
    VerseEntry.sample
}
