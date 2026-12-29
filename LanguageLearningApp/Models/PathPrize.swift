import Foundation

struct PathPrize: Identifiable, Hashable {
    let id: String
    let afterNodeId: String
    let imageName: String
    let reward: Int
    let playsCompanionVideo: Bool
}

enum PathPrizeCatalog {
    static let images = [
        "PrizeGemStar",
        "PrizeGemCrystal",
        "PrizeGemBag",
        "PrizeGemGreen",
        "PrizeGemPastel",
        "PrizeGemShield",
        "PrizeGemBlue",
        "PrizeGemRuby",
        "PrizeGemCluster",
        "PrizeGemPurple"
    ]

    static let rewards = [5, 10, 7, 8, 10, 12, 8, 10, 15, 12]

    static func prizes(for course: LanguageCourse) -> [PathPrize] {
        var prizes: [PathPrize] = []
        var index = 0
        for unit in LessonPathBuilder.units(for: course) {
            guard let practice = PracticePathCatalog.practice(forWeek: unit.weekNumber, courseId: course.id),
                  PracticePathCatalog.isLastPracticeOfLevel(practice, courseId: course.id),
                  let node = unit.nodes.last else { continue }
            prizes.append(
                PathPrize(
                    id: "\(course.id)#prize-\(node.id)",
                    afterNodeId: node.id,
                    imageName: images[index % images.count],
                    reward: rewards[index % rewards.count],
                    playsCompanionVideo: index == 1
                )
            )
            index += 1
        }
        return prizes
    }

    static func nextPrize(for course: LanguageCourse, claimed: Set<String>) -> PathPrize? {
        prizes(for: course).first { !claimed.contains($0.id) }
    }

    static func prize(for course: LanguageCourse, unitIndex: Int) -> PathPrize? {
        prizes(for: course).first { prize in
            LessonPathBuilder.units(for: course).first { $0.nodes.last?.id == prize.afterNodeId }?.index == unitIndex
        }
    }
}
