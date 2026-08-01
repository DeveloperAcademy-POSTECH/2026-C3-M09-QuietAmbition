import SwiftUI

struct EditorCanvasView: View { //배경과 편집중인 스티커
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let stickers: [Sticker] //원본 스티커 배열
    let selectedLayoutIndex: Int //선택된 레이아웃 번호
    let decorationStyle: CanvasDecorationStyle
    let informationStyles: Set<CanvasDecorationStyle>
    @Binding var informationPositions: [CanvasDecorationStyle: CGPoint]
    @Binding var informationScales: [CanvasDecorationStyle: CGFloat]
    let selectedDate: Date
    @Binding var placedStickers: [StickerItem] //캔버스에 배치된 스티커
    @Binding var selectedStickerID: UUID?// 선택된 스티커 ID
    @Binding var canvasSize: CGSize //캔버스 실제 크기
    let onStickerWillChange: () -> Void //스티커 변경 직전에 호출할 함수

    var body: some View {
        GeometryReader { geometry in //실제 크기 측정
            ZStack {
                backgroundImage(size: geometry.size) //배경 이미지
                CanvasDecorationLayer(
                    style: decorationStyle,
                    canvasSize: geometry.size,
                    mainStickerItem: mainStickerItem,
                    cityName: backgroundState.locationName,
                    placedStickers: placedStickers,
                    selectedDate: selectedDate
                )
                ForEach(placedStickers.reversed()) { item in
                    PlacedStickerView(
                        item: item,
                        placedStickers: $placedStickers,
                        selectedStickerID: $selectedStickerID,
                        canvasSize: canvasSize,
                        onWillChange: onStickerWillChange
                    )
                }

                ForEach(Array(informationStyles).sorted { $0.title < $1.title }, id: \.self) { style in
                    CanvasDecorationLayer(
                        style: style,
                        canvasSize: geometry.size,
                        mainStickerItem: mainStickerItem,
                        cityName: backgroundState.locationName,
                        placedStickers: placedStickers,
                        selectedDate: selectedDate,
                        informationPosition: informationPositionBinding(for: style),
                        informationScale: informationScaleBinding(for: style)
                    )
                }
            }
            .coordinateSpace(name: "editorCanvas")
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
            backgroundPhoto(uiImage, size: size)
        }
    }

    private func backgroundPhoto(_ uiImage: UIImage, size: CGSize) -> some View {
        Image(uiImage: uiImage)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size.width, height: size.height)
            .clipped()
    }

    private var mainStickerItem: StickerItem? {
        placedStickers.first { $0.sticker.category == .main } ?? placedStickers.first
    }

    private func informationPositionBinding(for style: CanvasDecorationStyle) -> Binding<CGPoint> {
        Binding(
            get: {
                informationPositions[style] ?? defaultInformationPosition(for: style)
            },
            set: { newPosition in
                informationPositions[style] = newPosition
            }
        )
    }

    private func defaultInformationPosition(for style: CanvasDecorationStyle) -> CGPoint {
        style == .cityText ? CGPoint(x: 0.5, y: 0.86) : CGPoint(x: 0.5, y: 0.5)
    }

    private func informationScaleBinding(for style: CanvasDecorationStyle) -> Binding<CGFloat> {
        Binding(
            get: { informationScales[style] ?? 1 },
            set: { informationScales[style] = $0 }
        )
    }
}
