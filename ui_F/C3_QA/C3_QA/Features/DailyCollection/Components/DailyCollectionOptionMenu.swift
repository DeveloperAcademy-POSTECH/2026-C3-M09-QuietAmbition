//
//  DailyCollectionOptionMenu.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionOptionMenu

/// 상세 화면의 더보기 버튼을 눌렀을 때 표시되는 옵션 메뉴
/// 수정과 삭제 기능을 제공
struct DailyCollectionOptionMenu: View {
    let editAction: () -> Void
    let deleteAction: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button {
                editAction()
            } label: {
                DailyCollectionOptionMenuRow(
                    title: "수정",
                    iconName: "square.and.pencil",
                    foregroundColor: .black
                )
            }

            Divider()

            Button(role: .destructive) {
                deleteAction()
            } label: {
                DailyCollectionOptionMenuRow(
                    title: "삭제",
                    iconName: "trash",
                    foregroundColor: .red
                )
            }
        }
        .frame(width: 110)
        .background(.white.opacity(0.85)) // 수정/삭제 버튼이 더 잘 보이도록 투명도 조절 (0.8 -> 0.85)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(radius: 8)
    }
}
// MARK: - DailyCollectionOptionMenuRow

private struct DailyCollectionOptionMenuRow: View {
    let title: String
    let iconName: String
    let foregroundColor: Color

    var body: some View {
        HStack(spacing: 25) {
            Text(title)
            Image(systemName: iconName)
        }
        .font(.caption)
        //.bold()
        .foregroundStyle(foregroundColor)
        .padding()
    }
}
