import Foundation

enum CardType: CaseIterable {
    case move1
    case move2
    case move3
    case backUp
    case turnLeft
    case turnRight
    case uTurn

    var title: String {
        switch self {
        case .move1:
            return "MOVE 1"
        case .move2:
            return "MOVE 2"
        case .move3:
            return "MOVE 3"
        case .backUp:
            return "BACK UP"
        case .turnLeft:
            return "TURN LEFT"
        case .turnRight:
            return "TURN RIGHT"
        case .uTurn:
            return "U-TURN"
        }
    }
}
