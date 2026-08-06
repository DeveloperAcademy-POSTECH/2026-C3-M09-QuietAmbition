//
//  DailyCollectionDescriptionView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionDescriptionView

/// 상세 화면에서 하루 모음 설명을 보여주거나 수정하는 View
/// 수정 모드일 때는 TextField와 저장/취소 버튼을 표시
struct DailyCollectionDescriptionView: View {
    
    /// 기존에 저장된 설명 텍스트
    let description: String?

    /// 사용자가 수정 중인 설명 텍스트
    @Binding var editedDescription: String
    /// 현재 수정 상태인지 여부
    @Binding var isEditingDescription: Bool

    /// 설명 입력 창의 키보드 포커스 상태
    let isDescriptionFocused: FocusState<Bool>.Binding
    


    var body: some View {
        if isEditingDescription {
            descriptionEditor
        } else {
            descriptionText
        }
    }

    /// 기존 설명 수정 화면
    private var descriptionEditor: some View {
        TextField(
            "",text: $editedDescription, axis: .vertical)///axis: 어느 방향으로 움직이는지에 대한 '기준 축'
        
        .font(.body)
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .lineLimit(4...8) /// 여러 줄 입력 허용
        .scrollContentBackground(.hidden)
        .padding(.horizontal, 20)
        .padding(.vertical, 16) /// 텍스트 박스 여백 조율
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 15)) /// 상단 이미지의 곡률과 동일하게 조정
        .frame(height: 180, alignment: .top) // [+ 수정] 텍스트 박스 높이 고정 + 표시 범위를 넘어가는 텍스트는 박스 내부에서 스크롤
        .focused(isDescriptionFocused)

    }

    /// 작성된 설명 화면
    private var descriptionText: some View {
        Group {
            if let description, !description.isEmpty {
                
                // [+ 수정] 텍스트 부분만 스크롤이 되게끔 수정
                ScrollView(.vertical) {
                    Text(description)
                        .font(.body)
                        .foregroundStyle(.white)
                        .lineSpacing(10)
                        .multilineTextAlignment(.center)
                    
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal, 4)
                    }
                .frame(height: 180)
                .scrollIndicators(.hidden)

            } else {
                Text("작성된 기록이 없습니다.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
    }
}
