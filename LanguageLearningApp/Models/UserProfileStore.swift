import Foundation
import Combine

/// Persists the learner's regional (UI) language and the single active course to learn.
final class UserProfileStore: ObservableObject {
    static let shared = UserProfileStore()

    @Published var uiLanguageCode: String {
        didSet { UserDefaults.standard.set(uiLanguageCode, forKey: Keys.uiLanguage) }
    }

    @Published var selectedCourseId: String? {
        didSet { UserDefaults.standard.set(selectedCourseId, forKey: Keys.courseId) }
    }

    @Published var avatarSkinIndex: Int {
        didSet { UserDefaults.standard.set(avatarSkinIndex, forKey: Keys.avatarSkin) }
    }

    @Published var avatarOutfitIndex: Int {
        didSet { UserDefaults.standard.set(avatarOutfitIndex, forKey: Keys.avatarOutfit) }
    }

    @Published var ageBand: String {
        didSet { UserDefaults.standard.set(ageBand, forKey: Keys.ageBand) }
    }

    @Published var startLevel: String {
        didSet { UserDefaults.standard.set(startLevel, forKey: Keys.startLevel) }
    }

    @Published var launchFirstLesson: Bool {
        didSet { UserDefaults.standard.set(launchFirstLesson, forKey: Keys.launchFirstLesson) }
    }

    @Published var dailyGoalMinutes: Int {
        didSet { UserDefaults.standard.set(dailyGoalMinutes, forKey: Keys.dailyGoal) }
    }

    var hasCompletedOnboarding: Bool {
        selectedCourseId != nil
    }

    private enum Keys {
        static let uiLanguage = "profile.uiLanguage.v1"
        static let courseId = "profile.selectedCourseId.v1"
        static let avatarSkin = "profile.avatarSkin.v1"
        static let avatarOutfit = "profile.avatarOutfit.v1"
        static let ageBand = "profile.ageBand.v1"
        static let startLevel = "profile.startLevel.v1"
        static let launchFirstLesson = "profile.launchFirstLesson.v1"
        static let dailyGoal = "profile.dailyGoalMinutes.v1"
    }

    private init() {
        uiLanguageCode = UserDefaults.standard.string(forKey: Keys.uiLanguage)
            ?? Locale.current.language.languageCode?.identifier
            ?? "en"
        let savedCourse = UserDefaults.standard.string(forKey: Keys.courseId)
        let offeredCourses = ["ielts_english", "spanish", "french", "german", "swedish"]
        if let savedCourse, offeredCourses.contains(savedCourse) {
            selectedCourseId = savedCourse
        } else {
            selectedCourseId = nil
            if savedCourse != nil {
                UserDefaults.standard.removeObject(forKey: Keys.courseId)
            }
        }
        avatarSkinIndex = UserDefaults.standard.object(forKey: Keys.avatarSkin) as? Int ?? 2
        avatarOutfitIndex = UserDefaults.standard.object(forKey: Keys.avatarOutfit) as? Int ?? 0
        ageBand = UserDefaults.standard.string(forKey: Keys.ageBand) ?? "adult"
        startLevel = UserDefaults.standard.string(forKey: Keys.startLevel) ?? "zero"
        launchFirstLesson = UserDefaults.standard.bool(forKey: Keys.launchFirstLesson)
        dailyGoalMinutes = UserDefaults.standard.object(forKey: Keys.dailyGoal) as? Int ?? 10
    }

    func completeOnboarding(uiLanguageCode: String, courseId: String, ageBand: String, startLevel: String, dailyGoalMinutes: Int) {
        self.uiLanguageCode = uiLanguageCode
        self.ageBand = ageBand
        self.startLevel = startLevel
        self.dailyGoalMinutes = dailyGoalMinutes
        self.launchFirstLesson = true
        self.selectedCourseId = courseId
    }

    func changeCourse(to courseId: String) {
        selectedCourseId = courseId
    }

    func resetOnboarding() {
        selectedCourseId = nil
    }
}

struct RegionalLanguage: Identifiable, Hashable {
    let code: String
    let name: String
    let nativeName: String
    let flagEmoji: String

    var id: String { code }

    static let supported: [RegionalLanguage] = [
        .init(code: "en", name: "English", nativeName: "English", flagEmoji: "🇬🇧"),
        .init(code: "es", name: "Spanish", nativeName: "Español", flagEmoji: "🇪🇸"),
        .init(code: "fr", name: "French", nativeName: "Français", flagEmoji: "🇫🇷"),
        .init(code: "de", name: "German", nativeName: "Deutsch", flagEmoji: "🇩🇪"),
        .init(code: "pt", name: "Portuguese", nativeName: "Português", flagEmoji: "🇵🇹"),
        .init(code: "it", name: "Italian", nativeName: "Italiano", flagEmoji: "🇮🇹"),
        .init(code: "cs", name: "Czech", nativeName: "Čeština", flagEmoji: "🇨🇿"),
        .init(code: "fi", name: "Finnish", nativeName: "Suomi", flagEmoji: "🇫🇮"),
        .init(code: "sv", name: "Swedish", nativeName: "Svenska", flagEmoji: "🇸🇪"),
        .init(code: "ja", name: "Japanese", nativeName: "日本語", flagEmoji: "🇯🇵"),
        .init(code: "ko", name: "Korean", nativeName: "한국어", flagEmoji: "🇰🇷"),
        .init(code: "ar", name: "Arabic", nativeName: "العربية", flagEmoji: "🇸🇦"),
        .init(code: "ur", name: "Urdu", nativeName: "اردو", flagEmoji: "🇵🇰"),
        .init(code: "zh", name: "Chinese", nativeName: "中文", flagEmoji: "🇨🇳"),
        .init(code: "hi", name: "Hindi", nativeName: "हिन्दी", flagEmoji: "🇮🇳"),
    ]

    static func matching(code: String) -> RegionalLanguage {
        supported.first { $0.code == code } ?? supported[0]
    }
}
