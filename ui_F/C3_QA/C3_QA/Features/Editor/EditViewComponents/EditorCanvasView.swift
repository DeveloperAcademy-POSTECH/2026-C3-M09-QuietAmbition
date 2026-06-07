import SwiftUI

struct EditorCanvasView: View { //배경과 편집중인 스티커
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let stickers: [Sticker] //원본 스티커 배열
    let selectedLayoutIndex: Int //선택된 레이아웃 번호
    @Binding var placedStickers: [StickerItem] //캔버스에 배치된 스티커
    @Binding var selectedStickerID: UUID?// 선택된 스티커 ID
    @Binding var canvasSize: CGSize //캔버스 실제 크기
    let onStickerWillChange: () -> Void //스티커 변경 직전에 호출할 함수

    var body: some View {
        GeometryReader { geometry in //실제 크기 측정
            ZStack {
                backgroundImage(size: geometry.size) //배경 이미지
                decorations // 별/도트 장식

                ForEach(placedStickers.reversed()) { item in
                    PlacedStickerView(
                        item: item,
                        placedStickers: $placedStickers,
                        selectedStickerID: $selectedStickerID,
                        canvasSize: canvasSize,
                        onWillChange: onStickerWillChange
                    )
                }
            }
            .onChange(of: geometry.size) { newSize in //크기 바뀌면 저장
                canvasSize = newSize
            }
            .onAppear { //처음 나타날 때 저장
                canvasSize = geometry.size
            }
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.white, lineWidth: 5)
            )
        }
    }

    @ViewBuilder //조건에 따라 View를 반환하거나 안해도 됨
    private func backgroundImage(size: CGSize) -> some View { //배경 이미지가 있을때만 보여주는 함수
        if let imageData = backgroundState.imageData, //if let은 값이 있으면 꺼내서 쓰기, 없으면 무시
           let uiImage = UIImage(data: imageData) { //imageData를 실제 이미지로 변환 -> 배경 이미지가 있고, ㅂ ㅕㄴ환도 성공했을 때만 실행ㄴ한다.
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size.width, height: size.height)
        }
    }

    @ViewBuilder
    private var decorations: some View { //별과 도트를 그린다.
        if placedStickers.count <= 3 && selectedLayoutIndex == 0 {
            let result = SmallLayoutPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: selectedLayoutIndex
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
