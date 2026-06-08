import SpriteKit

extension GameScene {
    func handleTouchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        if gameStateManager.isProgramming, executeButton.contains(location), registerManager.allRegistersAssigned() {
            startExecution()
            return
        }

        guard gameStateManager.isProgramming else { return }
        guard let cardNode = cardManager.cardNode(at: location, in: self) else { return }

        cardManager.beginDragging(cardNode: cardNode, touchLocation: location)
        if let cardID = cardManager.draggingState?.cardID {
            registerManager.clearCard(cardID)
            cardManager.updateCardAssignment(cardID: cardID, register: nil)
        }
        redrawHandArea()
        updateRegisterHighlights(for: location)
        updateHUD()
    }

    func handleTouchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard gameStateManager.isProgramming,
              let touch = touches.first,
              cardManager.draggingState != nil else { return }
        let location = touch.location(in: self)
        cardManager.updateDraggingCard(to: location)
        updateRegisterHighlights(for: location)
    }

    func finalizeTouch(_ touch: UITouch?) {
        guard gameStateManager.isProgramming, let dragState = cardManager.endDragging() else { return }
        let point = touch?.location(in: self) ?? .zero
        let targetRegister = registerNodes.first(where: { $0.value.contains(point) })?.key

        if let targetRegister {
            registerManager.assign(cardID: dragState.cardID, to: targetRegister)
            cardManager.updateCardAssignment(cardID: dragState.cardID, register: targetRegister)
        } else {
            registerManager.clearCard(dragState.cardID)
            cardManager.updateCardAssignment(cardID: dragState.cardID, register: nil)
        }

        currentRegisterHighlight = nil
        cardManager.syncNodeStates()
        redrawHandArea()
        syncRegisterNodes()
        updateHUD()
    }
}
