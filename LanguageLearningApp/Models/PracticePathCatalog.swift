import Foundation

enum PracticeBand: String {
    case alphabet
    case words
    case shortPhrase
    case sentence
    case paragraph
}

struct PracticeItem: Identifiable, Hashable {
    let id: String
    let weekNumber: Int
    let level: String
    let title: String
    let subtitle: String
    let icon: String
    let band: PracticeBand
}

struct PracticeLevelGroup: Identifiable, Hashable {
    var id: String { level }
    let level: String
    let title: String
    let practices: [PracticeItem]
}

enum PracticePathCatalog {
    static let practices: [PracticeItem] = [
        item("alphabets", 1, "A1", "Alphabets", "Letters and sounds", "textformat.abc", .alphabet),
        item("words", 2, "A1", "Words", "First useful words", "textformat", .words),
        item("phrases", 12, "A1", "Phrases", "Short everyday lines", "text.bubble.fill", .shortPhrase),
        item("greetings", 3, "A1", "Greetings", "Say hello and goodbye", "hand.wave.fill", .shortPhrase),
        item("introduce", 13, "A1", "Introduce yourself", "Name, home, and language", "person.fill", .shortPhrase),
        item("numbers", 14, "A1", "Numbers", "Count and ask how many", "number", .words),
        item("family", 5, "A1", "Family", "People close to you", "person.2.fill", .shortPhrase),
        item("grocery", 15, "A1", "Grocery", "Food you buy in a shop", "cart.fill", .shortPhrase),
        item("restaurant", 4, "A1", "Order in a restaurant", "Ask for food and drink", "fork.knife", .shortPhrase),
        item("sentences", 16, "A1", "Sentences", "Simple A1 sentences", "text.alignleft", .sentence),
        item("routine", 6, "A2", "Daily routine", "What you do in a day", "sun.max.fill", .sentence),
        item("places", 7, "A2", "Places in town", "Where things are", "building.2.fill", .sentence),
        item("shopping", 17, "A2", "Shopping", "Buy something and pay", "bag.fill", .sentence),
        item("directions", 18, "A2", "Asking directions", "Find your way", "map.fill", .sentence),
        item("plans", 19, "A2", "Making plans", "Say what you will do", "calendar", .sentence),
        item("past", 8, "B1", "Plans and the past", "Talk about before and next", "clock.fill", .sentence),
        item("travel", 20, "B1", "Travel", "Tickets, times, and bags", "tram.fill", .sentence),
        item("health", 21, "B1", "Health", "Say how you feel", "cross.case.fill", .sentence),
        item("opinions", 9, "B2", "Opinions", "Say what you think", "quote.bubble.fill", .paragraph),
        item("discussion", 22, "B2", "Discussion", "Agree, add, and conclude", "bubble.left.and.bubble.right.fill", .paragraph),
        item("work", 10, "C1", "Work", "Jobs and experience", "briefcase.fill", .paragraph),
        item("study", 23, "C1", "Study", "Classes and assignments", "book.fill", .paragraph),
        item("nuance", 11, "C2", "Nuance", "Balance two sides", "slider.horizontal.3", .paragraph),
        item("debate", 24, "C2", "Debate", "Claim, proof, and reply", "megaphone.fill", .paragraph)
    ]

    static var groups: [PracticeLevelGroup] {
        let order = ["A1", "A2", "B1", "B2", "C1", "C2"]
        return order.compactMap { level in
            let items = practices.filter { $0.level == level }
            guard !items.isEmpty else { return nil }
            return PracticeLevelGroup(level: level, title: levelTitle(level), practices: items)
        }
    }

    static func practice(forWeek week: Int) -> PracticeItem? {
        practices.first { $0.weekNumber == week }
    }

    static func practice(at index: Int) -> PracticeItem? {
        practices.indices.contains(index) ? practices[index] : nil
    }

    static func index(forWeek week: Int) -> Int? {
        practices.firstIndex { $0.weekNumber == week }
    }

    static func band(forPracticeIndex index: Int) -> PracticeBand {
        practice(at: max(index - 1, 0))?.band ?? .sentence
    }

    static func cefrLabel(forPracticeIndex index: Int) -> String {
        practice(at: max(index - 1, 0))?.level ?? "A1"
    }

    static func startIndex(for startLevel: String) -> Int {
        let level: String
        switch startLevel {
        case "a2": level = "A2"
        case "b1": level = "B1"
        case "b2": level = "B2"
        case "c1": level = "C1"
        case "c2": level = "C2"
        default: return 1
        }
        return (practices.firstIndex { $0.level == level } ?? 0) + 1
    }

    static func isLevelComplete(_ level: String, clearedWeeks: Set<Int>) -> Bool {
        let items = practices.filter { $0.level == level }
        return !items.isEmpty && items.allSatisfy { clearedWeeks.contains($0.weekNumber) }
    }

    static func isLastPracticeOfLevel(_ practice: PracticeItem) -> Bool {
        practices.last { $0.level == practice.level }?.id == practice.id
    }

    static func levelTitle(_ level: String) -> String {
        switch level {
        case "A1": return "A1 · Beginner"
        case "A2": return "A2 · Everyday"
        case "B1": return "B1 · Independent"
        case "B2": return "B2 · Confident"
        case "C1": return "C1 · Advanced"
        default: return "C2 · Mastery"
        }
    }

    private static func item(
        _ id: String,
        _ week: Int,
        _ level: String,
        _ title: String,
        _ subtitle: String,
        _ icon: String,
        _ band: PracticeBand
    ) -> PracticeItem {
        PracticeItem(id: id, weekNumber: week, level: level, title: title, subtitle: subtitle, icon: icon, band: band)
    }
}
