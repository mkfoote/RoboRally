import SpriteKit

final class CardNode: SKSpriteNode {
    enum VisualState {
        case available
        case dragging
        case assigned
    }

    var card: Card {
        didSet {
            titleLabel.text = card.type.title
        }
    }

    private let titleLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private var visualState: VisualState = .available

    init(card: Card) {
        self.card = card
        super.init(texture: AssetCatalog.cardTexture(size: CGSize(width: 120, height: 168)), color: .clear, size: CGSize(width: 120, height: 168))
        isUserInteractionEnabled = false
        name = "card"

        titleLabel.fontSize = 18
        titleLabel.numberOfLines = 2
        titleLabel.preferredMaxLayoutWidth = 90
        titleLabel.verticalAlignmentMode = .center
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.position = .zero
        titleLabel.text = card.type.title
        titleLabel.fontColor = UIColor(red: 0.13, green: 0.16, blue: 0.2, alpha: 1)
        addChild(titleLabel)
        setVisualState(.available)
    }

    func resize(to size: CGSize) {
        guard self.size != size else { return }
        self.size = size
        texture = AssetCatalog.cardTexture(size: size)
        titleLabel.fontSize = max(11, size.height * 0.13)
        titleLabel.preferredMaxLayoutWidth = size.width * 0.74
    }

    func setVisualState(_ state: VisualState) {
        visualState = state
        switch state {
        case .available:
            alpha = 1
            setScale(1)
            color = .clear
            colorBlendFactor = 0
        case .dragging:
            alpha = 0.95
            setScale(1.06)
            color = UIColor.white.withAlphaComponent(0.15)
            colorBlendFactor = 1
        case .assigned:
            alpha = 1
            setScale(0.96)
            color = UIColor(red: 0.25, green: 0.62, blue: 0.36, alpha: 0.18)
            colorBlendFactor = 1
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
