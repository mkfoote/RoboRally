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
