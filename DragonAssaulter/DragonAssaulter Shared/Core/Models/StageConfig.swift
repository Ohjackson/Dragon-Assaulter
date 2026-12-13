import Foundation

typealias StageSpawnEvent = (time: TimeInterval, type: EnemyType, count: Int)

struct StageConfig {
    let stageIndex: Int
    let duration: TimeInterval
    let spawns: [StageSpawnEvent]

    static let chapterOne = StageConfigLibrary()
}

struct StageConfigLibrary {
    private let configs: [Int: StageConfig]

    init() {
        configs = StageConfigLibrary.buildChapterOne()
    }

    func stage(for index: Int) -> StageConfig {
        configs[index] ?? StageConfig(stageIndex: index, duration: 40, spawns: [])
    }

    private static func buildChapterOne() -> [Int: StageConfig] {
        var dict: [Int: StageConfig] = [:]

        func add(_ idx: Int, _ duration: TimeInterval, _ spawns: [StageSpawnEvent]) {
            dict[idx] = StageConfig(stageIndex: idx, duration: duration, spawns: spawns)
        }

        add(1, 35, [
            (2, .whelp, 3),
            (8, .whelp, 3),
            (14, .whelp, 4)
        ])

        add(2, 40, [
            (2, .whelp, 3),
            (10, .whelp, 4),
            (18, .whelp, 3),
            (26, .darter, 2)
        ])

        add(3, 45, [
            (2, .whelp, 4),
            (12, .whelp, 4),
            (22, .whelp, 4),
            (30, .bulwark, 2)
        ])

        add(4, 50, [
            (2, .whelp, 4),
            (12, .darter, 2),
            (18, .whelp, 4),
            (28, .darter, 2),
            (34, .bulwark, 2),
            (40, .whelp, 2)
        ])

        add(5, 55, [
            (2, .whelpWeak, 3),
            (10, .whelpWeak, 3),
            (18, .darter, 3),
            (28, .darter, 3),
            (38, .whelp, 6)
        ])

        add(6, 60, [
            (2, .darter, 3),
            (10, .whelp, 5),
            (20, .darter, 3),
            (30, .whelp, 5),
            (40, .bulwark, 2),
            (48, .darter, 2)
        ])

        add(7, 65, [
            (2, .splitter, 2),
            (12, .darter, 4),
            (22, .whelp, 4),
            (32, .darter, 4),
            (42, .bulwark, 2),
            (52, .whelp, 4),
            (58, .darter, 2)
        ])

        add(8, 70, [
            (2, .splitter, 2),
            (10, .darter, 4),
            (20, .splitter, 2),
            (30, .whelp, 4),
            (40, .darter, 4),
            (50, .bulwark, 2),
            (58, .whelp, 4),
            (64, .darter, 2)
        ])

        add(9, 75, [
            (2, .splitter, 3),
            (12, .darter, 4),
            (22, .splitter, 3),
            (34, .darter, 4),
            (44, .bulwark, 2),
            (52, .whelp, 4),
            (60, .darter, 4),
            (68, .whelp, 2)
        ])

        add(10, 80, [
            (2, .splitter, 4),
            (12, .darter, 4),
            (22, .splitter, 4),
            (34, .darter, 4),
            (46, .bulwark, 2),
            (54, .whelp, 4),
            (62, .darter, 4),
            (70, .whelp, 2),
            (74, .splitter, 2)
        ])

        return dict
    }
}
