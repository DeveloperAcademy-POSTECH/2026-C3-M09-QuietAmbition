import SwiftUI

enum FourStickerPlacement {
    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {
        let featuredSlot: FixedStickerSlot
        let surroundingSlots: [FixedStickerSlot]

        switch optionIndex {
        case 0:
            featuredSlot = .init(x: 0.50, y: 0.49, width: 0.40)
            surroundingSlots = [
                .init(x: 0.18, y: 0.18, width: 0.23),
                .init(x: 0.82, y: 0.30, width: 0.17),
                .init(x: 0.79, y: 0.78, width: 0.23)
            ]
        case 1:
            featuredSlot = .init(x: 0.49, y: 0.60, width: 0.52)
            surroundingSlots = [
                .init(x: 0.33, y: 0.18, width: 0.22),
                .init(x: 0.65, y: 0.18, width: 0.22),
                .init(x: 0.78, y: 0.72, width: 0.16)
            ]
        default:
            featuredSlot = .init(x: 0.50, y: 0.68, width: 0.48)
            surroundingSlots = [
                .init(x: 0.14, y: 0.39, width: 0.18),
                .init(x: 0.50, y: 0.20, width: 0.18),
                .init(x: 0.86, y: 0.39, width: 0.18)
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
