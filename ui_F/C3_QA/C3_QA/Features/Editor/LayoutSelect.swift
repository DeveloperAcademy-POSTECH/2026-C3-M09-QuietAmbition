//
//  ContentView.swift
//  C3_layoutView
//
//  Created by unsistty on 5/30/26.
//

import SwiftUI

// 레이아웃 선택 화면입니다.
// 배경 이미지와 누끼 스티커들을 받아서 3가지 배치안을 미리 보여주고,
// 사용자가 선택한 배치안을 다음 화면(LayoutText)으로 넘깁니다.
struct LayoutSelect: View {
    @Binding var path: [AppRoute]

    // 현재 선택된 레이아웃 번호입니다.
    // 0, 1, 2 중 하나를 저장합니다.
    @State private var selectedLayoutIndex = 0

    // 사용자가 선택한 배경 이미지 상태입니다.
    // 이미지 데이터, 비율, 확대/축소값, 위치값을 포함합니다.
    let backgroundState: BackgroundImageState
    

    // 사용자가 선택한 누끼 스티커 배열입니다.
    // 메인, 보조, 장식 카테고리로 나누어 사용됩니다.
    let stickers: [Sticker]
    let selectedDate: Date
    @Binding var editedPlacedStickers: [StickerItem]?

    // LayoutSelect를 만들 때 필요한 데이터를 받는 초기화 함수입니다.
    // 기본값을 넣어두면 프리뷰나 테스트 시에도 화면을 쉽게 띄울 수 있습니다.
    init(
        path: Binding<[AppRoute]>,
        backgroundState: BackgroundImageState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero),
        stickers: [Sticker] = [],
        selectedDate: Date = Date(),
        editedPlacedStickers: Binding<[StickerItem]?> = .constant(nil)
    ) {
        self._path = path
        self.backgroundState = backgroundState
        self.stickers = stickers
        self.selectedDate = selectedDate
        self._editedPlacedStickers = editedPlacedStickers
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

                VStack(spacing: contentSpacing) {
                    Spacer(minLength: 0)

                    // 현재 선택된 레이아웃을 크게 보여주는 메인 미리보기입니다.
                    if stickers.count <= 3 || stickers.count >= 7 {
                        AnyLayoutPreview(
                            backgroundState: backgroundState,
                            stickers: stickers,
                            optionIndex: selectedLayoutIndex,
                            previewWidth: mainPreviewWidth
                        )
                    } else {
                        LayoutOptionPreview(
                            backgroundState: backgroundState,
                            stickers: stickers,
                            optionIndex: selectedLayoutIndex,
                            previewWidth: mainPreviewWidth
                        )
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
                                previewWidth: thumbnailWidth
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
                editedPlacedStickers = nil
                path.append(.layoutTextView(
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    diaryText: "",
                    editedLayoutState: nil,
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
    }
}

// Xcode Canvas에서 LayoutSelect 화면을 미리보기로 확인하기 위한 코드입니다.
#Preview {
    LayoutSelect(path: .constant([]))
}
