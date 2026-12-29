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
    static var practices: [PracticeItem] {
        practices(for: UserProfileStore.shared.selectedCourseId)
    }

    static func practices(for courseId: String?) -> [PracticeItem] {
        courseId == "swedish" ? swedishPractices : defaultPractices
    }

    static var groups: [PracticeLevelGroup] {
        groups(for: UserProfileStore.shared.selectedCourseId)
    }

    static func groups(for courseId: String?) -> [PracticeLevelGroup] {
        let order = courseId == "swedish"
            ? ["A0", "A1", "A2", "B1", "B2", "C1", "C2"]
            : ["A1", "A2", "B1", "B2", "C1", "C2"]
        let items = practices(for: courseId)
        return order.compactMap { level in
            let levelItems = items.filter { $0.level == level }
            guard !levelItems.isEmpty else { return nil }
            return PracticeLevelGroup(level: level, title: levelTitle(level), practices: levelItems)
        }
    }

    static func practice(forWeek week: Int, courseId: String? = nil) -> PracticeItem? {
        practices(for: courseId ?? UserProfileStore.shared.selectedCourseId).first { $0.weekNumber == week }
    }

    static func practice(at index: Int, courseId: String? = nil) -> PracticeItem? {
        let items = practices(for: courseId ?? UserProfileStore.shared.selectedCourseId)
        return items.indices.contains(index) ? items[index] : nil
    }

    static func index(forWeek week: Int, courseId: String? = nil) -> Int? {
        practices(for: courseId ?? UserProfileStore.shared.selectedCourseId).firstIndex { $0.weekNumber == week }
    }

    static func band(forPracticeIndex index: Int, courseId: String? = nil) -> PracticeBand {
        practice(at: max(index - 1, 0), courseId: courseId)?.band ?? .sentence
    }

    static func cefrLabel(forPracticeIndex index: Int, courseId: String? = nil) -> String {
        practice(at: max(index - 1, 0), courseId: courseId)?.level ?? "A1"
    }

    static func startIndex(for startLevel: String, courseId: String? = nil) -> Int {
        let items = practices(for: courseId ?? UserProfileStore.shared.selectedCourseId)
        let level: String
        switch startLevel {
        case "a0": level = "A0"
        case "a2": level = "A2"
        case "b1": level = "B1"
        case "b2": level = "B2"
        case "c1": level = "C1"
        case "c2": level = "C2"
        case "a1":
            if items.contains(where: { $0.level == "A0" }) {
                return (items.firstIndex { $0.level == "A1" } ?? 0) + 1
            }
            return 1
        default:
            return 1
        }
        return (items.firstIndex { $0.level == level } ?? 0) + 1
    }

    static func isLevelComplete(_ level: String, clearedWeeks: Set<Int>, courseId: String? = nil) -> Bool {
        let items = practices(for: courseId ?? UserProfileStore.shared.selectedCourseId).filter { $0.level == level }
        return !items.isEmpty && items.allSatisfy { clearedWeeks.contains($0.weekNumber) }
    }

    static func isLastPracticeOfLevel(_ practice: PracticeItem, courseId: String? = nil) -> Bool {
        practices(for: courseId ?? UserProfileStore.shared.selectedCourseId).last { $0.level == practice.level }?.id == practice.id
    }

    static func levelTitle(_ level: String) -> String {
        switch level {
        case "A0": return "A0 · Absolute beginner"
        case "A1": return "A1 · Beginner"
        case "A2": return "A2 · Everyday"
        case "B1": return "B1 · Independent"
        case "B2": return "B2 · Confident"
        case "C1": return "C1 · Advanced"
        default: return "C2 · Mastery"
        }
    }

    private static let defaultPractices: [PracticeItem] = [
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

    /// Full Swedish path from the A0–C2 content plan. Other languages keep the shorter starter path.
    static let swedishPractices: [PracticeItem] = [
        item("sv-a0-alphabet", 1, "A0", "Alphabet and Å Ä Ö", "Letters, names, and Swedish characters", "textformat.abc", .alphabet),
        item("sv-a0-sounds", 2, "A0", "Pronunciation", "Sound and letter relationships", "waveform", .alphabet),
        item("sv-a0-greetings", 3, "A0", "Greetings", "Hello, thanks, and polite words", "hand.wave.fill", .words),
        item("sv-a0-names", 4, "A0", "Names and details", "Name, age, and where you live", "person.fill", .words),
        item("sv-a0-numbers", 5, "A0", "Numbers, dates, time", "Count, days, and clock time", "number", .words),
        item("sv-a0-countries", 6, "A0", "Countries and languages", "Where you are from", "globe.europe.africa.fill", .words),
        item("sv-a0-family", 7, "A0", "Family and objects", "People and everyday things", "person.2.fill", .words),
        item("sv-a0-colours", 8, "A0", "Colours and shapes", "Simple descriptions", "paintpalette.fill", .words),
        item("sv-a0-calendar", 9, "A0", "Days, months, seasons", "The calendar year", "calendar", .words),
        item("sv-a0-classroom", 10, "A0", "Questions and classroom", "Ask, repeat, and understand", "questionmark.bubble.fill", .shortPhrase),
        item("sv-a1-introduce", 11, "A1", "Introducing yourself", "Name, home, and language", "person.crop.circle", .shortPhrase),
        item("sv-a1-family", 12, "A1", "Family and relationships", "People close to you", "figure.2.and.child.holdinghands", .shortPhrase),
        item("sv-a1-home", 13, "A1", "Home and rooms", "Where things are at home", "house.fill", .shortPhrase),
        item("sv-a1-food", 14, "A1", "Food and restaurants", "Order food and drink", "fork.knife", .shortPhrase),
        item("sv-a1-shopping", 15, "A1", "Shopping and prices", "Buy something and pay", "cart.fill", .shortPhrase),
        item("sv-a1-routine", 16, "A1", "Daily routines", "What you do in a day", "sun.max.fill", .sentence),
        item("sv-a1-hobbies", 17, "A1", "Hobbies and free time", "What you like to do", "figure.run", .sentence),
        item("sv-a1-work", 18, "A1", "Work and professions", "Jobs and workplaces", "briefcase.fill", .sentence),
        item("sv-a1-transport", 19, "A1", "Transport and directions", "Find your way", "tram.fill", .sentence),
        item("sv-a1-weather", 20, "A1", "Weather and seasons", "Talk about the weather", "cloud.sun.fill", .sentence),
        item("sv-a2-people", 21, "A2", "People and personality", "Describe a person", "person.text.rectangle", .sentence),
        item("sv-a2-health", 22, "A2", "Health and appointments", "Say how you feel and book a time", "cross.case.fill", .sentence),
        item("sv-a2-education", 23, "A2", "Education and learning", "Classes, homework, and school", "book.fill", .sentence),
        item("sv-a2-workplace", 24, "A2", "Workplace and colleagues", "Workdays and simple tasks", "building.2.fill", .sentence),
        item("sv-a2-travel", 25, "A2", "Travel and accommodation", "Tickets, hotels, and bags", "airplane", .sentence),
        item("sv-a2-plans", 26, "A2", "Plans and appointments", "Arrange a time to meet", "calendar.badge.clock", .sentence),
        item("sv-a2-housing", 27, "A2", "Housing and renting", "Flats, rent, and neighbours", "key.fill", .sentence),
        item("sv-a2-social", 28, "A2", "Social activities", "Invite, accept, and decline", "party.popper.fill", .sentence),
        item("sv-a2-childhood", 29, "A2", "Childhood and the past", "Talk about earlier years", "clock.fill", .sentence),
        item("sv-a2-future", 30, "A2", "Future plans", "Ambitions and next steps", "flag.fill", .sentence),
        item("sv-b1-professional", 31, "B1", "Professional life", "Work tasks and experience", "briefcase.circle.fill", .paragraph),
        item("sv-b1-society", 32, "B1", "Swedish society", "Everyday life and culture", "building.columns.fill", .paragraph),
        item("sv-b1-relationships", 33, "B1", "Relationships and social issues", "Friends, family, and community", "heart.fill", .paragraph),
        item("sv-b1-technology", 34, "B1", "Technology and digital life", "Phones, apps, and the internet", "desktopcomputer", .paragraph),
        item("sv-b1-environment", 35, "B1", "Environment", "Nature, waste, and sustainability", "leaf.fill", .paragraph),
        item("sv-b1-news", 36, "B1", "News and current affairs", "Summarize a short news story", "newspaper.fill", .paragraph),
        item("sv-b1-career", 37, "B1", "Education and career", "Studies, courses, and jobs", "graduationcap.fill", .paragraph),
        item("sv-b1-travel", 38, "B1", "Travel experiences", "Trips, delays, and memories", "map.fill", .paragraph),
        item("sv-b1-opinions", 39, "B1", "Opinions and arguments", "Say what you think and why", "quote.bubble.fill", .paragraph),
        item("sv-b1-problems", 40, "B1", "Problem-solving", "Explain a problem and a solution", "wrench.and.screwdriver.fill", .paragraph),
        item("sv-b2-professional", 41, "B2", "Professional communication", "Meetings, email, and updates", "envelope.fill", .paragraph),
        item("sv-b2-business", 42, "B2", "Business and economics", "Prices, work, and the economy", "chart.line.uptrend.xyaxis", .paragraph),
        item("sv-b2-politics", 43, "B2", "Politics and society", "Public issues and civic life", "building.columns", .paragraph),
        item("sv-b2-science", 44, "B2", "Science and technology", "Explain a process or discovery", "atom", .paragraph),
        item("sv-b2-media", 45, "B2", "Media and journalism", "Compare reports and headlines", "dot.radiowaves.left.and.right", .paragraph),
        item("sv-b2-psychology", 46, "B2", "Psychology and behaviour", "Habits, stress, and motivation", "brain.head.profile", .paragraph),
        item("sv-b2-discussion", 47, "B2", "Advanced discussions", "Agree, challenge, and conclude", "bubble.left.and.bubble.right.fill", .paragraph),
        item("sv-b2-academic", 48, "B2", "Academic communication", "Present a short academic point", "text.book.closed.fill", .paragraph),
        item("sv-b2-negotiation", 49, "B2", "Negotiations and presentations", "Propose, bargain, and present", "person.wave.2.fill", .paragraph),
        item("sv-b2-critical", 50, "B2", "Critical thinking", "Weigh evidence and claims", "checkmark.seal.fill", .paragraph),
        item("sv-c1-academic", 51, "C1", "Academic Swedish", "Precise study language", "books.vertical.fill", .paragraph),
        item("sv-c1-writing", 52, "C1", "Professional writing", "Formal letters and reports", "pencil.and.outline", .paragraph),
        item("sv-c1-literature", 53, "C1", "Swedish literature", "Theme, voice, and interpretation", "book.closed.fill", .paragraph),
        item("sv-c1-journalism", 54, "C1", "Advanced journalism", "Angle, source, and tone", "newspaper", .paragraph),
        item("sv-c1-culture", 55, "C1", "Culture and history", "Discuss a cultural question", "theatermasks.fill", .paragraph),
        item("sv-c1-debates", 56, "C1", "Complex social debates", "Hold a nuanced position", "megaphone.fill", .paragraph),
        item("sv-c1-research", 57, "C1", "Research and presentations", "Method, result, and limit", "chart.bar.doc.horizontal", .paragraph),
        item("sv-c1-rhetoric", 58, "C1", "Rhetoric and persuasion", "Build a convincing case", "quote.opening", .paragraph),
        item("sv-c1-idioms", 59, "C1", "Idioms and expressions", "Natural Swedish phrasing", "text.quote", .paragraph),
        item("sv-c1-texts", 60, "C1", "Interpreting complex texts", "Implied meaning and tone", "doc.text.magnifyingglass", .paragraph),
        item("sv-c2-literary", 61, "C2", "Literary analysis", "Style, structure, and effect", "text.alignleft", .paragraph),
        item("sv-c2-research", 62, "C2", "Advanced academic research", "Synthesize several sources", "doc.on.doc.fill", .paragraph),
        item("sv-c2-executive", 63, "C2", "Specialist communication", "Precise professional language", "person.crop.rectangle.stack.fill", .paragraph),
        item("sv-c2-culture", 64, "C2", "Cultural references", "Idiom, allusion, and context", "sparkles", .paragraph),
        item("sv-c2-rhetoric", 65, "C2", "Advanced rhetoric", "Audience, purpose, and stance", "speaker.wave.3.fill", .paragraph),
        item("sv-c2-philosophy", 66, "C2", "Political and philosophical talk", "Abstract claims and replies", "lightbulb.fill", .paragraph),
        item("sv-c2-terminology", 67, "C2", "Specialized terminology", "Field-specific vocabulary", "character.book.closed.fill", .paragraph),
        item("sv-c2-interpretation", 68, "C2", "Critical interpretation", "Read between the lines", "eye.fill", .paragraph),
        item("sv-c2-style", 69, "C2", "Stylistic precision", "Register, tone, and nuance", "slider.horizontal.3", .paragraph),
        item("sv-c2-near-native", 70, "C2", "Near-native communication", "Flexible, precise Swedish", "star.circle.fill", .paragraph)
    ]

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
