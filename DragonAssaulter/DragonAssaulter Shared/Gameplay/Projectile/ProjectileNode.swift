import SpriteKit

final class ProjectileNode: SKShapeNode {
    var velocity: CGVector
    let damage: CGFloat
    let isPerfectCandidate: Bool

    init(position: CGPoint, velocity: CGVector, damage: CGFloat, isPerfectCandidate: Bool) {
        self.velocity = velocity
        self.damage = damage
        self.isPerfectCandidate = isPerfectCandidate
        super.init()

        let radius: CGFloat = 6
        self.path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2), transform: nil)
        self.fillColor = .cyan
        self.strokeColor = .clear
        self.position = position
        self.name = "projectile"
        self.zPosition = 5
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
