//
//  GameViewController.swift
//  DragonAssaulter iOS
//
//  Created by Jaehyun on 2/1/26.
//

import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {
    private var coordinator: GameCoordinator?

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let skView = self.view as? SKView else { return }
        skView.ignoresSiblingOrder = true
        skView.showsFPS = true
        skView.showsNodeCount = true

        coordinator = GameCoordinator(view: skView)
        coordinator?.start()
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
