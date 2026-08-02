import SwiftUI

enum SixStickerPlacement {
    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {
        let featuredSlot: FixedStickerSlot
        let surroundingSlots: [FixedStickerSlot]

        switch optionIndex {
        case 0:
            featuredSlot = .init(x: 0.50, y: 0.50, width: 0.39)
            surroundingSlots = [
                .init(x: 0.19, y: 0.19, width: 0.23),
                .init(x: 0.52, y: 0.14, width: 0.16),
                .init(x: 0.82, y: 0.31, width: 0.17),
                .init(x: 0.23, y: 0.78, width: 0.16),
                .init(x: 0.79, y: 0.81, width: 0.24)
            ]
        case 1:
            featuredSlot = .init(x: 0.50, y: 0.50, width: 0.39)
            surroundingSlots = [
                .init(x: 0.18, y: 0.31, width: 0.17),
                .init(x: 0.48, y: 0.14, width: 0.16),
                .init(x: 0.81, y: 0.19, width: 0.23),
                .init(x: 0.21, y: 0.81, width: 0.24),
                .init(x: 0.77, y: 0.78, width: 0.16)
            ]
        default:
            featuredSlot = .init(x: 0.50, y: 0.72, width: 0.48)
            surroundingSlots = [
                .init(x: 0.12, y: 0.43, width: 0.17),
                .init(x: 0.30, y: 0.31, width: 0.17),
                .init(x: 0.50, y: 0.24, width: 0.17),
                .init(x: 0.70, y: 0.31, width: 0.17),
                .init(x: 0.88, y: 0.43, width: 0.17)
            ]
        }

        return FixedStickerPlacementSupport.placements(
            stickers: stickers,
            canvasSize: canvasSize,
            featuredSlot: featuredSlot,
            surroundingSlots: surroundingSlots
        )
    }
}
