//
//  ContentView.swift
//  C3_layoutView
//
//  Created by unsistty on 5/30/26.
//
import SwiftUI

// fullScreenCover(item:)에 사용할 수 있도록 편집 대상 레이아웃 인덱스를 감싸는 래퍼입니다.
struct EditingLayoutItem: Identifiable {
    let id: Int          // == 레이아웃 인덱스 (0/1/2)
    var index: Int { id }
}

// 레이아웃 선택 화면입니다.
// 배경 이미지와 누끼 스티커들을 받아서 3가지 배치안을 미리 보여주고,
// 사용자가 선택한 배치안을 다음 화면(LayoutText)으로 넘깁니다.
struct LayoutSelect: View {
    @Binding var path: [AppRoute]

    // 현재 선택된 레이아웃 번호입니다.
    // 0, 1, 2 중 하나를 저장합니다.
    @State private var selectedLayoutIndex = 0

    // 3개 레이아웃 각각의 편집본입니다. 편집되지 않은 레이아웃은 nil로 두고 원본을 렌더링합니다.
    @State private var editedStates: [EditedLayoutState?] = [nil, nil, nil]

    // 현재 편집 화면(fullScreenCover)으로 띄울 레이아웃입니다.
    @State private var editingItem: EditingLayoutItem? = nil

    // 메인 미리보기를 길게 눌러 원본과 편집본을 비교할 때 사용합니다.
    @State private var isShowingOriginal = false

    // 롱프레스 안내 토스트를 보여줄지 여부입니다.
    @State private var isShowingToast = true

    @State private var showBackAlert = false

    // 사용자가 선택한 배경 이미지 상태입니다.
    // 이미지 데이터, 비율, 확대/축소값, 위치값을 포함합니다.
    let backgroundState: BackgroundImageState


    // 사용자가 선택한 누끼 스티커 배열입니다.
    // 메인, 보조, 장식 카테고리로 나누어 사용됩니다.
    let stickers: [Sticker]
    let selectedDate: Date

    // LayoutSelect를 만들 때 필요한 데이터를 받는 초기화 함수입니다.
    // 기본값을 넣어두면 프리뷰나 테스트 시에도 화면을 쉽게 띄울 수 있습니다.
    init(
        path: Binding<[AppRoute]>,
        backgroundState: BackgroundImageState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero),
        stickers: [Sticker] = [],
        selectedDate: Date = Date()
    ) {
        self._path = path
        self.backgroundState = backgroundState
        self.stickers = stickers
        self.selectedDate = selectedDate
    }

    // LayoutOptionPreview와 같은 비율 계산을 사용해서,
    // 가운데 영역 안에서 미리보기들이 넘치지 않도록 가로 길이를 정합니다.
    private var previewHeightMultiplier: CGFloat {
        switch backgroundState.ratio {
        case "3:4": return 420 / 326
        case "4:3": return 244 / 326
        case "9:16": return 580 / 326
        case "16:9": return 184 / 326
        default: return 1
        }
    }

    // 세 레이아웃 중 하나라도 편집본이 있으면 true 입니다.
    private var hasAnyEdit: Bool {
        editedStates.contains { $0 != nil }
    }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                let horizontalPadding: CGFloat = 24
                let thumbnailSpacing: CGFloat = 12
                let contentSpacing: CGFloat = 14
                let guideTextHeight: CGFloat = 34
                let maxContentWidth = geometry.size.width - horizontalPadding * 2
                let thumbnailWidth = max(64, (maxContentWidth - thumbnailSpacing * 2) / 3)
                let thumbnailHeight = thumbnailWidth * previewHeightMultiplier
                let remainingHeight = geometry.size.height - thumbnailHeight - guideTextHeight - contentSpacing * 4
                let mainPreviewWidth = min(maxContentWidth, max(120, remainingHeight / previewHeightMultiplier))
                let mainPreviewHeight = mainPreviewWidth * previewHeightMultiplier

                VStack(spacing: contentSpacing) {
                    Spacer(minLength: 0)

                    // 현재 선택된 레이아웃을 크게 보여주는 메인 미리보기입니다.
                    ZStack(alignment: .topTrailing) {
                        // 원본과 편집본을 항상 동일한 크기의 상자 안에서 렌더링합니다.
                        // 원본을 항상 아래에 깔아두고 편집본을 opacity로만 토글하여
                        // 롱 프레스 중에도 뷰 트리 구조가 바뀌지 않게 해 제스처가 취소되지 않도록 합니다.
                        ZStack {
                            if stickers.count <= 3 || stickers.count >= 7 {
                                AnyLayoutPreview(
                                    backgroundState: backgroundState,
                                    stickers: stickers,
                                    optionIndex: selectedLayoutIndex,
                                    previewWidth: mainPreviewWidth,
                                    cornerRadius: 16,
                                    showsBorder: false
                                )
                            } else {
                                LayoutOptionPreview(
                                    backgroundState: backgroundState,
                                    stickers: stickers,
                                    optionIndex: selectedLayoutIndex,
                                    previewWidth: mainPreviewWidth,
                                    cornerRadius: 16,
                                    showsBorder: false
                                )
                            }

                            // 편집본이 있으면 원본 위에 겹쳐 보여주고, 롱 프레스 중에는 숨겨 원본을 노출합니다.
                            if let edited = editedStates[selectedLayoutIndex],
                               edited.canvasSize.width > 0 {
                                EditedCanvasSnapshot(
                                    backgroundState: backgroundState,
                                    placedStickers: edited.placedStickers,
                                    canvasSize: edited.canvasSize,
                                    selectedLayoutIndex: selectedLayoutIndex,
                                    decorationStyle: edited.decorationStyle,
                                    selectedDate: selectedDate,
                                    cornerRadius: 0,
                                    showsBorder: false
                                )
                                .scaleEffect(mainPreviewWidth / edited.canvasSize.width)
                                .frame(width: mainPreviewWidth, height: mainPreviewHeight)
                                .opacity(isShowingOriginal ? 0 : 1)
                            }
                        }
                        .frame(width: mainPreviewWidth, height: mainPreviewHeight)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 5)
                        }
                        .contentShape(Rectangle())
                        // 미리보기를 길게 누르면 원본을 보여주고, 떼면 편집본으로 돌아옵니다.
                        .onLongPressGesture(minimumDuration: 0.2, maximumDistance: .infinity) {
                            // 길게 누름 완료 시 별도 동작 없음
                        } onPressingChanged: { pressing in
                            isShowingOriginal = pressing
                        }

                        // 메인 미리보기 우측 상단의 편집 버튼입니다.
                        Button {
                            editingItem = EditingLayoutItem(id: selectedLayoutIndex)
                        } label: {
                            Text("편집")
                                .font(.system(size: 13))
                                .bold()
                                .foregroundStyle(.white)
                                .frame(maxWidth: 65)
                                .frame(height: 30)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Capsule())
                        }
                        .padding(.top, 16)
                        .padding(.trailing, 16)
                    }
                    .frame(width: mainPreviewWidth, height: mainPreviewHeight)
                    .overlay(alignment: .top) {
                        // 화면 진입 시 잠깐 떴다가 사라지는 롱프레스 안내 토스트입니다.
                        if isShowingToast {
                            ToastView(message: "화면을 꾹 눌러서 원본을 확인해보세요")
                                .padding(.top, 8)
                                .onAppear {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                        withAnimation { isShowingToast = false }
                                    }
                                }
                        }
                    }

                    // 사용자에게 선택 방법을 알려주는 안내 문구입니다.
                    Text("3가지 배치 중 가장 마음에 드는 사진 한 장을 선택해주세요.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, minHeight: guideTextHeight, alignment: .center)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // 하단의 3가지 레이아웃 썸네일 버튼 영역입니다.
                    HStack(spacing: thumbnailSpacing) {
                        ForEach(0..<3, id: \.self) { index in
                            LayoutThumbnailButton(
                                backgroundState: backgroundState,
                                stickers: stickers,
                                optionIndex: index,
                                isSelected: selectedLayoutIndex == index,
                                previewWidth: thumbnailWidth,
                                editedState: editedStates[index],
                                selectedDate: selectedDate
                            ) {
                                // 썸네일을 누르면 해당 레이아웃 번호가 선택됩니다.
                                selectedLayoutIndex = index
                            }
                            .frame(width: thumbnailWidth, height: thumbnailHeight)
                            // .clipped()
                            .contentShape(Rectangle())
                        }
                    }
                    .frame(width: maxContentWidth+30, height: thumbnailHeight+30, alignment: .center)

                    Spacer(minLength: 0)
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }

            // 선택한 레이아웃 번호를 가지고 다음 화면으로 이동하는 버튼입니다.
            Button {
                path.append(.layoutTextView(
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    diaryText: "",
                    editedLayoutState: editedStates[selectedLayoutIndex],
                    selectedDate: selectedDate
                ))
            } label: {
                Text("선택하기")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, maxHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 20)
            .tint(.white)
            .foregroundStyle(.black)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .navigationTitle("레이아웃 선택")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    if hasAnyEdit {
                        showBackAlert = true
                    } else if !path.isEmpty {
                        path.removeLast()
                    }
                } label: {
                    Image(systemName: "chevron.backward")
                        .foregroundStyle(.white)
                }
            }
        }
        .alert("뒤로 가면 현재까지의 편집 내용은 사라집니다. 정말 사진 선택 화면으로 돌아가시겠습니까?", isPresented: $showBackAlert) {
            Button("취소", role: .cancel) { }
            Button("돌아가기", role: .destructive) {
                if !path.isEmpty { path.removeLast() }
            }
        }
        .fullScreenCover(item: $editingItem) { item in
            EditView(
                path: $path,
                backgroundState: backgroundState,
                stickers: stickers,
                editedLayoutState: editedStates[item.index],
                diaryText: "",
                selectedLayoutIndex: item.index,
                selectedDate: selectedDate,
                onCommit: { newState in
                    editedStates[item.index] = newState
                    isShowingToast = true   // 편집 완료 후 다시 안내
                },
                onRevert: { editedStates[item.index] = nil }
            )
        }
    }
}

// Xcode Canvas에서 LayoutSelect 화면을 미리보기로 확인하기 위한 코드입니다.
#Preview {
    LayoutSelect(path: .constant([]))
}
