import SpriteKit

extension GameScene {
    func buildStaticUI() {
        buildStatusUI()
        buildRegisterUI()
        buildHandUI()
        buildDebugUI()
    }

    func beginNewProgrammingRound() {
        gameStateManager.startProgrammingPhase()
        registerManager.clearAll()
        cardManager.generateHand()

        handCardLayer.removeAllChildren()
        for card in cardManager.orderedCards() {
            guard let cardNode = cardManager.node(for: card.id) else { continue }
            handCardLayer.addChild(cardNode)
        }

        syncRegisterNodes()
        cardManager.syncNodeStates()
    }

    func buildHandUI() {
        for _ in 0..<10 {
            let slotNode = SKSpriteNode(texture: AssetCatalog.handSlotTexture(size: CGSize(width: 80, height: 56)))
            slotNode.zPosition = -1
            handSlotNodes.append(slotNode)
            handSlotLayer.addChild(slotNode)
        }
    }

    func layoutHandArea(_ frame: CGRect) {
        let columns = 5
        let rows = 2
        let horizontalSpacing: CGFloat = 8
        let verticalSpacing: CGFloat = 8
        let availableWidth = frame.width - horizontalSpacing * CGFloat(columns - 1)
        let availableHeight = frame.height - verticalSpacing * CGFloat(rows - 1)
        let cardWidth = min(86, availableWidth / CGFloat(columns))
        let cardHeight = min(frame.height * 0.46, availableHeight / CGFloat(rows))
        let cardSize = CGSize(width: cardWidth, height: cardHeight)
        let totalGridWidth = CGFloat(columns) * cardWidth + CGFloat(columns - 1) * horizontalSpacing
        let totalGridHeight = CGFloat(rows) * cardHeight + CGFloat(rows - 1) * verticalSpacing
        let startX = frame.midX - totalGridWidth / 2 + cardWidth / 2
        let startY = frame.midY + totalGridHeight / 2 - cardHeight / 2

        for index in 0..<handSlotNodes.count {
            let row = index / columns
            let column = index % columns
            let slotNode = handSlotNodes[index]
            if slotNode.size != cardSize {
                slotNode.size = cardSize
                slotNode.texture = AssetCatalog.handSlotTexture(size: cardSize)
            }
            slotNode.position = CGPoint(
                x: startX + CGFloat(column) * (cardWidth + horizontalSpacing),
                y: startY - CGFloat(row) * (cardHeight + verticalSpacing)
            )
        }

        for (index, card) in cardManager.orderedCards().enumerated() {
            guard index < handSlotNodes.count else { continue }
            guard card.assignedRegister == nil else { continue }
            guard let node = cardManager.node(for: card.id), cardManager.draggingState?.cardID != card.id else { continue }
            let slotNode = handSlotNodes[index]
            node.resize(to: cardSize)
            node.position = slotNode.position
            node.zPosition = 0
        }
    }

    func redrawHandArea() {
        guard handAreaFrame != .zero else { return }
        layoutHandArea(handAreaFrame)
    }
}
