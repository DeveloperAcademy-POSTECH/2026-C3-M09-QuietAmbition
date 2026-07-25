//
//  MediumLayoutPlacement.swift
//  C3_QA
//
//  Created by unsistty on 6/8/26.
//

import SwiftUI

// 중간 개수의 스티커를 자동 배치하는 레이아웃 계산기.
// 스티커 역할(main/sub/decoration), 캔버스 크기, 선택한 옵션을 바탕으로
// 위치·크기·회전값을 계산한다.
enum MediumLayoutPlacement {

    // 자동 배치 결과를 편집 화면에서 바로 사용할 StickerItem 배열로 변환한다.
    static func stickerItems(
        stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int,
        fallbackPosition: CGPoint
    ) -> [StickerItem] {
        // 원본 스티커 배열 순서에 맞는 배치 결과를 먼저 계산한다.
        let placements = placements(
            for: stickers,
            canvasSize: canvasSize,
            optionIndex: optionIndex
        )

        var result: [StickerItem] = []

        for index in stickers.indices {
            let sticker = stickers[index]

            // 계산 결과가 없을 때도 편집 화면이 깨지지 않도록 기본값을 사용한다.
            let position = index < placements.count ? placements[index].position : fallbackPosition
            let scale = index < placements.count ? placements[index].scale : 1.0
            let rotation = index < placements.count ? placements[index].rotation : .zero

            result.append(
                StickerItem(
                    sticker: sticker,
                    position: position,
                    scale: scale,
                    rotation: rotation
                )
            )
        }

        return result
    }

    // 스티커를 역할별로 분류하고, 각 스티커의 최종 배치값을 계산한다.
    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {
        // main은 가장 크게 강조할 주인공,
        // sub는 보조 피사체,
        // decoration은 주변 분위기를 만드는 장식 역할이다.
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers = stickers.filter { $0.category == .sub }
        let decorationStickers = stickers.filter { $0.category == .decoration }

        // 캔버스 비율에 맞춰 역할별 기본 프레임 크기를 정한다.
        // main > sub > decoration 순으로 시각적 우선순위를 부여한다.
        let mainStickerFrameSize = CGSize(
            width: canvasSize.width * 0.58,
            height: canvasSize.height * 0.5
        )
        let subStickerFrameSize = CGSize(
            width: canvasSize.width * 0.32,
            height: canvasSize.height * 0.3
        )
        let decorationStickerFrameSize = CGSize(
            width: canvasSize.width * 0.15,
            height: canvasSize.height * 0.15
        )

        // 옵션 3에서 메인 스티커 주변에 보조 스티커를 배치할 때 사용할 기준 영역.
        let mainGuideFrameSize = CGSize(
            width: mainStickerFrameSize.width + 20,
            height: mainStickerFrameSize.height + 20
        )

        // 선택한 레이아웃 옵션의 main/sub/decoration 배치 결과를 계산한다.
        let layout = makeLayoutResult(
            mainStickers: mainStickers,
            subStickers: subStickers,
            decorationStickers: decorationStickers,
            previewWidth: canvasSize.width,
            previewHeight: canvasSize.height,
            mainStickerFrameSize: mainStickerFrameSize,
            subStickerFrameSize: subStickerFrameSize,
            decorationStickerFrameSize: decorationStickerFrameSize,
            mainGuideFrameSize: mainGuideFrameSize,
            optionIndex: optionIndex
        )

        // 카테고리별로 계산한 결과를 입력받은 stickers의 원래 순서와 다시 연결한다.
        return stickers.map { sticker in
            placementResult(
                for: sticker,
                mainStickers: mainStickers,
                subStickers: subStickers,
                decorationStickers: decorationStickers,
                layout: layout,
                canvasSize: canvasSize
            )
        }
    }

    // 옵션 번호에 따라 서로 다른 시각적 스타일의 레이아웃을 선택한다.
    static func makeLayoutResult(
        mainStickers: [Sticker],
        subStickers: [Sticker],
        decorationStickers: [Sticker],
        previewWidth: CGFloat,
        previewHeight: CGFloat,
        mainStickerFrameSize: CGSize,
        subStickerFrameSize: CGSize,
        decorationStickerFrameSize: CGSize,
        mainGuideFrameSize: CGSize,
        optionIndex: Int
    ) -> LayoutPreviewResult {
        switch optionIndex {
        case 0:
            // 중심축과 여백을 살린 정적인 배치.
            return makeElegantLayoutResult(
                mainStickers: mainStickers,
                subStickers: subStickers,
                decorationStickers: decorationStickers,
                previewWidth: previewWidth,
                previewHeight: previewHeight,
                mainStickerFrameSize: mainStickerFrameSize,
                subStickerFrameSize: subStickerFrameSize,
                decorationStickerFrameSize: decorationStickerFrameSize
            )

        case 1:
            // 비대칭과 큰 회전값을 이용한 역동적인 배치.
            return makeKitschLayoutResult(
                mainStickers: mainStickers,
                subStickers: subStickers,
                decorationStickers: decorationStickers,
                previewWidth: previewWidth,
                previewHeight: previewHeight,
                mainStickerFrameSize: mainStickerFrameSize,
                subStickerFrameSize: subStickerFrameSize,
                decorationStickerFrameSize: decorationStickerFrameSize
            )

        default:
            // 중심과 좌우 균형을 우선하는 안정적인 배치.
            return makeStableLayoutResult(
                mainStickers: mainStickers,
                subStickers: subStickers,
                decorationStickers: decorationStickers,
                previewWidth: previewWidth,
                previewHeight: previewHeight,
                mainStickerFrameSize: mainStickerFrameSize,
                subStickerFrameSize: subStickerFrameSize,
                decorationStickerFrameSize: decorationStickerFrameSize
            )
        }
    }

    // 특정 스티커가 어느 카테고리의 몇 번째 요소인지 찾아 최종 배치값으로 변환한다.
    private static func placementResult(
        for sticker: Sticker,
        mainStickers: [Sticker],
        subStickers: [Sticker],
        decorationStickers: [Sticker],
        layout: LayoutPreviewResult,
        canvasSize: CGSize
    ) -> SmallPlacementResult {
        // main은 한 장만 강조하므로 첫 번째 main 스티커만 main 배치값을 사용한다.
        if let mainIndex = mainStickers.firstIndex(
            where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }
        ),
           mainIndex == 0,
           let mainPlacement = layout.main {
            return makePlacementResult(from: mainPlacement, canvasSize: canvasSize)
        }

        // sub/decoration은 각 카테고리 내부의 순서를 유지해 배치값을 연결한다.
        if let subIndex = subStickers.firstIndex(
            where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }
        ),
           subIndex < layout.sub.count {
            return makePlacementResult(
                from: layout.sub[subIndex],
                canvasSize: canvasSize
            )
        }

        if let decorationIndex = decorationStickers.firstIndex(
            where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }
        ),
           decorationIndex < layout.decoration.count {
            return makePlacementResult(
                from: layout.decoration[decorationIndex],
                canvasSize: canvasSize
            )
        }

        // 예상하지 못한 매칭 실패 시 중앙에 기본 크기로 배치한다.
        return SmallPlacementResult(
            position: CGPoint(
                x: canvasSize.width / 2,
                y: canvasSize.height / 2
            ),
            rotation: .zero,
            scale: 1.0
        )
    }

    // 프레임 크기로 저장된 LayoutStickerPlacement를
    // 편집 화면의 기준 스티커 크기에 대한 scale 값으로 변환한다.
    private static func makePlacementResult(
        from placement: LayoutStickerPlacement,
        canvasSize: CGSize
    ) -> SmallPlacementResult {
        SmallPlacementResult(
            position: placement.position,
            rotation: placement.rotation,
            scale: placement.frameSize.width
                / EditorCanvasMetrics.stickerSize(for: canvasSize)
        )
    }

    // 스티커의 프레임 전체가 캔버스 내부에 남도록 중심 좌표를 제한한다.
    private static func clampedPosition(
        _ position: CGPoint,
        frameSize: CGSize,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> CGPoint {
        let halfWidth = frameSize.width / 2
        let halfHeight = frameSize.height / 2

        let clampedX = min(
            max(position.x, halfWidth),
            previewWidth - halfWidth
        )
        let clampedY = min(
            max(position.y, halfHeight),
            previewHeight - halfHeight
        )

        return CGPoint(x: clampedX, y: clampedY)
    }

    // 옵션별 후보 좌표를 반환한다.
    // bestPlacement에서 겹침과 중심 거리 점수를 비교할 때 사용한다.
    private static func candidatePositions(
        for optionIndex: Int,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> [CGPoint] {
        let centerX = previewWidth / 2
        let centerY = previewHeight / 2

        switch optionIndex {
        case 0:
            // 중심 근처에 자연스럽게 모이는 후보군.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(
                    x: centerX - previewWidth * 0.13,
                    y: centerY + previewHeight * 0.11
                ),
                CGPoint(
                    x: centerX + previewWidth * 0.15,
                    y: centerY - previewHeight * 0.07
                ),
                CGPoint(
                    x: centerX - previewWidth * 0.15,
                    y: centerY - previewHeight * 0.13
                ),
                CGPoint(
                    x: centerX + previewWidth * 0.11,
                    y: centerY + previewHeight * 0.13
                ),
                CGPoint(
                    x: centerX,
                    y: centerY - previewHeight * 0.17
                )
            ]

        case 1:
            // option 0보다 더 넓은 범위에 퍼지는 후보군.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(
                    x: centerX - previewWidth * 0.17,
                    y: centerY + previewHeight * 0.15
                ),
                CGPoint(
                    x: centerX + previewWidth * 0.17,
                    y: centerY - previewHeight * 0.13
                ),
                CGPoint(
                    x: centerX - previewWidth * 0.20,
                    y: centerY - previewHeight * 0.06
                ),
                CGPoint(
                    x: centerX + previewWidth * 0.18,
                    y: centerY + previewHeight * 0.07
                ),
                CGPoint(
                    x: centerX,
                    y: centerY - previewHeight * 0.21
                )
            ]

        default:
            // 안정형 레이아웃은 guideFramePositions를 사용하므로 기본 후보는 중심만 둔다.
            return [CGPoint(x: centerX, y: centerY)]
        }
    }

    // 메인 스티커 주변 가이드 프레임의 모서리와 가장자리에
    // sub/decoration을 놓기 위한 후보 위치를 만든다.
    private static func guideFramePositions(
        center: CGPoint,
        stickerFrameSize: CGSize,
        mainGuideFrameSize: CGSize,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> [CGPoint] {
        let halfGuideWidth = mainGuideFrameSize.width / 2
        let halfGuideHeight = mainGuideFrameSize.height / 2

        let leftX = center.x - halfGuideWidth
        let rightX = center.x + halfGuideWidth
        let topY = center.y - halfGuideHeight
        let bottomY = center.y + halfGuideHeight

        // 좌상단 그룹과 우하단 그룹을 구성해 대각선 방향의 흐름을 만든다.
        return [
            CGPoint(x: leftX, y: topY),
            CGPoint(x: leftX + halfGuideWidth * 0.35, y: topY),
            CGPoint(x: leftX, y: topY + halfGuideHeight * 0.35),
            CGPoint(
                x: leftX + halfGuideWidth * 0.18,
                y: topY + halfGuideHeight * 0.18
            ),

            CGPoint(x: rightX, y: bottomY),
            CGPoint(x: rightX - halfGuideWidth * 0.35, y: bottomY),
            CGPoint(x: rightX, y: bottomY - halfGuideHeight * 0.35),
            CGPoint(
                x: rightX - halfGuideWidth * 0.18,
                y: bottomY - halfGuideHeight * 0.18
            )
        ].map {
            // 가이드 좌표가 캔버스 경계를 벗어날 수 있으므로 개별 보정을 적용한다.
            clampedPosition(
                $0,
                frameSize: stickerFrameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            )
        }
    }

    // 가이드 위치 중 index에 맞는 좌표를 선택하고,
    // 이미 놓인 스티커와 과도하게 겹치면 위치를 조정한다.
    private static func guideFramePlacement(
        index: Int,
        center: CGPoint,
        frameSize: CGSize,
        placedItems: [LayoutStickerPlacement],
        mainGuideFrameSize: CGSize,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> LayoutStickerPlacement {
        let positions = guideFramePositions(
            center: center,
            stickerFrameSize: frameSize,
            mainGuideFrameSize: mainGuideFrameSize,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )

        // 위치 개수를 넘어가도 순환해 사용할 수 있도록 나머지 연산을 사용한다.
        let selectedPosition = positions[index % positions.count]
        let placement = LayoutStickerPlacement(
            position: selectedPosition,
            frameSize: frameSize
        )

        return adjustedPlacement(
            placement,
            placedItems: placedItems,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )
    }

    // 두 스티커 프레임을 CGRect로 변환한 뒤 교차 영역의 넓이를 계산한다.
    private static func overlapArea(
        _ first: LayoutStickerPlacement,
        _ second: LayoutStickerPlacement
    ) -> CGFloat {
        let firstRect = CGRect(
            x: first.position.x - first.frameSize.width / 2,
            y: first.position.y - first.frameSize.height / 2,
            width: first.frameSize.width,
            height: first.frameSize.height
        )

        let secondRect = CGRect(
            x: second.position.x - second.frameSize.width / 2,
            y: second.position.y - second.frameSize.height / 2,
            width: second.frameSize.width,
            height: second.frameSize.height
        )

        let intersection = firstRect.intersection(secondRect)

        guard !intersection.isNull else { return 0 }

        return intersection.width * intersection.height
    }

    // 후보 위치의 적합도를 계산한다. 반환값이 작을수록 더 좋은 위치다.
    private static func placementScore(
        _ placement: LayoutStickerPlacement,
        placedItems: [LayoutStickerPlacement],
        preferCenter: Bool,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> CGFloat {
        let center = CGPoint(
            x: previewWidth / 2,
            y: previewHeight / 2
        )
        let distanceFromCenter = hypot(
            placement.position.x - center.x,
            placement.position.y - center.y
        )

        // 기존 요소와 겹치는 총 면적을 페널티로 사용한다.
        let overlapPenalty = placedItems.reduce(CGFloat.zero) { total, item in
            total + overlapArea(placement, item)
        }

        // main은 중앙에 가까울수록 유리하고,
        // sub/decoration은 적당히 퍼진 느낌을 내기 위해 중심에서 먼 위치도 허용한다.
        return preferCenter
            ? distanceFromCenter + overlapPenalty * 3
            : overlapPenalty * 3 - distanceFromCenter * 0.15
    }

    // 겹침이 허용 비율을 넘는 경우,
    // 현재 스티커를 기존 스티커로부터 멀어지는 방향으로 밀어낸다.
    private static func adjustedPlacement(
        _ placement: LayoutStickerPlacement,
        placedItems: [LayoutStickerPlacement],
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> LayoutStickerPlacement {
        var adjustedPosition = placement.position

        for item in placedItems {
            let overlap = overlapArea(
                LayoutStickerPlacement(
                    position: adjustedPosition,
                    frameSize: placement.frameSize
                ),
                item
            )

            // 서로 크기가 다를 수 있으므로 더 작은 프레임 면적을 기준으로 겹침 비율을 구한다.
            let smallerArea = min(
                placement.frameSize.width * placement.frameSize.height,
                item.frameSize.width * item.frameSize.height
            )

            guard smallerArea > 0 else { continue }

            let overlapRatio = overlap / smallerArea
            let allowedOverlapRatio: CGFloat = 0.3

            // 30% 이하의 겹침은 콜라주 느낌을 위해 허용한다.
            guard overlapRatio > allowedOverlapRatio else { continue }

            // 허용치를 얼마나 초과했는지에 따라 이동 거리를 정한다.
            let pushRatio = min(
                (overlapRatio - allowedOverlapRatio) / overlapRatio,
                1
            )

            // 기존 스티커 중심에서 현재 스티커 중심으로 향하는 벡터를 구한다.
            var directionX = adjustedPosition.x - item.position.x
            var directionY = adjustedPosition.y - item.position.y
            let distance = max(hypot(directionX, directionY), 1)

            directionX /= distance
            directionY /= distance

            let pushDistance = min(
                placement.frameSize.width,
                placement.frameSize.height
            ) * pushRatio

            adjustedPosition.x += directionX * pushDistance
            adjustedPosition.y += directionY * pushDistance

            // 밀어낸 좌표도 최종적으로 캔버스 내부에 고정한다.
            adjustedPosition = clampedPosition(
                adjustedPosition,
                frameSize: placement.frameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            )
        }

        return LayoutStickerPlacement(
            position: adjustedPosition,
            frameSize: placement.frameSize
        )
    }

    // 후보 좌표에서 가장 적합한 위치를 선택한 뒤,
    // 마지막으로 겹침 보정까지 적용해 최종 배치값을 반환한다.
    private static func bestPlacement(
        frameSize: CGSize,
        placedItems: [LayoutStickerPlacement],
        preferCenter: Bool,
        optionIndex: Int,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> LayoutStickerPlacement {
        // 후보 좌표를 스티커 프레임 크기에 맞춰 캔버스 내부로 보정한다.
        let candidates = candidatePositions(
            for: optionIndex,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        ).map { position in
            LayoutStickerPlacement(
                position: clampedPosition(
                    position,
                    frameSize: frameSize,
                    previewWidth: previewWidth,
                    previewHeight: previewHeight
                ),
                frameSize: frameSize
            )
        }

        // 중심 거리와 겹침 면적을 비교해 가장 낮은 점수의 후보를 선택한다.
        let selectedPlacement = candidates.min { first, second in
            placementScore(
                first,
                placedItems: placedItems,
                preferCenter: preferCenter,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            ) < placementScore(
                second,
                placedItems: placedItems,
                preferCenter: preferCenter,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            )
        } ?? LayoutStickerPlacement(
            // 후보가 없을 경우를 대비해 중앙 좌표를 기본값으로 사용한다.
            position: clampedPosition(
                CGPoint(
                    x: previewWidth / 2,
                    y: previewHeight / 2
                ),
                frameSize: frameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            ),
            frameSize: frameSize
        )

        return adjustedPlacement(
            selectedPlacement,
            placedItems: placedItems,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )
    }

    // option 0: 중심축과 상하 여백을 살려 차분하고 정돈된 느낌을 만든다.
    private static func makeElegantLayoutResult(
        mainStickers: [Sticker],
        subStickers: [Sticker],
        decorationStickers: [Sticker],
        previewWidth: CGFloat,
        previewHeight: CGFloat,
        mainStickerFrameSize: CGSize,
        subStickerFrameSize: CGSize,
        decorationStickerFrameSize: CGSize
    ) -> LayoutPreviewResult {
        // main을 화면 중앙보다 약간 아래에 두어 위쪽 sub와 균형을 맞춘다.
        let mainPlacement = mainStickers.isEmpty ? nil : LayoutStickerPlacement(
            position: clampedPosition(
                CGPoint(
                    x: previewWidth * 0.5,
                    y: previewHeight * 0.60
                ),
                frameSize: mainStickerFrameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            ),
            frameSize: mainStickerFrameSize,
            rotation: .degrees(-1)
        )

        let subBasePositions = [
            CGPoint(x: previewWidth * 0.50, y: previewHeight * 0.20),
            CGPoint(x: previewWidth * 0.50, y: previewHeight * 0.82)
        ]
        let subRotations: [Angle] = [.degrees(2), .degrees(-2)]

        let decorationBasePositions = [
            CGPoint(x: previewWidth * 0.26, y: previewHeight * 0.33),
            CGPoint(x: previewWidth * 0.74, y: previewHeight * 0.36),
            CGPoint(x: previewWidth * 0.50, y: previewHeight * 0.94)
        ]
        let decorationRotations: [Angle] = [
            .degrees(-6),
            .degrees(6),
            .zero
        ]

        return fixedLayoutResult(
            mainPlacement: mainPlacement,
            subStickers: subStickers,
            subBasePositions: subBasePositions,
            subRotations: subRotations,
            subStickerFrameSize: subStickerFrameSize,
            decorationStickers: decorationStickers,
            decorationBasePositions: decorationBasePositions,
            decorationRotations: decorationRotations,
            decorationStickerFrameSize: decorationStickerFrameSize,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )
    }

    // option 1: 비대칭 위치와 큰 회전값으로 키치하고 역동적인 분위기를 만든다.
    private static func makeKitschLayoutResult(
        mainStickers: [Sticker],
        subStickers: [Sticker],
        decorationStickers: [Sticker],
        previewWidth: CGFloat,
        previewHeight: CGFloat,
        mainStickerFrameSize: CGSize,
        subStickerFrameSize: CGSize,
        decorationStickerFrameSize: CGSize
    ) -> LayoutPreviewResult {
        // main을 좌측 아래에 치우치게 두고 큰 기울기를 적용한다.
        let mainPlacement: LayoutStickerPlacement? =
            mainStickers.isEmpty ? nil : LayoutStickerPlacement(
                position: clampedPosition(
                    CGPoint(
                        x: previewWidth * 0.34,
                        y: previewHeight * 0.62
                    ),
                    frameSize: mainStickerFrameSize,
                    previewWidth: previewWidth,
                    previewHeight: previewHeight
                ),
                frameSize: mainStickerFrameSize,
                rotation: .degrees(-15)
            )

        let subBasePositions = [
            CGPoint(x: previewWidth * 0.82, y: previewHeight * 0.20),
            CGPoint(x: previewWidth * 0.76, y: previewHeight * 0.82)
        ]
        let subRotations: [Angle] = [.degrees(22), .degrees(-20)]

        let decorationBasePositions = [
            CGPoint(x: previewWidth * 0.12, y: previewHeight * 0.14),
            CGPoint(x: previewWidth * 0.94, y: previewHeight * 0.52),
            CGPoint(x: previewWidth * 0.18, y: previewHeight * 0.91)
        ]
        let decorationRotations: [Angle] = [
            .degrees(-28),
            .degrees(30),
            .degrees(22)
        ]

        return fixedLayoutResult(
            mainPlacement: mainPlacement,
            subStickers: subStickers,
            subBasePositions: subBasePositions,
            subRotations: subRotations,
            subStickerFrameSize: subStickerFrameSize,
            decorationStickers: decorationStickers,
            decorationBasePositions: decorationBasePositions,
            decorationRotations: decorationRotations,
            decorationStickerFrameSize: decorationStickerFrameSize,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )
    }

    // option 2: main을 중심에 두고 좌우 대칭을 맞춘 안정적인 구성을 만든다.
    private static func makeStableLayoutResult(
        mainStickers: [Sticker],
        subStickers: [Sticker],
        decorationStickers: [Sticker],
        previewWidth: CGFloat,
        previewHeight: CGFloat,
        mainStickerFrameSize: CGSize,
        subStickerFrameSize: CGSize,
        decorationStickerFrameSize: CGSize
    ) -> LayoutPreviewResult {
        let mainPlacement = mainStickers.isEmpty ? nil : LayoutStickerPlacement(
            position: clampedPosition(
                CGPoint(
                    x: previewWidth * 0.5,
                    y: previewHeight * 0.48
                ),
                frameSize: mainStickerFrameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            ),
            frameSize: mainStickerFrameSize
        )

        // sub는 하단 좌우에, decoration은 상단 좌우와 하단 중앙에 둔다.
        let subBasePositions = [
            CGPoint(x: previewWidth * 0.28, y: previewHeight * 0.70),
            CGPoint(x: previewWidth * 0.72, y: previewHeight * 0.70)
        ]
        let subRotations: [Angle] = [.zero, .zero]

        let decorationBasePositions = [
            CGPoint(x: previewWidth * 0.25, y: previewHeight * 0.24),
            CGPoint(x: previewWidth * 0.75, y: previewHeight * 0.24),
            CGPoint(x: previewWidth * 0.5, y: previewHeight * 0.86)
        ]
        let decorationRotations: [Angle] = [.zero, .zero, .zero]

        return fixedLayoutResult(
            mainPlacement: mainPlacement,
            subStickers: subStickers,
            subBasePositions: subBasePositions,
            subRotations: subRotations,
            subStickerFrameSize: subStickerFrameSize,
            decorationStickers: decorationStickers,
            decorationBasePositions: decorationBasePositions,
            decorationRotations: decorationRotations,
            decorationStickerFrameSize: decorationStickerFrameSize,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )
    }

    // 고정 좌표 프리셋을 실제 LayoutPreviewResult로 변환한다.
    // 입력 스티커 수가 프리셋 좌표 수를 초과하면 해당 카테고리의 앞부분만 배치한다.
    private static func fixedLayoutResult(
        mainPlacement: LayoutStickerPlacement?,
        subStickers: [Sticker],
        subBasePositions: [CGPoint],
        subRotations: [Angle],
        subStickerFrameSize: CGSize,
        decorationStickers: [Sticker],
        decorationBasePositions: [CGPoint],
        decorationRotations: [Angle],
        decorationStickerFrameSize: CGSize,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> LayoutPreviewResult {
        let subPlacements = Array(
            subStickers.prefix(subBasePositions.count).enumerated()
        ).map { index, _ in
            LayoutStickerPlacement(
                position: clampedPosition(
                    subBasePositions[index],
                    frameSize: subStickerFrameSize,
                    previewWidth: previewWidth,
                    previewHeight: previewHeight
                ),
                frameSize: subStickerFrameSize,
                rotation: subRotations[index]
            )
        }

        let decorationPlacements = Array(
            decorationStickers.prefix(decorationBasePositions.count).enumerated()
        ).map { index, _ in
            LayoutStickerPlacement(
                position: clampedPosition(
                    decorationBasePositions[index],
                    frameSize: decorationStickerFrameSize,
                    previewWidth: previewWidth,
                    previewHeight: previewHeight
                ),
                frameSize: decorationStickerFrameSize,
                rotation: decorationRotations[index]
            )
        }

        return LayoutPreviewResult(
            main: mainPlacement,
            sub: subPlacements,
            decoration: decorationPlacements
        )
    }
}
