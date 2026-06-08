import SpriteKit
import SKTiled

final class GameScene: SKScene {
    let boardLayer = SKNode()
    let robotLayer = SKNode()
    let effectsLayer = SKNode()
    let uiLayer = SKNode()
    let statusLayer = SKNode()
    let handLayer = SKNode()
    let handSlotLayer = SKNode()
    let handCardLayer = SKNode()
    let registerLayer = SKNode()
    let buttonLayer = SKNode()
    let debugLayer = SKNode()

    let gameStateManager = GameStateManager()
    var gameBoard = GameBoard(columns: 12, rows: 12)
    let boardManager = BoardManager()
    let cardManager = CardManager()
    let registerManager = RegisterManager()
    let gameEngine = GameEngine()
    let robotController = RobotController()
    var robot = Robot(x: 0, y: 0, direction: .up, health: 10, lives: 3, checkpoints: 0)

    let statusBackground = SKShapeNode()
    var statusLabels: [String: SKLabelNode] = [:]
    let executeButton = SKSpriteNode()
    let executeLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    var registerNodes: [Int: RegisterNode] = [:]
    var handSlotNodes: [SKSpriteNode] = []
    let debugLabel = SKLabelNode(fontNamed: "Menlo")
    var currentRegisterHighlight: Int?
    var handAreaFrame: CGRect = .zero
    var tilemap: SKTilemap?
    var displayedRobot: Robot?

    func buildLayers() {
        boardLayer.zPosition = 0
        effectsLayer.zPosition = 100
        uiLayer.zPosition = 200
        robotLayer.zPosition = 300
        debugLayer.zPosition = 400

        addChild(boardLayer)
        addChild(robotLayer)
        addChild(effectsLayer)
        addChild(uiLayer)
        uiLayer.addChild(statusLayer)
        uiLayer.addChild(handLayer)
        handLayer.addChild(handSlotLayer)
        handLayer.addChild(handCardLayer)
        uiLayer.addChild(registerLayer)
        uiLayer.addChild(buttonLayer)
        addChild(debugLayer)
    }

    override func didMove(to view: SKView) {
        if children.isEmpty {
            scaleMode = .resizeFill
            backgroundColor = UIColor(red: 0.1, green: 0.11, blue: 0.13, alpha: 1)
            anchorPoint = CGPoint(x: 0, y: 0)
            buildLayers()
            loadBoardMap()
            buildStaticUI()
            beginNewProgrammingRound()
            robotController.addRobot(to: robotLayer, boardManager: boardManager, robot: currentRobot)
        }

        layoutScene(for: size)
        updateHUD()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        layoutScene(for: size)
        updateHUD()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouchesBegan(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouchesMoved(touches, with: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        finalizeTouch(touches.first)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        finalizeTouch(touches.first)
    }

    var currentRobot: Robot {
        displayedRobot ?? robot
    }
}
