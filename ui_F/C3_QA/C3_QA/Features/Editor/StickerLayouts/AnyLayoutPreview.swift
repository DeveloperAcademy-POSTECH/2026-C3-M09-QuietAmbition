import SwiftUI

// MARK: - AnyLayoutPreview
//
// "레이아웃 선택" 화면(LayoutSelect)의 메인 미리보기 / 하단 썸네일에서 쓰는 View
// 실제 편집 화면(EditView)에 들어가지 않고도, 배경 사진 + 스티커가 어떻게 배치될지 보여준다.
//   - 1~3장 / 7~9장 -> defaultLayoutPreview
//   - 4~6장         -> LayoutOptionPreview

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

    // MARK: body
    // 4~6장은 전용 최종 뷰를 사용하고, 나머지는 기본 미리보기를 사용합니다.
    @ViewBuilder
    var body: some View {
        if (4...6).contains(stickers.count) {
            LayoutOptionPreview(
                backgroundState: backgroundState,
                stickers: stickers,
                optionIndex: optionIndex,
                previewWidth: previewWidth,
                cornerRadius: cornerRadius,
                showsBorder: showsBorder
            )
        } else {
            defaultLayoutPreview
                .frame(width: previewWidth, height: previewHeight)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                .overlay {
                    if showsBorder {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.white, lineWidth: previewWidth > 100 ? 5 : 2)
                    }
                }
        }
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
