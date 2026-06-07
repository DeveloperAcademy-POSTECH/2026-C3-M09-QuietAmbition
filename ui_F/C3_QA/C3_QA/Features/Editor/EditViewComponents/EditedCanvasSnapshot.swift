import SwiftUI

struct EditedCanvasSnapshot: View { //ImageRenderer로 최종 이미지 렌더링 할때 쓰는 View
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let placedStickers: [StickerItem] //배치된 스티커들
    let canvasSize: CGSize//캔버스 실제 크기
    let selectedLayoutIndex: Int //선택된 레이아웃 번호 0,1,2

    var body: some View {
        ZStack {
            Color.black //배경 이미지 없을 때 검은색

            if let imageData = backgroundState.imageData, //배경 이미지 있으면 표시
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: canvasSize.width, height: canvasSize.height)
            }

            if placedStickers.count <= 3 && selectedLayoutIndex == 0 { //1-3장이고 optionIndex 0일때만 별과 도트를 표시한다.
                let result = SmallLayoutPlacement.placements(
                    for: placedStickers.map { $0.sticker },
                    canvasSize: canvasSize,
                    optionIndex: selectedLayoutIndex
                )

                ForEach(result.decorations.indices, id: \.self) { index in //decorations 배열을 하나씩 꺼낸다.
                    let decoration = result.decorations[index] //배열 길이만큼 반복해서 별과 도트를 하나씩 그리낟.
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
        .clipShape(RoundedRectangle(cornerRadius: 15)) //화면 밖으로 안 삐져나오게 하려고 함.
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.white, lineWidth: 5)
        )
    }
}
