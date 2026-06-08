import Foundation

struct Card: Identifiable, Equatable {
    let id: UUID
    let type: CardType
    var assignedRegister: Int?
}
