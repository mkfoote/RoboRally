import SpriteKit

final class BoardTileNode: SKSpriteNode {
    let tile: BoardTile

    init(tile: BoardTile, size: CGSize) {
        self.tile = tile
        super.init(texture: AssetCatalog.texture(for: tile, size: size), color: .clear, size: size)
        name = "boardTile"
        colorBlendFactor = 0
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
