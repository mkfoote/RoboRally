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
