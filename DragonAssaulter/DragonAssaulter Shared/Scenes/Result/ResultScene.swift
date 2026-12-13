import SpriteKit

final class ResultScene: SKScene {
    var onNext: (() -> Void)?
    var onRetry: (() -> Void)?
    var onUpgrade: (() -> Void)?

    private var stageIndex: Int = 1
    private var result: CombatResult = .init(outcome: .clear, stageIndex: 1, runGold: 0)
    private var progress: PlayerProgress = .load()

    func configure(stageIndex: Int, result: CombatResult, progress: PlayerProgress) {
        self.stageIndex = stageIndex
        self.result = result
        self.progress = progress
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)
        buildUI()
    }

    private func buildUI() {
        removeAllChildren()
        let titleText = result.outcome == .clear ? "클리어" : "실패"
        let title = SKLabelNode(text: titleText)
        title.fontName = "Helvetica-Bold"
        title.fontSize = 26
        title.position = CGPoint(x: frame.midX, y: frame.midY + 80)
        addChild(title)

        let gold = SKLabelNode(text: "획득 골드: \(result.runGold)")
        gold.fontName = "Helvetica"
        gold.fontSize = 16
        gold.position = CGPoint(x: frame.midX, y: frame.midY + 40)
        addChild(gold)

        let retry = button(text: "다시하기", name: "retry")
        retry.position = CGPoint(x: frame.midX - 160, y: frame.midY - 40)
        addChild(retry)

        let upgrade = button(text: "업그레이드", name: "upgrade")
        upgrade.position = CGPoint(x: frame.midX, y: frame.midY - 40)
        addChild(upgrade)

        let next = button(text: "다음", name: "next")
        next.position = CGPoint(x: frame.midX + 160, y: frame.midY - 40)
        next.alpha = result.outcome == .clear ? 1.0 : 0.4
        next.isUserInteractionEnabled = false
        addChild(next)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let location = touches.first?.location(in: self) else { return }
        let nodes = nodes(at: location)
        if nodes.contains(where: { $0.name == "retry" }) {
            onRetry?()
            return
        }
        if nodes.contains(where: { $0.name == "upgrade" }) {
            onUpgrade?()
            return
        }
        if result.outcome == .clear, nodes.contains(where: { $0.name == "next" }) {
            onNext?()
            return
        }
    }

    private func button(text: String, name: String) -> SKShapeNode {
        let node = SKShapeNode(rectOf: CGSize(width: 120, height: 44), cornerRadius: 12)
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
