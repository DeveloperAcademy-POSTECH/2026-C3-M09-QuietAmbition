import SwiftUI

struct LargeLayoutPlacement {

    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {

        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        // category 기반으로 분류
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers  = stickers.filter { $0.category == .sub }
        let decoStickers = stickers.filter { $0.category == .decoration }
        let ordered = mainStickers + subStickers + decoStickers
        let count = ordered.count

        // 배치 좌표 계산 (ordered 기준)
        var positionResults: [SmallPlacementResult] = []

        switch optionIndex {

        // MARK: - optionIndex 0: 중앙 메인 콜라주
        case 0:
            positionResults.append(make(cx, cy - h * 0.04, -2, 2.35))

            let collagePlacements: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.31, cy - h * 0.25, -12, 1.05),
                (cx + w * 0.31, cy - h * 0.23,  11, 1.00),
                (cx - w * 0.34, cy + h * 0.18,   8, 1.10),
                (cx + w * 0.34, cy + h * 0.20,  -9, 1.05),
                (cx - w * 0.18, cy + h * 0.35, -10, 0.95),
                (cx + w * 0.18, cy + h * 0.36,  10, 0.95),
                (cx - w * 0.05, cy - h * 0.37,  -6, 0.85),
                (cx + w * 0.20, cy - h * 0.35,   7, 0.80)
            ]

            for index in 1..<count {
                let placement = collagePlacements[index - 1]
                positionResults.append(
                    make(placement.0, placement.1, placement.2, placement.3)
                )
            }

        // MARK: - optionIndex 1: 메인 중앙 + 테두리 주변 장식
        case 1:
            positionResults.append(make(cx, cy - h * 0.02, -1, 2.20))

            let surrounds: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.18, cy - h * 0.35, -10, 0.92),
                (cx + w * 0.18, cy - h * 0.35,  10, 0.92),
                (cx - w * 0.39, cy - h * 0.14, -14, 1.02),
                (cx + w * 0.39, cy - h * 0.14,  14, 1.02),
                (cx - w * 0.38, cy + h * 0.15,   8, 0.96),
                (cx + w * 0.38, cy + h * 0.15,  -8, 0.96),
                (cx - w * 0.19, cy + h * 0.36,  12, 0.88),
                (cx + w * 0.19, cy + h * 0.36, -12, 0.88)
            ]

            for i in 1..<count {
                let idx = i - 1
                let placement = surrounds[idx]
                positionResults.append(
                    make(placement.0, placement.1, placement.2, placement.3)
                )
            }

        // MARK: - optionIndex 2: 지그재그 스크랩북
        default:
            let scrapbookPlacements: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.30, cy - h * 0.28,  -9, 1.10),
                (cx - w * 0.08, cy - h * 0.34,   5, 1.05),
                (cx + w * 0.17, cy - h * 0.26,  -4, 1.10),
                (cx + w * 0.34, cy - h * 0.15,   8, 0.90),
                (cx - w * 0.31, cy + h * 0.24,   7, 1.05),
                (cx - w * 0.04, cy + h * 0.30,  -6, 1.10),
                (cx + w * 0.25, cy + h * 0.25,   5, 1.00),
                (cx - w * 0.18, cy + h * 0.02, -10, 0.85),
                (cx + w * 0.18, cy + h * 0.04,  10, 0.85)
            ]

            for index in 0..<count {
                let placement = scrapbookPlacements[index]
                positionResults.append(
                    make(placement.0, placement.1, placement.2, placement.3)
                )
            }
        }

        // 원본 stickers 순서에 맞게 result 매핑
        return stickers.map { sticker in
            if let index = ordered.firstIndex(where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }) {
                return index < positionResults.count ? positionResults[index] : make(cx, cy, 0, 1.0)
            }
            return make(cx, cy, 0, 1.0)
        }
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
