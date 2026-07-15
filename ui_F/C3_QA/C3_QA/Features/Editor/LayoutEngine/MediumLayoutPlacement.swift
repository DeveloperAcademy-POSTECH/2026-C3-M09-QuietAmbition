//
//  MediumLayoutPlacement.swift
//  C3_QA
//
//  Created by unsistty on 6/8/26.
//

import SwiftUI

// 중간 크기 캔버스에서 스티커들의 위치, 크기, 배치를 계산하는 전용 타입입니다.
enum MediumLayoutPlacement {
    // Sticker 배열을 실제 편집 화면에서 사용할 StickerItem 배열로 변환합니다.
    static func stickerItems(
        stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int,
        fallbackPosition: CGPoint
    ) -> [StickerItem] {
        // 현재 레이아웃 옵션에 맞는 각 스티커의 배치 결과를 먼저 계산합니다.
        let placements = placements(
            for: stickers,
            canvasSize: canvasSize,
            optionIndex: optionIndex
        )

        var result: [StickerItem] = []

        for index in stickers.indices {
            let sticker = stickers[index]

            // 계산된 배치값이 있으면 사용하고, 없으면 fallbackPosition을 사용합니다.
            let position = index < placements.count ? placements[index].position : fallbackPosition
            let scale = index < placements.count ? placements[index].scale : 1.0
            let rotation = index < placements.count ? placements[index].rotation : Angle.zero

            let item = StickerItem(
                sticker: sticker,
                position: position,
                scale: scale,
                rotation: rotation
            )
            result.append(item)
        }

        return result
    }

    // 스티커 카테고리별로 분리한 뒤, 캔버스 크기에 맞는 배치 결과를 계산합니다.
    static func placements(
        for stickers: [Sticker],
        canvasSize: CGSize,
        optionIndex: Int
    ) -> [SmallPlacementResult] {
        // 메인, 서브, 장식 스티커를 카테고리별로 나눕니다.
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers = stickers.filter { $0.category == .sub }
        let decorationStickers = stickers.filter { $0.category == .decoration }

        // 캔버스 크기를 기준으로 각 카테고리의 기본 프레임 크기를 정합니다.
        let mainStickerFrameSize = CGSize(width: canvasSize.width * 0.58, height: canvasSize.height * 0.5)
        let subStickerFrameSize = CGSize(width: canvasSize.width * 0.32, height: canvasSize.height * 0.3)
        let decorationStickerFrameSize = CGSize(width: canvasSize.width * 0.15, height: canvasSize.height * 0.15)

        // 메인 스티커 주변에 서브/장식 스티커를 배치할 때 기준이 되는 가이드 영역입니다.
        let mainGuideFrameSize = CGSize(
            width: mainStickerFrameSize.width + 20,
            height: mainStickerFrameSize.height + 20
        )

        // 실제 메인/서브/장식 배치 결과를 한 번에 계산합니다.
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

        // 원래 stickers 순서를 유지하면서 각 스티커에 맞는 배치 결과를 반환합니다.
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

    // 메인, 서브, 장식 스티커의 최종 위치를 계산합니다.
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

    // 특정 스티커가 메인/서브/장식 중 어디에 해당하는지 찾아 SmallPlacementResult로 변환합니다.
    private static func placementResult(
        for sticker: Sticker,
        mainStickers: [Sticker],
        subStickers: [Sticker],
        decorationStickers: [Sticker],
        layout: LayoutPreviewResult,
        canvasSize: CGSize
    ) -> SmallPlacementResult {
        // 첫 번째 메인 스티커라면 main 배치값을 사용합니다.
        if let mainIndex = mainStickers.firstIndex(where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }),
           mainIndex == 0,
           let mainPlacement = layout.main {
            return makePlacementResult(from: mainPlacement, canvasSize: canvasSize)
        }

        // 서브 스티커라면 서브 배열에서 같은 순서의 배치값을 사용합니다.
        if let subIndex = subStickers.firstIndex(where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }),
           subIndex < layout.sub.count {
            return makePlacementResult(from: layout.sub[subIndex], canvasSize: canvasSize)
        }

        // 장식 스티커라면 장식 배열에서 같은 순서의 배치값을 사용합니다.
        if let decorationIndex = decorationStickers.firstIndex(where: { $0.imageWithoutStroke === sticker.imageWithoutStroke }),
           decorationIndex < layout.decoration.count {
            return makePlacementResult(from: layout.decoration[decorationIndex], canvasSize: canvasSize)
        }

        // 배치 대상이 아니거나 매칭 실패 시 중앙에 기본값으로 배치합니다.
        return SmallPlacementResult(
            position: CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2),
            rotation: .zero,
            scale: 1.0
        )
    }

    // LayoutStickerPlacement를 편집 화면에서 쓰는 SmallPlacementResult 형태로 변환합니다.
    private static func makePlacementResult(
        from placement: LayoutStickerPlacement,
        canvasSize: CGSize
    ) -> SmallPlacementResult {
        SmallPlacementResult(
            position: placement.position,
            rotation: placement.rotation,
            scale: placement.frameSize.width / EditorCanvasMetrics.stickerSize(for: canvasSize)
        )
    }

    // 스티커가 캔버스 밖으로 나가지 않도록 위치를 보정합니다.
    private static func clampedPosition(
        _ position: CGPoint,
        frameSize: CGSize,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> CGPoint {
        let halfWidth = frameSize.width / 2
        let halfHeight = frameSize.height / 2
        let clampedX = min(max(position.x, halfWidth), previewWidth - halfWidth)
        let clampedY = min(max(position.y, halfHeight), previewHeight - halfHeight)
        return CGPoint(x: clampedX, y: clampedY)
    }

    // optionIndex에 따라 후보 좌표들을 반환합니다.
    private static func candidatePositions(
        for optionIndex: Int,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> [CGPoint] {
        let centerX = previewWidth / 2
        let centerY = previewHeight / 2

        switch optionIndex {
        case 0:
            // 1번 옵션: 중앙을 기준으로 주변에 자연스럽게 퍼지는 후보 좌표입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.13, y: centerY + previewHeight * 0.11),
                CGPoint(x: centerX + previewWidth * 0.15, y: centerY - previewHeight * 0.07),
                CGPoint(x: centerX - previewWidth * 0.15, y: centerY - previewHeight * 0.13),
                CGPoint(x: centerX + previewWidth * 0.11, y: centerY + previewHeight * 0.13),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.17)
            ]
        case 1:
            // 2번 옵션: 1번보다 더 넓게 퍼지는 후보 좌표입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.17, y: centerY + previewHeight * 0.15),
                CGPoint(x: centerX + previewWidth * 0.17, y: centerY - previewHeight * 0.13),
                CGPoint(x: centerX - previewWidth * 0.20, y: centerY - previewHeight * 0.06),
                CGPoint(x: centerX + previewWidth * 0.18, y: centerY + previewHeight * 0.07),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.21)
            ]
        default:
            // 3번 옵션은 guideFramePositions를 사용하므로 기본 후보는 중앙만 둡니다.
            return [CGPoint(x: centerX, y: centerY)]
        }
    }

    // 메인 스티커 주변 가이드 프레임을 기준으로 서브/장식 스티커 후보 위치를 만듭니다.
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

        // 좌상단에서 우하단 방향으로 이어지는 느낌의 후보 위치들입니다.
        return [
            CGPoint(x: leftX, y: topY),
            CGPoint(x: leftX + halfGuideWidth * 0.35, y: topY),
            CGPoint(x: leftX, y: topY + halfGuideHeight * 0.35),
            CGPoint(x: leftX + halfGuideWidth * 0.18, y: topY + halfGuideHeight * 0.18),

            CGPoint(x: rightX, y: bottomY),
            CGPoint(x: rightX - halfGuideWidth * 0.35, y: bottomY),
            CGPoint(x: rightX, y: bottomY - halfGuideHeight * 0.35),
            CGPoint(x: rightX - halfGuideWidth * 0.18, y: bottomY - halfGuideHeight * 0.18)
        ].map {
            clampedPosition(
                $0,
                frameSize: stickerFrameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            )
        }
    }

    // guideFramePositions에서 index에 해당하는 위치를 골라 배치합니다.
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
        let selectedPosition = positions[index % positions.count]
        let placement = LayoutStickerPlacement(position: selectedPosition, frameSize: frameSize)

        // 선택한 위치가 기존 스티커와 너무 겹치면 살짝 밀어냅니다.
        return adjustedPlacement(
            placement,
            placedItems: placedItems,
            previewWidth: previewWidth,
            previewHeight: previewHeight
        )
    }

    // 두 스티커 프레임이 겹치는 면적을 계산합니다.
    private static func overlapArea(_ first: LayoutStickerPlacement, _ second: LayoutStickerPlacement) -> CGFloat {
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

    // 후보 위치의 점수를 계산합니다. 점수가 낮을수록 좋은 위치입니다.
    private static func placementScore(
        _ placement: LayoutStickerPlacement,
        placedItems: [LayoutStickerPlacement],
        preferCenter: Bool,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> CGFloat {
        let center = CGPoint(x: previewWidth / 2, y: previewHeight / 2)
        let distanceFromCenter = hypot(placement.position.x - center.x, placement.position.y - center.y)

        // 이미 배치된 스티커들과 겹치는 면적이 클수록 페널티가 커집니다.
        let overlapPenalty = placedItems.reduce(CGFloat.zero) { total, item in
            total + overlapArea(placement, item)
        }

        // 메인은 중앙에 가까울수록 좋고, 서브/장식은 겹침이 적으면서 약간 퍼져 보이는 쪽을 선호합니다.
        return preferCenter ? distanceFromCenter + overlapPenalty * 3 : overlapPenalty * 3 - distanceFromCenter * 0.15
    }

    // 허용 범위보다 많이 겹치는 스티커를 바깥 방향으로 살짝 밀어냅니다.
    private static func adjustedPlacement(
        _ placement: LayoutStickerPlacement,
        placedItems: [LayoutStickerPlacement],
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> LayoutStickerPlacement {
        var adjustedPosition = placement.position

        for item in placedItems {
            let overlap = overlapArea(
                LayoutStickerPlacement(position: adjustedPosition, frameSize: placement.frameSize),
                item
            )

            let smallerArea = min(
                placement.frameSize.width * placement.frameSize.height,
                item.frameSize.width * item.frameSize.height
            )

            guard smallerArea > 0 else { continue }

            let overlapRatio = overlap / smallerArea
            let allowedOverlapRatio: CGFloat = 0.3

            // 30% 이내 겹침은 허용합니다.
            guard overlapRatio > allowedOverlapRatio else { continue }

            let pushRatio = min((overlapRatio - allowedOverlapRatio) / overlapRatio, 1)

            // 현재 스티커가 기존 스티커로부터 멀어지는 방향을 계산합니다.
            var directionX = adjustedPosition.x - item.position.x
            var directionY = adjustedPosition.y - item.position.y
            let distance = max(hypot(directionX, directionY), 1)

            directionX /= distance
            directionY /= distance

            let pushDistance = min(placement.frameSize.width, placement.frameSize.height) * pushRatio
            adjustedPosition.x += directionX * pushDistance
            adjustedPosition.y += directionY * pushDistance

            // 밀어낸 뒤에도 캔버스 밖으로 나가지 않게 보정합니다.
            adjustedPosition = clampedPosition(
                adjustedPosition,
                frameSize: placement.frameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            )
        }

        return LayoutStickerPlacement(position: adjustedPosition, frameSize: placement.frameSize)
    }

    // 후보 좌표 중 가장 적절한 위치를 선택한 뒤, 겹침을 보정한 최종 배치를 반환합니다.
    private static func bestPlacement(
        frameSize: CGSize,
        placedItems: [LayoutStickerPlacement],
        preferCenter: Bool,
        optionIndex: Int,
        previewWidth: CGFloat,
        previewHeight: CGFloat
    ) -> LayoutStickerPlacement {
        // optionIndex에 맞는 후보 위치들을 만들고, 캔버스 밖으로 나가지 않게 보정합니다.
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

        // 후보들 중 점수가 가장 낮은 위치를 선택합니다.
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
            position: clampedPosition(
                CGPoint(x: previewWidth / 2, y: previewHeight / 2),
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
    // 1번째 옵션: 세련되고 정적인 우아함이 느껴지도록 중심축과 여백을 살린 배치입니다.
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
        let mainPlacement = mainStickers.isEmpty ? nil : LayoutStickerPlacement(
            position: clampedPosition(
                CGPoint(x: previewWidth * 0.5, y: previewHeight * 0.60),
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
        let decorationRotations: [Angle] = [.degrees(-6), .degrees(6), .zero]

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

    // 2번째 옵션: 키치하고 귀여운 분위기가 나도록 비대칭, 큰 회전, 튀는 리듬을 강조합니다.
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
        let mainPlacement: LayoutStickerPlacement? = mainStickers.isEmpty ? nil : LayoutStickerPlacement(
            position: clampedPosition(
                CGPoint(x: previewWidth * 0.34, y: previewHeight * 0.62),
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
        let decorationRotations: [Angle] = [.degrees(-28), .degrees(30), .degrees(22)]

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

    // 3번째 옵션: 사용자가 가장 안정적으로 받아들일 수 있도록 중심과 좌우 균형을 우선한 배치입니다.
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
                CGPoint(x: previewWidth * 0.5, y: previewHeight * 0.48),
                frameSize: mainStickerFrameSize,
                previewWidth: previewWidth,
                previewHeight: previewHeight
            ),
            frameSize: mainStickerFrameSize
        )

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
        let subPlacements = Array(subStickers.prefix(subBasePositions.count).enumerated()).map { index, _ in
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

        let decorationPlacements = Array(decorationStickers.prefix(decorationBasePositions.count).enumerated()).map { index, _ in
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
