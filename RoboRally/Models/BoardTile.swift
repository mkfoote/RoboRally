import Foundation

struct BoardCoordinate: Hashable {
    let x: Int
    let y: Int

    static func +(lhs: BoardCoordinate, rhs: BoardCoordinate) -> BoardCoordinate {
        BoardCoordinate(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static func *(lhs: BoardCoordinate, rhs: Int) -> BoardCoordinate {
        BoardCoordinate(x: lhs.x * rhs, y: lhs.y * rhs)
    }
}

struct GameBoard {
    let columns: Int
    let rows: Int

    func clampedCoordinate(_ coordinate: BoardCoordinate) -> BoardCoordinate {
        BoardCoordinate(
            x: min(max(coordinate.x, 0), max(columns - 1, 0)),
            y: min(max(coordinate.y, 0), max(rows - 1, 0))
        )
    }

    func isValid(coordinate: BoardCoordinate) -> Bool {
        (0..<columns).contains(coordinate.x) && (0..<rows).contains(coordinate.y)
    }
}

enum BoardTileType {
    case floor
    case wall
    case checkpoint
}

struct BoardTile {
    let coordinate: BoardCoordinate
    let type: BoardTileType
    let variant: Int?

    init(coordinate: BoardCoordinate, type: BoardTileType, variant: Int? = nil) {
        self.coordinate = coordinate
        self.type = type
        self.variant = variant
    }
}
