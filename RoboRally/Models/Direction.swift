import CoreGraphics

enum Direction: CaseIterable {
    case up
    case right
    case down
    case left

    var angle: CGFloat {
        switch self {
        case .up:
            return .pi
        case .right:
            return .pi / 2
        case .down:
            return 0
        case .left:
            return -.pi / 2
        }
    }

    var delta: BoardCoordinate {
        switch self {
        case .up:
            return BoardCoordinate(x: 0, y: 1)
        case .right:
            return BoardCoordinate(x: 1, y: 0)
        case .down:
            return BoardCoordinate(x: 0, y: -1)
        case .left:
            return BoardCoordinate(x: -1, y: 0)
        }
    }

    var backwardDelta: BoardCoordinate {
        BoardCoordinate(x: -delta.x, y: -delta.y)
    }

    var displayName: String {
        switch self {
        case .up:
            return "up"
        case .right:
            return "right"
        case .down:
            return "down"
        case .left:
            return "left"
        }
    }

    func turnedLeft() -> Direction {
        switch self {
        case .up:
            return .left
        case .left:
            return .down
        case .down:
            return .right
        case .right:
            return .up
        }
    }

    func turnedRight() -> Direction {
        switch self {
        case .up:
            return .right
        case .right:
            return .down
        case .down:
            return .left
        case .left:
            return .up
        }
    }

    func turnedAround() -> Direction {
        turnedLeft().turnedLeft()
    }
}
