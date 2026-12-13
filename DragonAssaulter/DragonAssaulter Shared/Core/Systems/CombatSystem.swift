import Foundation

struct CombatSystem {
    var combatState = CombatState()
    var stageState: StageState

    init(stageState: StageState) {
        self.stageState = stageState
    }

    mutating func tick(dt: TimeInterval, pendingSpawns: Bool, enemyCount: Int) -> CombatResult? {
        combatState.cooldown = max(0, combatState.cooldown - dt)
        stageState.timeRemaining = max(0, stageState.timeRemaining - dt)

        // Clear condition: timer expired and all enemies cleared
        if stageState.timeRemaining <= 0 && !pendingSpawns && enemyCount == 0 {
            return CombatResult(outcome: .clear, stageIndex: stageState.stageIndex, runGold: combatState.runGold)
        }

        if combatState.wallHP <= 0 {
            return CombatResult(outcome: .fail, stageIndex: stageState.stageIndex, runGold: combatState.runGold)
        }
        return nil
    }

    mutating func applyWallDamage(_ amount: Int) {
        combatState.wallHP = max(0, combatState.wallHP - amount)
    }

    mutating func startCooldown(duration: TimeInterval) {
        combatState.cooldown = duration
    }

    var canFire: Bool { combatState.cooldown <= 0 }
}
