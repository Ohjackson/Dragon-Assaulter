import SpriteKit

final class PreStageScene: SKScene {
    var onStart: ((PlayerProgress) -> Void)?
    var onBack: (() -> Void)?

    private var progress: PlayerProgress = .load()
    private var stageIndex: Int = 1

    private var goldLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
    private var cardNodes: [SKShapeNode] = []

    func configure(progress: PlayerProgress, stageIndex: Int) {
        self.progress = progress
        self.stageIndex = stageIndex
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.08, blue: 0.12, alpha: 1)
        buildUI()
    }

    private func buildUI() {
        removeAllChildren()
        cardNodes.removeAll()

        let title = SKLabelNode(text: "Stage \(stageIndex) 준비")
        title.fontName = "Helvetica-Bold"
        title.fontSize = 20
        title.position = CGPoint(x: frame.midX, y: frame.maxY - 80)
        addChild(title)

        goldLabel.fontSize = 16
        goldLabel.position = CGPoint(x: frame.midX, y: frame.maxY - 120)
        addChild(goldLabel)

        let names = ["데미지", "볼리", "리로드"]
        let descriptions = [
            "화살 피해 상승",
            "한 번에 더 많은 화살",
            "쿨다운 감소"
        ]

        let startX = frame.midX - 200
        for i in 0..<3 {
            let card = SKShapeNode(rectOf: CGSize(width: 180, height: 140), cornerRadius: 16)
            card.strokeColor = .white
            card.lineWidth = 2
            card.fillColor = SKColor(red: 0.16, green: 0.16, blue: 0.2, alpha: 1)
            card.position = CGPoint(x: startX + CGFloat(i) * 200, y: frame.midY)
            card.name = "card_\(i)"
            addChild(card)
            cardNodes.append(card)

            let title = SKLabelNode(text: names[i])
            title.fontName = "Helvetica-Bold"
            title.fontSize = 16
            title.position = CGPoint(x: 0, y: 30)
            card.addChild(title)

            let desc = SKLabelNode(text: descriptions[i])
            desc.fontName = "Helvetica"
            desc.fontSize = 12
            desc.position = CGPoint(x: 0, y: 5)
            card.addChild(desc)
        }

        let startBtn = button(text: "시작", name: "start_btn")
        startBtn.position = CGPoint(x: frame.midX + 120, y: frame.minY + 80)
        addChild(startBtn)

        let backBtn = button(text: "맵으로", name: "back_btn")
        backBtn.position = CGPoint(x: frame.midX - 120, y: frame.minY + 80)
        addChild(backBtn)

        refreshCards()
    }

    private func refreshCards() {
        goldLabel.text = "골드: \(progress.gold)"

        let nextCosts: [Int?] = [
            UpgradePricing.damageCost(for: progress.upgrades.damageLevel),
            UpgradePricing.volleyCost(for: progress.upgrades.volleyLevel),
            UpgradePricing.reloadCost(for: progress.upgrades.reloadLevel)
        ]

        for (idx, card) in cardNodes.enumerated() {
            card.childNode(withName: "level_\(idx)")?.removeFromParent()
            card.childNode(withName: "cost_\(idx)")?.removeFromParent()

            let levelText: String
            switch idx {
            case 0: levelText = "Lv \(progress.upgrades.damageLevel)"
            case 1: levelText = "Lv \(progress.upgrades.volleyLevel)"
            default: levelText = "Lv \(progress.upgrades.reloadLevel)"
            }

            let level = SKLabelNode(text: levelText)
            level.name = "level_\(idx)"
            level.fontName = "Helvetica-Bold"
            level.fontSize = 14
            level.position = CGPoint(x: 0, y: -24)
            card.addChild(level)

            let costLabel = SKLabelNode(text: nextCosts[idx].flatMap { "Cost: \($0)" } ?? "Max")
            costLabel.name = "cost_\(idx)"
            costLabel.fontName = "Helvetica"
            costLabel.fontSize = 12
            costLabel.fontColor = nextCosts[idx].map { $0 <= progress.gold ? .green : .red } ?? .gray
            costLabel.position = CGPoint(x: 0, y: -44)
            card.addChild(costLabel)
        }
    }

    private func tryPurchase(index: Int) {
        switch index {
        case 0:
            guard let cost = UpgradePricing.damageCost(for: progress.upgrades.damageLevel) else { return }
            guard progress.gold >= cost else { return }
            progress.gold -= cost
            progress.upgrades.damageLevel += 1
        case 1:
            guard let cost = UpgradePricing.volleyCost(for: progress.upgrades.volleyLevel) else { return }
            guard progress.gold >= cost else { return }
            progress.gold -= cost
            progress.upgrades.volleyLevel += 1
        case 2:
            guard let cost = UpgradePricing.reloadCost(for: progress.upgrades.reloadLevel) else { return }
            guard progress.gold >= cost else { return }
            progress.gold -= cost
            progress.upgrades.reloadLevel += 1
        default: break
        }
        refreshCards()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let hitNodes = nodes(at: location)
        if let card = hitNodes.first(where: { $0.name?.hasPrefix("card_") == true }),
           let idxStr = card.name?.split(separator: "_").last,
           let idx = Int(idxStr) {
            tryPurchase(index: idx)
            return
        }

        if hitNodes.contains(where: { $0.name == "start_btn" }) {
            onStart?(progress)
            return
        }

        if hitNodes.contains(where: { $0.name == "back_btn" }) {
            onBack?()
        }
    }

    private func button(text: String, name: String) -> SKShapeNode {
        let node = SKShapeNode(rectOf: CGSize(width: 140, height: 46), cornerRadius: 12)
        node.fillColor = .orange
        node.strokeColor = .white
        node.lineWidth = 2
        node.name = name

        let label = SKLabelNode(text: text)
        label.fontName = "Helvetica-Bold"
        label.fontSize = 16
        label.verticalAlignmentMode = .center
        label.position = .zero
        label.name = name
        node.addChild(label)
        return node
    }
}

// MARK: - Pricing helpers
enum UpgradePricing {
    static func damageCost(for currentLevel: Int) -> Int? {
        let maxLevel = 20
        guard currentLevel < maxLevel else { return nil }
        let base: Double = 30
        let growth: Double = 1.18
        let cost = Int(base * pow(growth, Double(currentLevel - 1)))
        return max(1, cost)
    }

    static func volleyCost(for currentLevel: Int) -> Int? {
        let table: [Int: Int] = [1: 300, 2: 900, 3: 1800, 4: 3500, 5: 6500]
        guard currentLevel < 5 else { return nil }
        return table[currentLevel + 1]
    }

    static func reloadCost(for currentLevel: Int) -> Int? {
        let table: [Int: Int] = [2: 250, 3: 600, 4: 1200, 5: 2200]
        guard currentLevel < 5 else { return nil }
        return table[currentLevel + 1]
    }
}
