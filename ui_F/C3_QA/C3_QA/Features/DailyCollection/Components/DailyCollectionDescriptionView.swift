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
    
    /// 저장 버튼을 눌렀을 때 실행할 동작
    let saveAction: () -> Void
    


    var body: some View {
        if isEditingDescription {
            descriptionEditor
        } else {
            descriptionText
        }
    }

    /// 기존 설명 수정 화면
    private var descriptionEditor: some View {
        VStack(spacing: 25) {
            TextField(
                "",
                text: $editedDescription, axis: .vertical) ///axis: 어느 방향으로 움직이는지에 대한 '기준 축'
            .font(.body)
            .foregroundStyle(.white)
            .lineLimit(4...8) /// 여러 줄 입력 허용
            .scrollContentBackground(.hidden)
            .padding(.horizontal, 20)
            .padding(.vertical, 16) // 텍스트 박스 여백 조율
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 15)) // 상단 이미지의 곡률과 동일하게 조정
            .frame(minHeight: 120, alignment: .top)
            .focused(isDescriptionFocused)
            
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button {
                        /// 입력 포커스를 해제해서 키보드 내림
                        isDescriptionFocused.wrappedValue = false
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44) /// 터치 영역 확보
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            
            HStack(spacing: 12) {
                cancelButton
                saveButton
            }
        }
    }

    /// 수정 취소 버튼
    private var cancelButton: some View {
        Button {
            isDescriptionFocused.wrappedValue = false
            editedDescription = description ?? ""
            isEditingDescription = false
        } label: {
            Text("취소")
                .font(.title3)
                .bold()
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 53)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 30))
        }
    }

    /// 수정 내용 저장 버튼
    private var saveButton: some View {
        Button {
            saveAction()
        } label: {
            Text("저장")
                .font(.title3)
                .bold()
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 53)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 30))
        }
    }

    /// 작성된 설명 화면
    private var descriptionText: some View {
        Group {
            if let description, !description.isEmpty {
                Text(description)
                    .font(.body)
                    .foregroundStyle(.white)
                    .lineSpacing(10)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
            } else {
                Text("작성된 기록이 없습니다.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
    }
}
