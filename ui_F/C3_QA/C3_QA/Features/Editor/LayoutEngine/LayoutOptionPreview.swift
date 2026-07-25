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
        CGSize(width: previewWidth * 0.58, height: previewHeight * 0.5)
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
        CGSize(width: previewWidth * 0.32, height: previewHeight * 0.3)
    }

    // 장식성 소품
    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.15, height: previewHeight * 0.15)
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

            ForEach(Array(decorationStickers.prefix(layout.decoration.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                    .rotationEffect(layout.decoration[index].rotation)
                    .position(layout.decoration[index].position)
            }

            ForEach(Array(subStickers.prefix(layout.sub.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                    .rotationEffect(layout.sub[index].rotation)
                    .position(layout.sub[index].position)
            }

            if let mainSticker = mainStickers.first,
               let mainPlacement = layout.main {
                Image(uiImage: stickerImage(for: mainSticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                    .rotationEffect(mainPlacement.rotation)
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
