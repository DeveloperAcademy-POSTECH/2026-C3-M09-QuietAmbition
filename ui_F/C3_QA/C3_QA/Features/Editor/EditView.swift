//
//  ContentView.swift
//  EditView
//
//  Created by yunseo on 5/30/26.
//

import SwiftUI
internal import UniformTypeIdentifiers

struct StickerItem: Identifiable {
    let id: Int
    var position: CGSize = .zero
}

struct PlacedStickerView: View {
    let sticker: StickerItem
    let geoSize: CGSize
    @Binding var placedStickers: [StickerItem]
    
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.blue.opacity(0.7))
            .frame(width: 60, height: 60)
            .offset(sticker.position)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if let i = placedStickers.firstIndex(where: { $0.id == sticker.id }) {
                            let newX = min(max(sticker.position.width + value.translation.width, -geoSize.width/2 + 30), geoSize.width/2 - 30)
                            let newY = min(max(sticker.position.height + value.translation.height, -geoSize.height/2 + 30), geoSize.height/2 - 30)
                            placedStickers[i].position = CGSize(width: newX, height: newY)
                        }
                    }
                    .onEnded { value in
                        if let i = placedStickers.firstIndex(where: { $0.id == sticker.id }) {
                            let newX = min(max(sticker.position.width + value.translation.width, -geoSize.width/2 + 30), geoSize.width/2 - 30)
                            let newY = min(max(sticker.position.height + value.translation.height, -geoSize.height/2 + 30), geoSize.height/2 - 30)
                            placedStickers[i].position = CGSize(width: newX, height: newY)
                        }
                    }
            )
            .contextMenu {
                Button(role: .destructive) {
                    placedStickers.removeAll { $0.id == sticker.id }
                } label: {
                    Label("삭제", systemImage: "trash")
                }
            }
    }
}

struct EditView: View {
    @State var selectedIndex: Int = 0
    @State var stickers: [Int] = Array(0..<9)
    @State var draggingItem: Int? = nil
    @State var scrollOffset: CGFloat = 0
    @State var placedStickers: [StickerItem] = []
    @State var showTip: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    // 취소 / 완료
                    HStack {
                        NavigationLink {
                            LayoutText(selectedImageName: "photo 1")
                        } label: {
                            Text("취소")
                        }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 3)
                        .background(Color.gray.opacity(0.4))
                        .cornerRadius(20)
                        .foregroundColor(.white)
                        
                        Spacer()
                        NavigationLink(destination: LayoutText(selectedImageName: "photo 1")) {
                            Text("완료")
                                .padding(.horizontal, 15)
                                .padding(.vertical, 3)
                                .background(Color.white)
                                .cornerRadius(20)
                                .foregroundColor(.black)
                        }
                    }
                    .padding(.top, 30)
                    
                    // 되돌리기 / 편집 / 물음표
                    ZStack {
                        Text("편집")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity, alignment: .center)
                        
                        HStack {
                            HStack(spacing: 16) {
                                Button(action: {}) {
                                    Image(systemName: "arrow.uturn.backward")
                                }
                                Button(action: {}) {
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
                    
                    // 중앙 이미지
                    Spacer()
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.gray.opacity(1))
                        .aspectRatio(3/4, contentMode: .fit)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white, lineWidth: 5)
                        )
                        .overlay(
                            GeometryReader { geo in
                                ZStack {
                                    ForEach(placedStickers) { sticker in
                                        PlacedStickerView(
                                            sticker: sticker,
                                            geoSize: geo.size,
                                            placedStickers: $placedStickers
                                        )
                                    }
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        )
                    
                    // 하단 텍스트
                    Spacer()
                    Text("스티커를 눌러서 레이아웃을 변경해보세요.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    // 하단 스티커 목록
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(stickers, id: \.self) { index in
                                ZStack(alignment: .top) {
                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(Color.gray.opacity(1))
                                        .frame(width: 90, height: 90)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 15)
                                                .stroke(
                                                    selectedIndex == index ? Color.blue : Color.clear,
                                                    lineWidth: 3
                                                )
                                        )
                                        .onDrag {
                                            draggingItem = index
                                            return NSItemProvider(object: "\(index)" as NSString)
                                        }
                                        .onDrop(of: [.text], delegate: StickerDropDelegate(item: index, stickers: $stickers, draggingItem: $draggingItem))
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        stickers.removeAll { $0 == index }
                                    } label: {
                                        Label("삭제", systemImage: "trash")
                                    }
                                }
                                .onTapGesture {
                                    selectedIndex = index
                                    placedStickers.append(StickerItem(id: index))
                                }
                            }
                        }
                        .padding(.horizontal)
                        .overlay(GeometryReader { geo in
                            Color.clear
                                .preference(key: ScrollOffsetKey.self, value: geo.frame(in: .named("scroll")).minX)
                        })
                    }
                    .coordinateSpace(name: "scroll")
                    .onPreferenceChange(ScrollOffsetKey.self) { value in
                        scrollOffset = -value
                    }
                    
                    // 스크롤바
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 100)
                            .fill(Color.gray.opacity(0.6))
                            .frame(height: 4)
                        
                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 100)
                                .fill(Color.white)
                                .frame(width: 120, height: 4)
                                .offset(x: min(max(scrollOffset / CGFloat(stickers.count * 102 - Int(geo.size.width)) * (geo.size.width - 120), 0), geo.size.width - 120))
                        }
                        .frame(height: 4)
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.horizontal)
                .foregroundColor(.white)
                .ignoresSafeArea(edges: .top)
            }
            .sheet(isPresented: $showTip) {
                TipView()
                    .presentationDetents([.medium])
            }
            .navigationBarBackButtonHidden(true)
            .statusBarHidden(true)
        }
    }
}

//드래그 순서 바꾸는 함쑤
struct StickerDropDelegate: DropDelegate {
    let item: Int
    @Binding var stickers: [Int]
    @Binding var draggingItem: Int?
    
    func performDrop(info: DropInfo) -> Bool {
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let dragging = draggingItem,
              dragging != item,
              let from = stickers.firstIndex(of: dragging),
              let to = stickers.firstIndex(of: item) else { return }
        
        withAnimation {
            stickers.move(fromOffsets: IndexSet(integer: from), toOffset: to > from ? to + 1 : to)
        }
    }
}

//스크롤바 위치 계산 함수
struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview {
    EditView()
}
