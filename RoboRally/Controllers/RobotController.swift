import SpriteKit

final class RobotController {
    private(set) var robot: Robot
    private(set) var robotNode: RobotNode

    init(robot: Robot) {
        self.robot = robot
        self.robotNode = RobotNode(size: CGSize(width: 72, height: 72))
        self.robotNode.update(for: robot)
    }

    func addRobot(to layer: SKNode, boardManager: BoardManager) {
        robotNode.position = boardManager.tilePosition(for: robot.coordinate)
        layer.addChild(robotNode)
    }

    func updateLayout(using boardManager: BoardManager) {
        let tileSize = boardManager.tileSize
        let size = CGSize(width: tileSize.width * 0.78, height: tileSize.height * 0.78)
        robotNode.resize(to: size)
        robotNode.position = boardManager.tilePosition(for: robot.coordinate)
    }

    func action(
        for cardType: CardType,
        boardManager: BoardManager,
        stateDidChange: @escaping (Robot) -> Void
    ) -> SKAction {
        switch cardType {
        case .move1:
            return forwardMovementAction(steps: 1, boardManager: boardManager, stateDidChange: stateDidChange)
        case .move2:
            return forwardMovementAction(steps: 2, boardManager: boardManager, stateDidChange: stateDidChange)
        case .move3:
            return forwardMovementAction(steps: 3, boardManager: boardManager, stateDidChange: stateDidChange)
        case .backUp:
            return backwardMovementAction(steps: 1, boardManager: boardManager, stateDidChange: stateDidChange)
        case .turnLeft:
            return rotationAction(
                targetDirection: robot.direction.turnedLeft(),
                stateDidChange: stateDidChange
            )
        case .turnRight:
            return rotationAction(
                targetDirection: robot.direction.turnedRight(),
                stateDidChange: stateDidChange
            )
        case .uTurn:
            return rotationAction(
                targetDirection: robot.direction.turnedAround(),
                stateDidChange: stateDidChange
            )
        }
    }

    private func forwardMovementAction(
        steps: Int,
        boardManager: BoardManager,
        stateDidChange: @escaping (Robot) -> Void
    ) -> SKAction {
        movementAction(
            steps: steps,
            delta: robot.direction.delta,
            boardManager: boardManager,
            stateDidChange: stateDidChange
        )
    }

    private func backwardMovementAction(
        steps: Int,
        boardManager: BoardManager,
        stateDidChange: @escaping (Robot) -> Void
    ) -> SKAction {
        movementAction(
            steps: steps,
            delta: robot.direction.backwardDelta,
            boardManager: boardManager,
            stateDidChange: stateDidChange
        )
    }

    private func movementAction(
        steps: Int,
        delta: BoardCoordinate,
        boardManager: BoardManager,
        stateDidChange: @escaping (Robot) -> Void
    ) -> SKAction {
        var actions: [SKAction] = []

        for _ in 0..<steps {
            let nextCoordinate = boardManager.clampedCoordinate(robot.coordinate + delta)
            robot.coordinate = nextCoordinate
            let nextPosition = boardManager.tilePosition(for: nextCoordinate)
            actions.append(SKAction.move(to: nextPosition, duration: 0.28))
            actions.append(SKAction.run { [weak self] in
                guard let self else { return }
                self.robotNode.update(for: self.robot)
                stateDidChange(self.robot)
            })
        }

        return SKAction.sequence(actions)
    }

    private func rotationAction(
        targetDirection: Direction,
        stateDidChange: @escaping (Robot) -> Void
    ) -> SKAction {
        robot.direction = targetDirection
        let angle = targetDirection.angle
        return SKAction.sequence([
            SKAction.rotate(toAngle: angle, duration: 0.22, shortestUnitArc: true),
            SKAction.run { [weak self] in
                guard let self else { return }
                self.robotNode.update(for: self.robot)
                stateDidChange(self.robot)
            }
        ])
    }
}
