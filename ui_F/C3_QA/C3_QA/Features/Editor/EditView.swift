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
    var decorationStyle: CanvasDecorationStyle = .none
    var informationStyles: Set<CanvasDecorationStyle> = []
    var informationPositions: [CanvasDecorationStyle: CGPoint] = [:]
    var informationScales: [CanvasDecorationStyle: CGFloat] = [:]
}

enum CanvasDecorationStyle: String, CaseIterable, Hashable {
    case none
    case starDust
    case tomatoFrame
    case watermelonFrame
    case grapeFrame
    case lemonFrame
    case musicNotes
    case hearts
    case cityText
    case circles
    case paletteDots
    case smallLayoutStars
    case mediumLayoutStars
    case scrapbookDate
    case tastyLabel
    case afternoonLabel
    case goodMorningLabel

    var title: String {
        switch self {
        case .none: return "없음"
        case .starDust: return "별"
        case .tomatoFrame: return "토마토"
        case .watermelonFrame: return "수박"
        case .grapeFrame: return "포도"
        case .lemonFrame: return "레몬"
        case .musicNotes: return "음표"
        case .hearts: return "하트"
        case .cityText: return "장소"
        case .circles: return "원"
        case .paletteDots: return "팔레트"
        case .smallLayoutStars: return "작은별"
        case .mediumLayoutStars: return "큰별"
        case .scrapbookDate: return "날짜"
        case .tastyLabel: return "맛있다"
        case .afternoonLabel: return "어느 날 오후"
        case .goodMorningLabel: return "좋은 아침"
        }
    }

    var systemImageName: String {
        switch self {
        case .none: return "slash.circle"
        case .starDust: return "sparkles"
        case .tomatoFrame: return "circle.grid.cross"
        case .watermelonFrame: return "circle.hexagongrid"
        case .grapeFrame: return "circle.grid.3x3.fill"
        case .lemonFrame: return "leaf"
        case .musicNotes: return "music.note"
        case .hearts: return "heart.fill"
        case .cityText: return "location.fill"
        case .circles: return "circle.fill"
        case .paletteDots: return "paintpalette.fill"
        case .smallLayoutStars: return "star.fill"
        case .mediumLayoutStars: return "sparkle"
        case .scrapbookDate: return "calendar"
        case .tastyLabel: return "burst.fill"
        case .afternoonLabel: return "oval.fill"
        case .goodMorningLabel: return "bubble.fill"
        }
    }
}

struct EditView: View {
    @Binding var path: [AppRoute]
  
    let backgroundState: BackgroundImageState //배경 이미지
    let stickers: [Sticker] //원본 스티커 배열
    let editedLayoutState: EditedLayoutState?
    var diaryText: String //일기 텍스트
    var selectedLayoutIndex: Int //선택된 레이아웃 번호
    let selectedDate: Date

    // [추가] fullScreenCover에서 편집 결과를 상위 뷰로 전달하기 위한 클로저 (nil 기본값으로 기존 호출부 호환)
    var onCommit: ((EditedLayoutState) -> Void)? = nil
    var onRevert: (() -> Void)? = nil

    @State var selectedStickerID: UUID? = nil //선택된 스티커 ID
    @State var draggingItem: Int? = nil //드래그 중인 스티커 인덱스
    @State var placedStickers: [StickerItem] = [] //캔버스에 배치된 스티커들
    @AppStorage("hasSeenEditorTip") var hasSeenTip: Bool = false //팁북을 한 번이라도 봤는지 (기기에 저장됨)
    @State var showTip: Bool = false //도움말 표시 여부
    @State var undohistory: [[StickerItem]] = [] //undo
    @State var redoHistory: [[StickerItem]] = [] //redo
    @State var canvasGeoSize: CGSize = .zero //캔버스 실제 크기
    @State var canvasFrame: CGRect = .zero
    @State var toolbarFrame: CGRect = .zero
    @State var completeButtonFrame: CGRect = .zero
    @State var undoRedoFrame: CGRect = .zero
    @State var decorationPickerFrame: CGRect = .zero
    @State var stickerRowFrame: CGRect = .zero
    @State var selectedDecorationStyle: CanvasDecorationStyle = .none
    @State var selectedInformationStyles: Set<CanvasDecorationStyle> = []
    @State var informationPositions: [CanvasDecorationStyle: CGPoint] = [:]
    @State var informationScales: [CanvasDecorationStyle: CGFloat] = [:]
    @State private var showRevertAlert: Bool = false // [추가] '복귀 버튼' 클릭 시, Alert 표시 여부
    @State private var baselineLayoutState: EditedLayoutState? = nil // [추가] 편집 화면 진입 시점의 기준 상태 (변경 여부 판단용)
    @Environment(\.dismiss) private var dismiss // [추가] fullScreenCover를 닫기 위한 dismiss

    // 미리보기 카드(AnyLayoutPreview / LayoutOptionPreview 등)와 완전히 동일한 종횡비를 사용합니다.
    // 미리보기는 previewHeight = previewWidth * (아래 표) 로 카드 높이를 정하므로,
    // 편집 캔버스의 종횡비(width/height)도 그 역수로 맞춰야 편집 화면과
    // 미리보기/최종 이미지의 배경·스티커 배치가 어긋나지 않습니다.
    var canvasAspectRatio: CGFloat {
        switch backgroundState.ratio {
        case "3:4":  return 326 / 420
        case "4:3":  return 326 / 244
        case "9:16": return 326 / 580
        case "16:9": return 326 / 184
        default:     return 1
        }
    }
    
    // [추가] 현재 편집 중인 상태를 하나의 값으로 묶어 비교에 사용
    private var currentLayoutState: EditedLayoutState {
        EditedLayoutState(
            placedStickers: placedStickers,
            canvasSize: canvasGeoSize,
            decorationStyle: selectedDecorationStyle,
            informationStyles: selectedInformationStyles,
            informationPositions: informationPositions,
            informationScales: informationScales
        )
    }

    // [추가] 선택된 정보 스타일에 해당하는 값만 실제 화면에 그려지므로, 그 항목만 비교 대상으로 추림
    private func liveInformationPositions(_ state: EditedLayoutState) -> [CanvasDecorationStyle: CGPoint] {
        state.informationPositions.filter { state.informationStyles.contains($0.key) }
    }

    private func liveInformationScales(_ state: EditedLayoutState) -> [CanvasDecorationStyle: CGFloat] {
        state.informationScales.filter { state.informationStyles.contains($0.key) }
    }

    // [추가] 캔버스 크기는 편집 내용이 아니므로 제외하고, 실제 편집 요소만 비교
    private func isSameEdit(_ lhs: EditedLayoutState, _ rhs: EditedLayoutState) -> Bool {
        lhs.placedStickers == rhs.placedStickers
            && lhs.decorationStyle == rhs.decorationStyle
            && lhs.informationStyles == rhs.informationStyles
            && liveInformationPositions(lhs) == liveInformationPositions(rhs)
            && liveInformationScales(lhs) == liveInformationScales(rhs)
    }

    //[추가] 저장된 편집 상태와 현재 편집 상태가 동일한지 확인(저장된 상태==편집 상태이면 '복귀'/저장된 상태와 편집 상태가 다르면 '완료')
    var shouldShowRevertButton: Bool {
        guard let editedLayoutState else {
            // editedLayoutState가 nil이면 최초 편집 상태
            return false
        }

        // [추가] 기준 상태가 아직 준비되지 않은 진입 직후에는 저장된 편집이 있으므로 '복귀'로 표시
        guard baselineLayoutState != nil else { return true }

        return isSameEdit(currentLayoutState, editedLayoutState)
    }

    // [추가] 진입 시점의 기준 상태와 비교해 실제로 바뀐 편집 내용이 하나라도 있는지 판단
    var hasUnsavedChanges: Bool {
        guard let baselineLayoutState else { return false }
        return !isSameEdit(currentLayoutState, baselineLayoutState)
    }

    // [추가] '복귀'는 항상 누를 수 있고, '완료'는 편집된 내용이 있을 때만 활성화 (아이폰 사진 앱과 동일한 동작)
    var isPrimaryActionEnabled: Bool {
        shouldShowRevertButton ? true : hasUnsavedChanges
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea() // [+ 수정] 앱 배경색과 통일

            VStack(spacing: 16) {
                EditorTopBar( //상단 취소/완료/undo/redo/도움말
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    diaryText: diaryText,
                    makeFinalImage: renderEditedImage,
                    
                    // [추가] 저장 상태와 현재 상태가 같으면 복귀 버튼 표시
                    showsRevertButton: shouldShowRevertButton,

                    // [추가] 편집된 내용이 없으면 '완료' 버튼 비활성화
                    isPrimaryActionEnabled: isPrimaryActionEnabled,

                    onCancel: { dismiss() },
                    onComplete: {
                        let state = EditedLayoutState(
                            placedStickers: placedStickers,
                            canvasSize: canvasGeoSize,
                            decorationStyle: selectedDecorationStyle,
                            informationStyles: selectedInformationStyles,
                            informationPositions: informationPositions,
                            informationScales: informationScales
                        )
                        onCommit?(state)
                        dismiss()
                    },
                    
                    // [추가] '복귀 버튼'을 눌렀을 때, 바로 원본으로 바뀌지 않고 확인 alert를 표시
                    onRevert: {
                            showRevertAlert = true
                        },
                    
                    onUndo: undo,
                    onRedo: redo,
                    onShowTip: { showTip = true },
                    canUndo: !undohistory.isEmpty,
                    canRedo: !redoHistory.isEmpty,
                    completeButtonFrame: $completeButtonFrame,
                    undoRedoFrame: $undoRedoFrame
                )
                .zIndex(1)

                EditorCanvasView( //중앙 캔버스
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    decorationStyle: selectedDecorationStyle,
                    informationStyles: selectedInformationStyles,
                    informationPositions: $informationPositions,
                    informationScales: $informationScales,
                    selectedDate: selectedDate,
                    placedStickers: $placedStickers,
                    selectedStickerID: $selectedStickerID,
                    canvasSize: $canvasGeoSize,
                    onStickerWillChange: saveHistory
                )
                .aspectRatio(canvasAspectRatio, contentMode: .fit) //캔버스 비율을 포토픽커 선택 비율에 맞게 유지
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .global)
                } action: { newFrame in
                    canvasFrame = newFrame
                }

                Spacer()

                StickerToolbarView( //하단 스티커 목록
                    placedStickers: $placedStickers,
                    selectedStickerID: $selectedStickerID,
                    decorationPickerFrame: $decorationPickerFrame,
                    stickerRowFrame: $stickerRowFrame,
                    draggingItem: $draggingItem,
                    selectedDecorationStyle: $selectedDecorationStyle,
                    selectedInformationStyles: $selectedInformationStyles,
                    onWillChange: saveHistory
                )
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .global)
                } action: { newFrame in
                    toolbarFrame = newFrame
                }
                
                Spacer()
            }
            .padding(.horizontal)
            .foregroundColor(.white)
            .ignoresSafeArea(edges: .top)
            
            //TipView 연결
            if showTip{
                TipView(
                    isPresented: $showTip,
                    canvasFrame: canvasFrame,
                    toolbarFrame: toolbarFrame,
                    completeButtonFrame: completeButtonFrame,
                    undoRedoFrame: undoRedoFrame,
                    decorationPickerFrame: decorationPickerFrame,
                    stickerRowFrame: stickerRowFrame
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
        .onAppear {
            if !hasSeenTip { //한 번도 안 봤을 때만 자동으로 띄움
                showTip = true
                hasSeenTip = true
            }
        }
        .navigationBarBackButtonHidden(true)
        .statusBarHidden(true)
        
        // [추가] 복귀 버튼을 눌렀을 때, 원본으로 복귀 여부를 확인하는 alert
        .alert(
            "원본으로 복귀하시겠습니까?",
            isPresented: $showRevertAlert
        ) {
            // 취소하면 아무것도 변경하지 않고 편집 화면을 유지
            Button("취소", role: .cancel) { }

            // 편집 내용을 제거하는 동작이므로 destructive 역할 지정
            Button("확인", role: .destructive) {
                revertToOriginal()
            }
        } message: {
            Text("이전의 모든 편집 내용이 사라지고, 원본으로 돌아갑니다.")
        }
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
    
    // [추가] 복귀 alert에서 사용자가 '확인'을 눌렀을 경우 '복귀' 실행
    func revertToOriginal() {
        // 상위 뷰의 편집 상태를 제거하고 편집 화면을 닫습니다.
        onRevert?()
        dismiss()
    }
    
    func applyLayout(canvasSize: CGSize) {
        if let editedLayoutState {
            placedStickers = editedLayoutState.placedStickers
            selectedDecorationStyle = editedLayoutState.decorationStyle
            selectedInformationStyles = editedLayoutState.informationStyles
            informationPositions = editedLayoutState.informationPositions
            informationScales = editedLayoutState.informationScales

            // [추가] 저장된 편집 상태로 복원한 경우, 그 상태가 곧 '변경 없음'의 기준
            if baselineLayoutState == nil {
                baselineLayoutState = currentLayoutStateSnapshot(canvasSize: canvasSize)
            }
        } else {
            placedStickers = EditorLayoutCalculator.makeStickerItems(
                stickers: stickers,
                canvasSize: canvasSize,
                selectedLayoutIndex: selectedLayoutIndex
            )

            // [추가] 자동 배치는 캔버스 크기가 바뀔 때마다 새로 계산되므로 기준의 스티커 배치도 함께 갱신하고,
            //       사용자가 직접 고른 장식 정보는 기준에 섞이지 않도록 최초 값을 그대로 유지
            if var baseline = baselineLayoutState {
                baseline.placedStickers = placedStickers
                baseline.canvasSize = canvasSize
                baselineLayoutState = baseline
            } else {
                baselineLayoutState = currentLayoutStateSnapshot(canvasSize: canvasSize)
            }
        }
    }

    // [추가] 지정한 캔버스 크기로 현재 편집 상태를 스냅샷
    private func currentLayoutStateSnapshot(canvasSize: CGSize) -> EditedLayoutState {
        EditedLayoutState(
            placedStickers: placedStickers,
            canvasSize: canvasSize,
            decorationStyle: selectedDecorationStyle,
            informationStyles: selectedInformationStyles,
            informationPositions: informationPositions,
            informationScales: informationScales
        )
    }

    func renderEditedImage() -> UIImage {
        let renderer = ImageRenderer(
            content: EditedCanvasSnapshot(
                backgroundState: backgroundState,
                placedStickers: placedStickers,
                canvasSize: canvasGeoSize, // 실제 캔버스 크기 사용
                selectedLayoutIndex: selectedLayoutIndex,
                decorationStyle: selectedDecorationStyle,
                informationStyles: selectedInformationStyles,
                informationPositions: informationPositions,
                informationScales: informationScales,
                selectedDate: selectedDate,
                cornerRadius: 0,
                showsBorder: false
            )
        )
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage ?? UIImage()
    }
}

struct CanvasDecorationLayer: View {
    let style: CanvasDecorationStyle
    let canvasSize: CGSize
    let mainStickerItem: StickerItem?
    let cityName: String?
    let placedStickers: [StickerItem]
    let selectedDate: Date
    var informationPosition: Binding<CGPoint>? = nil
    var informationScale: Binding<CGFloat>? = nil
    @State private var scaleAtGestureStart: CGFloat?

    var body: some View {
        ZStack {
            switch style {
            case .none:
                EmptyView()
            case .starDust:
                starDust
            case .tomatoFrame, .watermelonFrame, .grapeFrame, .lemonFrame:
                fruitFrame
            case .musicNotes:
                musicNotes
            case .hearts:
                hearts
            case .cityText:
                cityText
            case .circles:
                circles
            case .paletteDots:
                paletteDots
            case .smallLayoutStars:
                smallLayoutStars
            case .mediumLayoutStars:
                mediumLayoutStars
            case .scrapbookDate:
                scrapbookDate
            case .tastyLabel:
                tastyLabel
            case .afternoonLabel:
                afternoonLabel
            case .goodMorningLabel:
                goodMorningLabel
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
    }

    private var frameCenter: CGPoint {
        mainStickerItem?.position ?? CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
    }

    private var frameSize: CGSize {
        let baseSize = mainStickerItem.map {
            EditorCanvasMetrics.stickerSize(for: canvasSize) * $0.scale
        } ?? canvasSize.width * 0.42

        let width = min(canvasSize.width * 0.82, max(canvasSize.width * 0.42, baseSize * 1.18))
        let height = min(canvasSize.height * 0.76, max(canvasSize.height * 0.34, baseSize * 1.48))
        return CGSize(width: width, height: height)
    }

    private var starDust: some View {
        ForEach(Array(starDustItems.enumerated()), id: \.offset) { _, item in
            DecorationStarShape()
                .fill(item.color)
                .frame(width: item.size, height: item.size)
                .rotationEffect(item.rotation)
                .position(x: canvasSize.width * item.x, y: canvasSize.height * item.y)
                .opacity(item.opacity)
        }
    }

    private var musicNotes: some View {
        ForEach(Array(musicNoteItems.enumerated()), id: \.offset) { _, item in
            Image(systemName: item.symbol)
                .font(.system(size: item.size, weight: .semibold))
                .foregroundStyle(.white.opacity(item.opacity))
                .rotationEffect(item.rotation)
                .position(x: canvasSize.width * item.x, y: canvasSize.height * item.y)
        }
    }

    private var fruitFrame: some View {
        FruitFrameView(style: style, frameSize: frameSize)
            .position(frameCenter)
    }

    private var hearts: some View {
        ForEach(Array(heartItems.enumerated()), id: \.offset) { _, item in
            Image(systemName: "heart.fill")
                .font(.system(size: item.size, weight: .bold))
                .foregroundStyle(item.color.opacity(item.opacity))
                .rotationEffect(item.rotation)
                .position(x: canvasSize.width * item.x, y: canvasSize.height * item.y)
        }
    }

    private var circles: some View {
        ForEach(Array(circleItems.enumerated()), id: \.offset) { _, item in
            Circle()
                .fill(item.color.opacity(item.opacity))
                .frame(width: item.size, height: item.size)
                .position(x: canvasSize.width * item.x, y: canvasSize.height * item.y)
        }
    }

    @ViewBuilder
    private var cityText: some View {
        if let cityName, !cityName.isEmpty {
            HStack(spacing: max(6, canvasSize.width * 0.018)) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: max(16, canvasSize.width * 0.055), weight: .bold))
                Text(cityName.uppercased())
                    .font(.system(size: max(20, canvasSize.width * 0.092), weight: .black, design: .rounded))
                    .tracking(3)
            }
                .foregroundStyle(.white)
                .padding(.horizontal, max(12, canvasSize.width * 0.04))
                .padding(.vertical, max(7, canvasSize.height * 0.014))
                .background {
                    RoundedRectangle(cornerRadius: max(12, canvasSize.width * 0.035))
                        .fill(Color.gray.opacity(0.42))
                        .overlay {
                            RoundedRectangle(cornerRadius: max(12, canvasSize.width * 0.035))
                                .stroke(Color.white.opacity(0.55), lineWidth: max(1.5, canvasSize.width * 0.006))
                        }
                }
                .shadow(color: .black.opacity(0.45), radius: 6, x: 0, y: 2)
                .scaleEffect(informationScale?.wrappedValue ?? 1)
                .position(resolvedInformationPosition(default: CGPoint(x: 0.5, y: 0.86)))
                .gesture(informationDragGesture)
                .simultaneousGesture(informationMagnifyGesture)
        }
    }

    private var paletteDots: some View {
        let colors = PaletteColorExtractor.colors(from: placedStickers)
        return ZStack {
            ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                let dot = paletteDotItems[index % paletteDotItems.count]
                Circle()
                    .fill(color.opacity(dot.opacity))
                    .frame(width: dot.size, height: dot.size)
                    .overlay {
                        Circle()
                            .stroke(Color.white.opacity(0.58), lineWidth: max(1, dot.size * 0.08))
                    }
                    .position(x: canvasSize.width * dot.x, y: canvasSize.height * dot.y)
            }
        }
    }

    private var smallLayoutStars: some View {
        let result = SmallLayoutPlacement.placements(
            for: placedStickers.map { $0.sticker },
            canvasSize: canvasSize,
            optionIndex: 0
        )

        return ZStack {
            ForEach(result.decorations.indices, id: \.self) { index in
                let decoration = result.decorations[index]
                if decoration.shape == .star {
                    DecorationStarShape()
                        .fill(decoration.color)
                        .frame(width: decoration.size, height: decoration.size)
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

    private var mediumLayoutStars: some View {
        ForEach(Array(mediumStarItems.enumerated()), id: \.offset) { _, star in
            DecorationStarShape()
                .fill(Color.white)
                .frame(width: star.size.width, height: star.size.height)
                .position(star.position)
                .opacity(star.opacity)
        }
    }

    private var scrapbookDate: some View {
        Text(scrapbookDateText)
            .font(.system(size: max(18, min(42, canvasSize.width * 0.12)), weight: .bold))
            .multilineTextAlignment(.center)
            .foregroundColor(.white)
            .lineSpacing(max(1, canvasSize.width * 0.008))
            .shadow(color: .black.opacity(0.55), radius: max(2, canvasSize.width * 0.01), x: 0, y: 1)
            .scaleEffect(informationScale?.wrappedValue ?? 1)
            .position(resolvedInformationPosition(default: CGPoint(x: 0.5, y: 0.5)))
            .gesture(informationDragGesture)
            .simultaneousGesture(informationMagnifyGesture)
    }

    private func resolvedInformationPosition(default defaultPosition: CGPoint) -> CGPoint {
        let normalizedPosition = informationPosition?.wrappedValue ?? defaultPosition
        return CGPoint(
            x: canvasSize.width * normalizedPosition.x,
            y: canvasSize.height * normalizedPosition.y
        )
    }

    private var informationDragGesture: some Gesture {
        DragGesture(coordinateSpace: .named("editorCanvas"))
            .onChanged { value in
                guard informationPosition != nil,
                      canvasSize.width > 0,
                      canvasSize.height > 0 else { return }

                informationPosition?.wrappedValue = CGPoint(
                    x: min(max(value.location.x / canvasSize.width, 0.08), 0.92),
                    y: min(max(value.location.y / canvasSize.height, 0.08), 0.92)
                )
            }
    }

    private var informationMagnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                guard informationScale != nil else { return }
                let initialScale = scaleAtGestureStart ?? informationScale?.wrappedValue ?? 1
                if scaleAtGestureStart == nil {
                    scaleAtGestureStart = initialScale
                }
                informationScale?.wrappedValue = min(
                    max(initialScale * value.magnification, 0.5),
                    2.0
                )
            }
            .onEnded { _ in
                scaleAtGestureStart = nil
            }
    }

    private var labelWidth: CGFloat {
        min(canvasSize.width * 0.68, canvasSize.height * 0.62)
    }

    private var labelPosition: CGPoint {
        CGPoint(x: canvasSize.width / 2, y: canvasSize.height * 0.20)
    }

    private var tastyLabel: some View {
        ZStack {
            DecorationBurstShape(points: 18, innerRatio: 0.72)
                .fill(
                    LinearGradient(
                        colors: [.yellow, Color.yellow.opacity(0.45), .yellow],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text("맛있다")
                .font(.system(size: max(18, labelWidth * 0.15), weight: .black, design: .rounded))
                .foregroundStyle(.black)
        }
        .frame(width: labelWidth, height: labelWidth * 0.52)
        .rotationEffect(.degrees(-3))
        .shadow(color: .black.opacity(0.18), radius: 3, x: 0, y: 2)
        .position(labelPosition)
    }

    private var afternoonLabel: some View {
        Text("어느 날 오후")
            .font(.system(size: max(16, labelWidth * 0.105), weight: .black, design: .rounded))
            .tracking(max(1, labelWidth * 0.012))
            .foregroundStyle(Color(red: 0.78, green: 0.22, blue: 0.24))
            .frame(width: labelWidth, height: labelWidth * 0.36)
            .background {
                Capsule()
                    .fill(Color(red: 0.53, green: 0.86, blue: 0.93))
                    .overlay {
                        Capsule()
                            .stroke(Color(red: 0.78, green: 0.22, blue: 0.24), lineWidth: max(5, labelWidth * 0.035))
                    }
            }
            .rotationEffect(.degrees(2))
            .shadow(color: .black.opacity(0.18), radius: 3, x: 0, y: 2)
            .position(labelPosition)
    }

    private var goodMorningLabel: some View {
        ZStack {
            Capsule()
                .fill(Color(red: 0.48, green: 0.94, blue: 0.79))
                .frame(width: labelWidth, height: labelWidth * 0.34)

            Text("좋은 아침  ★")
                .font(.system(size: max(16, labelWidth * 0.105), weight: .black, design: .rounded))
                .foregroundStyle(.black)

            Circle()
                .fill(Color(red: 0.48, green: 0.94, blue: 0.79))
                .frame(width: labelWidth * 0.09, height: labelWidth * 0.09)
                .offset(x: -labelWidth * 0.35, y: labelWidth * 0.23)

            Circle()
                .fill(Color(red: 0.48, green: 0.94, blue: 0.79))
                .frame(width: labelWidth * 0.035, height: labelWidth * 0.035)
                .offset(x: -labelWidth * 0.43, y: labelWidth * 0.30)
        }
        .frame(width: labelWidth, height: labelWidth * 0.52)
        .rotationEffect(.degrees(-2))
        .shadow(color: .black.opacity(0.15), radius: 3, x: 0, y: 2)
        .position(labelPosition)
    }

    private var starDustItems: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double, rotation: Angle, color: Color)] {
        let scale = max(canvasSize.width, canvasSize.height) / 420
        return [
            (0.11, 0.16, 12 * scale, 0.82, .degrees(-8), .white),
            (0.25, 0.10, 7 * scale, 0.62, .degrees(16), .yellow.opacity(0.9)),
            (0.44, 0.18, 9 * scale, 0.68, .degrees(24), .white),
            (0.78, 0.12, 14 * scale, 0.78, .degrees(-20), .white),
            (0.90, 0.28, 8 * scale, 0.58, .degrees(8), .yellow.opacity(0.85)),
            (0.15, 0.44, 10 * scale, 0.58, .degrees(32), .white),
            (0.36, 0.56, 6 * scale, 0.48, .degrees(-30), .white),
            (0.70, 0.52, 11 * scale, 0.65, .degrees(12), .yellow.opacity(0.8)),
            (0.86, 0.68, 7 * scale, 0.56, .degrees(-14), .white),
            (0.19, 0.80, 14 * scale, 0.72, .degrees(22), .white),
            (0.51, 0.86, 8 * scale, 0.5, .degrees(6), .yellow.opacity(0.8)),
            (0.76, 0.88, 12 * scale, 0.7, .degrees(-26), .white)
        ]
    }

    private var musicNoteItems: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double, rotation: Angle, symbol: String)] {
        let scale = max(canvasSize.width, canvasSize.height) / 420
        return [
            (0.14, 0.23, 22 * scale, 0.78, .degrees(-18), "music.note"),
            (0.36, 0.13, 18 * scale, 0.66, .degrees(12), "music.quarternote.3"),
            (0.68, 0.20, 24 * scale, 0.72, .degrees(20), "music.note"),
            (0.86, 0.37, 17 * scale, 0.58, .degrees(-8), "music.note.list"),
            (0.22, 0.57, 19 * scale, 0.62, .degrees(15), "music.note"),
            (0.77, 0.63, 25 * scale, 0.76, .degrees(-22), "music.quarternote.3"),
            (0.42, 0.81, 20 * scale, 0.6, .degrees(-10), "music.note"),
            (0.91, 0.84, 18 * scale, 0.54, .degrees(18), "music.note")
        ]
    }

    private var heartItems: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double, rotation: Angle, color: Color)] {
        let scale = max(canvasSize.width, canvasSize.height) / 420
        return [
            (0.12, 0.18, 16 * scale, 0.8, .degrees(-18), .pink),
            (0.30, 0.11, 10 * scale, 0.62, .degrees(12), .red),
            (0.58, 0.16, 18 * scale, 0.7, .degrees(20), .white),
            (0.84, 0.24, 13 * scale, 0.7, .degrees(-10), .pink),
            (0.18, 0.48, 12 * scale, 0.56, .degrees(18), .white),
            (0.73, 0.49, 20 * scale, 0.74, .degrees(-20), .red),
            (0.91, 0.63, 11 * scale, 0.58, .degrees(14), .pink),
            (0.24, 0.78, 21 * scale, 0.78, .degrees(-14), .red),
            (0.52, 0.88, 12 * scale, 0.55, .degrees(8), .white),
            (0.80, 0.86, 15 * scale, 0.68, .degrees(18), .pink)
        ]
    }

    private var circleItems: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double, color: Color)] {
        let scale = max(canvasSize.width, canvasSize.height) / 420
        return [
            (0.10, 0.20, 18 * scale, 0.54, .cyan),
            (0.25, 0.12, 10 * scale, 0.48, .yellow),
            (0.48, 0.18, 24 * scale, 0.42, .mint),
            (0.82, 0.16, 14 * scale, 0.58, .orange),
            (0.91, 0.39, 28 * scale, 0.36, .pink),
            (0.17, 0.56, 12 * scale, 0.5, .white),
            (0.68, 0.58, 17 * scale, 0.44, .blue),
            (0.35, 0.75, 30 * scale, 0.34, .yellow),
            (0.58, 0.88, 12 * scale, 0.48, .cyan),
            (0.86, 0.82, 22 * scale, 0.4, .mint)
        ]
    }

    private var paletteDotItems: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] {
        let scale = max(canvasSize.width, canvasSize.height) / 420
        return [
            (0.14, 0.17, 24 * scale, 0.82),
            (0.29, 0.10, 14 * scale, 0.74),
            (0.82, 0.18, 28 * scale, 0.78),
            (0.91, 0.42, 16 * scale, 0.68),
            (0.18, 0.76, 30 * scale, 0.76),
            (0.70, 0.88, 20 * scale, 0.72)
        ]
    }

    private var mediumStarItems: [(position: CGPoint, size: CGSize, opacity: Double)] {
        let baseScale = canvasSize.width / 326
        let sizes: [CGFloat] = [60, 24, 42, 18, 36, 52, 22, 34, 46, 28].map { $0 * baseScale }
        let points: [CGPoint] = [
            CGPoint(x: canvasSize.width * 0.10, y: canvasSize.height * 0.13),
            CGPoint(x: canvasSize.width * 0.28, y: canvasSize.height * 0.10),
            CGPoint(x: canvasSize.width * 0.18, y: canvasSize.height * 0.33),
            CGPoint(x: canvasSize.width * 0.43, y: canvasSize.height * 0.27),
            CGPoint(x: canvasSize.width * 0.34, y: canvasSize.height * 0.52),
            CGPoint(x: canvasSize.width * 0.60, y: canvasSize.height * 0.45),
            CGPoint(x: canvasSize.width * 0.50, y: canvasSize.height * 0.70),
            CGPoint(x: canvasSize.width * 0.76, y: canvasSize.height * 0.62),
            CGPoint(x: canvasSize.width * 0.68, y: canvasSize.height * 0.86),
            CGPoint(x: canvasSize.width * 0.90, y: canvasSize.height * 0.82)
        ]

        return zip(points, sizes).enumerated().map { index, item in
            let (point, size) = item
            return (
                position: point,
                size: CGSize(width: size, height: size),
                opacity: index % 2 == 0 ? 0.9 : 0.65
            )
        }
    }

    private var scrapbookDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy\nMMMM\nd"
        return formatter.string(from: selectedDate)
    }
}

private struct DecorationBurstShape: Shape {
    let points: Int
    let innerRatio: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadiusX = rect.width / 2
        let outerRadiusY = rect.height / 2
        let count = max(points, 4) * 2
        var path = Path()

        for index in 0..<count {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * 2 * .pi / CGFloat(count)
            let radius = index.isMultiple(of: 2) ? 1 : innerRatio
            let point = CGPoint(
                x: center.x + cos(angle) * outerRadiusX * radius,
                y: center.y + sin(angle) * outerRadiusY * radius
            )
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }

        path.closeSubpath()
        return path
    }
}

private enum PaletteColorExtractor {
    static func colors(from placedStickers: [StickerItem], maxCount: Int = 6) -> [Color] {
        var buckets: [Int: (count: Int, red: CGFloat, green: CGFloat, blue: CGFloat)] = [:]

        for item in placedStickers {
            let image = item.sticker.imageWithoutStroke
            guard let cgImage = image.cgImage else { continue }

            let width = 22
            let height = 22
            let bytesPerPixel = 4
            let bytesPerRow = width * bytesPerPixel
            var pixels = [UInt8](repeating: 0, count: width * height * bytesPerPixel)

            guard let context = CGContext(
                data: &pixels,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { continue }

            context.interpolationQuality = .medium
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

            stride(from: 0, to: pixels.count, by: bytesPerPixel).forEach { offset in
                let alpha = CGFloat(pixels[offset + 3]) / 255
                guard alpha > 0.22 else { return }

                let red = CGFloat(pixels[offset]) / 255
                let green = CGFloat(pixels[offset + 1]) / 255
                let blue = CGFloat(pixels[offset + 2]) / 255
                let brightness = max(red, green, blue)
                let saturation = brightness == 0 ? 0 : (brightness - min(red, green, blue)) / brightness

                guard brightness > 0.16, brightness < 0.96, saturation > 0.1 else { return }

                let key = (Int(red * 5) << 16) | (Int(green * 5) << 8) | Int(blue * 5)
                var bucket = buckets[key] ?? (0, 0, 0, 0)
                bucket.count += 1
                bucket.red += red
                bucket.green += green
                bucket.blue += blue
                buckets[key] = bucket
            }
        }

        let extracted = buckets.values
            .filter { $0.count > 3 }
            .sorted { $0.count > $1.count }
            .prefix(maxCount)
            .map {
                Color(
                    red: Double($0.red / CGFloat($0.count)),
                    green: Double($0.green / CGFloat($0.count)),
                    blue: Double($0.blue / CGFloat($0.count))
                )
            }

        return extracted.isEmpty ? [.pink, .yellow, .mint, .cyan, .orange, .purple] : Array(extracted)
    }
}

private struct FruitFrameView: View {
    let style: CanvasDecorationStyle
    let frameSize: CGSize

    var body: some View {
        ZStack {
            switch style {
            case .tomatoFrame:
                tomatoFrame
            case .watermelonFrame:
                watermelonFrame
            case .grapeFrame:
                grapeFrame
            case .lemonFrame:
                lemonFrame
            default:
                EmptyView()
            }
        }
        .frame(width: frameSize.width, height: frameSize.height)
    }

    private var cornerRadius: CGFloat {
        min(frameSize.width, frameSize.height) * 0.16
    }

    private var tomatoFrame: some View {
        photoFrame(
            primary: .red,
            accent: .pink,
            fruitSymbol: "🍅",
            decorationColors: [.yellow, .white]
        )
    }

    private var watermelonFrame: some View {
        photoFrame(
            primary: .green,
            accent: .red,
            fruitSymbol: "🍉",
            decorationColors: [.pink, .white]
        )
    }

    private var grapeFrame: some View {
        photoFrame(
            primary: .purple,
            accent: .indigo,
            fruitSymbol: "🍇",
            decorationColors: [.mint, .white]
        )
    }

    private var lemonFrame: some View {
        photoFrame(
            primary: .yellow,
            accent: .orange,
            fruitSymbol: "🍋",
            decorationColors: [.yellow, .white]
        )
    }

    private func photoFrame(
        primary: Color,
        accent: Color,
        fruitSymbol: String,
        decorationColors: [Color]
    ) -> some View {
        ZStack {
            // 참고 이미지처럼 두께감 있는 손그림 사각 프레임을 겹쳐 그립니다.
            SketchedRoundedRectangle(wobble: 0.025)
                .stroke(
                    primary.opacity(0.96),
                    style: StrokeStyle(
                        lineWidth: max(6, frameSize.width * 0.038),
                        lineCap: .round,
                        lineJoin: .round
                    )
                )

            SketchedRoundedRectangle(wobble: 0.014)
                .stroke(
                    accent.opacity(0.68),
                    style: StrokeStyle(
                        lineWidth: max(2, frameSize.width * 0.012),
                        lineCap: .round,
                        lineJoin: .round,
                        dash: [max(3, frameSize.width * 0.018), max(2, frameSize.width * 0.012)]
                    )
                )
                .padding(max(4, frameSize.width * 0.018))

            Text(fruitSymbol)
                .font(.system(size: max(34, frameSize.width * 0.19)))
                .shadow(color: .black.opacity(0.22), radius: 2, x: 0, y: 2)
                .position(x: frameSize.width * 0.5, y: frameSize.height * 0.055)

            ForEach(Array(photoFrameDecorationPoints.enumerated()), id: \.offset) { index, point in
                DecorationStarShape()
                    .fill(decorationColors[index % decorationColors.count])
                    .frame(
                        width: frameSize.width * point.size,
                        height: frameSize.width * point.size
                    )
                    .rotationEffect(.degrees(Double(index * 17) - 24))
                    .shadow(color: .black.opacity(0.16), radius: 1, x: 0, y: 1)
                    .position(
                        x: frameSize.width * point.x,
                        y: frameSize.height * point.y
                    )
            }
        }
    }

    private var photoFrameDecorationPoints: [(x: CGFloat, y: CGFloat, size: CGFloat)] {
        [
            (0.03, 0.31, 0.045),
            (0.08, 0.43, 0.032),
            (0.04, 0.58, 0.055),
            (0.10, 0.72, 0.038),
            (0.17, 0.91, 0.052),
            (0.31, 0.96, 0.032),
            (0.82, 0.93, 0.044)
        ]
    }

    private func sketchFrame(color: Color, accent: Color) -> some View {
        ZStack {
            SketchedRoundedRectangle(wobble: 0.045)
                .stroke(color.opacity(0.88), style: StrokeStyle(lineWidth: max(5, frameSize.width * 0.04), lineCap: .round, lineJoin: .round))
            SketchedRoundedRectangle(wobble: 0.032)
                .stroke(accent.opacity(0.5), style: StrokeStyle(lineWidth: max(2, frameSize.width * 0.016), lineCap: .round, lineJoin: .round))
                .padding(max(5, frameSize.width * 0.028))
        }
    }

    private func seedPosition(_ index: Int) -> CGPoint {
        let points: [(CGFloat, CGFloat)] = [
            (0.25, 0.18), (0.5, 0.13), (0.75, 0.18), (0.87, 0.42),
            (0.75, 0.82), (0.5, 0.87), (0.25, 0.82), (0.13, 0.42)
        ]
        let point = points[index % points.count]
        return CGPoint(x: frameSize.width * point.0, y: frameSize.height * point.1)
    }

    private func grapePosition(_ index: Int) -> CGPoint {
        let points: [(CGFloat, CGFloat)] = [
            (0.06, 0.12), (0.13, 0.08), (0.20, 0.14),
            (0.80, 0.12), (0.88, 0.08), (0.94, 0.16),
            (0.07, 0.86), (0.15, 0.92), (0.23, 0.84),
            (0.78, 0.86), (0.86, 0.92), (0.94, 0.84),
            (0.08, 0.48), (0.92, 0.48), (0.48, 0.08),
            (0.52, 0.92), (0.16, 0.28), (0.84, 0.72)
        ]
        let point = points[index % points.count]
        return CGPoint(x: frameSize.width * point.0, y: frameSize.height * point.1)
    }

    private func tomatoDotPosition(_ index: Int) -> CGPoint {
        let points: [(CGFloat, CGFloat)] = [
            (0.12, 0.22), (0.87, 0.25), (0.16, 0.78), (0.84, 0.76), (0.50, 0.92)
        ]
        let point = points[index % points.count]
        return CGPoint(x: frameSize.width * point.0, y: frameSize.height * point.1)
    }

    private func lemonSegmentPoint(_ index: Int) -> CGPoint {
        let angle = CGFloat(index) * .pi / 4 + .pi / 8
        let radiusX = frameSize.width * 0.34
        let radiusY = frameSize.height * 0.28
        return CGPoint(
            x: frameSize.width * 0.5 + cos(angle) * radiusX,
            y: frameSize.height * 0.5 + sin(angle) * radiusY
        )
    }
}

private struct DecorationStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.42
        var path = Path()

        for index in 0..<10 {
            let angle = CGFloat(index) * .pi / 5 - .pi / 2
            let radius = index.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )

            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }
}

private struct SketchedRoundedRectangle: Shape {
    let wobble: CGFloat

    func path(in rect: CGRect) -> Path {
        let inset = min(rect.width, rect.height) * 0.06
        let left = rect.minX + inset
        let right = rect.maxX - inset
        let top = rect.minY + inset
        let bottom = rect.maxY - inset
        let radius = min(rect.width, rect.height) * 0.16
        var path = Path()

        path.move(to: CGPoint(x: left + radius * 0.9, y: top + rect.height * wobble))
        path.addCurve(
            to: CGPoint(x: right - radius, y: top - rect.height * wobble * 0.5),
            control1: CGPoint(x: rect.midX * 0.72, y: top - rect.height * wobble),
            control2: CGPoint(x: rect.midX * 1.26, y: top + rect.height * wobble)
        )
        path.addQuadCurve(
            to: CGPoint(x: right + rect.width * wobble * 0.28, y: top + radius),
            control: CGPoint(x: right, y: top)
        )
        path.addCurve(
            to: CGPoint(x: right - rect.width * wobble * 0.2, y: bottom - radius),
            control1: CGPoint(x: right + rect.width * wobble, y: rect.midY * 0.82),
            control2: CGPoint(x: right - rect.width * wobble * 0.65, y: rect.midY * 1.18)
        )
        path.addQuadCurve(
            to: CGPoint(x: right - radius, y: bottom + rect.height * wobble * 0.34),
            control: CGPoint(x: right, y: bottom)
        )
        path.addCurve(
            to: CGPoint(x: left + radius, y: bottom - rect.height * wobble * 0.25),
            control1: CGPoint(x: rect.midX * 1.25, y: bottom + rect.height * wobble),
            control2: CGPoint(x: rect.midX * 0.74, y: bottom - rect.height * wobble)
        )
        path.addQuadCurve(
            to: CGPoint(x: left - rect.width * wobble * 0.26, y: bottom - radius),
            control: CGPoint(x: left, y: bottom)
        )
        path.addCurve(
            to: CGPoint(x: left + rect.width * wobble * 0.18, y: top + radius),
            control1: CGPoint(x: left - rect.width * wobble, y: rect.midY * 1.16),
            control2: CGPoint(x: left + rect.width * wobble * 0.52, y: rect.midY * 0.83)
        )
        path.addQuadCurve(
            to: CGPoint(x: left + radius * 0.9, y: top + rect.height * wobble),
            control: CGPoint(x: left, y: top)
        )
        return path
    }
}

private struct LeafDoodleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control1: CGPoint(x: rect.width * 0.22, y: rect.minY),
            control2: CGPoint(x: rect.width * 0.78, y: rect.minY + rect.height * 0.12)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.midY),
            control1: CGPoint(x: rect.width * 0.78, y: rect.maxY - rect.height * 0.12),
            control2: CGPoint(x: rect.width * 0.22, y: rect.maxY)
        )
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.midY))
        path.addCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.midY),
            control1: CGPoint(x: rect.width * 0.42, y: rect.midY - rect.height * 0.18),
            control2: CGPoint(x: rect.width * 0.65, y: rect.midY + rect.height * 0.18)
        )
        return path
    }
}

private struct SeedShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}
