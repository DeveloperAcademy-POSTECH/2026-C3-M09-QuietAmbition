import SwiftUI

struct EditedCanvasSnapshot: View { //ImageRenderer로 최종 이미지 렌더링 할때 쓰는 View
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let placedStickers: [StickerItem] //배치된 스티커들
    let canvasSize: CGSize//캔버스 실제 크기
    let selectedLayoutIndex: Int //선택된 레이아웃 번호 0,1,2
    let decorationStyle: CanvasDecorationStyle
    let informationStyles: Set<CanvasDecorationStyle>
    let informationPositions: [CanvasDecorationStyle: CGPoint]
    let informationScales: [CanvasDecorationStyle: CGFloat]
    let selectedDate: Date
    var cornerRadius: CGFloat = 15
    var showsBorder: Bool = true

    var body: some View {
        ZStack {
            Color.black //배경 이미지 없을 때 검은색
            backgroundImage
            CanvasDecorationLayer(
                style: decorationStyle,
                canvasSize: canvasSize,
                mainStickerItem: mainStickerItem,
                cityName: backgroundState.locationName,
                placedStickers: placedStickers,
                selectedDate: selectedDate
            )
            // 변경 후
            ForEach(placedStickers.reversed()) { item in //palcedStickers 배열을 뒤집어서 반복. 배열 앞에 있는 스티커가 화면 위에 쌓이도록 한다.

                Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke)
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: EditorCanvasMetrics.stickerSize(for: canvasSize) * item.scale,
                        height: EditorCanvasMetrics.stickerSize(for: canvasSize) * item.scale
                    )
                    .rotationEffect(item.rotation)
                    .position(item.position)
            }

            ForEach(Array(informationStyles).sorted { $0.title < $1.title }, id: \.self) { style in
                CanvasDecorationLayer(
                    style: style,
                    canvasSize: canvasSize,
                    mainStickerItem: mainStickerItem,
                    cityName: backgroundState.locationName,
                    placedStickers: placedStickers,
                    selectedDate: selectedDate,
                    informationPosition: .constant(
                        informationPositions[style] ?? defaultInformationPosition(for: style)
                    ),
                    informationScale: .constant(informationScales[style] ?? 1)
                )
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius)) //화면 밖으로 안 삐져나오게 하려고 함.
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: 5)
            }
        }
    }

    private var mainStickerItem: StickerItem? {
        placedStickers.first { $0.sticker.category == .main } ?? placedStickers.first
    }

    private func defaultInformationPosition(for style: CanvasDecorationStyle) -> CGPoint {
        style == .cityText ? CGPoint(x: 0.5, y: 0.86) : CGPoint(x: 0.5, y: 0.5)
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
            .frame(width: canvasSize.width, height: canvasSize.height)
            .clipped()
    }
}
