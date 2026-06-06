//
//  AnyLayoutPreview.swift
//  C3_QA
//

import SwiftUI

// 스티커 개수에 따라 자동으로 맞는 레이아웃 미리보기를 보여주는 View
// 1-3개: SmallLayoutPreview
// 4-6개: MediumLayoutPreview
// 7-9개: 미정
struct AnyLayoutPreview: View {
    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let optionIndex: Int
    let previewWidth: CGFloat
    var cornerRadius: CGFloat = 16
    var showsBorder: Bool = true
    
    var body: some View {
        if stickers.count <= 3 {
            SmallLayoutPreview(
                backgroundState: backgroundState,
                stickers: stickers,
                optionIndex: optionIndex,
                previewWidth: previewWidth,
                cornerRadius: cornerRadius,
                showsBorder: showsBorder
            )
        } else if stickers.count <= 6 {
            // TODO: 다른 팀원 파일 연결
            // MediumLayoutPreview(
            //     backgroundState: backgroundState,
            //     stickers: stickers,
            //     optionIndex: optionIndex,
            //     previewWidth: previewWidth,
            //     cornerRadius: cornerRadius,
            //     showsBorder: showsBorder
            // )
            SmallLayoutPreview( // 임시로 SmallLayoutPreview 사용
                backgroundState: backgroundState,
                stickers: stickers,
                optionIndex: optionIndex,
                previewWidth: previewWidth,
                cornerRadius: cornerRadius,
                showsBorder: showsBorder
            )
        } else {
            // TODO: 7-9개 미정
            SmallLayoutPreview( // 임시로 SmallLayoutPreview 사용
                backgroundState: backgroundState,
                stickers: stickers,
                optionIndex: optionIndex,
                previewWidth: previewWidth,
                cornerRadius: cornerRadius,
                showsBorder: showsBorder
            )
        }
    }
}
