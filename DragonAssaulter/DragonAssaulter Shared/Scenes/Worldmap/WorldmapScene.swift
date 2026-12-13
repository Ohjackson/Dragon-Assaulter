import SpriteKit

final class WorldmapScene: SKScene {
    var onSelectStage: ((Int) -> Void)?
    private var progress: PlayerProgress = .load()
    private var stageConfig: StageConfigLibrary = .init()

    func configure(with progress: PlayerProgress, stageConfig: StageConfigLibrary) {
        self.progress = progress
        self.stageConfig = stageConfig
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.10, green: 0.08, blue: 0.12, alpha: 1)
        buildNodes()
    }

    private func buildNodes() {
        removeAllChildren()

        let total = 11
        let spacingY = (frame.height - 200) / CGFloat(total - 1)
        let startY = frame.minY + 120
        let startX = frame.midX - 80
        let pathNode = SKShapeNode()
        let path = CGMutablePath()

        for i in 1...total {
            let y = startY + CGFloat(i - 1) * spacingY + sin(CGFloat(i) * 0.9) * 24
            let x = startX + CGFloat(i % 2) * 120
            let point = CGPoint(x: x, y: y)

            let node = SKShapeNode(circleOfRadius: i == total ? 32 : 24)
            node.position = point
            node.name = "stage_\(i)"

            let unlocked = i <= progress.unlockedStage
            let cleared = i < progress.unlockedStage

            if cleared {
                node.fillColor = .green
            } else if unlocked {
                node.fillColor = .cyan
            } else {
                node.fillColor = .darkGray
            }
            node.strokeColor = .white
            node.lineWidth = 2
            addChild(node)

            let label = SKLabelNode(text: i == total ? "B" : "\(i)")
            label.fontName = "Helvetica-Bold"
            label.fontSize = 14
            label.position = CGPoint(x: 0, y: -6)
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            label.fontColor = .black
            node.addChild(label)

            if i == 1 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        pathNode.path = path
        pathNode.strokeColor = .orange
        pathNode.lineWidth = 6
        pathNode.zPosition = -1
        pathNode.lineCap = .round
        addChild(pathNode)

        let title = SKLabelNode(text: "Dragon Assaulter — Chapter 1")
        title.fontName = "Helvetica-Bold"
        title.fontSize = 20
        title.position = CGPoint(x: frame.midX, y: frame.maxY - 80)
        addChild(title)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = nodes(at: location)
        if let target = nodes.first(where: { $0.name?.hasPrefix("stage_") == true }),
           let name = target.name,
           let idx = Int(name.split(separator: "_").last ?? "") {
            if idx <= progress.unlockedStage {
                onSelectStage?(idx)
            } else {
                showToast(text: "이전 스테이지를 클리어하세요")
            }
        }
    }

    private func showToast(text: String) {
        let label = SKLabelNode(text: text)
        label.fontName = "Helvetica-Bold"
        label.fontSize = 14
        label.position = CGPoint(x: frame.midX, y: frame.midY)
        label.alpha = 0
        addChild(label)
        label.run(.sequence([
            .fadeIn(withDuration: 0.15),
            .wait(forDuration: 1.0),
            .fadeOut(withDuration: 0.25),
            .removeFromParent()
        ]))
    }
}
