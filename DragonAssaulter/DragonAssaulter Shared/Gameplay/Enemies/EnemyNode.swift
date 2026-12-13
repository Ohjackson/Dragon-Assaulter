import SpriteKit

final class EnemyNode: SKShapeNode {
    let spec: EnemyRuntimeSpec
    var hp: CGFloat
    var isDead: Bool = false

    init(spec: EnemyRuntimeSpec, start: CGPoint) {
        self.spec = spec
        self.hp = spec.hp
        super.init()
        let radius: CGFloat = 18
        self.path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2), transform: nil)
        self.fillColor = color(for: spec.type)
        self.strokeColor = .black
        self.lineWidth = 1
        self.position = start
        self.name = "enemy"
        self.zPosition = 4
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func applyDamage(_ amount: CGFloat) -> Bool {
        hp -= amount
        if hp <= 0 {
            isDead = true
            return true
        }
        return false
    }

    private func color(for type: EnemyType) -> SKColor {
        switch type {
        case .whelp: return .orange
        case .darter: return .magenta
        case .bulwark: return .brown
        case .splitter: return .purple
        case .whelpWeak: return .yellow
        }
    }
}
