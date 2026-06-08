import SwiftUI

struct SmallPlacementResult {
    let position: CGPoint
    let rotation: Angle
    let scale: CGFloat
}

struct SmallLayoutPlacement {

    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> SmallLayoutResult {

        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        let mainStickers  = stickers.filter { $0.category == .main }
        let subStickers   = stickers.filter { $0.category == .sub }
        let decoStickers  = stickers.filter { $0.category == .decoration }
        let ordered = mainStickers + subStickers + decoStickers

        var positionResults: [SmallPlacementResult] = []

        switch ordered.count {
        case 1:
            switch optionIndex {
            case 0:
                positionResults = [make(cx, cy, 0, 3.5)]
            case 1:
                positionResults = [make(cx - w * 0.08, cy + h * 0.06, -8, 2.6)]
            default:
                positionResults = [make(cx + w * 0.08, cy - h * 0.06, 8, 2.6)]
            }

        case 2:
            switch optionIndex {
            case 0:
                positionResults = [
                    make(cx - w * 0.1, cy + h * 0.05, -5, 2.4),
                    make(cx + w * 0.12, cy - h * 0.08, 12, 1.6)
                ]
            case 1:
                positionResults = [
                    make(cx + w * 0.1, cy + h * 0.05, 5, 2.4),
                    make(cx - w * 0.12, cy - h * 0.08, -12, 1.6)
                ]
            default:
                positionResults = [
                    make(cx - w * 0.28, cy - h * 0.18, -8, 2.4),
                    make(cx + w * 0.28, cy + h * 0.18, 10, 1.6)
                ]
            }

        case 3:
            switch optionIndex {
            case 0:
                positionResults = [
                    make(cx, cy - h * 0.05, -3, 2.6),           // main 중앙
                    make(cx - w * 0.05, cy + h * 0.28, 8, 1.6), // sub 하단 중앙
                    make(cx - w * 0.28, cy - h * 0.28, -15, 0.9) // deco 좌상단
                ]
            case 1:
                positionResults = [
                    make(cx, cy - h * 0.08, 3, 2.2),
                    make(cx - w * 0.18, cy + h * 0.15, -12, 1.5),
                    make(cx + w * 0.18, cy + h * 0.15, 10, 0.9)
                ]
            default:
                positionResults = [
                    make(cx - w * 0.16, cy - h * 0.12, -8, 2.2),
                    make(cx + w * 0.18, cy + h * 0.08, 12, 1.5),
                    make(cx + w * 0.28, cy - h * 0.26, 15, 0.9)
                ]
            }

        default:
            break
        }

        let stickerPlacements = stickers.map { sticker -> SmallPlacementResult in
            if let index = ordered.firstIndex(where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }) {
                return index < positionResults.count ? positionResults[index] : make(cx, cy, 0, 1.0)
            }
            return make(cx, cy, 0, 1.0)
        }

        let decorations: [DecorationItem] = optionIndex == 0 ? makeDecorations(canvasSize: canvasSize) : []
        return SmallLayoutResult(stickerPlacements: stickerPlacements, decorations: decorations)
    }

    private static func makeDecorations(canvasSize: CGSize) -> [DecorationItem] {
        let w = canvasSize.width
        let h = canvasSize.height

        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, Color(red: 0.4, green: 0.2, blue: 0.1)]

        let starPositions: [(CGFloat, CGFloat, Double)] = [
            (w * 0.05, h * 0.08, 15),
            (w * 0.20, h * 0.04, -10),
            (w * 0.75, h * 0.05, 20),
            (w * 0.92, h * 0.10, -15),
            (w * 0.08, h * 0.30, 10),
            (w * 0.95, h * 0.35, -20),
            (w * 0.05, h * 0.65, 15),
            (w * 0.92, h * 0.60, -10),
            (w * 0.10, h * 0.88, -15),
            (w * 0.45, h * 0.96, 10),
            (w * 0.80, h * 0.92, 20),
            (w * 0.95, h * 0.85, -5),
        ]

        let dotPositions: [(CGFloat, CGFloat)] = [
            (w * 0.12, h * 0.12),
            (w * 0.35, h * 0.03),
            (w * 0.60, h * 0.06),
            (w * 0.88, h * 0.22),
            (w * 0.97, h * 0.50),
            (w * 0.03, h * 0.50),
            (w * 0.03, h * 0.75),
            (w * 0.25, h * 0.97),
            (w * 0.65, h * 0.97),
            (w * 0.90, h * 0.75),
        ]

        var items: [DecorationItem] = []

        for (i, pos) in starPositions.enumerated() {
            items.append(DecorationItem(
                position: CGPoint(x: pos.0, y: pos.1),
                shape: .star,
                size: 10,
                color: colors[i % colors.count],
                rotation: .degrees(pos.2)
            ))
        }

        for (i, pos) in dotPositions.enumerated() {
            items.append(DecorationItem(
                position: CGPoint(x: pos.0, y: pos.1),
                shape: .dot,
                size: 6,
                color: colors[(i + 2) % colors.count],
                rotation: .zero
            ))
        }

        return items
    }

    private static func make(
        _ x: CGFloat,
        _ y: CGFloat,
        _ rotation: Double,
        _ scale: CGFloat
    ) -> SmallPlacementResult {
        SmallPlacementResult(
            position: CGPoint(x: x, y: y),
            rotation: .degrees(rotation),
            scale: scale
        )
    }
}
