import SwiftUI

struct EditedCanvasSnapshot: View { //ImageRenderer로 최종 이미지 렌더링 할때 쓰는 View
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let placedStickers: [StickerItem] //배치된 스티커들
    let canvasSize: CGSize//캔버스 실제 크기
    let selectedLayoutIndex: Int //선택된 레이아웃 번호 0,1,2
    let decorationStyle: CanvasDecorationStyle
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

            ForEach(placedStickers.reversed()) { item in //palcedStickers 배열을 뒤집어서 반복. 배열 앞에 있는 스티커가 화면 위에 쌓이도록 한다.
                Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke)// 테두리 on/off에 따라 이미지 선택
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
