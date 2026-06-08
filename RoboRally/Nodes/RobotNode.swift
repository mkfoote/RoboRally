import SpriteKit

final class RobotNode: SKSpriteNode {
    private let arrowNode = SKSpriteNode(texture: AssetCatalog.robotArrowTexture(size: CGSize(width: 24, height: 28)))

    init(size: CGSize) {
        super.init(texture: AssetCatalog.robotTexture(size: size), color: .clear, size: size)
        name = "robot"
        colorBlendFactor = 0
        arrowNode.zPosition = 1
        addChild(arrowNode)
    }

    func resize(to size: CGSize) {
        self.size = size
        texture = AssetCatalog.robotTexture(size: size)
        arrowNode.texture = AssetCatalog.robotArrowTexture(size: CGSize(width: size.width * 0.34, height: size.height * 0.38))
        arrowNode.position = CGPoint(x: 0, y: size.height * 0.1)
    }

    func update(for robot: Robot) {
        zRotation = robot.direction.spriteKitAngle
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension Direction {
    var spriteKitAngle: CGFloat {
        switch self {
        case .up:
            return .pi
        case .right:
            return .pi / 2
        case .down:
            return 0
        case .left:
            return -.pi / 2
        }
    }
}
