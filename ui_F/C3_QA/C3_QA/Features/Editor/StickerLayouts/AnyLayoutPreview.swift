import SwiftUI

// MARK: - AnyLayoutPreview
//
// "레이아웃 선택" 화면(LayoutSelect)의 메인 미리보기 / 하단 썸네일에서 쓰는 View
// 실제 편집 화면(EditView)에 들어가지 않고도, 배경 사진 + 스티커가 어떻게 배치될지 보여준다.
//   - 1~3장 / 7~9장 -> defaultLayoutPreview (편집 화면과 동일한 EditorLayoutCalculator 재사용)
//   - 4~6장         -> mediumLayoutPreview (MediumLayoutPlacement의 카테고리별 고정 프레임 방식)

struct AnyLayoutPreview: View {
    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let optionIndex: Int
    let previewWidth: CGFloat
    var cornerRadius: CGFloat = 16
    var showsBorder: Bool = true

    // MARK: 미리보기 크기 계산
    // 배경 사진 비율(3:4, 4:3, 9:16, 16:9)에 맞춰 세로 길이를 정하고, 그 크기를 캔버스 크기로 쓴다.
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

    // 1~3장/7~9장 구간에서 쓰는, 편집 화면과 동일한 배치 계산 결과
    private var placedStickers: [StickerItem] {
        EditorLayoutCalculator.makeStickerItems(
            stickers: stickers,
            canvasSize: canvasSize,
            selectedLayoutIndex: optionIndex
        )
    }

    // MARK: body - 스티커 개수에 따라 두 미리보기 중 하나를 고르기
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

    // MARK: 1~3장 / 7~9장용 미리보기
    // EditorLayoutCalculator가 계산해준 placedStickers를 그대로 그린다.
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

    // MARK: 4~6장(Medium)용 미리보기
    // main 스티커 1개(있으면) + sub 여러 개 + decoration 여러 개를 MediumLayoutPlacement가
    // 계산해준 좌표에 맞춰 각각 그린다. 세 카테고리가 서로 다른 고정 프레임 크기를 쓰낟.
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

    // MARK: Medium 레이아웃 전용 고정 프레임 크기 + 카테고리 분류
    // previewWidth/Height 비율로 잡혀 있어 미리보기 크기가 바뀌어도 비율은 유지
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

    // MARK: 공용 헬퍼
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
