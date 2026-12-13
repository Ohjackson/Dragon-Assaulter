import Foundation
import CoreGraphics

enum EnemyType: String {
    case whelp = "Whelp"
    case darter = "Darter"
    case bulwark = "Bulwark"
    case splitter = "Splitter"
    case whelpWeak = "WhelpWeak"
}

struct EnemySpec {
    let type: EnemyType
    let baseHP: CGFloat
    let baseSpeed: CGFloat
    let wallDamage: Int
    let gold: Int
    let weakPointRadius: CGFloat
    let splitsInto: (type: EnemyType, count: Int)?

    func scaled(for stageIndex: Int) -> EnemyRuntimeSpec {
        let hpMultiplier = 1 + 0.10 * CGFloat(max(0, stageIndex - 1))
        let speedMultiplier = 1 + 0.04 * CGFloat(max(0, stageIndex - 1))
        return EnemyRuntimeSpec(type: type,
                                hp: baseHP * hpMultiplier,
                                speed: baseSpeed * speedMultiplier,
                                wallDamage: wallDamage,
                                gold: gold,
                                weakPointRadius: weakPointRadius,
                                splitsInto: splitsInto)
    }
}

struct EnemyRuntimeSpec {
    let type: EnemyType
    let hp: CGFloat
    let speed: CGFloat
    let wallDamage: Int
    let gold: Int
    let weakPointRadius: CGFloat
    let splitsInto: (type: EnemyType, count: Int)?
}

struct EnemyLibrary {
    static let shared = EnemyLibrary()
    private let specs: [EnemyType: EnemySpec]

    private init() {
        specs = [
            .whelp: EnemySpec(type: .whelp, baseHP: 40, baseSpeed: 1.0, wallDamage: 5, gold: 2, weakPointRadius: 18, splitsInto: nil),
            .darter: EnemySpec(type: .darter, baseHP: 30, baseSpeed: 1.6, wallDamage: 6, gold: 2, weakPointRadius: 16, splitsInto: nil),
            .bulwark: EnemySpec(type: .bulwark, baseHP: 120, baseSpeed: 0.7, wallDamage: 10, gold: 4, weakPointRadius: 20, splitsInto: nil),
            .splitter: EnemySpec(type: .splitter, baseHP: 60, baseSpeed: 0.9, wallDamage: 6, gold: 3, weakPointRadius: 16, splitsInto: (.whelpWeak, 2)),
            .whelpWeak: EnemySpec(type: .whelpWeak, baseHP: 25, baseSpeed: 1.05, wallDamage: 4, gold: 1, weakPointRadius: 14, splitsInto: nil)
        ]
    }

    func spec(for type: EnemyType, stageIndex: Int) -> EnemyRuntimeSpec {
        let base = specs[type] ?? specs[.whelp]!
        return base.scaled(for: stageIndex)
    }
}
