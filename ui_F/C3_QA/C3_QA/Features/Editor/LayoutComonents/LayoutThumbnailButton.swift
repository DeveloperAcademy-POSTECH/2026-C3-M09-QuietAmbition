//
//  Untitled.swift
//  C3_QA
//
//  Created by unsistty on 6/5/26.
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

    // 썸네일을 눌렀을 때 실행할 동작입니다.
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // 작은 크기의 레이아웃 미리보기입니다.
            LayoutOptionPreview(
                backgroundState: backgroundState,
                stickers: stickers,
                optionIndex: optionIndex,
                previewWidth: previewWidth,
                cornerRadius: 13,
                showsBorder: false
            )
//            AnyLayoutPreview(
//                backgroundState: backgroundState,
//                stickers: stickers,
//                optionIndex: optionIndex,
//                previewWidth: 90,
//                cornerRadius: 13,
//                showsBorder: false
//            )
            .overlay {
                // 선택된 썸네일이면 흰색 테두리를 보여주고,
                // 선택되지 않은 썸네일이면 테두리를 숨깁니다.
                RoundedRectangle(cornerRadius: 13)
                    .stroke(isSelected ? Color.white : Color.clear, lineWidth: 4)
            }
        }
        // 버튼 기본 효과를 제거해서 이미지 썸네일처럼 보이게 합니다.
        .buttonStyle(.plain)
    }
}
