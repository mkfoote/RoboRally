import SpriteKit

extension GameScene {
    func bindRegisterUI() {
        registerNodes.removeAll()
        registerSlotDefaultStyles.removeAll()
        for (index, node) in registerSlotAnchorNodes.enumerated() {
            let register = index + 1
            guard register <= registerManager.registerCount else { continue }
            registerNodes[register] = node
            registerSlotDefaultStyles[register] = (node.strokeColor, node.glowWidth)
        }
    }

    func layoutRegisterArea(_ frame: CGRect) {
        guard !registerSlotAnchorNodes.isEmpty else { return }

        syncRegisterNodes()
    }

    func syncRegisterNodes() {
        let cardsByID = Dictionary(uniqueKeysWithValues: cardManager.hand.map { ($0.id, $0) })

        for register in 1...registerManager.registerCount {
            guard let node = registerNodes[register] else { continue }
            let assignedCard = registerManager.assignedCardID(for: register).flatMap { cardsByID[$0] }

            if gameStateManager.activeRegister == register {
                setRegisterSlot(node, register: register, visualState: .active)
            } else if currentRegisterHighlight == register, gameStateManager.isProgramming {
                setRegisterSlot(node, register: register, visualState: .highlighted)
            } else if assignedCard != nil {
                setRegisterSlot(node, register: register, visualState: .assigned)
            } else {
                setRegisterSlot(node, register: register, visualState: .empty)
            }
        }

        for card in cardManager.hand where card.assignedRegister != nil {
            guard let node = cardManager.node(for: card.id),
                  let register = card.assignedRegister,
                  let registerNode = registerNodes[register] else { continue }
            positionCardNode(node, at: registerNode.position, from: registerNode.parent ?? registerBackdropNode)
            node.zPosition = 50
        }
    }

    func updateRegisterHighlights(for point: CGPoint) {
        currentRegisterHighlight = registerHit(at: point)
        syncRegisterNodes()
    }

    func startExecution() {
        guard gameStateManager.isProgramming, registerManager.allRegistersAssigned() else { return }
        removeAction(forKey: "automaticRegisterExecution")

        gameStateManager.startExecutionPhase()
        currentRegisterHighlight = nil
        syncRegisterNodes()
        updateHUD()

        let cardsByID = Dictionary(uniqueKeysWithValues: cardManager.hand.map { ($0.id, $0) })
        let sequence = registerManager.executionOrder(cardsByID: cardsByID)
        executeRegisterSequence(sequence, at: 0)
    }

    func executeRegisterSequence(_ sequence: [(register: Int, card: Card)], at index: Int) {
        guard index < sequence.count else {
            gameStateManager.setActiveRegister(nil)
            beginNewProgrammingRound()
            layoutScene(for: size)
            updateHUD()
            return
        }

        let item = sequence[index]
        gameStateManager.setActiveRegister(item.register)
        syncRegisterNodes()
        updateHUD()

        let execution = gameEngine.resolve(cardType: item.card.type, for: robot, on: gameBoard)
        displayedRobot = execution.initialRobot
        robotController.sync(with: execution.initialRobot, boardManager: boardManager)

        let registerAction = robotController.action(
            for: execution,
            boardManager: boardManager
        ) { [weak self] robot in
            self?.displayedRobot = robot
            self?.updateHUD()
        }

        let sequenceAction = SKAction.sequence([
            registerAction,
            SKAction.run { [weak self] in
                guard let self else { return }
                self.robot = execution.finalRobot
                self.displayedRobot = nil
                self.boardManager.refreshBoard()
                self.layoutScene(for: self.size)
                self.syncRegisterNodes()
                self.updateHUD()
            },
            SKAction.wait(forDuration: 0.6),
            SKAction.run { [weak self] in
                self?.executeRegisterSequence(sequence, at: index + 1)
            }
        ])

        run(sequenceAction, withKey: "registerExecution")
    }

    func scheduleAutomaticExecutionIfReady() {
        guard gameStateManager.isProgramming, registerManager.allRegistersAssigned() else { return }
        guard action(forKey: "automaticRegisterExecution") == nil else { return }

        run(
            SKAction.sequence([
                SKAction.wait(forDuration: 0.7),
                SKAction.run { [weak self] in
                    self?.startExecution()
                }
            ]),
            withKey: "automaticRegisterExecution"
        )
    }

    private enum RegisterSlotVisualState {
        case empty
        case highlighted
        case assigned
        case active
    }

    private func setRegisterSlot(_ node: SKShapeNode, register: Int, visualState: RegisterSlotVisualState) {
        switch visualState {
        case .empty:
            node.alpha = 1
            if let defaultStyle = registerSlotDefaultStyles[register] {
                node.strokeColor = defaultStyle.strokeColor
                node.glowWidth = defaultStyle.glowWidth
            } else {
                node.glowWidth = 0
            }
        case .highlighted:
            node.alpha = 1
            node.glowWidth = 4
            node.strokeColor = UIColor(red: 0.95, green: 0.78, blue: 0.18, alpha: 1)
        case .assigned:
            node.alpha = 1
            node.glowWidth = 2
            node.strokeColor = UIColor(red: 0.28, green: 0.62, blue: 0.35, alpha: 1)
        case .active:
            node.alpha = 1
            node.glowWidth = 4
            node.strokeColor = UIColor(red: 0.18, green: 0.52, blue: 0.95, alpha: 1)
        }
    }
}
