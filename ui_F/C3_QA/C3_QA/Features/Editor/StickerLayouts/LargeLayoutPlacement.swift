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

        // MARK: - optionIndex 0: 균등 그리드 (2줄 배치)
        case 0:
            let tileScale: CGFloat = 0.95
            let topCount = count >= 8 ? 4 : (count == 7 ? 4 : 5)
            let bottomCount = count - topCount

            for i in 0..<topCount {
                let spacing = w / CGFloat(topCount)
                let x = spacing * CGFloat(i) + spacing / 2
                let y = cy - h * 0.18
                let rotations: [Double] = [-6, 5, -4, 7, -5, 3, -7, 6, -3]
                let rot = rotations[i % rotations.count]
                positionResults.append(make(x, y, rot, tileScale))
            }
            for i in 0..<bottomCount {
                let spacing = w / CGFloat(bottomCount)
                let x = spacing * CGFloat(i) + spacing / 2
                let y = cy + h * 0.18
                let rotations: [Double] = [5, -6, 4, -7, 6, -3, 7, -5, 3]
                let rot = rotations[i % rotations.count]
                positionResults.append(make(x, y, rot, tileScale))
            }

        // MARK: - optionIndex 1: main 중앙 크게 + 나머지 주변
        case 1:
            positionResults.append(make(cx, cy, -3, 2.6))
            let surrounds: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.30, cy - h * 0.30, -15, 1.1),
                (cx + w * 0.30, cy - h * 0.28,  12, 1.0),
                (cx - w * 0.32, cy + h * 0.28,  10, 1.0),
                (cx + w * 0.28, cy + h * 0.30,  -8, 1.1),
                (cx - w * 0.10, cy - h * 0.38,   5, 0.9),
                (cx + w * 0.10, cy + h * 0.38, -12, 0.9),
                (cx - w * 0.32, cy + h * 0.02, -18, 0.85),
                (cx + w * 0.32, cy + h * 0.05,  14, 0.85),
            ]
            for i in 1..<count {
                let idx = i - 1
                if idx < surrounds.count {
                    let p = surrounds[idx]
                    positionResults.append(make(p.0, p.1, p.2, p.3))
                }
            }

        // MARK: - optionIndex 2: main 약간 위 크게 + 나머지 다른 위치
        default:
            positionResults.append(make(cx + w * 0.03, cy - h * 0.05, 5, 2.5))
            let surrounds: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.28, cy - h * 0.32,  20, 1.1),
                (cx + w * 0.32, cy - h * 0.25, -18, 1.0),
                (cx + w * 0.30, cy + h * 0.32,  15, 1.1),
                (cx - w * 0.30, cy + h * 0.30, -10, 1.0),
                (cx + w * 0.05, cy - h * 0.40,  -8, 0.9),
                (cx - w * 0.05, cy + h * 0.40,  10, 0.9),
                (cx - w * 0.33, cy + h * 0.05,  22, 0.85),
                (cx + w * 0.33, cy - h * 0.05, -20, 0.85),
            ]
            for i in 1..<count {
                let idx = i - 1
                if idx < surrounds.count {
                    let p = surrounds[idx]
                    positionResults.append(make(p.0, p.1, p.2, p.3))
                }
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
