import SwiftUI
import UniformTypeIdentifiers

struct StickerDropDelegate: DropDelegate {
    let item: Int //현재 스티커의 인덱스 번호
    @Binding var placedStickers: [StickerItem] //전체 스티커 배열
    @Binding var draggingItem: Int? //지금 드래그 중인 스티커 인덱스

    func performDrop(info: DropInfo) -> Bool { //드래그 완전히 끝났을 때
        draggingItem = nil //드래그 끝났으니 nil로 초기화
        return true //드롭 성공
    }

    func dropEntered(info: DropInfo) { //드래그 하다가 다른 스티커 위로 올라갔을 때
        guard let dragging = draggingItem, //드래그 중인 게 없거나, 자기 자신 위에 올라간거면 무시
              dragging != item else {
            return
        }

        withAnimation {
            placedStickers.move(//// dragging번째 스티커를
                fromOffsets: IndexSet(integer: dragging),
                toOffset: item > dragging ? item + 1 : item // item 위치로 이동
            )
            draggingItem = item // 이동했으니 드래그 인덱스 업데이트
        }
    }
}
