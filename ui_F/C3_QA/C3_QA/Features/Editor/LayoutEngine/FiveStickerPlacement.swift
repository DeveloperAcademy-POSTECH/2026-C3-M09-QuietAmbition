import SwiftUI

enum FiveStickerPlacement {
    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {
        let featuredSlot: FixedStickerSlot
        let surroundingSlots: [FixedStickerSlot]

        switch optionIndex {
        case 0:
            featuredSlot = .init(x: 0.50, y: 0.50, width: 0.40)
            surroundingSlots = [
                .init(x: 0.19, y: 0.19, width: 0.23),
                .init(x: 0.56, y: 0.14, width: 0.16),
                .init(x: 0.84, y: 0.32, width: 0.17),
                .init(x: 0.81, y: 0.81, width: 0.24)
            ]
        case 1:
            featuredSlot = .init(x: 0.51, y: 0.60, width: 0.50)
            surroundingSlots = [
                .init(x: 0.35, y: 0.18, width: 0.21),
                .init(x: 0.65, y: 0.18, width: 0.22),
                .init(x: 0.22, y: 0.58, width: 0.16),
                .init(x: 0.78, y: 0.76, width: 0.16)
            ]
        default:
            featuredSlot = .init(x: 0.50, y: 0.70, width: 0.48)
            surroundingSlots = [
                .init(x: 0.37, y: 0.25, width: 0.17),
                .init(x: 0.64, y: 0.25, width: 0.17),
                .init(x: 0.14, y: 0.43, width: 0.18),
                .init(x: 0.86, y: 0.43, width: 0.18)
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
