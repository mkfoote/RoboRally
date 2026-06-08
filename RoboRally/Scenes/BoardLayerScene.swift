import SpriteKit
import SKTiled

extension GameScene {
    func layoutScene(for size: CGSize) {
        let safeInset: CGFloat = 16
        let boardAreaHeight = size.height * 0.6
        let boardArea = CGRect(
            x: safeInset,
            y: size.height - boardAreaHeight - safeInset,
            width: size.width - safeInset * 2,
            height: boardAreaHeight
        )
        let boardVerticalOffset: CGFloat = 24
        let boardDimension = min(boardArea.width, boardArea.height)
        let boardFrame = CGRect(
            x: boardArea.midX - boardDimension / 2,
            y: size.height - safeInset - boardDimension - boardVerticalOffset,
            width: boardDimension,
            height: boardDimension
        )

        layoutBoardMap(in: boardFrame)
        robotController.updateLayout(using: boardManager, robot: currentRobot)

        let remainingTop = boardFrame.minY - safeInset - 150
        let registerAreaHeight = max(112, size.height * 0.17)
        let handAreaHeight = max(124, size.height * 0.16)
        let statusAreaHeight = max(68, remainingTop - registerAreaHeight - handAreaHeight - safeInset * 2)

        let registerArea = CGRect(x: safeInset, y: safeInset, width: size.width - safeInset * 2, height: registerAreaHeight)
        let handArea = CGRect(x: safeInset, y: registerArea.maxY + safeInset, width: size.width - safeInset * 2, height: handAreaHeight)
        let statusArea = CGRect(x: safeInset, y: handArea.maxY + safeInset, width: size.width - safeInset * 2, height: statusAreaHeight)
        handAreaFrame = handArea

        layoutStatusArea(statusArea)
        layoutHandArea(handArea)
        layoutRegisterArea(registerArea)

        debugLabel.position = CGPoint(x: safeInset, y: size.height - safeInset)
    }

    func loadBoardMap() {
        guard tilemap == nil else { return }
        guard let loadedTilemap = SKTilemap.load(tmxFile: "Map01.tmx", inDirectory: "TileMaps") else { return }

        tilemap = loadedTilemap
        boardLayer.addChild(loadedTilemap)
    }

    func layoutBoardMap(in boardFrame: CGRect) {
        guard let tilemap else {
            gameBoard = GameBoard(columns: boardManager.columns, rows: boardManager.rows)
            boardManager.configureBoard(in: boardFrame, columns: boardManager.columns, rows: boardManager.rows)
            return
        }

        let columns = Int(tilemap.size.width)
        let rows = Int(tilemap.size.height)
        let mapPixelSize = tilemap.sizeInPoints
        guard columns > 0, rows > 0, mapPixelSize.width > 0, mapPixelSize.height > 0 else {
            gameBoard = GameBoard(columns: max(columns, 1), rows: max(rows, 1))
            boardManager.configureBoard(
                in: boardFrame,
                columns: columns,
                rows: rows
            )
            return
        }

        let scale = min(
            boardFrame.width / mapPixelSize.width,
            boardFrame.height / mapPixelSize.height
        )
        let scaledMapSize = CGSize(width: mapPixelSize.width * scale, height: mapPixelSize.height * scale)
        let scaledTileSize = CGSize(width: tilemap.tileWidth * scale, height: tilemap.tileHeight * scale)
        let fittedBoardFrame = CGRect(
            x: boardFrame.midX - (scaledMapSize.width / 2),
            y: boardFrame.midY - (scaledMapSize.height / 2),
            width: scaledMapSize.width,
            height: scaledMapSize.height
        )

        gameBoard = GameBoard(columns: columns, rows: rows)
        tilemap.setScale(scale)
        tilemap.position = CGPoint(x: fittedBoardFrame.midX, y: fittedBoardFrame.midY)

        boardManager.configureBoard(
            in: fittedBoardFrame,
            columns: columns,
            rows: rows,
            tileSize: scaledTileSize,
            tilePositionResolver: { [weak self, weak tilemap] coordinate in
                guard let self, let tilemap else { return .zero }
                return self.boardPosition(for: coordinate, in: tilemap, rows: rows)
            },
            coordinateResolver: { [weak self, weak tilemap] point in
                guard let self, let tilemap else { return nil }
                return self.boardCoordinate(for: point, in: tilemap, rows: rows, columns: columns)
            },
            conveyorResolver: { [weak self, weak tilemap] coordinate in
                guard let self, let tilemap else { return false }
                return self.hasConveyor(at: coordinate, in: tilemap, rows: rows)
            }
        )
    }

    private func boardPosition(for coordinate: BoardCoordinate, in tilemap: SKTilemap, rows: Int) -> CGPoint {
        let tmxRow = rows - coordinate.y - 1
        let localPoint = CGPoint(
            x: -tilemap.sizeInPoints.width / 2 + (CGFloat(coordinate.x) + 0.5) * tilemap.tileWidth,
            y: tilemap.sizeInPoints.height / 2 - (CGFloat(tmxRow) + 0.5) * tilemap.tileHeight
        )
        return tilemap.convert(localPoint, to: self)
    }

    private func boardCoordinate(
        for point: CGPoint,
        in tilemap: SKTilemap,
        rows: Int,
        columns: Int
    ) -> BoardCoordinate? {
        let localPoint = tilemap.convert(point, from: self)
        let column = Int(floor((localPoint.x + tilemap.sizeInPoints.width / 2) / tilemap.tileWidth))
        let tmxRow = Int(floor((tilemap.sizeInPoints.height / 2 - localPoint.y) / tilemap.tileHeight))

        guard (0..<columns).contains(column), (0..<rows).contains(tmxRow) else {
            return nil
        }

        return BoardCoordinate(x: column, y: rows - tmxRow - 1)
    }

    private func hasConveyor(at coordinate: BoardCoordinate, in tilemap: SKTilemap, rows: Int) -> Bool {
        let tmxRow = rows - coordinate.y - 1
        return tilemap.tileAt(coordinate.x, tmxRow, inLayer: "Conveyers") != nil
    }
}
