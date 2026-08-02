import SwiftUI

struct FixedStickerSlot {
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
}

enum FixedStickerPlacementSupport {
    static func placements(
        stickers: [Sticker],
        canvasSize: CGSize,
        featuredSlot: FixedStickerSlot,
        surroundingSlots: [FixedStickerSlot]
    ) -> [SmallPlacementResult] {
        let featuredIndex = stickers.firstIndex { $0.category == .main } ?? 0
        let surroundingIndices = stickers.indices.filter { $0 != featuredIndex }
        let baseStickerSize = EditorCanvasMetrics.stickerSize(for: canvasSize)

        let prioritizedIndices = surroundingIndices.filter { stickers[$0].category == .sub }
            + surroundingIndices.filter { stickers[$0].category == .decoration }
            + surroundingIndices.filter {
                stickers[$0].category != .sub && stickers[$0].category != .decoration
            }
        let prioritizedSlots = surroundingSlots.enumerated()
            .sorted {
                if $0.element.width == $1.element.width { return $0.offset < $1.offset }
                return $0.element.width > $1.element.width
            }
            .map(\.element)

        var slotsByIndex: [Int: FixedStickerSlot] = [featuredIndex: featuredSlot]
        for (stickerIndex, slot) in zip(prioritizedIndices, prioritizedSlots) {
            slotsByIndex[stickerIndex] = slot
        }

        return stickers.indices.map { index in
            let slot = slotsByIndex[index] ?? featuredSlot
            // 좌표 프리셋은 그대로 두고 카테고리별 크기 차이만 강화합니다.
            // main은 기존 강조 크기, sub는 조금 더 크게, decoration은 확실히 작게 표시합니다.
            let categoryScale: CGFloat = switch stickers[index].category {
            case .main: 1.0
            case .sub: 1.08
            case .decoration: 0.72
            }
            let targetSize = canvasSize.width * slot.width * categoryScale
            let halfSize = targetSize / 2
            let requestedPosition = CGPoint(
                x: canvasSize.width * slot.x,
                y: canvasSize.height * slot.y
            )
            let position = CGPoint(
                x: min(max(requestedPosition.x, halfSize), canvasSize.width - halfSize),
                y: min(max(requestedPosition.y, halfSize), canvasSize.height - halfSize)
            )

            return SmallPlacementResult(
                position: position,
                rotation: .zero,
                scale: targetSize / baseStickerSize
            )
        }
    }
}
