//
//  LayoutOptionPreview.swift
//  C3_QA
//
//  Created by unsistty on 6/5/26.
//

import SwiftUI

// 배경 이미지 위에 메인/보조/장식 스티커를 배치해서 보여주는 공통 미리보기 뷰입니다.
// 큰 미리보기와 작은 썸네일에서 함께 사용됩니다.
struct LayoutOptionPreview: View {
    // 배경 이미지 상태입니다.
    let backgroundState: BackgroundImageState

    // 배치할 스티커 배열입니다.
    let stickers: [Sticker]

    // 0, 1, 2 중 어떤 레이아웃 배치안을 보여줄지 결정하는 값입니다.
    let optionIndex: Int

    // 미리보기의 가로 길이입니다.
    let previewWidth: CGFloat

    // 미리보기 모서리 둥글기 값입니다.
    var cornerRadius: CGFloat = 16

    // 미리보기 자체의 기본 흰색 테두리를 보여줄지 결정합니다.
    var showsBorder: Bool = true

    // 배경 비율에 맞춰 미리보기 높이를 계산합니다.
    // previewWidth를 기준으로 각 비율에 맞는 높이를 반환합니다.
    private var previewHeight: CGFloat {
        switch backgroundState.ratio {
        case "3:4": return previewWidth * 420 / 326
        case "4:3": return previewWidth * 244 / 326
        case "9:16": return previewWidth * 580 / 326
        case "16:9": return previewWidth * 184 / 326
        default: return previewWidth
        }
    }

    // 메인 스티커가 차지할 프레임 크기입니다.
    // 미리보기 영역의 약 60% 크기로 잡습니다.
    private var mainStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.6, height: previewHeight * 0.6)
    }

    // 보조 스티커가 차지할 프레임 크기입니다.
    // 미리보기 영역의 약 35% 크기로 잡습니다.
    private var subStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.35, height: previewHeight * 0.35)
    }

    // 장식 스티커가 차지할 프레임 크기입니다.
    // 미리보기 영역의 약 20% 크기로 잡습니다.
    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.2, height: previewHeight * 0.2)
    }

    // 전체 스티커 중 메인 카테고리만 골라냅니다.
    private var mainStickers: [Sticker] {
        stickers.filter { $0.category == .main }
    }

    // 전체 스티커 중 보조 카테고리만 골라냅니다.
    private var subStickers: [Sticker] {
        stickers.filter { $0.category == .sub }
    }

    // 전체 스티커 중 장식 카테고리만 골라냅니다.
    private var decorationStickers: [Sticker] {
        stickers.filter { $0.category == .decoration }
    }

    // 현재 optionIndex에 맞는 최종 배치 결과입니다.
    // 메인, 보조, 장식의 위치 정보가 들어갑니다.
    private var layout: LayoutPreviewResult {
        makeLayoutResult(optionIndex: optionIndex)
    }

    var body: some View {
        ZStack {
            // 배경 이미지가 없을 때도 영역이 보이도록 검은색 바탕을 깔아둡니다.
            Color.black

            // 배경 이미지 데이터가 있으면 UIImage로 변환해서 화면에 표시합니다.
            if let imageData = backgroundState.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    // 미리보기 영역을 꽉 채우도록 배경을 채웁니다.
                    .aspectRatio(contentMode: .fill)
                    .frame(width: previewWidth, height: previewHeight)
                    // 사용자가 조정한 배경 확대/축소값을 반영합니다.
                    .scaleEffect(backgroundState.scale)
                    // 사용자가 조정한 배경 위치값을 미리보기 크기에 맞게 변환해서 반영합니다.
                    .offset(scaledOffset(backgroundState.offset))
            }

            // 장식 스티커를 먼저 배치합니다.
            // 먼저 그려야 뒤쪽 레이어처럼 보입니다.
            ForEach(Array(decorationStickers.prefix(layout.decoration.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                    .position(layout.decoration[index].position)
            }

            // 보조 스티커를 장식 스티커 위에 배치합니다.
            ForEach(Array(subStickers.prefix(layout.sub.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                    .position(layout.sub[index].position)
            }

            // 메인 스티커를 가장 위에 배치합니다.
            // 메인 스티커는 첫 번째 메인 스티커 1개만 사용합니다.
            if let mainSticker = mainStickers.first,
               let mainPlacement = layout.main {
                Image(uiImage: stickerImage(for: mainSticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                    .position(mainPlacement.position)
            }
        }
        // 미리보기 전체 크기를 지정합니다.
        .frame(width: previewWidth, height: previewHeight)
        // 둥근 모서리로 잘라냅니다.
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            // 미리보기 외곽 테두리입니다.
            // showsBorder가 true일 때만 기본 테두리를 보여줍니다.
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: previewWidth > 100 ? 5 : 2)
            }
        }
    }

    // 원본 배경 offset 값을 현재 미리보기 크기에 맞게 축소/확대합니다.
    private func scaledOffset(_ offset: CGSize) -> CGSize {
        let scale = previewWidth / 326
        return CGSize(width: offset.width * scale, height: offset.height * scale)
    }

    // 스티커가 테두리 버전인지 아닌지에 따라 사용할 이미지를 선택합니다.
    private func stickerImage(for sticker: Sticker) -> UIImage {
        sticker.isStroke ? sticker.imageWithStroke : sticker.imageWithoutStroke
    }

    // 스티커 중심점이 미리보기 밖으로 나가지 않도록 좌표를 제한합니다.
    private func clampedPosition(_ position: CGPoint, frameSize: CGSize) -> CGPoint {
        let halfWidth = frameSize.width / 2
        let halfHeight = frameSize.height / 2
        let clampedX = min(max(position.x, halfWidth), previewWidth - halfWidth)
        let clampedY = min(max(position.y, halfHeight), previewHeight - halfHeight)
        return CGPoint(x: clampedX, y: clampedY)
    }

    // optionIndex에 따라 후보 좌표들을 반환합니다.
    // 각 배치안마다 스티커가 놓일 수 있는 위치 후보가 다릅니다.
    private func candidatePositions(for optionIndex: Int) -> [CGPoint] {
        let centerX = previewWidth / 2
        let centerY = previewHeight / 2

        switch optionIndex {
        case 0:
            // 0번 배치안: 중앙을 기준으로 주변에 모이는 배치입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.18, y: centerY + previewHeight * 0.16),
                CGPoint(x: centerX + previewWidth * 0.20, y: centerY - previewHeight * 0.10),
                CGPoint(x: centerX - previewWidth * 0.20, y: centerY - previewHeight * 0.18),
                CGPoint(x: centerX + previewWidth * 0.16, y: centerY + previewHeight * 0.18),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.24)
            ]
        case 1:
            // 1번 배치안: 좌하단과 우상단 쪽으로 조금 더 퍼지는 배치입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.24, y: centerY + previewHeight * 0.22),
                CGPoint(x: centerX + previewWidth * 0.24, y: centerY - previewHeight * 0.18),
                CGPoint(x: centerX - previewWidth * 0.28, y: centerY - previewHeight * 0.08),
                CGPoint(x: centerX + previewWidth * 0.26, y: centerY + previewHeight * 0.10),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.30)
            ]
        default:
            // 2번 배치안: 메인을 중심에 두고 좌우 대칭 느낌으로 배치합니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.28, y: centerY),
                CGPoint(x: centerX + previewWidth * 0.28, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.20, y: centerY - previewHeight * 0.24),
                CGPoint(x: centerX + previewWidth * 0.20, y: centerY + previewHeight * 0.24),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.30)
            ]
        }
    }

    // 두 스티커가 겹치는 면적을 계산합니다.
    // 겹침이 클수록 placementScore에서 불리하게 처리됩니다.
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

    // 특정 배치 후보가 얼마나 좋은지 점수로 계산합니다.
    // 점수가 낮을수록 더 좋은 위치입니다.
    private func placementScore(_ placement: LayoutStickerPlacement, placedItems: [LayoutStickerPlacement], preferCenter: Bool) -> CGFloat {
        let center = CGPoint(x: previewWidth / 2, y: previewHeight / 2)

        // 미리보기 중심에서 얼마나 떨어져 있는지 계산합니다.
        let distanceFromCenter = hypot(placement.position.x - center.x, placement.position.y - center.y)

        // 이미 배치된 스티커들과 얼마나 겹치는지 계산합니다.
        let overlapPenalty = placedItems.reduce(CGFloat.zero) { total, item in
            total + overlapArea(placement, item)
        }

        // 메인 스티커는 중앙을 선호합니다.
        // 보조/장식 스티커는 겹침을 피하면서 어느 정도 바깥쪽으로 퍼지도록 계산합니다.
        return preferCenter ? distanceFromCenter + overlapPenalty * 3 : overlapPenalty * 3 - distanceFromCenter * 0.15
    }

    // 후보 좌표들 중 가장 좋은 위치를 골라 LayoutStickerPlacement로 반환합니다.
    private func bestPlacement(frameSize: CGSize, placedItems: [LayoutStickerPlacement], preferCenter: Bool, optionIndex: Int) -> LayoutStickerPlacement {
        // 후보 좌표를 실제 스티커 배치 정보로 변환합니다.
        let candidates = candidatePositions(for: optionIndex).map { position in
            LayoutStickerPlacement(
                position: clampedPosition(position, frameSize: frameSize),
                frameSize: frameSize
            )
        }

        // 점수가 가장 낮은 후보를 선택합니다.
        return candidates.min { first, second in
            placementScore(first, placedItems: placedItems, preferCenter: preferCenter) < placementScore(second, placedItems: placedItems, preferCenter: preferCenter)
        } ?? LayoutStickerPlacement(
            // 혹시 후보가 없을 경우 중앙에 배치합니다.
            position: clampedPosition(CGPoint(x: previewWidth / 2, y: previewHeight / 2), frameSize: frameSize),
            frameSize: frameSize
        )
    }

    // 현재 레이아웃 번호에 맞게 메인/보조/장식 스티커의 최종 위치를 계산합니다.
    private func makeLayoutResult(optionIndex: Int) -> LayoutPreviewResult {
        // 이미 배치된 스티커 정보를 저장합니다.
        // 다음 스티커를 배치할 때 겹침 계산에 사용됩니다.
        var placedItems: [LayoutStickerPlacement] = []

        // 메인 스티커 배치 결과입니다.
        let mainPlacement: LayoutStickerPlacement?
        if !mainStickers.isEmpty {
            // 메인 스티커는 중앙을 선호하도록 배치합니다.
            let placement = bestPlacement(frameSize: mainStickerFrameSize, placedItems: placedItems, preferCenter: true, optionIndex: optionIndex)
            placedItems.append(placement)
            mainPlacement = placement
        } else {
            // 메인 스티커가 없으면 nil로 둡니다.
            mainPlacement = nil
        }

        // 보조 스티커는 최대 2개까지만 배치합니다.
        let subPlacements = subStickers.prefix(2).map { _ in
            let placement = bestPlacement(frameSize: subStickerFrameSize, placedItems: placedItems, preferCenter: false, optionIndex: optionIndex)
            placedItems.append(placement)
            return placement
        }

        // 장식 스티커는 최대 3개까지만 배치합니다.
        let decorationPlacements = decorationStickers.prefix(3).map { _ in
            let placement = bestPlacement(frameSize: decorationStickerFrameSize, placedItems: placedItems, preferCenter: false, optionIndex: optionIndex)
            placedItems.append(placement)
            return placement
        }

        // 계산된 배치 결과를 하나로 묶어서 반환합니다.
        return LayoutPreviewResult(
            main: mainPlacement,
            sub: Array(subPlacements),
            decoration: Array(decorationPlacements)
        )
    }
}
