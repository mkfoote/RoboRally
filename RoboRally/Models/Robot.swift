import Foundation

struct Robot {
    var x: Int
    var y: Int
    var direction: Direction
    var health: Int
    var lives: Int
    var checkpoints: Int

    var coordinate: BoardCoordinate {
        get { BoardCoordinate(x: x, y: y) }
        set {
            x = newValue.x
            y = newValue.y
        }
    }
}

enum RobotAction {
    case move(to: BoardCoordinate)
    case rotate(to: Direction)
}

struct CardExecution {
    let initialRobot: Robot
    let finalRobot: Robot
    let actions: [RobotAction]
}

struct GameEngine {
    func resolve(cardType: CardType, for robot: Robot, on board: GameBoard) -> CardExecution {
        var simulatedRobot = robot
        var actions: [RobotAction] = []

        switch cardType {
        case .move1:
            appendMovementActions(steps: 1, delta: simulatedRobot.direction.delta, board: board, robot: &simulatedRobot, actions: &actions)
        case .move2:
            appendMovementActions(steps: 2, delta: simulatedRobot.direction.delta, board: board, robot: &simulatedRobot, actions: &actions)
        case .move3:
            appendMovementActions(steps: 3, delta: simulatedRobot.direction.delta, board: board, robot: &simulatedRobot, actions: &actions)
        case .backUp:
            appendMovementActions(steps: 1, delta: simulatedRobot.direction.backwardDelta, board: board, robot: &simulatedRobot, actions: &actions)
        case .turnLeft:
            simulatedRobot.direction = simulatedRobot.direction.turnedLeft()
            actions.append(.rotate(to: simulatedRobot.direction))
        case .turnRight:
            simulatedRobot.direction = simulatedRobot.direction.turnedRight()
            actions.append(.rotate(to: simulatedRobot.direction))
        case .uTurn:
            simulatedRobot.direction = simulatedRobot.direction.turnedAround()
            actions.append(.rotate(to: simulatedRobot.direction))
        }

        return CardExecution(initialRobot: robot, finalRobot: simulatedRobot, actions: actions)
    }

    private func appendMovementActions(
        steps: Int,
        delta: BoardCoordinate,
        board: GameBoard,
        robot: inout Robot,
        actions: inout [RobotAction]
    ) {
        for _ in 0..<steps {
            robot.coordinate = board.clampedCoordinate(robot.coordinate + delta)
            actions.append(.move(to: robot.coordinate))
        }
    }
}
