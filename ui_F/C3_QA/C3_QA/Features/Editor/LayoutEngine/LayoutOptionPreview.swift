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

    // 2번째 레이아웃에서 대각선 방향으로 배치할 별 장식 위치입니다.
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
        MediumLayoutPlacement.makeLayoutResult(
            mainStickers: mainStickers,
            subStickers: subStickers,
            decorationStickers: decorationStickers,
            previewWidth: previewWidth,
            previewHeight: previewHeight,
            mainStickerFrameSize: mainStickerFrameSize,
            subStickerFrameSize: subStickerFrameSize,
            decorationStickerFrameSize: decorationStickerFrameSize,
            mainGuideFrameSize: mainGuideFrameSize,
            optionIndex: optionIndex
        )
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
                    .frame(width: mainGuideFrameSize.width + 30, height: mainGuideFrameSize.height + 30)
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
