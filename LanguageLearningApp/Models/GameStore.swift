import Foundation
import Combine

/// Gamified progress: XP, streak, gem lives, lesson nodes, and daily quests.
final class GameStore: ObservableObject {
    static let shared = GameStore()

    static let maxHearts = 5
    static let startingGems = 40
    static let questionGemCost = 2
    static let wrongGemCost = 3
    static let lessonGemReward = 2
    static let practiceGemRestore = 8
    static let lessonXP = 5
    static let perfectBonus = 0
    static let talkXP = 10

    @Published private(set) var xp: Int = 0
    @Published private(set) var gems: Int = GameStore.startingGems
    @Published private(set) var hearts: Int = GameStore.maxHearts
    @Published private(set) var claimedPrizes: Set<String> = []
    @Published private(set) var streak: Int = 0
    @Published private(set) var completedLessons: Set<String> = []
    @Published private(set) var lessonStars: [String: Int] = [:]
    @Published private(set) var lessonScores: [String: String] = [:]
    @Published private(set) var testMarks: [String: String] = [:]
    @Published private(set) var lastPracticeDay: String = ""
    @Published private(set) var dailyLessonDone = false
    @Published private(set) var dailySpeakCount = 0
    @Published private(set) var dailyTalkDone = false
    @Published private(set) var questClaimed = false
    @Published private(set) var practicedDays: Set<String> = []
    @Published private(set) var chestsOpened = 0

    private let xpKey = "game.xp.v1"
    private let gemsKey = "game.gems.v1"
    private let heartsKey = "game.hearts.v1"
    private let streakKey = "game.streak.v1"
    private let lessonsKey = "game.lessons.v1"
    private let starsKey = "game.stars.v1"
    private let scoresKey = "game.scores.v1"
    private let testMarksKey = "game.testMarks.v1"
    private let lastDayKey = "game.lastDay.v1"
    private let heartsDayKey = "game.heartsDay.v1"
    private let dailyLessonKey = "game.dailyLesson.v1"
    private let dailySpeakKey = "game.dailySpeak.v1"
    private let dailyTalkKey = "game.dailyTalk.v1"
    private let questClaimedKey = "game.questClaimed.v1"
    private let dailyStampKey = "game.dailyStamp.v1"
    private let practicedDaysKey = "game.practicedDays.v1"
    private let chestsKey = "game.chests.v1"
    private let prizesKey = "game.prizes.v1"
    private let gemLivesKey = "game.gemLives.v1"

    private init() {
        let defaults = UserDefaults.standard
        xp = defaults.integer(forKey: xpKey)
        gems = defaults.object(forKey: gemsKey) as? Int ?? Self.startingGems
        hearts = defaults.object(forKey: heartsKey) as? Int ?? Self.maxHearts
        if let saved = defaults.array(forKey: prizesKey) as? [String] {
            claimedPrizes = Set(saved)
        }
        if defaults.object(forKey: gemLivesKey) == nil {
            gems = max(gems, Self.startingGems)
            defaults.set(true, forKey: gemLivesKey)
        }
        streak = defaults.integer(forKey: streakKey)
        if let saved = defaults.array(forKey: lessonsKey) {
            completedLessons = Set(saved.compactMap { $0 as? String })
        }
        if let saved = defaults.dictionary(forKey: starsKey) {
            lessonStars = saved.compactMapValues { value in
                if let number = value as? Int { return number }
                if let number = value as? NSNumber { return number.intValue }
                return nil
            }
        }
        if let saved = defaults.dictionary(forKey: scoresKey) {
            lessonScores = saved.compactMapValues { $0 as? String }
        }
        if let saved = defaults.dictionary(forKey: testMarksKey) {
            testMarks = saved.compactMapValues { $0 as? String }
        }
        lastPracticeDay = defaults.string(forKey: lastDayKey) ?? ""
        if let saved = defaults.array(forKey: practicedDaysKey) as? [String] {
            practicedDays = Set(saved)
        } else if !lastPracticeDay.isEmpty {
            practicedDays = [lastPracticeDay]
        }
        chestsOpened = defaults.integer(forKey: chestsKey)
        refreshDailyState()
        persist()
    }

    /// Debug builds keep gem lives unlimited so lessons never stop for credits.
    static var unlimitedGems: Bool {
        #if DEBUG
        true
        #else
        false
        #endif
    }

    var gemDisplay: String {
        Self.unlimitedGems ? "∞" : "\(gems)"
    }

    var canAffordQuestion: Bool {
        Self.unlimitedGems || gems >= Self.questionGemCost
    }

    func spendQuestionGems(correct: Bool) {
        guard !Self.unlimitedGems else { return }
        let cost = correct ? Self.questionGemCost : Self.wrongGemCost
        gems = max(0, gems - cost)
        persist()
    }

    func restorePracticeGems() {
        gems += Self.practiceGemRestore
        persist()
    }

    func isPrizeClaimed(_ prizeId: String) -> Bool {
        claimedPrizes.contains(prizeId)
    }

    @discardableResult
    func claimPrize(_ prizeId: String, reward: Int) -> Int {
        guard !claimedPrizes.contains(prizeId) else { return 0 }
        claimedPrizes.insert(prizeId)
        gems += max(reward, 5)
        persist()
        return max(reward, 5)
    }

    func lessonKey(courseId: String, nodeId: String) -> String {
        "\(courseId)#\(nodeId)"
    }

    func isLessonCompleted(courseId: String, nodeId: String) -> Bool {
        completedLessons.contains(lessonKey(courseId: courseId, nodeId: nodeId))
    }

    func stars(courseId: String, nodeId: String) -> Int {
        lessonStars[lessonKey(courseId: courseId, nodeId: nodeId)] ?? 0
    }

    func unitStars(courseId: String, nodeIds: [String]) -> Int {
        let earned = nodeIds.map { stars(courseId: courseId, nodeId: $0) }.filter { $0 > 0 }
        if let best = earned.max() { return best }
        return nodeIds.contains(where: { isLessonCompleted(courseId: courseId, nodeId: $0) }) ? 1 : 0
    }

    func isUnitCleared(courseId: String, nodeIds: [String]) -> Bool {
        !nodeIds.isEmpty && nodeIds.allSatisfy { isLessonCompleted(courseId: courseId, nodeId: $0) }
    }

    func scoreLabel(courseId: String, nodeId: String) -> String? {
        lessonScores[lessonKey(courseId: courseId, nodeId: nodeId)]
    }

    func testResult(courseId: String, testId: String) -> (correct: Int, total: Int, marks: Int)? {
        guard let label = testMarks[lessonKey(courseId: courseId, nodeId: testId)] else { return nil }
        let parts = label.split(separator: "/")
        guard parts.count == 2, let correct = Int(parts[0]), let total = Int(parts[1]), total > 0 else { return nil }
        return (correct, total, SkillTestCatalog.marks(correct: correct, total: total))
    }

    func recordTest(courseId: String, testId: String, correct: Int, total: Int) {
        let key = lessonKey(courseId: courseId, nodeId: testId)
        let previous = testResult(courseId: courseId, testId: testId)?.correct ?? -1
        if correct >= previous {
            testMarks[key] = "\(correct)/\(total)"
        }
        persist()
    }

    func isBlockTestCleared(courseId: String, test: BlockSkillTest) -> Bool {
        isLessonCompleted(courseId: courseId, nodeId: test.nodeId)
    }

    func scorePair(courseId: String, nodeId: String) -> (correct: Int, total: Int)? {
        guard let label = scoreLabel(courseId: courseId, nodeId: nodeId) else { return nil }
        let parts = label.split(separator: "/")
        guard parts.count == 2, let correct = Int(parts[0]), let total = Int(parts[1]) else { return nil }
        return (correct, total)
    }

    func hasGoodScore(courseId: String, nodeId: String) -> Bool {
        guard let pair = scorePair(courseId: courseId, nodeId: nodeId), pair.total > 0 else { return false }
        if pair.total == 10 { return pair.correct >= 9 }
        return Double(pair.correct) / Double(pair.total) >= 0.9
    }

    func recentPercent(courseId: String) -> Int {
        let prefix = "\(courseId)#"
        let pairs = lessonScores.compactMap { key, label -> (Int, Int)? in
            guard key.hasPrefix(prefix) else { return nil }
            let parts = label.split(separator: "/")
            guard parts.count == 2, let correct = Int(parts[0]), let total = Int(parts[1]), total > 0 else { return nil }
            return (correct, total)
        }
        guard !pairs.isEmpty else { return 0 }
        let correct = pairs.reduce(0) { $0 + $1.0 }
        let total = pairs.reduce(0) { $0 + $1.1 }
        return Int((Double(correct) / Double(total) * 100).rounded())
    }

    func unitScoreLabel(courseId: String, nodeIds: [String]) -> String? {
        let pairs = nodeIds.compactMap { scorePair(courseId: courseId, nodeId: $0) }
        guard pairs.count == nodeIds.count, !pairs.isEmpty else { return nil }
        let correct = pairs.reduce(0) { $0 + $1.correct }
        let total = pairs.reduce(0) { $0 + $1.total }
        return "\(correct)/\(total)"
    }

    func completedCount(courseId: String, nodeIds: [String]) -> Int {
        nodeIds.filter { isLessonCompleted(courseId: courseId, nodeId: $0) }.count
    }

    /// First incomplete node is current; earlier nodes stay open for review.
    func isNodeUnlocked(courseId: String, nodeId: String, orderedIds: [String]) -> Bool {
        guard let index = orderedIds.firstIndex(of: nodeId) else { return false }
        if index == 0 { return true }
        return isLessonCompleted(courseId: courseId, nodeId: orderedIds[index - 1])
            || isLessonCompleted(courseId: courseId, nodeId: nodeId)
    }

    func currentNodeId(courseId: String, orderedIds: [String]) -> String? {
        orderedIds.first { !isLessonCompleted(courseId: courseId, nodeId: $0) } ?? orderedIds.last
    }

    func loseHeart() {
        guard hearts > 0 else { return }
        hearts -= 1
        persist()
    }

    func restoreHeart() {
        hearts = min(Self.maxHearts, hearts + 1)
        persist()
    }

    func refillHeartsWithGems() -> Bool {
        guard hearts < Self.maxHearts else { return false }
        if !Self.unlimitedGems {
            guard gems >= 10 else { return false }
            gems -= 10
        }
        hearts = Self.maxHearts
        persist()
        return true
    }

    func recordSpeakingTurn() {
        refreshDailyState()
        dailySpeakCount += 1
        persist()
    }

    func recordTalkSession() {
        refreshDailyState()
        dailyTalkDone = true
        addXP(Self.talkXP)
        markPracticedToday()
        persist()
    }

    func completeLesson(courseId: String, nodeId: String, correct: Int, total: Int) {
        refreshDailyState()
        let key = lessonKey(courseId: courseId, nodeId: nodeId)
        let percent = total > 0 ? Int((Double(correct) / Double(total) * 100).rounded()) : 0
        let starCount = percent >= 95 ? 3 : (percent >= 80 ? 2 : 1)
        let previous = lessonStars[key] ?? 0
        if starCount > previous {
            lessonStars[key] = starCount
        }
        let previousScore = scorePair(courseId: courseId, nodeId: nodeId)?.correct ?? -1
        if correct >= previousScore {
            lessonScores[key] = "\(correct)/\(total)"
        }
        let firstClear = !completedLessons.contains(key)
        completedLessons.insert(key)
        var gained = Self.lessonXP
        if percent == 100 { gained += Self.perfectBonus }
        if firstClear { gems += Self.lessonGemReward }
        addXP(gained)
        dailyLessonDone = true
        markPracticedToday()
        persist()
    }

    /// One city lesson clears every saved point for that city, with a single XP and gem award.
    func completeCity(courseId: String, nodeIds: [String], scoredNodeId: String, correct: Int, total: Int) {
        completeLesson(courseId: courseId, nodeId: scoredNodeId, correct: correct, total: total)
        let earnedStars = max(stars(courseId: courseId, nodeId: scoredNodeId), 1)
        let score = "\(correct)/\(total)"
        for id in nodeIds where id != scoredNodeId {
            let key = lessonKey(courseId: courseId, nodeId: id)
            completedLessons.insert(key)
            if earnedStars > (lessonStars[key] ?? 0) {
                lessonStars[key] = earnedStars
            }
            if lessonScores[key] == nil {
                lessonScores[key] = score
            }
        }
        persist()
    }

    /// Starting at a later CEFR level clears the earlier cities so the first module matches that level.
    func placeAtStart(courseId: String, units: [LessonUnit], startLevel: String) {
        let startUnit = CourseStartCatalog.startUnit(for: startLevel, courseId: courseId)
        guard startUnit > 1 else { return }
        for unit in units where unit.index < startUnit {
            markLessonsCleared(courseId: courseId, nodeIds: unit.nodes.map(\.id), stars: 1)
        }
        for test in SkillTestCatalog.blockTests(for: courseId) where test.afterLessonCount < startUnit {
            markLessonsCleared(courseId: courseId, nodeIds: [test.nodeId], stars: 1)
        }
        for exam in ModuleExamCatalog.exams(for: courseId) {
            guard let last = exam.practices.last,
                  let lastIndex = PracticePathCatalog.practices(for: courseId).firstIndex(where: { $0.id == last.id }),
                  lastIndex + 1 < startUnit else { continue }
            markLessonsCleared(courseId: courseId, nodeIds: [exam.nodeId], stars: 1)
        }
    }

    /// Older saves stored several lessons inside one city. A finished lesson now clears that city.
    func reconcileCityStages(courseId: String, units: [(id: String, nodeIds: [String])]) {
        var changed = false
        for unit in units {
            let started = unit.nodeIds.contains { isLessonCompleted(courseId: courseId, nodeId: $0) }
            let cleared = isUnitCleared(courseId: courseId, nodeIds: unit.nodeIds)
            guard started, !cleared else { continue }
            let earned = max(unitStars(courseId: courseId, nodeIds: unit.nodeIds), 1)
            for id in unit.nodeIds {
                let key = lessonKey(courseId: courseId, nodeId: id)
                if completedLessons.insert(key).inserted { changed = true }
                if (lessonStars[key] ?? 0) < earned {
                    lessonStars[key] = earned
                    changed = true
                }
            }
        }
        if changed { persist() }
    }

    private func markLessonsCleared(courseId: String, nodeIds: [String], stars earned: Int) {
        for id in nodeIds {
            let key = lessonKey(courseId: courseId, nodeId: id)
            completedLessons.insert(key)
            if earned > (lessonStars[key] ?? 0) {
                lessonStars[key] = earned
            }
        }
        persist()
    }

    func claimDailyQuest() -> Bool {
        refreshDailyState()
        guard !questClaimed, dailyQuestComplete else { return false }
        questClaimed = true
        gems += 8
        addXP(20)
        chestsOpened += 1
        persist()
        return true
    }

    func openLessonChest(reward: Int = 5) {
        gems += max(reward, 5)
        chestsOpened += 1
        persist()
    }

    func practiced(on stamp: String) -> Bool {
        practicedDays.contains(stamp)
    }

    var unlockedAchievements: [String] {
        var items: [String] = []
        if !completedLessons.isEmpty { items.append("first-stage") }
        if streak >= 3 { items.append("streak-3") }
        if streak >= 7 { items.append("streak-7") }
        if xp >= 100 { items.append("xp-100") }
        if chestsOpened > 0 { items.append("chest") }
        if lessonScores.values.contains(where: { $0.hasPrefix("10/") || $0.split(separator: "/").first == $0.split(separator: "/").last }) {
            items.append("perfect")
        }
        return items
    }

    var dailyQuestComplete: Bool {
        dailyLessonDone && dailySpeakCount >= 2 && dailyTalkDone
    }

    var dailyQuestProgress: Double {
        var done = 0.0
        if dailyLessonDone { done += 1 }
        done += min(Double(dailySpeakCount) / 2.0, 1)
        if dailyTalkDone { done += 1 }
        return done / 3.0
    }

    private func addXP(_ amount: Int) {
        xp += amount
    }

    private func markPracticedToday() {
        let today = Self.dayStamp()
        if lastPracticeDay == today { return }
        if lastPracticeDay == Self.dayStamp(offset: -1) {
            streak += 1
        } else {
            streak = 1
        }
        lastPracticeDay = today
        practicedDays.insert(today)
    }

    private func refreshDailyState() {
        let today = Self.dayStamp()
        let stamp = UserDefaults.standard.string(forKey: dailyStampKey) ?? ""
        if stamp != today {
            dailyLessonDone = false
            dailySpeakCount = 0
            dailyTalkDone = false
            questClaimed = false
            UserDefaults.standard.set(today, forKey: dailyStampKey)
            persist()
        } else {
            dailyLessonDone = UserDefaults.standard.bool(forKey: dailyLessonKey)
            dailySpeakCount = UserDefaults.standard.integer(forKey: dailySpeakKey)
            dailyTalkDone = UserDefaults.standard.bool(forKey: dailyTalkKey)
            questClaimed = UserDefaults.standard.bool(forKey: questClaimedKey)
        }
        if lastPracticeDay != today, lastPracticeDay != Self.dayStamp(offset: -1), !lastPracticeDay.isEmpty {
            streak = 0
        }
    }

    private func refillHeartsIfNeeded() {
        let today = Self.dayStamp()
        let stamp = UserDefaults.standard.string(forKey: heartsDayKey) ?? ""
        if stamp != today {
            hearts = Self.maxHearts
            UserDefaults.standard.set(today, forKey: heartsDayKey)
            persist()
        }
    }

    private func persist() {
        let defaults = UserDefaults.standard
        defaults.set(xp, forKey: xpKey)
        defaults.set(gems, forKey: gemsKey)
        defaults.set(hearts, forKey: heartsKey)
        defaults.set(streak, forKey: streakKey)
        defaults.set(Array(completedLessons), forKey: lessonsKey)
        defaults.set(lessonStars, forKey: starsKey)
        defaults.set(lessonScores, forKey: scoresKey)
        defaults.set(testMarks, forKey: testMarksKey)
        defaults.set(lastPracticeDay, forKey: lastDayKey)
        defaults.set(dailyLessonDone, forKey: dailyLessonKey)
        defaults.set(dailySpeakCount, forKey: dailySpeakKey)
        defaults.set(dailyTalkDone, forKey: dailyTalkKey)
        defaults.set(questClaimed, forKey: questClaimedKey)
        defaults.set(Array(practicedDays), forKey: practicedDaysKey)
        defaults.set(chestsOpened, forKey: chestsKey)
        defaults.set(Array(claimedPrizes), forKey: prizesKey)
    }

    static func dayStamp(offset: Int = 0) -> String {
        let date = Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date()
        return dayStamp(for: date)
    }

    static func dayStamp(for date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 0, comps.month ?? 0, comps.day ?? 0)
    }
}
