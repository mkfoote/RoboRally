import SpriteKit
import SKTiled
import UIKit

final class GameScene: SKScene {
    enum ShellNode: String {
        case boardBucket = "board_bucket"
        case boardBackdrop = "board_backdrop"
        case boardViewport = "board_viewport"
        case boardMask = "board_mask"
        case boardContent = "board_content"
        case boardLayer = "board_layer"
        case robotLayer = "robot_layer"
        case statusBucket = "status_bucket"
        case statusBackdrop = "status_backdrop"
        case statusLayer = "status_layer"
        case handBucket = "hand_bucket"
        case handBackdrop = "hand_backdrop"
        case handSlotLayer = "hand_slot_layer"
        case handCardLayer = "hand_card_layer"
        case registerBucket = "register_bucket"
        case registerBackdrop = "register_backdrop"
        case registerLayer = "register_layer"
    }

    var boardLayer: SKNode!
    var robotLayer: SKNode!
    var statusLayer: SKNode!
    var handSlotLayer: SKNode!
    var handCardLayer: SKNode!
    var registerLayer: SKNode!

    let gameStateManager = GameStateManager()
    var gameBoard = GameBoard(columns: 12, rows: 12)
    let boardManager = BoardManager()
    let cardManager = CardManager()
    let registerManager = RegisterManager()
    let gameEngine = GameEngine()
    let robotController = RobotController()
    var robot = Robot(x: 0, y: 0, direction: .up, health: 10, lives: 3, checkpoints: 0)

    var statusLabels: [String: SKLabelNode] = [:]
    var registerNodes: [Int: SKShapeNode] = [:]
    var currentRegisterHighlight: Int?
    var handAreaFrame: CGRect = .zero
    var boardViewportFrame: CGRect = .zero
    var tilemap: SKTilemap?
    var displayedRobot: Robot?

    var didInitializeScene = false

    var boardBucketNode: SKNode!
    var boardBackdropNode: SKShapeNode!
    var boardViewportNode: SKCropNode!
    var boardMaskNode: SKSpriteNode!
    var boardContentNode: SKNode!
    var statusBucketNode: SKNode!
    var statusBackdropNode: SKShapeNode!
    var handBucketNode: SKNode!
    var handBackdropNode: SKShapeNode!
    var registerBucketNode: SKNode!
    var registerBackdropNode: SKShapeNode!
    var handSlotAnchorNodes: [SKShapeNode] = []
    var registerSlotAnchorNodes: [SKShapeNode] = []
    var registerSlotDefaultStyles: [Int: (strokeColor: SKColor, glowWidth: CGFloat)] = [:]

    static func loadAuthoredScene() -> GameScene {
        guard let authoredScene = SKScene(fileNamed: "GameScene") else {
            return GameScene(size: UIScreen.main.bounds.size)
        }

        if let gameScene = authoredScene as? GameScene {
            return gameScene
        }

        let gameScene = GameScene(size: authoredScene.size)
        gameScene.name = authoredScene.name
        gameScene.anchorPoint = authoredScene.anchorPoint
        gameScene.backgroundColor = authoredScene.backgroundColor

        for child in authoredScene.children {
            child.removeFromParent()
            gameScene.addChild(child)
        }

        return gameScene
    }

    override func didMove(to view: SKView) {
        if !didInitializeScene {
            scaleMode = .resizeFill
            backgroundColor = UIColor(red: 0.1, green: 0.11, blue: 0.13, alpha: 1)
            anchorPoint = CGPoint(x: 0, y: 0)
            bindAuthoredSceneNodes()
            configureSceneLayers()
            loadBoardMap()
            buildStaticUI()
            beginNewProgrammingRound()
            robotController.addRobot(to: robotLayer, boardManager: boardManager, robot: currentRobot)
            didInitializeScene = true
        }

        layoutScene(for: size)
        updateHUD()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        guard didInitializeScene else { return }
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

    func configureSceneLayers() {
        boardLayer.zPosition = 0
        robotLayer.zPosition = 200
        statusLayer.zPosition = 10
        handSlotLayer.zPosition = -1
        handCardLayer.zPosition = 0
        registerLayer.zPosition = 10
    }

    func bindAuthoredSceneNodes() {
        boardBucketNode = requiredNode(.boardBucket, as: SKNode.self)
        boardBackdropNode = requiredNode(.boardBackdrop, as: SKShapeNode.self)
        boardViewportNode = requiredNode(.boardViewport, as: SKCropNode.self)
        boardMaskNode = requiredMaskNode()
        boardContentNode = requiredNode(.boardContent, as: SKNode.self)
        boardLayer = requiredNode(.boardLayer, as: SKNode.self)
        robotLayer = requiredNode(.robotLayer, as: SKNode.self)
        statusBucketNode = requiredNode(.statusBucket, as: SKNode.self)
        statusBackdropNode = requiredNode(.statusBackdrop, as: SKShapeNode.self)
        statusLayer = requiredNode(.statusLayer, as: SKNode.self)
        handBucketNode = requiredNode(.handBucket, as: SKNode.self)
        handBackdropNode = requiredNode(.handBackdrop, as: SKShapeNode.self)
        handSlotLayer = requiredNode(.handSlotLayer, as: SKNode.self)
        handCardLayer = requiredNode(.handCardLayer, as: SKNode.self)
        registerBucketNode = requiredNode(.registerBucket, as: SKNode.self)
        registerBackdropNode = requiredNode(.registerBackdrop, as: SKShapeNode.self)
        registerLayer = requiredNode(.registerLayer, as: SKNode.self)
        handSlotAnchorNodes = slotNodes(in: handBackdropNode)
        registerSlotAnchorNodes = slotNodes(in: registerBackdropNode)
    }

    func centeredFrame(for size: CGSize) -> CGRect {
        CGRect(
            x: -size.width / 2,
            y: -size.height / 2,
            width: size.width,
            height: size.height
        )
    }

    func localPoint(_ point: CGPoint, in node: SKNode?) -> CGPoint {
        guard let node else { return point }
        return node.convert(point, from: self)
    }

    func registerHit(at scenePoint: CGPoint) -> Int? {
        registerNodes.first { _, node in
            node.contains(localPoint(scenePoint, in: node.parent))
        }?.key
    }

    private func requiredNode<T: SKNode>(_ shellNode: ShellNode, as type: T.Type) -> T {
        guard let node = childNode(withName: "//\(shellNode.rawValue)") as? T else {
            preconditionFailure("GameScene.sks is missing required \(T.self) named \(shellNode.rawValue)")
        }
        return node
    }

    private func requiredMaskNode() -> SKSpriteNode {
        guard let maskNode = boardViewportNode.maskNode as? SKSpriteNode,
              maskNode.name == ShellNode.boardMask.rawValue else {
            preconditionFailure("GameScene.sks node \(ShellNode.boardViewport.rawValue) must use \(ShellNode.boardMask.rawValue) as its mask")
        }
        return maskNode
    }

    func slotNodes(in parent: SKNode) -> [SKShapeNode] {
        parent.children
            .compactMap { $0 as? SKShapeNode }
            .filter { ($0.name ?? "").hasPrefix("card_bg_") }
            .sorted { lhs, rhs in
                guard let lhsName = lhs.name, let rhsName = rhs.name else { return lhs.position.x < rhs.position.x }
                return lhsName.localizedStandardCompare(rhsName) == .orderedAscending
            }
    }
}
