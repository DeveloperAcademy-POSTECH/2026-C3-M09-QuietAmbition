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
        //터치 영역 지정
            .contentShape(Rectangle())
            .allowsHitTesting(selectedStickerID == item.id)
//            .onTapGesture {
//                guard selectedStickerID == nil || selectedStickerID == item.id else { return }
//                //이미 선택된 상태면 테두리 토글
//                if selectedStickerID == item.id{
//                    onWillChange() //변경 전 hitstory wjwkd
//                    selectedStickerID = item.id // 이 스티커를 선택 상태로
//                    if let index = placedStickers.firstIndex(where: { $0.id == item.id }) {  // 전체 배열에서 이 스티커 찾아서
//                        placedStickers[index].sticker.isStroke.toggle()  // 테두리 on/off 토글
//                    }
//                }
//                else{
//                    //선택 안 된 상태면 선택만
//                    selectedStickerID = item.id
//                }
//            }
        //드래그
            .gesture(
                DragGesture()
                    .updating($dragOffset) { value, state, _ in
                        guard selectedStickerID == item.id else { return }
                        state = value.translation // 드래그 중: dragOffset을 실시간으로 업데이트. value: 현재 드래그 정보, state: dragOffset에 넣을 임시 값, _ 사용하지 않는 제스처 상태 정보, 드래그를 시작한 위치부터 현재 손가락 위치까지 이동한 거리를 임시로 저장
                    }
                    .onEnded { value in //손가락을 화면에서 뗐을 때 한번 실행된다.
                        guard selectedStickerID == item.id else { return } //현재 선택된 스티커만 움직이게한다. 다른 스티커라면 종료

                        if let index = placedStickers.firstIndex(where: { $0.id == item.id }) { //placedStickers 배열에서 지금 움직인 스티커 위치 찾기
                            onWillChange() //좌표 바꾸기 전에 현재 상태 Undo 기록에 저장

                            let newX = placedStickers[index].position.x + value.translation.width //기존 X 좌표에 가로 이동 거리를 더해 새로운 X 좌표를 계산
                            let newY = placedStickers[index].position.y + value.translation.height //기존 Y 좌표에 세로 이동 거리를 더해 새로운 Y 좌표를 계산

                            placedStickers[index].position.x = min(
                                max(newX, 0), //좌표가 캔버스 사이즈 밖으로 안나가도록 함
                                canvasSize.width
                            )

                            placedStickers[index].position.y = min(
                                max(newY, 0), //좌표가 캔버스 사이즈 밖으로 안나가도록 함
                                canvasSize.height
                            )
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

//#Preview {
//    NavigationStack {
//        EditView(
//            path: .constant([]),
//            backgroundState: BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero), //.constant를 쓰는 이유 -> Preview에서는 실제로 바인딩할 부모뷰가 없어서 .constant()로 임시 바인딩을 만들어서 넘겨준다. .constant는 Binding타입인데 읽기 전용이다.
//            stickers: [], editedLayoutState: <#EditedLayoutState?#>,
//            diaryText: "",
//            selectedLayoutIndex: 0,
//            placedStickers: .constant(nil)
//        )
//    }
//}
