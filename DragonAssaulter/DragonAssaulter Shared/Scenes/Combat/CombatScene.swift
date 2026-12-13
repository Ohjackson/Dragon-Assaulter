import SpriteKit

final class CombatScene: SKScene {
    var onFinish: ((CombatResult) -> Void)?

    private var progress: PlayerProgress = .load()
    private var stageConfig: StageConfig = StageConfig(stageIndex: 1, duration: 40, spawns: [])

    private var inputSystem = InputSystem()
    private var projectileSystem = ProjectileSystem()
    private var enemySystem = EnemySystem()
    private var combatSystem: CombatSystem = CombatSystem(stageState: StageState(stageIndex: 1, duration: 40, timeRemaining: 40))

    private var projectiles: [ProjectileNode] = []
    private var lastUpdate: TimeInterval = 0
    private var slowTimer: TimeInterval = 0
    private var hitStopScheduled = false

    // HUD
    private let wallLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
    private let timeLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
    private let goldLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
    private let cooldownNode = SKShapeNode(rectOf: CGSize(width: 60, height: 12), cornerRadius: 6)

    func configure(stageIndex: Int, stageConfig: StageConfig, progress: PlayerProgress) {
        self.progress = progress
        self.stageConfig = stageConfig
        self.enemySystem.configure(stageIndex: stageIndex, spawns: stageConfig.spawns)
        self.combatSystem = CombatSystem(stageState: StageState(stageIndex: stageIndex,
                                                                duration: stageConfig.duration,
                                                                timeRemaining: stageConfig.duration))
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.06, green: 0.05, blue: 0.09, alpha: 1)
        setupWorld()
        layoutHUD()
        lastUpdate = 0
    }

    private func setupWorld() {
        // Ground line for reference
        let ground = SKShapeNode(rectOf: CGSize(width: frame.width, height: 4))
        ground.fillColor = .gray
        ground.strokeColor = .clear
        ground.position = CGPoint(x: frame.midX, y: frame.minY + 40)
        ground.zPosition = 1
        addChild(ground)

        // Wall at left
        let wall = SKShapeNode(rectOf: CGSize(width: 12, height: frame.height - 160), cornerRadius: 4)
        wall.fillColor = .red
        wall.strokeColor = .clear
        wall.position = CGPoint(x: frame.minX + 40, y: frame.midY)
        wall.zPosition = 2
        wall.name = "wall"
        addChild(wall)
    }

    private func layoutHUD() {
        wallLabel.fontSize = 14
        wallLabel.position = CGPoint(x: frame.minX + 80, y: frame.maxY - 40)
        addChild(wallLabel)

        timeLabel.fontSize = 14
        timeLabel.position = CGPoint(x: frame.midX, y: frame.maxY - 40)
        addChild(timeLabel)

        goldLabel.fontSize = 14
        goldLabel.position = CGPoint(x: frame.maxX - 80, y: frame.maxY - 40)
        addChild(goldLabel)

        cooldownNode.fillColor = .darkGray
        cooldownNode.strokeColor = .white
        cooldownNode.lineWidth = 1
        cooldownNode.position = CGPoint(x: frame.midX, y: frame.minY + 60)
        addChild(cooldownNode)

        refreshHUD()
    }

    private func refreshHUD() {
        wallLabel.text = "성벽 HP: \(combatSystem.combatState.wallHP)"
        timeLabel.text = String(format: "남은 시간: %.0fs", combatSystem.stageState.timeRemaining)
        goldLabel.text = "골드: \(combatSystem.combatState.runGold)"

        let ratio = CGFloat(max(0, min(1, combatSystem.combatState.cooldown / progress.reloadCooldown)))
        let bar = SKShapeNode(rectOf: CGSize(width: 60 * ratio, height: 12), cornerRadius: 6)
        bar.fillColor = .cyan
        bar.strokeColor = .clear
        bar.position = .zero
        cooldownNode.removeAllChildren()
        cooldownNode.addChild(bar)
    }

    // MARK: - Touch handling
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        inputSystem.begin(at: touch.location(in: self), time: touch.timestamp)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        guard combatSystem.canFire else { return }
        let flick = inputSystem.finish(at: touch.location(in: self), time: touch.timestamp)
        let origin = CGPoint(x: frame.minX + 60, y: frame.midY)
        projectileSystem.fireVolley(from: origin,
                                    baseDirection: flick.direction,
                                    flick: flick,
                                    progress: progress,
                                    in: self,
                                    store: &projectiles)
        combatSystem.startCooldown(duration: progress.reloadCooldown)
    }

    // MARK: - Game loop
    override func update(_ currentTime: TimeInterval) {
        let dt = lastUpdate > 0 ? min(1/20, currentTime - lastUpdate) : 0
        lastUpdate = currentTime
        guard dt > 0 else { return }

        // Perfect slow handling
        if slowTimer > 0 {
            slowTimer -= dt
            speed = 0.35
        } else if speed != 1.0 {
            speed = 1.0
        }

        // Enemies
        let wallDamage = enemySystem.update(dt: dt, scene: self, wallX: frame.minX + 46)
        if wallDamage > 0 {
            combatSystem.applyWallDamage(wallDamage)
            flashWall()
        }

        // Projectiles
        projectileSystem.update(dt: dt,
                                in: self,
                                projectiles: &projectiles,
                                enemies: &enemySystem.enemies,
                                combatState: &combatSystem.combatState,
                                onEnemyKilled: { [weak self] enemy in
                                    guard let self else { return }
                                    self.enemySystem.handleDeath(of: enemy, in: self)
                                },
                                onPerfect: { [weak self] in
                                    self?.applyPerfectEffects()
                                })

        if let result = combatSystem.tick(dt: dt,
                                          pendingSpawns: enemySystem.hasPendingSpawns,
                                          enemyCount: enemySystem.enemies.count) {
            finish(result: result)
            return
        }

        refreshHUD()
    }

    private func flashWall() {
        guard let wall = childNode(withName: "wall") as? SKShapeNode else { return }
        wall.run(.sequence([
            .colorize(with: .yellow, colorBlendFactor: 0.8, duration: 0.05),
            .wait(forDuration: 0.05),
            .colorize(with: .red, colorBlendFactor: 1.0, duration: 0.05)
        ]))
    }

    private func finish(result: CombatResult) {
        var finalResult = result
        let baseClear = 40 + 10 * (combatSystem.stageState.stageIndex - 1)
        if result.outcome == .clear {
            combatSystem.combatState.runGold += baseClear
        } else {
            combatSystem.combatState.runGold += Int(Double(baseClear) * 0.3)
        }
        finalResult = CombatResult(outcome: result.outcome,
                                   stageIndex: result.stageIndex,
                                   runGold: combatSystem.combatState.runGold)
        isPaused = true
        run(.sequence([
            .wait(forDuration: 0.2),
            .run { [weak self] in self?.onFinish?(finalResult) }
        ]))
    }

    private func applyPerfectEffects() {
        slowTimer = 0.20
        guard !hitStopScheduled else { return }
        hitStopScheduled = true
        let originalSpeed = speed
        speed = 0.05
        run(.sequence([
            .wait(forDuration: 0.07),
            .run { [weak self] in
                guard let self else { return }
                self.speed = originalSpeed
                self.hitStopScheduled = false
            }
        ]))
    }
}
