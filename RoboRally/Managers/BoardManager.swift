import CoreGraphics

final class BoardManager {
    private(set) var columns = 12
    private(set) var rows = 12

    private(set) var boardFrame: CGRect = .zero
    private(set) var tileSize: CGSize = .zero
    private var explicitTileSize: CGSize?
    private var tilePositionResolver: ((BoardCoordinate) -> CGPoint)?
    private var coordinateResolver: ((CGPoint) -> BoardCoordinate?)?
    private var conveyorResolver: ((BoardCoordinate) -> Bool)?

    func configureBoard(
        in frame: CGRect,
        columns: Int,
        rows: Int,
        tileSize: CGSize? = nil,
        tilePositionResolver: ((BoardCoordinate) -> CGPoint)? = nil,
        coordinateResolver: ((CGPoint) -> BoardCoordinate?)? = nil,
        conveyorResolver: ((BoardCoordinate) -> Bool)? = nil
    ) {
        self.boardFrame = frame
        self.columns = max(columns, 1)
        self.rows = max(rows, 1)
        self.explicitTileSize = tileSize
        self.tilePositionResolver = tilePositionResolver
        self.coordinateResolver = coordinateResolver
        self.conveyorResolver = conveyorResolver
        updateTileSize()
    }

    func refreshBoard() {
        updateTileSize()
    }

    func tilePosition(for coordinate: BoardCoordinate) -> CGPoint {
        if let tilePositionResolver {
            return tilePositionResolver(coordinate)
        }

        let x = boardFrame.minX + (CGFloat(coordinate.x) + 0.5) * tileSize.width
        let y = boardFrame.minY + (CGFloat(coordinate.y) + 0.5) * tileSize.height
        return CGPoint(x: x, y: y)
    }

    func coordinateForPosition(_ position: CGPoint) -> BoardCoordinate? {
        if let coordinateResolver {
            return coordinateResolver(position)
        }

        guard boardFrame.contains(position), tileSize.width > 0, tileSize.height > 0 else {
            return nil
        }

        let column = Int((position.x - boardFrame.minX) / tileSize.width)
        let row = Int((position.y - boardFrame.minY) / tileSize.height)
        let coordinate = BoardCoordinate(x: column, y: row)
        return isValid(coordinate: coordinate) ? coordinate : nil
    }

    func clampedCoordinate(_ coordinate: BoardCoordinate) -> BoardCoordinate {
        BoardCoordinate(
            x: min(max(coordinate.x, 0), columns - 1),
            y: min(max(coordinate.y, 0), rows - 1)
        )
    }

    func isValid(coordinate: BoardCoordinate) -> Bool {
        (0..<columns).contains(coordinate.x) && (0..<rows).contains(coordinate.y)
    }

    func isConveyor(at coordinate: BoardCoordinate) -> Bool {
        guard isValid(coordinate: coordinate) else { return false }
        return conveyorResolver?(coordinate) ?? false
    }

    private func updateTileSize() {
        if let explicitTileSize {
            tileSize = explicitTileSize
            return
        }

        guard !boardFrame.isEmpty else {
            tileSize = .zero
            return
        }

        tileSize = CGSize(
            width: boardFrame.width / CGFloat(columns),
            height: boardFrame.height / CGFloat(rows)
        )
    }
}
