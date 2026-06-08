import SpriteKit

final class RobotController {
    private(set) var robotNode: RobotNode

    init() {
        self.robotNode = RobotNode(size: CGSize(width: 72, height: 72))
    }

    func addRobot(to layer: SKNode, boardManager: BoardManager, robot: Robot) {
        robotNode.position = boardManager.tilePosition(for: robot.coordinate)
        robotNode.update(for: robot)
        layer.addChild(robotNode)
    }

    func updateLayout(using boardManager: BoardManager, robot: Robot) {
        let tileSize = boardManager.tileSize
        let size = CGSize(width: tileSize.width * 0.78, height: tileSize.height * 0.78)
        robotNode.resize(to: size)
        sync(with: robot, boardManager: boardManager)
    }

    func sync(with robot: Robot, boardManager: BoardManager) {
        robotNode.position = boardManager.tilePosition(for: robot.coordinate)
        robotNode.update(for: robot)
    }

    func action(
        for execution: CardExecution,
        boardManager: BoardManager,
        stateDidChange: @escaping (Robot) -> Void
    ) -> SKAction {
        var animatedRobot = execution.initialRobot
        let actions = execution.actions.flatMap { action -> [SKAction] in
            switch action {
            case .move(let coordinate):
                animatedRobot.coordinate = coordinate
                let nextPosition = boardManager.tilePosition(for: coordinate)
                return [
                    SKAction.move(to: nextPosition, duration: 0.28),
                    SKAction.run { [weak self] in
                        guard let self else { return }
                        self.robotNode.update(for: animatedRobot)
                        stateDidChange(animatedRobot)
                    }
                ]
            case .rotate(let direction):
                animatedRobot.direction = direction
                return [
                    SKAction.rotate(toAngle: direction.spriteKitAngle, duration: 0.22, shortestUnitArc: true),
                    SKAction.run { [weak self] in
                        guard let self else { return }
                        self.robotNode.update(for: animatedRobot)
                        stateDidChange(animatedRobot)
                    }
                ]
            }
        }
        return actions.isEmpty ? SKAction.wait(forDuration: 0) : SKAction.sequence(actions)
    }
}
