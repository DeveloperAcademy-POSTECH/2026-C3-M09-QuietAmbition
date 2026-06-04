//
//  DailyCollectionDescriptionView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionDescriptionView

/// 상세 화면에서 하루 모음 설명을 보여주거나 수정하는 View
/// 수정 모드일 때는 TextEditor와 저장/취소 버튼을 표시
struct DailyCollectionDescriptionView: View {
    
    /// 기존에 저장된 설명 텍스트
    let description: String?

    /// 사용자가 수정 중인 설명 텍스트
    @Binding var editedDescription: String
    /// 현재 수정 상태인지 여부
    @Binding var isEditingDescription: Bool

    /// 저장 버튼을 눌렀을 때 실행할 동작
    let saveAction: () -> Void

    var body: some View {
        if isEditingDescription {
            descriptionEditor
        } else {
            descriptionText
        }
    }

    /// 설명 수정 화면
    private var descriptionEditor: some View {
        VStack(spacing: 12) {
            TextEditor(text: $editedDescription)
                .font(.system(size: 15))
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .frame(minHeight: 120)

            HStack(spacing: 12) {
                cancelButton
                saveButton
            }
        }
    }

    /// 수정 취소 버튼
    private var cancelButton: some View {
        Button {
            editedDescription = description ?? ""
            isEditingDescription = false
        } label: {
            Text("취소")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    /// 수정 내용 저장 버튼
    private var saveButton: some View {
        Button {
            saveAction()
        } label: {
            Text("저장")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    /// 작성된 설명 화면
    private var descriptionText: some View {
        Group {
            if let description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .lineSpacing(10)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
            } else {
                Text("작성된 기록이 없습니다.")
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
