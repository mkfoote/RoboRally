import SpriteKit

final class RegisterNode: SKSpriteNode {
    enum VisualState {
        case empty
        case highlighted
        case assigned
        case active
    }

    let registerNumber: Int
    private let titleLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private let subtitleLabel = SKLabelNode(fontNamed: "Menlo")

    var assignedCard: Card? {
        didSet {
            updateText()
        }
    }

    init(registerNumber: Int, size: CGSize) {
        self.registerNumber = registerNumber
        super.init(texture: AssetCatalog.registerTexture(size: size), color: .clear, size: size)
        name = "register_\(registerNumber)"

        titleLabel.fontSize = max(12, size.height * 0.22)
        titleLabel.fontColor = .white
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: size.height * 0.18)
        addChild(titleLabel)

        subtitleLabel.fontSize = max(10, size.height * 0.14)
        subtitleLabel.fontColor = UIColor.white.withAlphaComponent(0.92)
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.preferredMaxLayoutWidth = size.width * 0.82
        subtitleLabel.position = CGPoint(x: 0, y: -size.height * 0.14)
        addChild(subtitleLabel)

        updateText()
        setVisualState(.empty)
    }

    func resize(to size: CGSize) {
        self.size = size
        texture = AssetCatalog.registerTexture(size: size)
        titleLabel.fontSize = max(12, size.height * 0.22)
        titleLabel.position = CGPoint(x: 0, y: size.height * 0.18)
        subtitleLabel.fontSize = max(10, size.height * 0.14)
        subtitleLabel.position = CGPoint(x: 0, y: -size.height * 0.14)
        subtitleLabel.preferredMaxLayoutWidth = size.width * 0.82
    }

    func setVisualState(_ state: VisualState) {
        switch state {
        case .empty:
            color = .clear
            colorBlendFactor = 0
            alpha = 0.9
        case .highlighted:
            color = UIColor(red: 0.95, green: 0.78, blue: 0.18, alpha: 0.26)
            colorBlendFactor = 1
            alpha = 1
        case .assigned:
            color = UIColor(red: 0.28, green: 0.62, blue: 0.35, alpha: 0.2)
            colorBlendFactor = 1
            alpha = 1
        case .active:
            color = UIColor(red: 0.18, green: 0.52, blue: 0.95, alpha: 0.28)
            colorBlendFactor = 1
            alpha = 1
        }
    }

    private func updateText() {
        titleLabel.text = "R\(registerNumber)"
        subtitleLabel.text = assignedCard?.type.title ?? "DROP"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
