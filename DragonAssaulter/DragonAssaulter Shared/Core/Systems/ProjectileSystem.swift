import SpriteKit

final class ProjectileSystem {
    private let gravity: CGFloat = -900 // points per second^2

    func fireVolley(from origin: CGPoint,
                    baseDirection: CGVector,
                    flick: FlickResult,
                    progress: PlayerProgress,
                    in scene: SKScene,
                    store projectiles: inout [ProjectileNode]) {
        let angles = progress.volleyAngles
        for deg in angles {
            let dir = rotate(vector: baseDirection, degrees: deg)
            let velocity = CGVector(dx: dir.dx * flick.launchSpeed, dy: dir.dy * flick.launchSpeed)
            let node = ProjectileNode(position: origin,
                                      velocity: velocity,
                                      damage: progress.damageValue,
                                      isPerfectCandidate: flick.isPerfectCandidate)
            scene.addChild(node)
            projectiles.append(node)
        }
    }

    func update(dt: TimeInterval,
                in scene: SKScene,
                projectiles: inout [ProjectileNode],
                enemies: inout [EnemyNode],
                combatState: inout CombatState,
                onEnemyKilled: (EnemyNode) -> Void,
                onPerfect: () -> Void) {
        let bounds = scene.frame.insetBy(dx: -50, dy: -50)
        var remaining: [ProjectileNode] = []

        for projectile in projectiles {
            // Integrate simple gravity
            projectile.velocity.dy += gravity * CGFloat(dt)
            projectile.position.x += projectile.velocity.dx * CGFloat(dt)
            projectile.position.y += projectile.velocity.dy * CGFloat(dt)

            // Remove if out of bounds
            if !bounds.contains(projectile.position) {
                projectile.removeFromParent()
                continue
            }

            var hitSomething = false
            for enemy in enemies where !enemy.isDead {
                let dist = hypot(enemy.position.x - projectile.position.x,
                                 enemy.position.y - projectile.position.y)
                if dist < 22 { // collision radius
                    let hitWeak = dist < enemy.spec.weakPointRadius
                    let isPerfect = projectile.isPerfectCandidate && hitWeak
                    let damage = projectile.damage * (isPerfect ? 1.8 : 1.0)
                    let killed = enemy.applyDamage(damage)
                    hitSomething = true

                    // Small flash
                    enemy.run(SKAction.sequence([
                        SKAction.scale(to: 1.1, duration: 0.05),
                        SKAction.scale(to: 1.0, duration: 0.05)
                    ]))

                    if isPerfect {
                        combatState.runGold += Int.random(in: 1...2)
                        onPerfect()
                    }

                    if killed {
                        onEnemyKilled(enemy)
                        combatState.runGold += enemy.spec.gold
                    }
                    break
                }
            }

            if !hitSomething {
                remaining.append(projectile)
            } else {
                projectile.removeFromParent()
            }
        }

        projectiles = remaining
    }

    // MARK: - Helpers
    private func rotate(vector: CGVector, degrees: CGFloat) -> CGVector {
        let rad = degrees * .pi / 180
        let cosA = cos(rad)
        let sinA = sin(rad)
        return CGVector(dx: vector.dx * cosA - vector.dy * sinA,
                        dy: vector.dx * sinA + vector.dy * cosA)
    }
}
