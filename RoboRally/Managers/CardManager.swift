import CoreGraphics
import SpriteKit

final class CardManager {
    struct DragState {
        let cardID: UUID
        let sourceRegister: Int?
        let sourcePosition: CGPoint
        let touchOffset: CGPoint
    }

    private(set) var hand: [Card] = []
    private(set) var cardNodes: [UUID: CardNode] = [:]
    private(set) var draggingState: DragState?
    private var handOrder: [UUID] = []

    func generateHand() {
        hand.removeAll()
        handOrder.removeAll()
        cardNodes.removeAll()

        let deck = CardType.allCases
        for index in 0..<9 {
            let type = deck.randomElement() ?? .move1
            let card = Card(id: UUID(), type: index < deck.count ? deck[index] : type, assignedRegister: nil)
            hand.append(card)
            handOrder.append(card.id)
            cardNodes[card.id] = CardNode(card: card)
        }
    }

    func cardNode(at point: CGPoint, in node: SKNode) -> CardNode? {
        let nodes = node.nodes(at: point)
        return nodes.compactMap { current -> CardNode? in
            if let cardNode = current as? CardNode {
                return cardNode
            }
            return current.parent as? CardNode
        }.first
    }

    func unassignedCards() -> [Card] {
        handOrder.compactMap { id in
            guard let card = hand.first(where: { $0.id == id }), card.assignedRegister == nil else {
                return nil
            }
            return card
        }
    }

    func orderedCards() -> [Card] {
        handOrder.compactMap { id in
            hand.first(where: { $0.id == id })
        }
    }

    func card(for id: UUID) -> Card? {
        hand.first { $0.id == id }
    }

    func node(for id: UUID) -> CardNode? {
        cardNodes[id]
    }

    func updateCardAssignment(cardID: UUID, register: Int?) {
        guard let index = hand.firstIndex(where: { $0.id == cardID }) else { return }
        hand[index].assignedRegister = register
        cardNodes[cardID]?.card = hand[index]
    }

    func resetAssignments() {
        for index in hand.indices {
            hand[index].assignedRegister = nil
            cardNodes[hand[index].id]?.card = hand[index]
        }
    }

    func beginDragging(cardNode: CardNode, touchLocation: CGPoint) {
        draggingState = DragState(
            cardID: cardNode.card.id,
            sourceRegister: cardNode.card.assignedRegister,
            sourcePosition: cardNode.position,
            touchOffset: CGPoint(x: touchLocation.x - cardNode.position.x, y: touchLocation.y - cardNode.position.y)
        )
        cardNode.setVisualState(.dragging)
        cardNode.zPosition = 10_000
    }

    func updateDraggingCard(to touchLocation: CGPoint) {
        guard let draggingState, let cardNode = cardNodes[draggingState.cardID] else { return }
        cardNode.position = CGPoint(
            x: touchLocation.x - draggingState.touchOffset.x,
            y: touchLocation.y - draggingState.touchOffset.y
        )
    }

    func endDragging() -> DragState? {
        defer { draggingState = nil }
        return draggingState
    }

    func restoreDraggedCardPosition() {
        guard let draggingState, let cardNode = cardNodes[draggingState.cardID] else { return }
        cardNode.position = draggingState.sourcePosition
        cardNode.setVisualState(cardNode.card.assignedRegister == nil ? .available : .assigned)
        cardNode.zPosition = 0
    }

    func syncNodeStates() {
        for card in hand {
            let state: CardNode.VisualState = card.assignedRegister == nil ? .available : .assigned
            cardNodes[card.id]?.setVisualState(state)
        }
    }
}
