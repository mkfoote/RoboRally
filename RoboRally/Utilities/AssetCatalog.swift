import SpriteKit
import UIKit

enum AssetCatalog {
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
