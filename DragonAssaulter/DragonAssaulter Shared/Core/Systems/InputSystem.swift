import CoreGraphics
import Foundation

struct FlickResult {
    let power: CGFloat   // 0...1
    let direction: CGVector
    let launchSpeed: CGFloat
    let isPerfectCandidate: Bool
}

final class InputSystem {
    private var startPoint: CGPoint = .zero
    private var startTime: TimeInterval = 0

    // Tunables (from spec)
    private let minDrag: CGFloat = 20
    private let maxDrag: CGFloat = 220
    private let minSwipeSpeed: CGFloat = 600
    private let maxSwipeSpeed: CGFloat = 2600
    private let minSpeed: CGFloat = 650
    private let maxSpeed: CGFloat = 1450

    func begin(at point: CGPoint, time: TimeInterval) {
        startPoint = point
        startTime = time
    }

    func finish(at point: CGPoint, time: TimeInterval) -> FlickResult {
        let v = CGVector(dx: point.x - startPoint.x, dy: point.y - startPoint.y)
        let L = clamp(length(of: v), minDrag, maxDrag)
        let T = clamp(CGFloat(time - startTime), 0.05, 0.6)
        let S = clamp(L / T, minSwipeSpeed, maxSwipeSpeed)

        let Ln = normalize(L, min: minDrag, max: maxDrag)
        let Sn = normalize(S, min: minSwipeSpeed, max: maxSwipeSpeed)
        let power = clamp(0.7 * Ln + 0.3 * Sn, 0, 1)

        let speed = minSpeed + power * (maxSpeed - minSpeed)
        let dir = length(of: v) > 0.01 ? CGVector(dx: v.dx / length(of: v), dy: v.dy / length(of: v)) : CGVector(dx: 1, dy: 0)

        return FlickResult(power: power,
                           direction: dir,
                           launchSpeed: speed,
                           isPerfectCandidate: power >= 0.75)
    }

    private func length(of v: CGVector) -> CGFloat {
        sqrt(v.dx * v.dx + v.dy * v.dy)
    }

    private func clamp(_ value: CGFloat, _ min: CGFloat, _ max: CGFloat) -> CGFloat {
        Swift.max(min, Swift.min(max, value))
    }

    private func normalize(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        guard max > min else { return 0 }
        return clamp((value - min) / (max - min), 0, 1)
    }
}
