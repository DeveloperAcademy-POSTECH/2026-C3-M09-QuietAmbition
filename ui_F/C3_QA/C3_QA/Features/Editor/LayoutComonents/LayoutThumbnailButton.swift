//
//  Untitled.swift
//  C3_QA
//
//  Created by QuietAmbition on 6/5/26.
//
import SwiftUI

// 3가지 레이아웃 중 하나를 작게 보여주는 썸네일 버튼입니다.
struct LayoutThumbnailButton: View {
    // 배경 이미지 상태입니다.
    let backgroundState: BackgroundImageState

    // 미리보기에 배치할 스티커 배열입니다.
    let stickers: [Sticker]

    // 이 썸네일이 보여줄 레이아웃 번호입니다.
    let optionIndex: Int

    // 현재 선택된 썸네일인지 여부입니다.
    let isSelected: Bool

    // 썸네일 미리보기의 가로 길이입니다.
    var previewWidth: CGFloat = 90

    // 편집본이 있으면 원본 대신 편집된 스냅샷을 보여줍니다.
    var editedState: EditedLayoutState? = nil

    // 편집본 미리보기에 사용할 선택된 날짜입니다.
    let selectedDate: Date

    // 썸네일을 눌렀을 때 실행할 동작입니다.
    let action: () -> Void

    // 원본 미리보기(AnyLayoutPreview)와 동일한 비율로 상자 크기를 맞추기 위한 높이 배수입니다.
    private var previewHeightMultiplier: CGFloat {
        switch backgroundState.ratio {
        case "3:4":  return 420 / 326
        case "4:3":  return 244 / 326
        case "9:16": return 580 / 326
        case "16:9": return 184 / 326
        default:     return 1
        }
    }

    var body: some View {
        // 원본과 편집본이 항상 같은 크기의 상자를 차지하도록 고정 크기를 계산합니다.
        let boxWidth = previewWidth * 0.85
        let boxHeight = boxWidth * previewHeightMultiplier

        Button(action: action) {
            // 작은 크기의 레이아웃 미리보기입니다.
            Group {
                if let editedState, editedState.canvasSize.width > 0 {
                    EditedCanvasSnapshot(
                        backgroundState: backgroundState,
                        placedStickers: editedState.placedStickers,
                        canvasSize: editedState.canvasSize,
                        selectedLayoutIndex: optionIndex,
                        decorationStyle: editedState.decorationStyle,
                        informationStyles: editedState.informationStyles,
                        informationPositions: editedState.informationPositions,
                        informationScales: editedState.informationScales,
                        selectedDate: selectedDate,
                        cornerRadius: 0,
                        showsBorder: false
                    )
                    .scaleEffect(boxWidth / editedState.canvasSize.width)
                    .frame(width: boxWidth, height: boxHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                } else {
                    AnyLayoutPreview(
                        backgroundState: backgroundState,
                        stickers: stickers,
                        optionIndex: optionIndex,
                        previewWidth: boxWidth,
                        cornerRadius: 13,
                        showsBorder: false
                    )
                }
            }
            .frame(width: boxWidth, height: boxHeight)
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .strokeBorder(isSelected ? Color.white : Color.clear, lineWidth: 2)
            }
        }
        // 버튼 기본 효과를 제거해서 이미지 썸네일처럼 보이게 합니다.
        .buttonStyle(.plain)
    }
}
