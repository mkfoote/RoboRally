import SpriteKit
import UIKit

enum AssetCatalog {
    static func texture(for tile: BoardTile, size: CGSize) -> SKTexture {
        switch tile.type {
        case .floor:
            if let texture = openFloorTexture(variant: tile.variant ?? 0) {
                return texture
            }

            return filledTexture(
                size: size,
                fill: UIColor(red: 0.45, green: 0.48, blue: 0.52, alpha: 1),
                border: UIColor(red: 0.27, green: 0.29, blue: 0.33, alpha: 1),
                cornerRadius: 8
            )
        case .wall:
            return filledTexture(
                size: size,
                fill: UIColor(red: 0.22, green: 0.24, blue: 0.28, alpha: 1),
                border: UIColor(red: 0.11, green: 0.12, blue: 0.15, alpha: 1),
                cornerRadius: 8
            )
        case .checkpoint:
            return filledTexture(
                size: size,
                fill: UIColor(red: 0.23, green: 0.67, blue: 0.34, alpha: 1),
                border: UIColor(red: 0.15, green: 0.38, blue: 0.2, alpha: 1),
                cornerRadius: 8
            )
        }
    }

    static func robotTexture(size: CGSize) -> SKTexture {
        filledTexture(
            size: size,
            fill: UIColor(red: 0.9, green: 0.37, blue: 0.24, alpha: 1),
            border: UIColor(red: 0.42, green: 0.13, blue: 0.08, alpha: 1),
            cornerRadius: min(size.width, size.height) * 0.16
        )
    }

    static func robotArrowTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            UIColor.clear.setFill()
            context.fill(rect)

            let path = UIBezierPath()
            path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.45))
            path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.18, y: rect.minY + rect.height * 0.45))
            path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.18, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.18, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.18, y: rect.minY + rect.height * 0.45))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.45))
            path.close()

            UIColor.white.setFill()
            UIColor.black.withAlphaComponent(0.25).setStroke()
            path.lineWidth = 1.5
            path.fill()
            path.stroke()
        }
        return SKTexture(image: image)
    }

    static func cardTexture(size: CGSize) -> SKTexture {
        filledTexture(
            size: size,
            fill: UIColor(red: 0.96, green: 0.92, blue: 0.82, alpha: 1),
            border: UIColor(red: 0.53, green: 0.47, blue: 0.36, alpha: 1),
            cornerRadius: min(size.width, size.height) * 0.12
        )
    }

    static func registerTexture(size: CGSize) -> SKTexture {
        filledTexture(
            size: size,
            fill: UIColor(red: 0.17, green: 0.22, blue: 0.29, alpha: 1),
            border: UIColor(red: 0.38, green: 0.46, blue: 0.57, alpha: 1),
            cornerRadius: min(size.width, size.height) * 0.15
        )
    }

    static func handSlotTexture(size: CGSize) -> SKTexture {
        filledTexture(
            size: size,
            fill: UIColor(red: 0.14, green: 0.16, blue: 0.19, alpha: 1),
            border: UIColor(red: 0.34, green: 0.37, blue: 0.42, alpha: 1),
            cornerRadius: min(size.width, size.height) * 0.12
        )
    }

    static func buttonTexture(size: CGSize, enabled: Bool) -> SKTexture {
        filledTexture(
            size: size,
            fill: enabled
                ? UIColor(red: 0.16, green: 0.58, blue: 0.31, alpha: 1)
                : UIColor(red: 0.3, green: 0.32, blue: 0.36, alpha: 1),
            border: enabled
                ? UIColor(red: 0.1, green: 0.32, blue: 0.18, alpha: 1)
                : UIColor(red: 0.18, green: 0.2, blue: 0.23, alpha: 1),
            cornerRadius: min(size.width, size.height) * 0.25
        )
    }

    private static func openFloorTexture(variant: Int) -> SKTexture? {
        guard let image = UIImage(named: "Open Floor"), let cgImage = image.cgImage else {
            return nil
        }

        let columns = 6
        let rows = 4
        let normalizedVariant = ((variant % columns) + columns) % columns
        let tileWidth = cgImage.width / columns
        let tileHeight = cgImage.height / rows
        let cropRect = CGRect(
            x: normalizedVariant * tileWidth,
            y: 0,
            width: tileWidth,
            height: tileHeight
        )

        guard let tileImage = cgImage.cropping(to: cropRect) else {
            return nil
        }

        return SKTexture(cgImage: tileImage)
    }

    private static func filledTexture(size: CGSize, fill: UIColor, border: UIColor, cornerRadius: CGFloat) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { _ in
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
            fill.setFill()
            path.fill()
            border.setStroke()
            path.lineWidth = 2
            path.stroke()
        }
        return SKTexture(image: image)
    }
}
