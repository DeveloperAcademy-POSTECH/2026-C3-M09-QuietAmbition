import SwiftUI

// 스티커가 7~9장일 때 화면(캔버스) 위 어디에 배치할지 계산해주는 곳.
// "실제로 뷰를 그리는" 코드가 아니라, "각 스티커의 좌표·회전·크기 값만
// 숫자로 계산해서 배열로 돌려주는" 계산기라고 생각하면 됨.
//
// 레이아웃 옵션은 3가지(optionIndex로 구분):
//   0 = 원형 배치 (main 중앙 + 나머지가 원을 그리며 둘러쌈)
//   1 = 3x3 그리드 배치 (칸에 맞춰 가지런히)
//   2 = 계단식 콜라주 배치 (main 옆에 크고 작은 컷들을 흩뿌림)

struct LargeLayoutPlacement {
    // 반환되는 배열의 순서는 입력받은 stickers 배열과 1:1로 대응된다.
    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {

        // ---- 캔버스 기준 좌표값 미리 계산 ----
        // cx, cy = 캔버스 정중앙 좌표. 이후 모든 위치는 "중앙에서 얼마나
        // 떨어져 있는지"를 w(너비)·h(높이)의 비율로 표현한다.
        // 예) cx - w * 0.3  =  중앙에서 왼쪽으로 캔버스 너비의 30%만큼 이동
        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        // ---- 스티커를 카테고리별로 분류 ----
        // 스티커에는 main(가장 중요한 사진) / sub(보조) / decoration(장식)
        // 카테고리가 있고, 배치할 때는 항상 main → sub → decoration 순서로
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers = stickers.filter { $0.category == .sub }
        let decoStickers = stickers.filter { $0.category == .decoration }

        // main, sub, decoration을 이 순서로 이어붙인 배열.
        // (예: ordered[0]은 항상 main, ordered[1]은 sub 중 첫 번째, ...)
        let ordered = mainStickers + subStickers + decoStickers
        let count = ordered.count // 총 스티커 개수 (7, 8, 9 중 하나)

        // 최종적으로 ordered 순서에 맞는 위치들이 여기에 쌓인다.
        var positionResults: [SmallPlacementResult] = []

        switch optionIndex {
        // 0: 원형 배치
        // main을 캔버스 중앙에 크게 두고, 나머지 스티커들을 원을 그리듯 배치한다.
        case 0:
            // main(=ordered[0])의 위치. 좌표는 정중앙(cx, cy), 회전 없음(0),
            // 크기는 "캔버스 너비의 48%"가 되도록 scaleForWidth로 계산.
            positionResults.append(
                make(
                    cx,
                    cy,
                    0,
                    scaleForWidth(0.48, canvasSize: canvasSize)
                )
            )

            // main을 제외한 나머지(count - 1장)를 원형으로 배치한 결과를 이어붙인다.
            positionResults.append(
                contentsOf: circlePlacements(
                    count: count,
                    cx: cx,
                    cy: cy,
                    w: w,
                    h: h
                )
            )

        // 1: 3x3 그리드 배치
        // 9칸짜리 격자 중에서 스티커 개수(7/8/9)에 맞는 칸만 골라 채운다.
        // 이 옵션은 main도 다른 스티커와 동일하게 격자 칸 하나를 차지하므로,
        // 위에서처럼 main을 따로 append하지 않고 gridPlacements 결과를
        // 통째로 positionResults에 대입한다.
        case 1:
            positionResults = gridPlacements(
                count: count,
                cx: cx,
                cy: cy,
                w: w,
                h: h
            )

        // 2 (default): 계단식 콜라주 배치
        // main을 중앙 근처에 크게 두고, 그 주변에 크고 작은 포인트 컷들을
        // 정해진 자리에 흩뿌리듯 배치한다. (좌측 스택, 우상단 큰 컷,
        // 우측 계단, 좌하단 바 등 - 자세한 자리는 collagePlacements 참고)
        default:
            // main 위치. 정중앙에서 살짝 왼쪽/위로 치우친 자리.
            positionResults.append(
                make(
                    cx - w * 0.03,
                    cy - h * 0.02,
                    -1,
                    scaleForWidth(0.48, canvasSize: canvasSize)
                )
            )

            // main을 제외한 나머지 자리들(콜라주 프리셋)을 이어붙인다.
            positionResults.append(
                contentsOf: collagePlacements(
                    count: count,
                    cx: cx,
                    cy: cy,
                    w: w,
                    h: h
                )
            )
        }

        // ---- 원래 스티커 순서로 복원해서 반환 ----
        // 지금까지 계산한 positionResults는 "ordered(main→sub→decoration)"
        // 순서 기준이다. 하지만 이 함수를 호출하는 쪽(EditorLayoutCalculator 등)은
        // "원래 stickers 배열 순서"에 맞는 결과를 기대한다.
        // 그래서 각 sticker가 ordered 안에서 몇 번째였는지 찾아서(firstIndex),
        // 그 인덱스에 해당하는 위치값을 꺼내 다시 매칭시켜준다.
        // 이렇게 안 하면 스티커를 편집(순서 변경 등)할 때 위치가 엉뚱하게 튈 수 있기 때문에..
        return stickers.map { sticker in
            if let index = ordered.firstIndex(
                where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }
            ) {
                // 혹시 계산된 좌표 개수보다 인덱스가 큰 예외 상황이면
                // 중앙에 기본 크기로 배치.
                return index < positionResults.count
                    ? positionResults[index]
                    : make(cx, cy, 0, 1.0)
            }

            // ordered 안에서 못 찾은 경우(있을 수 없지만 안전장치)도 중앙에 배치.
            return make(cx, cy, 0, 1.0)
        }
    }

    // MARK: - option 0: 원형 배치 계산
    // main을 제외한 (count - 1)장을 캔버스 중앙 둘레에 고르게 뿌린다.
    // "몇 도 간격으로 몇 개를 놓을지"를 개수에 따라 자동으로 계산하기
    // 때문에, 장수가 6/7/8/9 무엇이든 이 함수 하나로 대응 가능하다.
    private static func circlePlacements(
        count: Int,
        cx: CGFloat,
        cy: CGFloat,
        w: CGFloat,
        h: CGFloat
    ) -> [SmallPlacementResult] {
        let satelliteCount = count - 1 // main을 뺀 나머지 개수
        guard satelliteCount > 0 else { return [] } // 나머지가 없으면(=1장) 빈 배열

        // 원(정확히는 타원)의 가로/세로 반지름. 캔버스 크기에 비례.
        let radiusX = w * 0.36
        let radiusY = h * 0.30

        // 나머지 개수만큼 균등하게 나눈 각도 간격. (예: 8개면 45도씩)
        let angleStep = 360.0 / Double(satelliteCount)

        // 시작 각도(첫 번째 컷을 몇 시 방향부터 놓을지) 결정.
        // - 8장(나머지가 8개)일 때만 반 스텝(angleStep/2)을 밀어서 시작한다.
        //   → 정확히 12시가 아니라 12시를 살짝 비켜간 두 자리에 컷이 오게 되어,
        //     위쪽 두 장이 좌우 대칭으로 짝을 이루는 모양이 된다.
        // - 그 외(7장·9장 등)는 0도(=정확히 12시 방향)부터 시작한다.
        let startAngle: Double = satelliteCount == 8 ? angleStep / 2 : 0

        // 0번째부터 (satelliteCount - 1)번째까지, 각도를 하나씩 늘려가며 좌표 계산.
        return (0..<satelliteCount).map { index in
            // 이번 컷의 각도(도 단위를 라디안으로 변환).
            let angle = (startAngle + angleStep * Double(index)) * .pi / 180

            // 삼각함수로 원 둘레 위의 x, y 좌표를 구한다.
            // sin(angle) → 중심에서 좌우로 얼마나 벗어났는지
            // cos(angle) → 중심에서 위아래로 얼마나 벗어났는지 (12시 방향이 0도 기준)
            let x = cx + radiusX * CGFloat(sin(angle))
            let y = cy - radiusY * CGFloat(cos(angle))

            // 오른쪽 절반(sin(angle) >= 0)에 있는 컷은 시계방향(10도)으로,
            // 왼쪽 절반은 반시계방향(-10도)으로 살짝 기울여서
            // 사진들이 안쪽(main)을 살짝 바라보는 듯한 느낌을 준다.
            let rotation: Double = CGFloat(sin(angle)) >= 0 ? 10 : -10

            return make(x, y, rotation, 1.0)
        }
    }

    // MARK: - option 1: 3x3 그리드 배치 계산
    // 3x3(총 9칸) 격자를 기준으로, 스티커 개수(7/8/9)에 맞는 칸만
    // 골라서 사용한다.
    private static func gridPlacements(
        count: Int,
        cx: CGFloat,
        cy: CGFloat,
        w: CGFloat,
        h: CGFloat
    ) -> [SmallPlacementResult] {
        // 3x3 격자 각 칸의 "중심 대비 상대 위치"를 -1/0/1로 미리 정의.
        // (열, 행) 순서이며, 인덱스는 왼쪽 위부터 오른쪽 아래까지 행 우선(0~8).
        //   0=좌상단 1=상단중앙 2=우상단
        //   3=좌측중앙 4=정중앙 5=우측중앙
        //   6=좌하단  7=하단중앙 8=우하단
        let cellOffsets: [(CGFloat, CGFloat)] = [
            (-1, -1), (0, -1), (1, -1),
            (-1,  0), (0,  0), (1,  0),
            (-1,  1), (0,  1), (1,  1)
        ]

        // 장수에 따라 9칸 중 실제로 사용할 칸의 인덱스 목록.
        let usedIndices: [Int]

        switch count {
        case 9:
            // 9장 → 9칸 전부 사용.
            usedIndices = Array(0..<9)

        case 8:
            // 8장 → 가운데(4번, 정중앙) 칸만 비우고 나머지 8칸 사용.
            usedIndices = [0, 1, 2, 3, 5, 6, 7, 8]

        default:
            // 7장 → 좌상단(0)·우하단(8) 대각선 모서리 두 칸을 비우고 7칸 사용.
            usedIndices = [1, 2, 3, 4, 5, 6, 7]
        }

        // 칸 하나의 가로/세로 간격(캔버스 크기 비례).
        let colGap = w * 0.27
        let rowGap = h * 0.27

        // 사용할 칸 인덱스마다 실제 좌표(중심 + 오프셋*간격)로 변환.
        // 회전은 0(그리드라 기울일 필요 없음), 크기는 0.92로 살짝 여백 확보.
        return usedIndices.map { index in
            let offset = cellOffsets[index]

            return make(
                cx + offset.0 * colGap,
                cy + offset.1 * rowGap,
                0,
                0.92
            )
        }
    }

    // MARK: - option 2: 계단식 콜라주 배치 계산
    // main 주변 8자리(좌측 스택 2, 우상단 큰 컷 1, 우측 계단 3, 좌하단 바 1,
    // 좌측 추가 1)를 미리 좌표로 정의해두고, 장수(7/8/9)에 따라 그중 몇 개를
    // 골라 배열로 반환한다.
    // 각 변수 이름이 "그 자리가 실제로 어디를 가리키는지"를 보여주도록
    // 지어져 있다 (예: stairTop = 계단의 가장 위 칸).

    private static func collagePlacements(
        count: Int,
        cx: CGFloat,
        cy: CGFloat,
        w: CGFloat,
        h: CGFloat
    ) -> [SmallPlacementResult] {

        // ---- 메인 왼쪽의 2장 스택 ----
        // main 왼쪽 옆에 세로로 살짝 겹쳐 쌓이는 두 컷.
        // leftTop = 스택 중 위쪽(더 작고 높은 자리)
        let leftTop = make(
            cx - w * 0.38,
            cy - h * 0.14,
            -6,
            0.55
        )

        // leftBottom = 스택 중 아래쪽(더 크고 main에 가까운 자리)
        let leftBottom = make(
            cx - w * 0.32,
            cy - h * 0.02,
            4,
            0.75
        )

        // ---- 우상단 큰 스티커 ----
        // 캔버스 오른쪽 위 모서리에 가장 크게(scale 1.15) 붙는 포인트 컷.
        let topRight = make(
            cx + w * 0.32,
            cy - h * 0.34,
            -3,
            1.15
        )

        // ---- 메인 오른쪽의 3단 계단 ----
        // main 오른쪽에서 우상단 큰 컷 쪽으로 갈수록 점점 올라가는
        // 3개의 자리. (아래→중간→위 순서로 이름 붙임)
        // stairTop = 계단의 가장 위(우상단 큰 컷과 가장 가까운 높이)
        let stairTop = make(
            cx + w * 0.43,
            cy - h * 0.11,
            -3,
            0.50
        )

        // stairMiddle = 계단 중간 높이
        let stairMiddle = make(
            cx + w * 0.29,
            cy + h * 0.03,
            2,
            0.50
        )

        // stairBottom = 계단의 가장 아래(main과 가장 가까운 높이).
        // 8·9장일 때만 추가로 쓰이는 자리 (7장에서는 사용 안 함, 아래 switch 참고).
        let stairBottom = make(
            cx + w * 0.15,
            cy + h * 0.17,
            -2,
            0.50
        )

        // ---- 좌하단 가로 스티커 ----
        // 캔버스 왼쪽 아래에 가로로 길게 눕듯이 놓이는 컷.
        let bottomLeft = make(
            cx - w * 0.42,
            cy + h * 0.36,
            0,
            0.75
        )

        // ---- 9장일 때만 쓰이는 왼쪽 추가 자리 ----
        // 좌측 스택(leftTop → leftBottom) 흐름을 이어받아 맨 아래에
        // 한 칸 더 끼워 넣는 자리. 9장일 때만 좌측도 3단이 된다.
        let leftExtra = make(
            cx - w * 0.21,
            cy + h * 0.10,
            6,
            0.55
        )

        // ---- 장수에 따라 실제로 반환할 자리 목록 결정 ----
        // main을 제외한 나머지 스티커 수만큼만 배열에 담아야 하므로,
        // 8자리 중 몇 개를 쓸지 count로 분기한다.
        switch count {
        case 9:
            // 9장 = 나머지 8장 → 8자리 전부 사용 (좌측 3단 + 우측 3단 + 우상단 + 좌하단).
            return [
                leftTop,
                leftBottom,
                topRight,
                stairTop,
                stairMiddle,
                stairBottom,
                bottomLeft,
                leftExtra
            ]

        case 8:
            // 8장 = 나머지 7장 → leftExtra만 빼고 7자리 사용
            // (좌측은 2단 그대로, 우측 계단은 3단까지 다 사용).
            return [
                leftTop,
                leftBottom,
                topRight,
                stairTop,
                stairMiddle,
                stairBottom,
                bottomLeft
            ]

        default:
            // 7장 = 나머지 6장 → stairBottom, leftExtra 둘 다 빼고 6자리 사용
            // (좌측 2단, 우측 계단은 2단까지만 사용).
            return [
                leftTop,
                leftBottom,
                topRight,
                stairTop,
                stairMiddle,
                bottomLeft
            ]
        }
    }

    // MARK: - 크기 비율 → scale 값 변환 헬퍼
    private static func scaleForWidth(
        _ widthRatio: CGFloat,
        canvasSize: CGSize
    ) -> CGFloat {
        // 이 캔버스 크기에서 스티커의 "기본(스케일 1.0일 때) 크기"가 몇 pt인지.
        let baseStickerSize = EditorCanvasMetrics.stickerSize(for: canvasSize)

        // 실제로 원하는 목표 크기(예: 캔버스 너비의 48%).
        let targetWidth = canvasSize.width * widthRatio

        // "목표 크기 ÷ 기본 크기" = 기본 크기에 곱해야 목표 크기가 나오는 배율.
        // 예) 기본 크기가 100pt이고 목표가 150pt면 1.5를 반환 → scale 1.5로 그리면
        //     실제로 150pt 크기가 된다.
        return targetWidth / baseStickerSize
    }

    // MARK: - 좌표/회전/배율 → 결과 타입 변환 헬퍼
    // 위에서 계속 나온 make(x, y, rotation, scale) 호출들을 짧게 쓰기 위한
    // 단순 포장 함수. 실제로 하는 일은 그냥 SmallPlacementResult를
    // 만들어서 반환하는 것뿐이다.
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
