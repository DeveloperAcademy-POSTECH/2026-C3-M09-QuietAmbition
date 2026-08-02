import SwiftUI

// 4~6장 레이아웃의 장수별 계산기를 선택하고 결과를 StickerItem으로 변환합니다.
enum MediumLayoutPlacement {
    static func stickerItems(
        stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int,
        fallbackPosition: CGPoint
    ) -> [StickerItem] {
        let placements = placements(
            for: stickers,
            canvasSize: canvasSize,
            optionIndex: optionIndex
        )

        return stickers.indices.map { index in
            StickerItem(
                sticker: stickers[index],
                position: index < placements.count ? placements[index].position : fallbackPosition,
                scale: index < placements.count ? placements[index].scale : 1.0,
                rotation: index < placements.count ? placements[index].rotation : .zero
            )
        }
    }

    private static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {
        switch stickers.count {
        case 4:
            FourStickerPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: optionIndex
            )
        case 5:
            FiveStickerPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: optionIndex
            )
        case 6:
            SixStickerPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: optionIndex
            )
        default:
            []
        }
    }
}
