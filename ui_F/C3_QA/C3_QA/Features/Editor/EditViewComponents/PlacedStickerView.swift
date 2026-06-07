import SwiftUI

enum EditorCanvasMetrics {
    static func stickerSize(for canvasSize: CGSize) -> CGFloat {
        canvasSize.width * 0.3
    }
}

struct PlacedStickerView: View {
    let item: StickerItem //View가 표시할 스티커
    @Binding var placedStickers: [StickerItem] //전체 스티커 배열
    @Binding var selectedStickerID: UUID? //선택된 스티커 ID
    @GestureState private var dragOffset: CGSize = .zero //드래그 중 이동거리
    @GestureState private var magnification: CGFloat = 1.0 //크기 배율
    @GestureState private var rotationAngle: Angle = .zero //회전 중 각도
    var canvasSize: CGSize
    var onWillChange: () -> Void

    var body: some View {
        Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke) //테두리 on이면 테두리 있는 이미지, off면 테두리 없는 이미지
            .resizable()
            .scaledToFit()
            .frame(
                width: EditorCanvasMetrics.stickerSize(for: canvasSize),
                height: EditorCanvasMetrics.stickerSize(for: canvasSize)
            ) //캔버스 너비의 30% 크기
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(selectedStickerID == item.id ? Color.blue : Color.clear, lineWidth: 3)
            ) //선택된 스티커면 파란 테두리, 아니면 투명
            .scaleEffect(item.scale * magnification) //저장된 크기  * 핀치 중 배율
            .rotationEffect(item.rotation + rotationAngle) // 저장된 회전 + 회전 중 각도
            .position(
                x: item.position.x + dragOffset.width,
                y: item.position.y + dragOffset.height
            )// 저장된 위치 + 드래그 중 이동 거리
            .onTapGesture {
                onWillChange() //변경 전 hitstory wjwkd
                selectedStickerID = item.id // 이 스티커를 선택 상태로
                if let index = placedStickers.firstIndex(where: { $0.id == item.id }) {  // 전체 배열에서 이 스티커 찾아서
                    placedStickers[index].sticker.isStroke.toggle()  // 테두리 on/off 토글
                }
            }
        //드래그
            .gesture(
                DragGesture()
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation // 드래그 중: dragOffset을 실시간으로 업데이트
                    }
                    .onEnded { value in
                        if let index = placedStickers.firstIndex(where: { $0.id == item.id }) {
                            onWillChange() // history 저장
                            placedStickers[index].position.x += value.translation.width // 드래그 끝: x 위치 저장
                            placedStickers[index].position.y += value.translation.height  // 드래그 끝: y 위치 저장
                        }
                    }
                
                //핀치
                    .simultaneously(with: //동시에 제스처 인식
                        MagnificationGesture()
                            .updating($magnification) { value, state, _ in
                                state = value // 핀치 중: magnification 실시간 업데이트
                            }
                            .onEnded { value in
                                if let index = placedStickers.firstIndex(where: { $0.id == item.id }) {
                                    onWillChange() // history 저장
                                    placedStickers[index].scale *= value // 핀치 끝: 크기 저장
                                }
                            }
                    )
                //회전
                    .simultaneously(with: //동시에 제스처 인식
                        RotationGesture()
                            .updating($rotationAngle) { value, state, _ in
                                state = value  // 회전 중: rotationAngle 실시간 업데이트
                            }
                            .onEnded { value in
                                if let index = placedStickers.firstIndex(where: { $0.id == item.id }) {
                                    onWillChange() // history 저장
                                    placedStickers[index].rotation += value  // 회전 끝: 각도 저장
                                }
                            }
                    )
            )
    }
}
