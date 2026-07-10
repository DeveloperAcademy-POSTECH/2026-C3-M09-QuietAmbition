//
//  ContentView.swift
//  EditView
//
//  Created by yunseo on 5/30/26.
//

import SwiftUI

enum DecorationShape { //별과 도트 종류
    case star
    case dot
}

struct DecorationItem { //별/도트/위치/크기/색상/회전 정보
    let position: CGPoint
    let shape: DecorationShape
    let size: CGFloat
    let color: Color
    let rotation: Angle
}

struct SmallLayoutResult { //스티커 배치 및 장식 결과
    let stickerPlacements: [SmallPlacementResult]
    let decorations: [DecorationItem]
}  

struct StickerItem: Identifiable,Hashable { //캔버스에 배치된 스티커 하나
    let id: UUID = UUID()
    var sticker: Sticker
    var position: CGPoint = .zero
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
}

struct EditedLayoutState: Hashable {
    var placedStickers: [StickerItem]
    var canvasSize: CGSize
    var starBackgroundStyle: StarBackgroundStyle = .none
}

struct EditView: View {
    @Binding var path: [AppRoute]
  
    let backgroundState: BackgroundImageState //배경 이미지
    let stickers: [Sticker] //원본 스티커 배열
    let editedLayoutState: EditedLayoutState?
    var diaryText: String //일기 텍스트
    var selectedLayoutIndex: Int //선택된 레이아웃 번호

    @State var selectedStickerID: UUID? = nil //선택된 스티커 ID
    @State var draggingItem: Int? = nil //드래그 중인 스티커 인덱스
    @State var placedStickers: [StickerItem] = [] //캔버스에 배치된 스티커들
    @State var showTip: Bool = false //도움말 표시 여부
    @State var undohistory: [[StickerItem]] = [] //undo
    @State var redoHistory: [[StickerItem]] = [] //redo
    @State var canvasGeoSize: CGSize = .zero //캔버스 실제 크기
    @State var canvasFrame: CGRect = .zero
    @State var backgroundStyleFrame: CGRect = .zero
    @State var toolbarFrame: CGRect = .zero
    @State var starBackgroundStyle: StarBackgroundStyle = .none
    
    //배경 비율
    var canvasAspectRatio: CGFloat {
        let parts = backgroundState.ratio.split(separator: ":").compactMap { Double($0) } // "3:4" → ["3", "4"]
        guard parts.count == 2, parts[1] != 0 else { return 1 }// → [3.0, 4.0]
        return CGFloat(parts[0] / parts[1]) // → 0.75
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 10) {
                EditorTopBar( //상단 취소/완료/undo/redo/도움말
                    path: $path,
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    diaryText: diaryText,
                    makeFinalImage: renderEditedImage,
                    onComplete: {
                        path.removeLast()
                        path.append(.layoutTextView(
                            backgroundState: backgroundState,
                            stickers: stickers,
                            selectedLayoutIndex: selectedLayoutIndex,
                            diaryText: diaryText,
                            editedLayoutState: EditedLayoutState(
                                placedStickers: placedStickers,
                                canvasSize: canvasGeoSize,
                                starBackgroundStyle: starBackgroundStyle
                            )
                        ))
                    },
                    onUndo: undo,
                    onRedo: redo,
                    onShowTip: { showTip = true },
                    canUndo: !undohistory.isEmpty,
                    canRedo: !redoHistory.isEmpty
                )

                EditorCanvasView( //중앙 캔버스
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    placedStickers: $placedStickers,
                    selectedStickerID: $selectedStickerID,
                    canvasSize: $canvasGeoSize,
                    starBackgroundStyle: starBackgroundStyle,
                    onStickerWillChange: saveHistory
                )
                .aspectRatio(canvasAspectRatio, contentMode: .fit) //캔버스 비율을 포토픽커 선택 비율에 맞게 유지
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .global)
                } action: { newFrame in
                    canvasFrame = newFrame
                }

                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 12) {
                    StarBackgroundStyleSelector(selection: $starBackgroundStyle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .onGeometryChange(for: CGRect.self) { proxy in
                            proxy.frame(in: .global)
                        } action: { newFrame in
                            backgroundStyleFrame = newFrame
                        }

                    Text("스티커를 눌러서 레이아웃을 변경해보세요.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.68))
                        .padding(.top, 18)

                    StickerToolbarView( //하단 스티커 목록
                        placedStickers: $placedStickers,
                        selectedStickerID: $selectedStickerID,
                        draggingItem: $draggingItem,
                        onWillChange: saveHistory
                    )
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .global)
                    } action: { newFrame in
                        toolbarFrame = newFrame
                    }
                }
                .padding(.top, 14)
                .padding(.horizontal, 12)
                .padding(.bottom, 16)
                .padding(.bottom, 18)
            }
            .padding(.horizontal)
            .foregroundColor(.white)
            .ignoresSafeArea(edges: .top)
            
            //TipView 연결
            if showTip{
                TipView(
                    isPresented: $showTip,
                    canvasFrame: canvasFrame,
                    backgroundStyleFrame: backgroundStyleFrame,
                    toolbarFrame: toolbarFrame
                )
                    .ignoresSafeArea()
            }

        }
        .onChange(of: canvasGeoSize) { newSize in
            guard newSize != .zero else { return } //guard는 조건이 거짓이면 else를 실행한다.
            applyLayout(canvasSize: newSize) //캔버스 크기 바뀌면 배치 다시 계산
        }
        .onAppear {
            guard canvasGeoSize != .zero else { return } //guard는 조건이 거짓이면 else를 실행한다.
            applyLayout(canvasSize: canvasGeoSize) //처음 나타날 때 배치 계산
        }
        .navigationBarBackButtonHidden(true)
        .statusBarHidden(true)
    }

    // 현재 상태를 history에 저장
    func saveHistory() {
        undohistory.append(placedStickers) //현재 상태 저장
        redoHistory = [] //redo 기록 초기화
        if undohistory.count > 20 { //최대 20개
            undohistory.removeFirst()
        }
    }

    // 마지막 저장 상태로 되돌리기
    func undo() {
        guard !undohistory.isEmpty else { return } //guard는 조건이 거짓이면 else를 실행한다. undo 기록이 비어있다면 return, 비어있지 않다면 계속 진행한다.
        redoHistory.append(placedStickers) //현재 상태를 redo에 저장
        placedStickers = undohistory.removeLast() //마지막 저장 상태로 복원
    }
    
    func redo() {
        guard !redoHistory.isEmpty else { return } //guard는 조건이 거짓이면 else를 실행한다.
        undohistory.append(placedStickers)
        placedStickers = redoHistory.removeLast()
    }
    
    func applyLayout(canvasSize: CGSize) {
        if let editedLayoutState {
            placedStickers = editedLayoutState.placedStickers
            starBackgroundStyle = editedLayoutState.starBackgroundStyle
        } else {
            placedStickers = EditorLayoutCalculator.makeStickerItems(
                stickers: stickers,
                canvasSize: canvasSize,
                selectedLayoutIndex: selectedLayoutIndex
            )
        }
    }

    func renderEditedImage() -> UIImage {
        let renderer = ImageRenderer(
            content: EditedCanvasSnapshot(
                backgroundState: backgroundState,
                placedStickers: placedStickers,
                canvasSize: canvasGeoSize, // 실제 캔버스 크기 사용
                selectedLayoutIndex: selectedLayoutIndex,
                starBackgroundStyle: starBackgroundStyle,
                cornerRadius: 0,
                showsBorder: false
            )
        )
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage ?? UIImage()
    }
}
