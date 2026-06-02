//
//  ContentView.swift
//  EditView
//
//  Created by yunseo on 5/30/26.
//

import SwiftUI
internal import UniformTypeIdentifiers

struct EditView: View {
    @State var selectedIndex: Int = 0
    @State var stickers: [Int] = Array(0..<9)
    @State var draggingItem: Int? = nil
    @State var scrollOffset: CGFloat = 0
    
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
                    .padding(.top,20)
                    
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
                            Button(action: {}) {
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
                                .onTapGesture(count: 2) {  // ← 더블탭 삭제
                                    stickers.removeAll { $0 == index }
                                }
                                .onTapGesture {
                                    selectedIndex = index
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
            .navigationBarBackButtonHidden(true)
            .statusBarHidden(true)
        }
    }
}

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

struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview {
    EditView()
}
