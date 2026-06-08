import SpriteKit

extension GameScene {
    func buildStatusUI() {
        statusLayer.addChild(statusBackground)

        let statusKeys = ["health", "lives", "checkpoints", "facing"]
        for key in statusKeys {
            let label = SKLabelNode(fontNamed: "Menlo-Bold")
            label.fontSize = 16
            label.fontColor = .white
            label.horizontalAlignmentMode = .left
            label.verticalAlignmentMode = .center
            statusLabels[key] = label
            statusLayer.addChild(label)
        }
    }

    func buildDebugUI() {
        debugLabel.fontSize = 13
        debugLabel.fontColor = UIColor.white.withAlphaComponent(0.75)
        debugLabel.horizontalAlignmentMode = .left
        debugLabel.verticalAlignmentMode = .top
        debugLabel.numberOfLines = 3
        debugLayer.addChild(debugLabel)
    }

    func layoutStatusArea(_ frame: CGRect) {
        statusBackground.path = UIBezierPath(roundedRect: frame, cornerRadius: 16).cgPath
        statusBackground.fillColor = UIColor(red: 0.15, green: 0.17, blue: 0.21, alpha: 1)
        statusBackground.strokeColor = UIColor(red: 0.28, green: 0.31, blue: 0.35, alpha: 1)
        statusBackground.lineWidth = 2

        let items = [
            ("health", "HEALTH"),
            ("lives", "LIVES"),
            ("checkpoints", "CHECKPOINTS"),
            ("facing", "FACING")
        ]

        let columnWidth = frame.width / CGFloat(items.count)
        for (index, item) in items.enumerated() {
            guard let label = statusLabels[item.0] else { continue }
            label.position = CGPoint(
                x: frame.minX + CGFloat(index) * columnWidth + 12,
                y: frame.midY
            )
        }
    }

    func updateHUD() {
        let robot = currentRobot
        statusLabels["health"]?.text = "HEALTH  \(robot.health)"
        statusLabels["lives"]?.text = "LIVES  \(robot.lives)"
        statusLabels["checkpoints"]?.text = "CHECKPOINTS  \(robot.checkpoints)"
        statusLabels["facing"]?.text = "FACING  \(robot.direction.displayName)"

        executeButton.texture = AssetCatalog.buttonTexture(
            size: executeButton.size == .zero ? CGSize(width: 116, height: 64) : executeButton.size,
            enabled: registerManager.allRegistersAssigned() && gameStateManager.isProgramming
        )
        executeLabel.alpha = registerManager.allRegistersAssigned() && gameStateManager.isProgramming ? 1 : 0.65

        let activeRegisterText = gameStateManager.activeRegister.map { "R\($0)" } ?? "-"
        let conveyorText = boardManager.isConveyor(at: robot.coordinate) ? "yes" : "no"
        debugLabel.text = """
        Phase: \(gameStateManager.phase.rawValue)
        Robot: (\(robot.x), \(robot.y)) \(robot.direction.displayName)
        Active Register: \(activeRegisterText)  Conveyor: \(conveyorText)
        """
    }
}
