import Foundation
import CoreGraphics

struct CombatState {
    var wallHP: Int = 100
    let wallMax: Int = 100
    var runGold: Int = 0
    var cooldown: TimeInterval = 0
    var isPerfectSlowActive: Bool = false
}

struct CombatResult {
    enum Outcome { case clear, fail }
    let outcome: Outcome
    let stageIndex: Int
    let runGold: Int
}
