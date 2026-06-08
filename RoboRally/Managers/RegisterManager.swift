import Foundation

final class RegisterManager {
    let registerCount = 5
    private(set) var assignments: [Int: UUID] = [:]

    func assignedCardID(for register: Int) -> UUID? {
        assignments[register]
    }

    func assignedRegister(for cardID: UUID) -> Int? {
        assignments.first(where: { $0.value == cardID })?.key
    }

    func assign(cardID: UUID, to register: Int) {
        guard (1...registerCount).contains(register) else { return }
        assignments = assignments.filter { $0.value != cardID }
        assignments[register] = cardID
    }

    func clearRegister(_ register: Int) {
        assignments.removeValue(forKey: register)
    }

    func clearCard(_ cardID: UUID) {
        assignments = assignments.filter { $0.value != cardID }
    }

    func clearAll() {
        assignments.removeAll()
    }

    func allRegistersAssigned() -> Bool {
        assignments.count == registerCount
    }

    func executionOrder(cardsByID: [UUID: Card]) -> [(register: Int, card: Card)] {
        (1...registerCount).compactMap { register in
            guard let cardID = assignments[register], let card = cardsByID[cardID] else {
                return nil
            }
            return (register, card)
        }
    }
}
