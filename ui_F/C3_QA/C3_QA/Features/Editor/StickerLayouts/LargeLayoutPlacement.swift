import SwiftUI

// 스티커 수가 많은 경우에 사용할 자동 레이아웃 계산기.
// main → sub → decoration 순으로 배치 우선순위를 정한 뒤,
// 선택한 옵션별 콜라주 프리셋을 적용한다.
struct LargeLayoutPlacement {

    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {

        // 캔버스 크기에 비례한 좌표를 만들기 위한 기준값.
        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        // main은 가장 먼저, 가장 크게 강조하고
        // sub와 decoration은 그 주변을 채우는 순서로 배치한다.
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers = stickers.filter { $0.category == .sub }
        let decoStickers = stickers.filter { $0.category == .decoration }

        // 자동 배치 프리셋의 인덱스 기준이 되는 정렬된 스티커 배열.
        let ordered = mainStickers + subStickers + decoStickers
        let count = ordered.count

        // ordered 순서에 맞는 위치·회전·배율 결과를 저장한다.
        var positionResults: [SmallPlacementResult] = []

        switch optionIndex {

        // option 0: 중앙의 main을 크게 두고, 나머지를 주변에 콜라주처럼 배치한다.
        case 0:
            // 첫 번째 요소(main)는 중앙에서 가장 큰 비중을 차지한다.
            positionResults.append(
                make(cx, cy - h * 0.04, -2, 2.35)
            )

            // 나머지 스티커가 main 주변을 감싸도록 배치할 위치 프리셋.
            // 각 튜플은 x좌표, y좌표, 회전 각도, 크기 배율 순서다.
            let collagePlacements: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.31, cy - h * 0.25, -12, 1.05),
                (cx + w * 0.31, cy - h * 0.23, 11, 1.00),
                (cx - w * 0.34, cy + h * 0.18, 8, 1.10),
                (cx + w * 0.34, cy + h * 0.20, -9, 1.05),
                (cx - w * 0.18, cy + h * 0.35, -10, 0.95),
                (cx + w * 0.18, cy + h * 0.36, 10, 0.95),
                (cx - w * 0.05, cy - h * 0.37, -6, 0.85),
                (cx + w * 0.20, cy - h * 0.35, 7, 0.80)
            ]

            // index 0은 main에 이미 사용했으므로, 두 번째 스티커부터 주변 프리셋을 적용한다.
            for index in 1..<count {
                let placement = collagePlacements[index - 1]

                positionResults.append(
                    make(
                        placement.0,
                        placement.1,
                        placement.2,
                        placement.3
                    )
                )
            }

        // option 1: main은 중앙에 두고, 나머지는 테두리 주변으로 분산한다.
        case 1:
            positionResults.append(
                make(cx, cy - h * 0.02, -1, 2.20)
            )

            // 중앙 main을 비워두고 테두리 주변을 따라 배치하는 좌표 프리셋.
            let surrounds: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.18, cy - h * 0.35, -10, 0.92),
                (cx + w * 0.18, cy - h * 0.35, 10, 0.92),
                (cx - w * 0.39, cy - h * 0.14, -14, 1.02),
                (cx + w * 0.39, cy - h * 0.14, 14, 1.02),
                (cx - w * 0.38, cy + h * 0.15, 8, 0.96),
                (cx + w * 0.38, cy + h * 0.15, -8, 0.96),
                (cx - w * 0.19, cy + h * 0.36, 12, 0.88),
                (cx + w * 0.19, cy + h * 0.36, -12, 0.88)
            ]

            for index in 1..<count {
                let placement = surrounds[index - 1]

                positionResults.append(
                    make(
                        placement.0,
                        placement.1,
                        placement.2,
                        placement.3
                    )
                )
            }

        // option 2: 스티커를 위아래로 엇갈리게 놓는 스크랩북형 배치.
        default:
            let scrapbookPlacements: [(CGFloat, CGFloat, Double, CGFloat)] = [
                (cx - w * 0.30, cy - h * 0.28, -9, 1.10),
                (cx - w * 0.08, cy - h * 0.34, 5, 1.05),
                (cx + w * 0.17, cy - h * 0.26, -4, 1.10),
                (cx + w * 0.34, cy - h * 0.15, 8, 0.90),
                (cx - w * 0.31, cy + h * 0.24, 7, 1.05),
                (cx - w * 0.04, cy + h * 0.30, -6, 1.10),
                (cx + w * 0.25, cy + h * 0.25, 5, 1.00),
                (cx - w * 0.18, cy + h * 0.02, -10, 0.85),
                (cx + w * 0.18, cy + h * 0.04, 10, 0.85)
            ]

            // 모든 스티커를 프리셋 순서대로 배치해 지그재그 흐름을 만든다.
            for index in 0..<count {
                let placement = scrapbookPlacements[index]

                positionResults.append(
                    make(
                        placement.0,
                        placement.1,
                        placement.2,
                        placement.3
                    )
                )
            }
        }

        // positionResults는 category 우선순위(ordered)로 계산되었다.
        // 편집 화면에서 스티커가 바뀌지 않도록, 입력받은 stickers 원래 순서로 결과를 복원한다.
        return stickers.map { sticker in
            if let index = ordered.firstIndex(
                where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }
            ) {
                // 배치값을 찾지 못한 예외 상황에서는 중앙에 기본값으로 배치한다.
                return index < positionResults.count
                    ? positionResults[index]
                    : make(cx, cy, 0, 1.0)
            }

            return make(cx, cy, 0, 1.0)
        }
    }

    // 좌표·회전·배율을 자동 배치 결과 타입으로 만드는 보조 함수.
    // 각 레이아웃 프리셋을 짧고 읽기 쉽게 작성하기 위해 사용한다.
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
