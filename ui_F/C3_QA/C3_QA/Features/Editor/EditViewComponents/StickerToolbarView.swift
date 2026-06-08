import SwiftUI
import UniformTypeIdentifiers

struct StickerToolbarView: View { //스티커 목록 화면
    @Binding var placedStickers: [StickerItem] //전체 스티커 배열
    @Binding var selectedStickerID: UUID? //선택된 스티커 ID
    @Binding var draggingItem: Int? //드래그 중인 스티커 인덱스
    @Binding var scrollOffset: CGFloat //스크롤 위치
    let onWillChange: () -> Void //변경 직전 실행한 함수

    var body: some View {
        VStack(spacing: 12) {
            //가로 스크롤
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {  // 스티커 썸네일들 가로로 나열
                    ForEach(placedStickers.indices, id: \.self) { index in
                        stickerThumbnail(at: index)  // 각 스티커 썸네일 그리기
                    }
                }
                .padding(.horizontal)
                .background(
                    GeometryReader { geometry in //실제 크기 계산
                        Color.clear.preference(
                            key: ScrollOffsetKey.self, // 스크롤 위치 추적
                            value: -geometry.frame(in: .named("scroll")).minX
                        )
                    }
                )
            }
            .coordinateSpace(name: "scroll")
            .onPreferenceChange(ScrollOffsetKey.self) {
                scrollOffset = $0 // 스크롤 위치 저장
            }

            scrollIndicator //하단 스크롤바
                .frame(height: 3)
                .padding(.horizontal)
        }
    }

    private func stickerThumbnail(at index: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: placedStickers[index].sticker.imageWithoutStroke)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .background(Color.gray)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(
                            selectedStickerID == placedStickers[index].id ? Color.blue : Color.clear, //선택된 스티커면 파란 테두리 아니라면 투명 테두리
                            lineWidth: 3
                        )
                )

            if placedStickers[index].sticker.isStroke {
                Image(systemName: "circle.fill") //테두리 on이면 뱃지표시
                    .font(.system(size: 10))
                    .foregroundColor(.white)
                    .padding(4)
            }
        }
        .onTapGesture {
            //guard selectedStickerID == nil || selectedStickerID == placedStickers[index].id else { return }
            if selectedStickerID == placedStickers[index].id {
                // 이미 선택된 상태면 테두리 토글
                onWillChange()
                placedStickers[index].sticker.isStroke.toggle()
            } else {
                // 선택 안 된 상태면 선택만
                selectedStickerID = placedStickers[index].id
            }
        }
        .onDrag {
            onWillChange()
            draggingItem = index // 드래그 중인 인덱스 저장
            return NSItemProvider(object: "\(index)" as NSString) // 드래그 데이터 전달
        } preview: {
            Color.clear
                .frame(width: 1, height: 1)
        }
        .onDrop(  // 드롭 이벤트 처리
            of: [.text],
            delegate: StickerDropDelegate(
                item: index,
                placedStickers: $placedStickers,
                draggingItem: $draggingItem
            )
        )
        .contextMenu {
            Button(role: .destructive) {
                onWillChange()
                let stickerID = placedStickers[index].id
                if selectedStickerID == stickerID {
                    selectedStickerID = nil
                }
                placedStickers.removeAll { $0.id == stickerID } // 스티커 삭제
            } label: {
                Label("삭제", systemImage: "trash")
            }
        }
    }

    //스크롤 바
    private var scrollIndicator: some View {
        GeometryReader { geometry in
            let contentWidth = CGFloat(placedStickers.count) * 92 + 32  // 전체 콘텐츠 너비
            let viewWidth = geometry.size.width
            let barWidth = max(40, viewWidth * viewWidth / contentWidth) // 스크롤바 너비 계산
            let maxOffset = viewWidth - barWidth
            let ratio = contentWidth > viewWidth ? scrollOffset / (contentWidth - viewWidth) : 0 // 스크롤 비율
            let barOffset = maxOffset * min(max(ratio, 0), 1) // 스크롤바 위치

            ZStack(alignment: .leading) {
                Capsule() // 회색 배경 바
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 3)

                Capsule() // 흰색 스크롤바
                    .fill(Color.white)
                    .frame(width: barWidth, height: 3)
                    .offset(x: barOffset)
            }
        }
    }
}

//자식 View가 부모 View한테 값을 전달 : PreferenceKey
private struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0 // 기본값 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue() // 새로운 값으로 업데이트
    }
}
