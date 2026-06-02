//
//  DailyCollectionDateRow.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionDateRow

/// 상세 화면 상단의 날짜와 더보기 버튼 영역
/// 더보기 버튼을 누르면 수정/삭제 옵션 메뉴를 표시
struct DailyCollectionDateRow: View {
    
    /// 상세 화면에 표시할 날짜 텍스트
    let dateText: String

    /// 옵션 메뉴 표시 여부
    @Binding var isShowingOptionMenu: Bool

    /// 수정 버튼을 눌렀을 때 실행할 동작
    let editAction: () -> Void
    /// 삭제 버튼을 눌렀을 때 실행할 동작
    let deleteAction: () -> Void

    var body: some View {
        HStack {
            Text(dateText)
                .font(.subheadline)
                .italic()
                .foregroundColor(.white)

            Spacer()

            Button {
                isShowingOptionMenu.toggle()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            .overlay(alignment: .topTrailing) {
                if isShowingOptionMenu {
                    DailyCollectionOptionMenu(
                        editAction: editAction,
                        deleteAction: deleteAction
                    )
                    .offset(x: 8, y: 28)
                    .zIndex(2)
                }
            }
        }
    }
}
