import SpriteKit

extension GameScene {
    func buildStatusUI() {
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

    func layoutStatusArea(_ frame: CGRect) {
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
    }
}
