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
        let parts = backgroundState.ratio
            .split(separator: ":")
            .compactMap { Double($0) }

        guard parts.count == 2, parts[0] != 0 else {
            return previewWidth
        }

        return previewWidth * CGFloat(parts[1] / parts[0])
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
        ZStack {
            Color.black
            backgroundImage
            decorations

            ForEach(placedStickers.reversed()) { item in
                Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke)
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
        .frame(width: previewWidth, height: previewHeight)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: previewWidth > 100 ? 5 : 2)
            }
        }
    }

    @ViewBuilder
    private var backgroundImage: some View {
        if let imageData = backgroundState.imageData,
           let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: previewWidth, height: previewHeight)
        }
    }

    @ViewBuilder
    private var decorations: some View {
        if stickers.count <= 3 && optionIndex == 0 {
            let result = SmallLayoutPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: optionIndex
            )

            ForEach(result.decorations.indices, id: \.self) { index in
                let decoration = result.decorations[index]
                if decoration.shape == .star {
                    Image(systemName: "star.fill")
                        .resizable()
                        .frame(width: decoration.size, height: decoration.size)
                        .foregroundColor(decoration.color)
                        .rotationEffect(decoration.rotation)
                        .position(decoration.position)
                } else {
                    Circle()
                        .fill(decoration.color)
                        .frame(width: decoration.size, height: decoration.size)
                        .position(decoration.position)
                }
            }
        }
    }
}
