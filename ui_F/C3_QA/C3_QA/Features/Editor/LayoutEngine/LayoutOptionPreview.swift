import SwiftUI

struct LayoutOptionPreview: View {
    let backgroundState: BackgroundImageState // 배경 이미지
    let stickers: [Sticker] // 스티커
    let optionIndex: Int // 레이아웃 선택
    let previewWidth: CGFloat // 미리보기 가로
    var cornerRadius: CGFloat = 16 // 미리보기 모서리 둥글기 값
    var showsBorder: Bool = true // 선택된 미리보기에 흰색 테두리
    

    private var previewHeight: CGFloat {
        switch backgroundState.ratio {
        case "3:4": return previewWidth * 420 / 326
        case "4:3": return previewWidth * 244 / 326
        case "9:16": return previewWidth * 580 / 326
        case "16:9": return previewWidth * 184 / 326
        default: return previewWidth
        }
    }

    // MARK: - 메인, 서브, 장식성 소품 크기 지정
    // 메인 피사체
    private var mainStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.45, height: previewHeight * 0.45)
    }

    // 3안 : 가이드 사각형
    private var mainGuideFrameSize: CGSize {
        CGSize(
            width: mainStickerFrameSize.width + 20,
            height: mainStickerFrameSize.height + 20
        )
    }
    
    // 서브
    private var subStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.35, height: previewHeight * 0.35)
    }
    
    // 장식성 소품
    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.2, height: previewHeight * 0.2)
    }

    private var optionTwoStarPlacements: [(position: CGPoint, size: CGSize, opacity: Double)] {
        let baseScale = previewWidth / 326
        let sizes: [CGFloat] = [60, 24, 42, 18, 36, 52, 22, 34, 46, 28].map { $0 * baseScale }
        let points: [CGPoint] = [
            CGPoint(x: previewWidth * 0.10, y: previewHeight * 0.13),
            CGPoint(x: previewWidth * 0.28, y: previewHeight * 0.10),
            CGPoint(x: previewWidth * 0.18, y: previewHeight * 0.33),
            CGPoint(x: previewWidth * 0.43, y: previewHeight * 0.27),
            CGPoint(x: previewWidth * 0.34, y: previewHeight * 0.52),
            CGPoint(x: previewWidth * 0.60, y: previewHeight * 0.45),
            CGPoint(x: previewWidth * 0.50, y: previewHeight * 0.70),
            CGPoint(x: previewWidth * 0.76, y: previewHeight * 0.62),
            CGPoint(x: previewWidth * 0.68, y: previewHeight * 0.86),
            CGPoint(x: previewWidth * 0.90, y: previewHeight * 0.82)
        ]

        return zip(points, sizes).enumerated().map { index, item in
            let (point, size) = item
            return (
                position: point,
                size: CGSize(width: size, height: size),
                opacity: index % 2 == 0 ? 0.9 : 0.65
            )
        }
    }

    // MARK: - 스티커 필터
    private var mainStickers: [Sticker] {
        stickers.filter { $0.category == .main }
    }

    private var subStickers: [Sticker] {
        stickers.filter { $0.category == .sub }
    }

    private var decorationStickers: [Sticker] {
        stickers.filter { $0.category == .decoration }
    }

    // MARK: - 최종 배치 결과, 전체 스티커의 위치 정보
    private var layout: LayoutPreviewResult {
        makeLayoutResult(optionIndex: optionIndex)
    }

    var body: some View {
        ZStack {
            Color.black

            if let imageData = backgroundState.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: previewWidth, height: previewHeight)
                    .scaleEffect(backgroundState.scale)
                    .offset(scaledOffset(backgroundState.offset))
            }

            if optionIndex == 2,
               let mainPlacement = layout.main {
                Rectangle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: mainGuideFrameSize.width, height: mainGuideFrameSize.height)
                    .position(mainPlacement.position)
            }

            if optionIndex == 1 {
                ForEach(Array(optionTwoStarPlacements.enumerated()), id: \.offset) { _, star in
                    StarShape()
                        .fill(Color.white)
                        .frame(width: star.size.width, height: star.size.height)
                        .position(star.position)
                        .opacity(star.opacity)
                }
            }

            ForEach(Array(decorationStickers.prefix(layout.decoration.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                    .position(layout.decoration[index].position)
            }

            ForEach(Array(subStickers.prefix(layout.sub.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                    .position(layout.sub[index].position)
            }

            if let mainSticker = mainStickers.first,
               let mainPlacement = layout.main {
                Image(uiImage: stickerImage(for: mainSticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                    .position(mainPlacement.position)
            }
        }
        .frame(width: previewWidth, height: previewHeight)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: previewWidth > 100 ? 5 : 2)
            }
        }
    }

    private func scaledOffset(_ offset: CGSize) -> CGSize {
        let scale = previewWidth / 326
        return CGSize(width: offset.width * scale, height: offset.height * scale)
    }

    private func stickerImage(for sticker: Sticker) -> UIImage {
        sticker.isStroke ? sticker.imageWithStroke : sticker.imageWithoutStroke
    }

    private func clampedPosition(_ position: CGPoint, frameSize: CGSize) -> CGPoint {
        let halfWidth = frameSize.width / 2
        let halfHeight = frameSize.height / 2
        let clampedX = min(max(position.x, halfWidth), previewWidth - halfWidth)
        let clampedY = min(max(position.y, halfHeight), previewHeight - halfHeight)
        return CGPoint(x: clampedX, y: clampedY)
    }

    private func candidatePositions(for optionIndex: Int) -> [CGPoint] {
        let centerX = previewWidth / 2
        let centerY = previewHeight / 2

        switch optionIndex {
        case 0:
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.13, y: centerY + previewHeight * 0.11),
                CGPoint(x: centerX + previewWidth * 0.15, y: centerY - previewHeight * 0.07),
                CGPoint(x: centerX - previewWidth * 0.15, y: centerY - previewHeight * 0.13),
                CGPoint(x: centerX + previewWidth * 0.11, y: centerY + previewHeight * 0.13),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.17)
            ]
        case 1:
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.17, y: centerY + previewHeight * 0.15),
                CGPoint(x: centerX + previewWidth * 0.17, y: centerY - previewHeight * 0.13),
                CGPoint(x: centerX - previewWidth * 0.20, y: centerY - previewHeight * 0.06),
                CGPoint(x: centerX + previewWidth * 0.18, y: centerY + previewHeight * 0.07),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.21)
            ]
        default:
            return [CGPoint(x: centerX, y: centerY)]
        }
    }

    private func guideFramePositions(center: CGPoint, stickerFrameSize: CGSize) -> [CGPoint] {
        let halfGuideWidth = mainGuideFrameSize.width / 2
        let halfGuideHeight = mainGuideFrameSize.height / 2
        let leftX = center.x - halfGuideWidth
        let rightX = center.x + halfGuideWidth
        let topY = center.y - halfGuideHeight
        let bottomY = center.y + halfGuideHeight

        return [
            CGPoint(x: leftX, y: topY),
            CGPoint(x: leftX + halfGuideWidth * 0.35, y: topY),
            CGPoint(x: leftX, y: topY + halfGuideHeight * 0.35),
            CGPoint(x: leftX + halfGuideWidth * 0.18, y: topY + halfGuideHeight * 0.18),

            CGPoint(x: rightX, y: bottomY),
            CGPoint(x: rightX - halfGuideWidth * 0.35, y: bottomY),
            CGPoint(x: rightX, y: bottomY - halfGuideHeight * 0.35),
            CGPoint(x: rightX - halfGuideWidth * 0.18, y: bottomY - halfGuideHeight * 0.18)
        ].map { clampedPosition($0, frameSize: stickerFrameSize) }
    }

    private func guideFramePlacement(index: Int, center: CGPoint, frameSize: CGSize, placedItems: [LayoutStickerPlacement]) -> LayoutStickerPlacement {
        let positions = guideFramePositions(center: center, stickerFrameSize: frameSize)
        let selectedPosition = positions[index % positions.count]
        let placement = LayoutStickerPlacement(position: selectedPosition, frameSize: frameSize)
        return adjustedPlacement(placement, placedItems: placedItems)
    }

    private func overlapArea(_ first: LayoutStickerPlacement, _ second: LayoutStickerPlacement) -> CGFloat {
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

    private func placementScore(_ placement: LayoutStickerPlacement, placedItems: [LayoutStickerPlacement], preferCenter: Bool) -> CGFloat {
        let center = CGPoint(x: previewWidth / 2, y: previewHeight / 2)

        let distanceFromCenter = hypot(placement.position.x - center.x, placement.position.y - center.y)

        let overlapPenalty = placedItems.reduce(CGFloat.zero) { total, item in
            total + overlapArea(placement, item)
        }

        return preferCenter ? distanceFromCenter + overlapPenalty * 3 : overlapPenalty * 3 - distanceFromCenter * 0.15
    }

    private func adjustedPlacement(_ placement: LayoutStickerPlacement, placedItems: [LayoutStickerPlacement]) -> LayoutStickerPlacement {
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

            guard overlapRatio > allowedOverlapRatio else { continue }

            let pushRatio = min((overlapRatio - allowedOverlapRatio) / overlapRatio, 1)

            var directionX = adjustedPosition.x - item.position.x
            var directionY = adjustedPosition.y - item.position.y
            let distance = max(hypot(directionX, directionY), 1)

            directionX /= distance
            directionY /= distance

            let pushDistance = min(placement.frameSize.width, placement.frameSize.height) * pushRatio
            adjustedPosition.x += directionX * pushDistance
            adjustedPosition.y += directionY * pushDistance
            adjustedPosition = clampedPosition(adjustedPosition, frameSize: placement.frameSize)
        }

        return LayoutStickerPlacement(position: adjustedPosition, frameSize: placement.frameSize)
    }

    private func bestPlacement(frameSize: CGSize, placedItems: [LayoutStickerPlacement], preferCenter: Bool, optionIndex: Int) -> LayoutStickerPlacement {
        let candidates = candidatePositions(for: optionIndex).map { position in
            LayoutStickerPlacement(
                position: clampedPosition(position, frameSize: frameSize),
                frameSize: frameSize
            )
        }

        let selectedPlacement = candidates.min { first, second in
            placementScore(first, placedItems: placedItems, preferCenter: preferCenter) < placementScore(second, placedItems: placedItems, preferCenter: preferCenter)
        } ?? LayoutStickerPlacement(
            position: clampedPosition(CGPoint(x: previewWidth / 2, y: previewHeight / 2), frameSize: frameSize),
            frameSize: frameSize
        )

        return adjustedPlacement(selectedPlacement, placedItems: placedItems)
    }

    private func makeOptionTwoLayoutResult() -> LayoutPreviewResult {
        let mainOffsetX = -40 * (previewWidth / 326)
        let mainPosition = clampedPosition(
            CGPoint(x: previewWidth / 2 + mainOffsetX, y: previewHeight / 2),
            frameSize: mainStickerFrameSize
        )

        let mainPlacement: LayoutStickerPlacement? = mainStickers.isEmpty ? nil : LayoutStickerPlacement(
            position: mainPosition,
            frameSize: mainStickerFrameSize
        )

        var placedItems = mainPlacement.map { [$0] } ?? []

        let subBasePositions = [
            CGPoint(x: previewWidth * 0.74, y: previewHeight * 0.22),
            CGPoint(x: previewWidth * 0.26, y: previewHeight * 0.80)
        ]

        let subPlacements = Array(subStickers.prefix(2).enumerated()).map { index, _ in
            let placement = LayoutStickerPlacement(
                position: clampedPosition(subBasePositions[index], frameSize: subStickerFrameSize),
                frameSize: subStickerFrameSize
            )
            placedItems.append(placement)
            return placement
        }

        let leftDecorationX = decorationStickerFrameSize.width / 2 + 10
        let rightDecorationX = previewWidth - decorationStickerFrameSize.width / 2 - 10
        let decorationBasePositions = [
            CGPoint(x: leftDecorationX, y: previewHeight * 0.25),
            CGPoint(x: rightDecorationX - 30 , y: previewHeight * 0.80),
            CGPoint(x: rightDecorationX, y: previewHeight * 0.70)
        ]

        let decorationPlacements = Array(decorationStickers.prefix(3).enumerated()).map { index, _ in
            let placement = LayoutStickerPlacement(
                position: clampedPosition(decorationBasePositions[index], frameSize: decorationStickerFrameSize),
                frameSize: decorationStickerFrameSize
            )
            placedItems.append(placement)
            return placement
        }

        return LayoutPreviewResult(
            main: mainPlacement,
            sub: subPlacements,
            decoration: decorationPlacements
        )
    }

    private func makeLayoutResult(optionIndex: Int) -> LayoutPreviewResult {
        if optionIndex == 1 {
            return makeOptionTwoLayoutResult()
        }

        var placedItems: [LayoutStickerPlacement] = []

        let mainPlacement: LayoutStickerPlacement?
        if !mainStickers.isEmpty {
            let placement = bestPlacement(frameSize: mainStickerFrameSize, placedItems: placedItems, preferCenter: true, optionIndex: optionIndex)
            placedItems.append(placement)
            mainPlacement = placement
        } else {
            mainPlacement = nil
        }

        let subPlacements = Array(subStickers.prefix(2).enumerated()).map { index, _ in
            let placement: LayoutStickerPlacement

            if optionIndex == 2,
               let mainPlacement {
                placement = guideFramePlacement(
                    index: index * 4,
                    center: mainPlacement.position,
                    frameSize: subStickerFrameSize,
                    placedItems: placedItems
                )
            } else {
                placement = bestPlacement(frameSize: subStickerFrameSize, placedItems: placedItems, preferCenter: false, optionIndex: optionIndex)
            }

            placedItems.append(placement)
            return placement
        }

        let decorationPlacements = Array(decorationStickers.prefix(3).enumerated()).map { index, _ in
            let placement: LayoutStickerPlacement

            if optionIndex == 2,
               let mainPlacement {
                placement = guideFramePlacement(
                    index: index + 1,
                    center: mainPlacement.position,
                    frameSize: decorationStickerFrameSize,
                    placedItems: placedItems
                )
            } else {
                placement = bestPlacement(frameSize: decorationStickerFrameSize, placedItems: placedItems, preferCenter: false, optionIndex: optionIndex)
            }

            placedItems.append(placement)
            return placement
        }

        return LayoutPreviewResult(
            main: mainPlacement,
            sub: Array(subPlacements),
            decoration: Array(decorationPlacements)
        )
    }
}

private struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.42
        var path = Path()

        for index in 0..<10 {
            let angle = CGFloat(index) * .pi / 5 - .pi / 2
            let radius = index.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )

            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }
}
