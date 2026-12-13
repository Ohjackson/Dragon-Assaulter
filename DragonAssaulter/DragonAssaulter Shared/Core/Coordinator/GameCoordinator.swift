import SpriteKit
import Foundation

/// Central app router that owns shared progress/state and swaps scenes.
final class GameCoordinator {
    private weak var view: SKView?
    private(set) var progress: PlayerProgress
    private let stageConfig = StageConfig.chapterOne

    init(view: SKView, progress: PlayerProgress = PlayerProgress.load()) {
        self.view = view
        self.progress = progress
    }

    func start() {
        showWorldmap()
    }

    func showWorldmap() {
        guard let view else { return }
        let scene = WorldmapScene(size: view.bounds.size)
        scene.scaleMode = .aspectFill
        scene.configure(with: progress, stageConfig: stageConfig)
        scene.onSelectStage = { [weak self] stageIndex in
            self?.showPreStage(stageIndex: stageIndex)
        }
        present(scene)
    }

    func showPreStage(stageIndex: Int) {
        guard let view else { return }
        let scene = PreStageScene(size: view.bounds.size)
        scene.scaleMode = .aspectFill
        scene.configure(progress: progress, stageIndex: stageIndex)
        scene.onStart = { [weak self] updatedProgress in
            guard let self else { return }
            self.progress = updatedProgress
            self.progress.save()
            self.startCombat(stageIndex: stageIndex)
        }
        scene.onBack = { [weak self] in
            self?.showWorldmap()
        }
        present(scene)
    }

    func startCombat(stageIndex: Int) {
        guard let view else { return }
        let scene = CombatScene(size: view.bounds.size)
        scene.scaleMode = .aspectFill
        let config = stageConfig.stage(for: stageIndex)
        scene.configure(stageIndex: stageIndex,
                        stageConfig: config,
                        progress: progress)
        scene.onFinish = { [weak self] result in
            guard let self else { return }
            var newProgress = self.progress
            switch result.outcome {
            case .clear:
                if stageIndex >= newProgress.unlockedStage {
                    newProgress.unlockedStage = stageIndex + 1
                }
                newProgress.gold += result.runGold
            case .fail:
                newProgress.gold += result.runGold
            }
            self.progress = newProgress
            self.progress.save()
            self.showResult(stageIndex: stageIndex, result: result)
        }
        present(scene)
    }

    func showResult(stageIndex: Int, result: CombatResult) {
        guard let view else { return }
        let scene = ResultScene(size: view.bounds.size)
        scene.scaleMode = .aspectFill
        scene.configure(stageIndex: stageIndex, result: result, progress: progress)
        scene.onNext = { [weak self] in
            self?.showWorldmap()
        }
        scene.onRetry = { [weak self] in
            self?.startCombat(stageIndex: stageIndex)
        }
        scene.onUpgrade = { [weak self] in
            self?.showPreStage(stageIndex: stageIndex)
        }
        present(scene)
    }

    private func present(_ scene: SKScene) {
        guard let view else { return }
        view.presentScene(scene, transition: SKTransition.crossFade(withDuration: 0.25))
    }
}
