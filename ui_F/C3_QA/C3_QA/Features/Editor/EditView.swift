//
//  ContentView.swift
//  EditView
//
//  Created by yunseo on 5/30/26.
//

import SwiftUI
import UniformTypeIdentifiers

enum DecorationShape {
    case star
    case dot
}

struct DecorationItem {
    let position: CGPoint
    let shape: DecorationShape
    let size: CGFloat
    let color: Color
    let rotation: Angle
}

struct SmallLayoutResult {
    let stickerPlacements: [SmallPlacementResult]
    let decorations: [DecorationItem]
}


struct StickerItem: Identifiable {
    let id: UUID = UUID()
    var sticker: Sticker
    var position: CGPoint = .zero
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
}

struct PlacedStickerView: View {
    let item: StickerItem
    @Binding var placedStickers: [StickerItem] //전체 스티커 목록
    @Binding var selectedStickerID: UUID? //선택된 스티커의 ID, 탭하면 값이 바뀌고, 선택된 스티커에 파란 테두리, UUID?는 ?는 아무것도 선택 안됐을 때 nil이 될 수 있다.
    @GestureState private var dragOffset: CGSize = .zero
    @GestureState private var magnification: CGFloat = 1.0
    @GestureState private var rotationAngle: Angle = .zero
    var canvasSize: CGSize
    var onChanged: () -> Void
    
    var body: some View {
        Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke)
            .resizable()
            .scaledToFit()
            .frame(width: canvasSize.width * 0.3, height: canvasSize.width * 0.3)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(selectedStickerID == item.id ? Color.blue : Color.clear, lineWidth: 3)
            )
            .scaleEffect(item.scale * magnification)
            .rotationEffect(item.rotation + rotationAngle)
            .position(
                x: item.position.x + dragOffset.width,
                y: item.position.y + dragOffset.height
            )
            .onTapGesture {
                selectedStickerID = item.id
                if let i = placedStickers.firstIndex(where: { $0.id == item.id }) {
                    placedStickers[i].sticker.isStroke.toggle() // 테두리 토글
                }
            }
            .gesture(
                DragGesture() //손가락으로 끌 때 감지
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in //드래그가 끝났을 때 실행
                        if let i = placedStickers.firstIndex(where: { $0.id == item.id }) { //전체 스티커 배열에서 내 스티커가 몇번째인지 찾는거
                            placedStickers[i].position.x += value.translation.width //드래그 한 만큼 스티커 x 위치를 옮긴다.
                            placedStickers[i].position.y += value.translation.height //드래그 한 만큼 스티커 y 위치를 옮긴다.
                        }
                        onChanged()
                    }
                    .simultaneously(with:
                        MagnificationGesture()
                            .updating($magnification) { value, state, _ in
                                state = value
                            }
                            .onEnded { value in
                                if let i = placedStickers.firstIndex(where: { $0.id == item.id }) {
                                    placedStickers[i].scale *= value
                                }
                                onChanged()
                            }
                    )
                    .simultaneously(with:
                        RotationGesture()
                            .updating($rotationAngle) { value, state, _ in
                                state = value
                            }
                            .onEnded { value in
                                if let i = placedStickers.firstIndex(where: { $0.id == item.id }) {
                                    placedStickers[i].rotation += value
                                }
                                onChanged()
                            }
                    )
            )
    }
}

struct EditView: View {
    @Binding var backgroundState: BackgroundImageState
    @Binding var stickers: [Sticker]
    var diaryText: String
    var selectedLayoutIndex: Int

    @State var selectedStickerID: UUID? = nil
    @State var draggingItem: Int? = nil
    @State var scrollOffset: CGFloat = 0
    @State var placedStickers: [StickerItem] = []
    @State var showTip: Bool = false
    @State var undohistory: [[StickerItem]] = []
    @State var redoHistory: [[StickerItem]] = []
    @State var canvasGeoSize: CGSize = .zero
    @Environment(\.dismiss) private var dismiss

    var canvasAspectRatio: CGFloat {
        let parts = backgroundState.ratio.split(separator: ":").compactMap { Double($0) }
        guard parts.count == 2, parts[1] != 0 else { return 1 }
        return CGFloat(parts[0] / parts[1])
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 16) {
                // 취소 / 완료
                HStack {
                    Button("취소") {
                        dismiss()
                    }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 3)
                        .background(Color.gray.opacity(0.4))
                        .cornerRadius(20)
                        .foregroundColor(.white)

                    Spacer()

                    NavigationLink {
                        DetailView(
                            backgroundState: backgroundState,
                            stickers: stickers,
                            selectedLayoutIndex: selectedLayoutIndex,
                            diaryText: diaryText,
                            finalImage: renderEditedImage()
                        )
                    } label: {
                        Text("완료")
                            .padding(.horizontal, 15)
                            .padding(.vertical, 3)
                            .background(Color.white)
                            .cornerRadius(20)
                            .foregroundColor(.black)
                    }
                }
                .padding(.top, 25)

                // 되돌리기 / 편집 / 물음표
                ZStack {
                    Text("편집")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .center)

                    HStack {
                        HStack(spacing: 16) {
                            Button(action: { undo() }) {
                                Image(systemName: "arrow.uturn.backward")
                            }
                            Button(action: { redo()}) {
                                Image(systemName: "arrow.uturn.forward")
                            }
                        }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.4))
                        .cornerRadius(20)

                        Spacer()

                        Button(action: { showTip = true }) {
                            Image(systemName: "questionmark")
                                .foregroundColor(.white)
                                .font(.system(size: 16))
                                .frame(width: 36, height: 36)
                                .background(Color.gray.opacity(0.4))
                                .clipShape(Circle())
                        }
                    }
                }

                // 중앙 캔버스
                GeometryReader { geo in //캔버스의 실제 크기를 알아내기 위한 컨테이너
                    ZStack {
                        //배경 이미지
                        if let imageData = backgroundState.imageData, //배경 이미지가 있을때만 보여주기. 없으면 검은 배경
                           let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: geo.size.width, height: geo.size.height)
                        }
                        // 별/도트 장식
                        if placedStickers.count <= 3 && selectedLayoutIndex == 0 {
                            let result = SmallLayoutPlacement.placements(for: stickers, canvasSize: canvasGeoSize, optionIndex: selectedLayoutIndex)
                            ForEach(result.decorations.indices, id: \.self) { i in
                                let deco = result.decorations[i]
                                if deco.shape == .star {
                                    Image(systemName: "star.fill")
                                        .resizable()
                                        .frame(width: deco.size, height: deco.size)
                                        .foregroundColor(deco.color)
                                        .rotationEffect(deco.rotation)
                                        .position(deco.position)
                                } else {
                                    Circle()
                                        .fill(deco.color)
                                        .frame(width: deco.size, height: deco.size)
                                        .position(deco.position)
                                }
                            }
                        }
                        
                        //스티커 (reversed: 배열 맨 앞이 화면 맨 위에 쌓임)
                        ForEach(placedStickers.reversed()) { item in
                            PlacedStickerView(
                                item: item,
                                placedStickers: $placedStickers,
                                selectedStickerID: $selectedStickerID,
                                canvasSize: canvasGeoSize, // 추가
                                onChanged: { saveHistory() }
                            )
                        }
                    }
                    .onChange(of: geo.size) { newSize in
                        canvasGeoSize = newSize
                    }
                    .onAppear { canvasGeoSize = geo.size }
                    
                    .clipShape(RoundedRectangle(cornerRadius: 15)) //캔버스 밖으로 스티커가 나오지 않도록 함.
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color.white, lineWidth: 5)
                    )
                }
                .aspectRatio(canvasAspectRatio, contentMode: .fit) //캔버스 비율을 포토픽커 선택 비율에 맞게 유지

                Spacer()

                Text("스티커를 눌러서 레이아웃을 변경해보세요.")
                    .font(.subheadline)
                    .foregroundColor(.gray)

                //하단 스티커 목록
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(placedStickers.indices, id: \.self) { index in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: placedStickers[index].sticker.imageWithoutStroke)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 80, height: 80)
                                    .background(Color.gray)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(selectedStickerID == placedStickers[index].id ? Color.blue : Color.clear, lineWidth: 3)
                                    )
                                
                                // 테두리 on일 때 뱃지 표시
                                if placedStickers[index].sticker.isStroke {
                                    Image(systemName: "circle.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white)
                                        .padding(4)
                                }
                            }
                            .onTapGesture {
                                selectedStickerID = placedStickers[index].id
                                placedStickers[index].sticker.isStroke.toggle() // 테두리 토글
                            }
                            .onDrag { //꾹 누르면 드래그
                                draggingItem = index //지금 드래그 중인 인덱스가 몇번째인지 저장
                                return NSItemProvider(object: "\(index)" as NSString) //인덱스 번호를 문자열로 담기
                            } preview: {
                                Color.clear
                                    .frame(width: 1, height: 1)
                            }
                            .onDrop(of: [.text], delegate: StickerDropDelegate(
                                item: index,
                                placedStickers: $placedStickers,
                                draggingItem: $draggingItem
                            ))
                            .contextMenu {
                                Button(role: .destructive) {
                                    saveHistory()
                                    if selectedStickerID == placedStickers[index].id {
                                        selectedStickerID = nil
                                    }
                                    placedStickers.removeAll { $0.id == placedStickers[index].id }
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                }
                            }
                        }                    }
                    .padding(.horizontal)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(key: ScrollOffsetKey.self,
                                value: -geo.frame(in: .named("scroll")).minX)
                        }
                    )
                }
                .coordinateSpace(name: "scroll") // ScrollView에 좌표 공간 지정
                .onPreferenceChange(ScrollOffsetKey.self) { scrollOffset = $0 }

                // 스크롤 바
                GeometryReader { barGeo in
                    let contentWidth = CGFloat(placedStickers.count) * 92 + 32
                    let viewWidth = barGeo.size.width
                    let barWidth = max(40, viewWidth * viewWidth / contentWidth)
                    let maxOffset = viewWidth - barWidth
                    let ratio = contentWidth > viewWidth ? scrollOffset / (contentWidth - viewWidth) : 0
                    let barOffset = maxOffset * min(max(ratio, 0), 1)

                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.gray.opacity(0.3)).frame(height: 3)
                        Capsule().fill(Color.white)
                            .frame(width: barWidth, height: 3)
                            .offset(x: barOffset)
                    }
                }
                .frame(height: 3)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.horizontal)
            .foregroundColor(.white)
            .ignoresSafeArea(edges: .top)
            
            //TipView 연결
            if showTip{
                TipView(isPresented: $showTip)
                    .ignoresSafeArea()
            }

        }
        .onChange(of: canvasGeoSize) { newSize in
            guard newSize != .zero else { return }
            applyLayout(canvasSize: newSize)
        }
        .onAppear {
            guard canvasGeoSize != .zero else { return }
            applyLayout(canvasSize: canvasGeoSize)
        }
        .navigationBarBackButtonHidden(true)
        .statusBarHidden(true)
    }

    // 현재 상태를 history에 저장
    func saveHistory() {
        undohistory.append(placedStickers)
        redoHistory = []
        if undohistory.count > 20 {
            undohistory.removeFirst()
        }
    }

    // 마지막 저장 상태로 되돌리기
    func undo() {
        guard !undohistory.isEmpty else { return }
        redoHistory.append(placedStickers)
        placedStickers = undohistory.removeLast()
    }
    
    func redo() {
        guard !redoHistory.isEmpty else { return }
        undohistory.append(placedStickers)
        placedStickers = redoHistory.removeLast()
    }
    
    func applyLayout(canvasSize: CGSize) {
        let mainStickers = stickers.filter { $0.category == .main }
        let subStickers = stickers.filter { $0.category == .sub }
        let decoStickers = stickers.filter { $0.category == .decoration }
        let ordered = mainStickers + subStickers + decoStickers

        let cx = canvasSize.width / 2
        let cy = canvasSize.height / 2
        let w = canvasSize.width
        let h = canvasSize.height

        if stickers.count <= 3 {
            let result = SmallLayoutPlacement.placements(for: stickers, canvasSize: canvasSize, optionIndex: selectedLayoutIndex)
            let placements = result.stickerPlacements
            placedStickers = stickers.enumerated().map { index, sticker in
                StickerItem(
                    sticker: sticker,
                    position: index < placements.count ? placements[index].position : CGPoint(x: cx, y: cy),
                    scale: index < placements.count ? placements[index].scale : 1.0,
                    rotation: index < placements.count ? placements[index].rotation : .zero
                )
            }
        } else if stickers.count <= 6 {
            let positions: [CGPoint]
            switch selectedLayoutIndex {
            case 0:
                positions = [
                    CGPoint(x: cx, y: cy),
                    CGPoint(x: cx - w * 0.18, y: cy + h * 0.16),
                    CGPoint(x: cx + w * 0.20, y: cy - h * 0.10),
                    CGPoint(x: cx - w * 0.20, y: cy - h * 0.18),
                    CGPoint(x: cx + w * 0.16, y: cy + h * 0.18),
                    CGPoint(x: cx, y: cy - h * 0.24)
                ]
            case 1:
                positions = [
                    CGPoint(x: cx, y: cy),
                    CGPoint(x: cx - w * 0.24, y: cy + h * 0.22),
                    CGPoint(x: cx + w * 0.24, y: cy - h * 0.18),
                    CGPoint(x: cx - w * 0.28, y: cy - h * 0.08),
                    CGPoint(x: cx + w * 0.26, y: cy + h * 0.10),
                    CGPoint(x: cx, y: cy - h * 0.30)
                ]
            default:
                positions = Array(repeating: CGPoint(x: cx, y: cy), count: 6)
            }
            let scales: [CGFloat] = [2.2, 1.4, 1.4, 0.9, 0.9, 0.9]
            placedStickers = ordered.enumerated().map { index, sticker in
                StickerItem(
                    sticker: sticker,
                    position: index < positions.count ? positions[index] : CGPoint(x: cx, y: cy),
                    scale: index < scales.count ? scales[index] : 1.0,
                    rotation: .zero
                )
            }
        } else {
            let placements = LargeLayoutPlacement.placements(for: stickers, canvasSize: canvasSize, optionIndex: selectedLayoutIndex)
            placedStickers = stickers.enumerated().map { index, sticker in
                StickerItem(
                    sticker: sticker,
                    position: index < placements.count ? placements[index].position : CGPoint(x: cx, y: cy),
                    scale: index < placements.count ? placements[index].scale : 1.0,
                    rotation: index < placements.count ? placements[index].rotation : .zero
                )
            }
        }
    }

    func renderEditedImage() -> UIImage {
        let renderer = ImageRenderer(
            content: EditedCanvasSnapshot(
                backgroundState: backgroundState,
                placedStickers: placedStickers,
                canvasSize: canvasGeoSize // 실제 캔버스 크기 사용
            )
        )
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage ?? UIImage()
    }
}

struct EditedCanvasSnapshot: View {
    let backgroundState: BackgroundImageState
    let placedStickers: [StickerItem]
    let canvasSize: CGSize

    var body: some View {
        ZStack {
            Color.black

            if let imageData = backgroundState.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: canvasSize.width, height: canvasSize.height)
            }
            
            // 별/도트 장식 (1장일 때)
            if placedStickers.count == 1 {
                let result = SmallLayoutPlacement.placements(for: placedStickers.map { $0.sticker }, canvasSize: canvasSize, optionIndex: 0)
                ForEach(result.decorations.indices, id: \.self) { i in
                    let deco = result.decorations[i]
                    if deco.shape == .star {
                        Image(systemName: "star.fill")
                            .resizable()
                            .frame(width: deco.size, height: deco.size)
                            .foregroundColor(deco.color)
                            .rotationEffect(deco.rotation)
                            .position(deco.position)
                    } else {
                        Circle()
                            .fill(deco.color)
                            .frame(width: deco.size, height: deco.size)
                            .position(deco.position)
                    }
                }
            }

            //스티커 (reversed: 배열 맨 앞이 화면 맨 위에 쌓임)
            ForEach(placedStickers.reversed()) { item in
                Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .scaleEffect(item.scale)
                    .rotationEffect(item.rotation)
                    .position(item.position)
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.white, lineWidth: 5)
        )
    }
}

//드래그 순서 바꾸는 함수
struct StickerDropDelegate: DropDelegate {
    let item: Int //스티커 인덱스
    @Binding var placedStickers: [StickerItem]
    @Binding var draggingItem: Int? //지금 드래그 중인 스티커의 인덱스, 없으면 nil

    func performDrop(info: DropInfo) -> Bool { //드래그가 완전히 끝났을 때 실행
        draggingItem = nil
        return true
    }

    func dropEntered(info: DropInfo) { //드래그하다가 다른 스티커 위로 올라갔을 때 실행된다.
        guard let dragging = draggingItem,
              dragging != item else { return } //드래그중인게 없거나, 자기 자신 위에 올라간 거면 아무것도 하지말라

        withAnimation {
            placedStickers.move( //배열에서 요소를 다른 위치로 옮기는 함수
                fromOffsets: IndexSet(integer: dragging), //dragging번째 스티커를 옮기는거
                toOffset: item > dragging ? item + 1 : item //어디로 옮길지
            )
            //스티커가 1, 2, 3, 4 순서로 있을 때
            //1번을 3번 자리로 옮기면 → item(3) > dragging(1) 이니까 3 + 1 = 4
            //3번을 1번 자리로 옮기면 → item(1) > dragging(3) 이 아니니까 그냥 1
            draggingItem = item //순서가 바뀌었으니 드래그 중인 인덱스를 새 위치로 업데이트
        }
    }
}

//스크롤 위치 바 추적
struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview {
    NavigationStack {
        EditView(
            backgroundState: .constant(BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero)), //.constant를 쓰는 이유 -> Preview에서는 실제로 바인딩할 부모뷰가 없어서 .constant()로 임시 바인딩을 만들어서 넘겨준다. .constant는 Binding타입인데 읽기 전용이다.
            stickers: .constant([]),
            diaryText: "",
            selectedLayoutIndex: 0
        )
    }
}
