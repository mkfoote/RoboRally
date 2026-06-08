import SpriteKit

extension GameScene {
    func buildRegisterUI() {
        for register in 1...registerManager.registerCount {
            let node = RegisterNode(registerNumber: register, size: CGSize(width: 120, height: 74))
            registerNodes[register] = node
            registerLayer.addChild(node)
        }

        executeButton.name = "executeButton"
        buttonLayer.addChild(executeButton)

        executeLabel.text = "EXECUTE"
        executeLabel.fontSize = 18
        executeLabel.fontColor = .white
        executeLabel.verticalAlignmentMode = .center
        executeButton.addChild(executeLabel)
    }

    func layoutRegisterArea(_ frame: CGRect) {
        let spacing: CGFloat = 8
        let buttonWidth: CGFloat = 116
        let registerWidth = (frame.width - buttonWidth - spacing * 5) / CGFloat(registerManager.registerCount)
        let registerSize = CGSize(width: registerWidth, height: frame.height * 0.82)

        for register in 1...registerManager.registerCount {
            guard let node = registerNodes[register] else { continue }
            let x = frame.minX + CGFloat(register - 1) * (registerWidth + spacing) + registerWidth / 2
            node.resize(to: registerSize)
            node.position = CGPoint(x: x, y: frame.midY)
        }

        let buttonSize = CGSize(width: buttonWidth, height: registerSize.height)
        executeButton.texture = AssetCatalog.buttonTexture(
            size: buttonSize,
            enabled: registerManager.allRegistersAssigned() && gameStateManager.isProgramming
        )
        executeButton.size = buttonSize
        executeButton.position = CGPoint(x: frame.maxX - buttonWidth / 2, y: frame.midY)
        executeLabel.position = .zero

        syncRegisterNodes()
    }

    func syncRegisterNodes() {
        let cardsByID = Dictionary(uniqueKeysWithValues: cardManager.hand.map { ($0.id, $0) })

        for register in 1...registerManager.registerCount {
            guard let node = registerNodes[register] else { continue }
            node.assignedCard = registerManager.assignedCardID(for: register).flatMap { cardsByID[$0] }

            if gameStateManager.activeRegister == register {
                node.setVisualState(.active)
            } else if currentRegisterHighlight == register, gameStateManager.isProgramming {
                node.setVisualState(.highlighted)
            } else if node.assignedCard != nil {
                node.setVisualState(.assigned)
            } else {
                node.setVisualState(.empty)
            }
        }

        for card in cardManager.hand where card.assignedRegister != nil {
            guard let node = cardManager.node(for: card.id),
                  let register = card.assignedRegister,
                  let registerNode = registerNodes[register] else { continue }
            node.resize(to: CGSize(width: registerNode.size.width * 0.9, height: registerNode.size.height * 0.74))
            node.position = registerNode.position
            node.zPosition = 0
        }
    }

    func updateRegisterHighlights(for point: CGPoint) {
        currentRegisterHighlight = registerNodes.first(where: { $0.value.contains(point) })?.key
        syncRegisterNodes()
    }

    func startExecution() {
        guard gameStateManager.isProgramming, registerManager.allRegistersAssigned() else { return }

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
}
