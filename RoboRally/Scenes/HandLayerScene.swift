import SpriteKit

extension GameScene {
    func buildStaticUI() {
        buildStatusUI()
        bindRegisterUI()
        handSlotAnchorNodes = slotNodes(in: handBackdropNode)
    }

    func beginNewProgrammingRound() {
        gameStateManager.startProgrammingPhase()
        registerManager.clearAll()
        cardManager.generateHand()

        handCardLayer.removeAllChildren()
        cardManager.orderedCards()
            .compactMap { cardManager.node(for: $0.id) }
            .forEach(handCardLayer.addChild)

        syncRegisterNodes()
        cardManager.syncNodeStates()
    }

    func layoutHandArea(_ frame: CGRect) {
        guard !handSlotAnchorNodes.isEmpty else { return }

        handAreaFrame = frame
        for (index, card) in cardManager.orderedCards().enumerated() {
            guard index < handSlotAnchorNodes.count else { continue }
            guard card.assignedRegister == nil else { continue }
            guard let node = cardManager.node(for: card.id), cardManager.draggingState?.cardID != card.id else { continue }
            let slotNode = handSlotAnchorNodes[index]
            positionCardNode(node, at: slotNode.position, from: slotNode.parent ?? handBackdropNode)
            node.zPosition = 0
        }
    }

    func redrawHandArea() {
        layoutHandArea(handAreaFrame)
    }

    func positionCardNode(_ node: CardNode, at position: CGPoint, from sourceNode: SKNode) {
        guard let parent = node.parent else {
            handCardLayer.addChild(node)
            node.position = handCardLayer.convert(position, from: sourceNode)
            return
        }

        node.position = parent.convert(position, from: sourceNode)
    }
}
