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
    ) -> [SmallPlacementResult] {

        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        switch stickers.count {
        case 1:
            switch optionIndex {
            case 0: // 중앙 크게
                return [make(cx, cy, 0, 2.8)]
            case 1: // 좌하단 기울기
                return [make(cx - w * 0.08, cy + h * 0.06, -8, 2.6)]
            default: // 우상단 기울기
                return [make(cx + w * 0.08, cy - h * 0.06, 8, 2.6)]
            }

        case 2:
            switch optionIndex {
            case 0: // main 좌하단, sub 오른쪽 위에 겹치기
                return [
                    make(cx - w * 0.1, cy + h * 0.05, -5, 2.4),
                    make(cx + w * 0.12, cy - h * 0.08, 12, 1.6)
                ]
            case 1: // main 우하단, sub 왼쪽 위에 겹치기
                return [
                    make(cx + w * 0.1, cy + h * 0.05, 5, 2.4),
                    make(cx - w * 0.12, cy - h * 0.08, -12, 1.6)
                ]
            default: // main 중앙, sub 우하단 겹치기
                return [
                    make(cx - w * 0.05, cy, -3, 2.4),
                    make(cx + w * 0.15, cy + h * 0.12, 10, 1.6)
                ]
            }

        case 3:
            switch optionIndex {
            case 0: // main 좌하단, sub 우상단 겹치기, decoration 좌상단 작게
                return [
                    make(cx - w * 0.1, cy + h * 0.08, -5, 2.2),
                    make(cx + w * 0.12, cy - h * 0.1, 12, 1.5),
                    make(cx - w * 0.15, cy - h * 0.18, -10, 0.9)
                ]
            case 1: // main 위 중앙, sub 좌하단, decoration 우하단 겹치기
                return [
                    make(cx, cy - h * 0.08, 3, 2.2),
                    make(cx - w * 0.18, cy + h * 0.15, -12, 1.5),
                    make(cx + w * 0.18, cy + h * 0.15, 10, 0.9)
                ]
            default: // main 우상단, sub 좌하단 겹치기, decoration 우하단
                return [
                    make(cx + w * 0.12, cy - h * 0.08, 8, 2.2),
                    make(cx - w * 0.12, cy + h * 0.1, -12, 1.5),
                    make(cx + w * 0.15, cy + h * 0.18, -5, 0.9)
                ]
            }

        default:
            return []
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
