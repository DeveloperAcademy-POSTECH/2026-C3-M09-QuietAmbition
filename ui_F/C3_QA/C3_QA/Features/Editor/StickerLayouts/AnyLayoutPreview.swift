//
//  AnyLayoutPreview.swift
//  C3_QA
//

import SwiftUI

// 편집 화면과 같은 계산 결과를 미리 보여주는 View
struct AnyLayoutPreview: View {
    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let optionIndex: Int
    let previewWidth: CGFloat
    var cornerRadius: CGFloat = 16
    var showsBorder: Bool = true

    private var previewHeight: CGFloat {
        switch backgroundState.ratio {
        case "3:4":  return previewWidth * 420 / 326
        case "4:3":  return previewWidth * 244 / 326
        case "9:16": return previewWidth * 580 / 326
        case "16:9": return previewWidth * 184 / 326
        default:     return previewWidth
        }
    }

    private var canvasSize: CGSize {
        CGSize(width: previewWidth, height: previewHeight)
    }

    private var placedStickers: [StickerItem] {
        EditorLayoutCalculator.makeStickerItems(
            stickers: stickers,
            canvasSize: canvasSize,
            selectedLayoutIndex: optionIndex
        )
    }

    var body: some View {
        Group {
            if usesMediumLayoutPreview {
                mediumLayoutPreview
            } else {
                defaultLayoutPreview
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

    private var usesMediumLayoutPreview: Bool {
        stickers.count >= 4 && stickers.count <= 6
    }

    private var defaultLayoutPreview: some View {
        ZStack {
            Color.black
            backgroundImage

            ForEach(placedStickers.reversed()) { item in
                Image(uiImage: stickerImage(for: item.sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: EditorCanvasMetrics.stickerSize(for: canvasSize),
                        height: EditorCanvasMetrics.stickerSize(for: canvasSize)
                    )
                    .scaleEffect(item.scale)
                    .rotationEffect(item.rotation)
                    .position(item.position)
            }
        }
    }

    private var mediumLayoutPreview: some View {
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
            
            ForEach(Array(decorationStickers.prefix(mediumLayout.decoration.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                    .rotationEffect(mediumLayout.decoration[index].rotation)
                    .position(mediumLayout.decoration[index].position)
            }

            ForEach(Array(subStickers.prefix(mediumLayout.sub.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                    .rotationEffect(mediumLayout.sub[index].rotation)
                    .position(mediumLayout.sub[index].position)
            }

            if let mainSticker = mainStickers.first,
               let mainPlacement = mediumLayout.main {
                Image(uiImage: stickerImage(for: mainSticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                    .rotationEffect(mainPlacement.rotation)
                    .position(mainPlacement.position)
            }
        }
    }

    private var mainStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.58, height: previewHeight * 0.5)
    }

    private var mainGuideFrameSize: CGSize {
        CGSize(
            width: mainStickerFrameSize.width + 20,
            height: mainStickerFrameSize.height + 20
        )
    }

    private var subStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.32, height: previewHeight * 0.3)
    }

    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.15, height: previewHeight * 0.15)
    }

    private var mainStickers: [Sticker] {
        stickers.filter { $0.category == .main }
    }

    private var subStickers: [Sticker] {
        stickers.filter { $0.category == .sub }
    }

    private var decorationStickers: [Sticker] {
        stickers.filter { $0.category == .decoration }
    }

    private var mediumLayout: LayoutPreviewResult {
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

    private func scaledOffset(_ offset: CGSize) -> CGSize {
        let scale = previewWidth / 326
        return CGSize(width: offset.width * scale, height: offset.height * scale)
    }

    private func stickerImage(for sticker: Sticker) -> UIImage {
        sticker.isStroke ? sticker.imageWithStroke : sticker.imageWithoutStroke
    }

    @ViewBuilder
    private var backgroundImage: some View {
        if let imageData = backgroundState.imageData,
           let uiImage = UIImage(data: imageData) {
            backgroundPhoto(uiImage)
        }
    }

    private func backgroundPhoto(_ uiImage: UIImage) -> some View {
        Image(uiImage: uiImage)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: previewWidth, height: previewHeight)
            .clipped()
    }
}
