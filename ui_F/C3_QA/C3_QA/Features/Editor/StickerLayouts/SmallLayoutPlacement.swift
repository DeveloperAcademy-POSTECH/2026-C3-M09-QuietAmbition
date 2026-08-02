import SwiftUI

// 스티커가 캔버스에서 사용할 위치, 회전값, 크기 배율을 담는다.
struct SmallPlacementResult {
    let position: CGPoint
    let rotation: Angle
    let scale: CGFloat
}

// 스티커 수가 적을 때(1~3개) 사용할 자동 레이아웃 계산기.
// 스티커의 역할(main/sub/decoration)과 선택한 옵션에 따라
// 미리 정의된 좌표·회전·크기 프리셋을 반환한다.
struct SmallLayoutPlacement {

    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> SmallLayoutResult {

        // 캔버스의 중심과 가로·세로 길이.
        // 모든 좌표는 화면 크기에 대응하도록 비율값으로 계산한다.
        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        // 분류 결과에 따라 주인공(main) → 보조(sub) → 장식(decoration) 순으로 정렬한다.
        // 배치 프리셋도 이 정렬 순서를 기준으로 만들어진다.
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers = stickers.filter { $0.category == .sub }
        let decoStickers = stickers.filter { $0.category == .decoration }
        let ordered = mainStickers + subStickers + decoStickers

        // ordered 순서에 맞춰 계산한 자동 배치 결과를 저장한다.
        var positionResults: [SmallPlacementResult] = []

        // 스티커 개수와 사용자가 고른 레이아웃 옵션에 따라
        // 위치, 회전, 크기 배율이 다른 프리셋을 적용한다.
        switch ordered.count {
        case 1: // 1장 레이아웃
            switch optionIndex {
            case 0:
                // 중앙을 강조하는 기본 레이아웃.
                positionResults = [make(cx, cy, 0, 1.5)]

            case 1:
                // 큰 스티커 한 장을 중앙보다 오른쪽에 배치한 레이아웃
                positionResults = [make(cx + w * 0.14, cy, 0, 2.5)]

            default:
                // 작은 스티커 한 장을 캔버스 오른쪽 위에 배치한 레이아웃(오른쪽과 위쪽 가장자리에 여백을 둠)
                positionResults = [make(cx + w * 0.23, cy - h * 0.23, 0, 1.55)]
            }

        case 2: // 2장 레이아웃
            switch optionIndex {
            case 0:
                // 크기가 비슷한 두 스티커를 캔버스 중앙에서 겹쳐 배치한 레이아웃
                // 첫 번째 스티커는 왼쪽 위 방향으로 회전하고, 두 번째 스티커는 오른쪽 아래 방향으로 회전함
                positionResults = [
                    make(cx - w * 0.10, cy - h * 0.03, -10, 2.0),
                    make(cx + w * 0.15, cy + h * 0.12, 13, 1.65)
                ]

            case 1:
                // 첫 번째 스티커는 왼쪽 아래에 매우 크게 배치해 스티커 일부가 캔버스 바깥으로 잘림
                // 두 번째 스티커는 오른쪽 아래 모서리에 작게 배치하고, 일부가 캔버스 바깥으로 잘리도록 위치함
                positionResults = [
                    make(cx - w * 0.19, cy + h * 0.08, 17, 2.45),
                    make(cx + w * 0.37, cy + h * 0.38, -15, 1.00)
                ]

            default:
                // 두 스티커가 서로 겹치지 않도록 대각선으로 분리함
                // 첫 번째 스티커는 왼쪽 아래, 두 번째 스티커는 오른쪽 위에 배치
                // 두 스티커 모두 회전 없음
                positionResults = [
                    make(cx - w * 0.23, cy + h * 0.24, 0, 1.5),
                    make(cx + w * 0.23, cy - h * 0.25, 0, 1.5)
                ]
            }

        case 3: // 3장 레이아웃
            switch optionIndex {
            case 0:
                // main은 오른쪽 중앙, sub는 왼쪽 위, decoration은 왼쪽 하단에 가장 작게 배치
                positionResults = [
                    make(cx + w * 0.195, cy, 0, 1.90),
                    make(cx - w * 0.27, cy - h * 0.12, 0, 1.35),
                    make(cx - w * 0.30, cy + h * 0.20, 0, 0.75)
                ]

            case 1:
                // main은 오른쪽 위에 크게 배치 + 회전 x
                // sub는 중앙에 배치하고 반시계 방향으로 회전
                // decoration은 왼쪽 아래에 작게 배치 + 회전
                positionResults = [
                    make(cx + w * 0.21, cy - h * 0.13, 0, 1.85),
                    make(cx - w * 0.11, cy + h * 0.06, -20, 1.35),
                    make(cx - w * 0.30, cy + h * 0.32, -50, 0.75)
                ]

            default:
                // 스티커를 왼쪽 위와 오른쪽 아래 모서리에 나누어 배치
                // main은 왼쪽 위에서 일부가 잘리도록 크게 배치
                // sub와 decoration은 오른쪽 아래에서 서로 겹치고 일부가 캔버스 바깥으로 잘리도록 배치
                positionResults = [
                    make(cx - w * 0.25, cy - h * 0.30, 17, 1.85),
                    make(cx + w * 0.31, cy + h * 0.34, -15, 1.35),
                    make(cx + w * 0.06, cy + h * 0.39, -40, 0.75)
                ]
            }

        default:
            break
        }

        // 자동 배치는 category 순서(ordered)로 계산했지만,
        // 최종 결과는 입력받은 원래 stickers 배열 순서와 동일해야 한다.
        // 이미지 객체를 기준으로 해당 스티커의 계산 결과를 다시 연결한다.
        let stickerPlacements = stickers.map { sticker -> SmallPlacementResult in
            if let index = ordered.firstIndex(
                where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }
            ) {
                // 계산 결과가 없는 예외 상황에서는 중앙의 기본값을 사용한다.
                return index < positionResults.count
                    ? positionResults[index]
                    : make(cx, cy, 0, 1.0)
            }

            return make(cx, cy, 0, 1.0)
        }

        // 첫 번째 레이아웃 옵션에서만 별·점 장식을 함께 표시한다.
        // 나머지 옵션은 스티커 자체의 구성에 집중한다.
        let decorations: [DecorationItem] = optionIndex == 0
            ? makeDecorations(canvasSize: canvasSize)
            : []

        return SmallLayoutResult(
            stickerPlacements: stickerPlacements,
            decorations: decorations
        )
    }

    // 첫 번째 레이아웃에 사용할 별·점 형태의 보조 장식을 생성한다.
    // 장식은 캔버스 테두리 위주로 놓아 스티커와의 시각적 충돌을 줄인다.
    private static func makeDecorations(canvasSize: CGSize) -> [DecorationItem] {
        let w = canvasSize.width
        let h = canvasSize.height

        // 장식 요소에 순환 적용할 색상 팔레트.
        let colors: [Color] = [
            .red,
            .blue,
            .green,
            .yellow,
            .purple,
            Color(red: 0.4, green: 0.2, blue: 0.1)
        ]

        // 별 장식의 위치와 회전값.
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
            (w * 0.95, h * 0.85, -5)
        ]

        // 점 장식의 위치.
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
            (w * 0.90, h * 0.75)
        ]

        var items: [DecorationItem] = []

        // 별 장식은 위치별 회전값을 적용한다.
        for (i, pos) in starPositions.enumerated() {
            items.append(
                DecorationItem(
                    position: CGPoint(x: pos.0, y: pos.1),
                    shape: .star,
                    size: 10,
                    color: colors[i % colors.count],
                    rotation: .degrees(pos.2)
                )
            )
        }

        // 점 장식은 회전이 필요 없으며,
        // 별과 색상이 겹치지 않도록 팔레트 시작 인덱스를 이동한다.
        for (i, pos) in dotPositions.enumerated() {
            items.append(
                DecorationItem(
                    position: CGPoint(x: pos.0, y: pos.1),
                    shape: .dot,
                    size: 6,
                    color: colors[(i + 2) % colors.count],
                    rotation: .zero
                )
            )
        }

        return items
    }

    // 좌표, 각도, 배율을 SmallPlacementResult로 만드는 보조 함수.
    // 프리셋 정의를 짧고 읽기 쉽게 유지하기 위해 사용한다.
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
