import Foundation

struct PathPrize: Identifiable, Hashable {
    let id: String
    let afterNodeId: String
    let imageName: String
    let reward: Int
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

    static let rewards = [5, 6, 7, 8, 10, 12, 8, 10, 15, 12]

    static func prizes(for course: LanguageCourse) -> [PathPrize] {
        var prizes: [PathPrize] = []
        var index = 0
        for unit in LessonPathBuilder.units(for: course) {
            let anchors = [0, 2, min(5, unit.nodes.count - 1)]
            for anchor in anchors where unit.nodes.indices.contains(anchor) {
                let node = unit.nodes[anchor]
                prizes.append(
                    PathPrize(
                        id: "\(course.id)#prize-\(node.id)",
                        afterNodeId: node.id,
                        imageName: images[index % images.count],
                        reward: rewards[index % rewards.count]
                    )
                )
                index += 1
            }
        }
        return prizes
    }

    static func nextPrize(for course: LanguageCourse, claimed: Set<String>) -> PathPrize? {
        prizes(for: course).first { !claimed.contains($0.id) }
    }
}
