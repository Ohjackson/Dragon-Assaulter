import SpriteKit

final class EnemySystem {
    private(set) var enemies: [EnemyNode] = []
    private var spawnQueue: [StageSpawnEvent] = []
    private var elapsed: TimeInterval = 0
    private var stageIndex: Int = 1
    private let speedScalar: CGFloat = 70 // converts speed stat to pts/sec

    func configure(stageIndex: Int, spawns: [StageSpawnEvent]) {
        self.stageIndex = stageIndex
        self.spawnQueue = spawns.sorted { $0.time < $1.time }
        self.elapsed = 0
        self.enemies.removeAll()
    }

    var hasPendingSpawns: Bool { !spawnQueue.isEmpty }

    func reset(scene: SKScene) {
        enemies.forEach { $0.removeFromParent() }
        enemies.removeAll()
        elapsed = 0
    }

    func update(dt: TimeInterval, scene: SKScene, wallX: CGFloat) -> Int {
        elapsed += dt
        // Spawn due enemies
        while let next = spawnQueue.first, next.time <= elapsed {
            spawnQueue.removeFirst()
            spawn(event: next, scene: scene)
        }

        var wallDamage = 0
        var alive: [EnemyNode] = []
        for enemy in enemies {
            guard !enemy.isDead else { continue }
            enemy.position.x -= enemy.spec.speed * speedScalar * CGFloat(dt)

            // Simple dash for darter: add small bursts every second
            if enemy.spec.type == .darter {
                enemy.position.x -= enemy.spec.speed * speedScalar * 0.35 * CGFloat(dt)
            }

            if enemy.position.x <= wallX {
                wallDamage += enemy.spec.wallDamage
                enemy.isDead = true
                enemy.removeFromParent()
                continue
            }
            alive.append(enemy)
        }
        enemies = alive
        return wallDamage
    }

    func handleDeath(of enemy: EnemyNode, in scene: SKScene) {
        enemy.isDead = true
        enemy.removeFromParent()
        if let split = enemy.spec.splitsInto {
            for i in 0..<split.count {
                let offsetY: CGFloat = (CGFloat(i) - CGFloat(split.count-1)/2) * 18
                let childPos = CGPoint(x: enemy.position.x + 10, y: enemy.position.y + offsetY)
                spawn(type: split.type, at: childPos, scene: scene)
            }
        }
    }

    private func spawn(event: StageSpawnEvent, scene: SKScene) {
        for _ in 0..<event.count {
            spawn(type: event.type, at: randomSpawnPoint(scene: scene), scene: scene)
        }
    }

    private func spawn(type: EnemyType, at point: CGPoint, scene: SKScene) {
        let spec = EnemyLibrary.shared.spec(for: type, stageIndex: stageIndex)
        let node = EnemyNode(spec: spec, start: point)
        scene.addChild(node)
        enemies.append(node)
    }

    private func randomSpawnPoint(scene: SKScene) -> CGPoint {
        let yMin: CGFloat = scene.frame.minY + 60
        let yMax: CGFloat = scene.frame.maxY - 60
        let y = CGFloat.random(in: yMin...yMax)
        let x = scene.frame.maxX + 40
        return CGPoint(x: x, y: y)
    }
}
