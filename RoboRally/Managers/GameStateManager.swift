import Foundation

final class GameStateManager {
    enum Phase: String {
        case programming
        case executing
    }

    private(set) var phase: Phase = .programming
    private(set) var activeRegister: Int?

    var isProgramming: Bool {
        phase == .programming
    }

    func startProgrammingPhase() {
        phase = .programming
        activeRegister = nil
    }

    func startExecutionPhase() {
        phase = .executing
        activeRegister = nil
    }

    func setActiveRegister(_ register: Int?) {
        activeRegister = register
    }
}
