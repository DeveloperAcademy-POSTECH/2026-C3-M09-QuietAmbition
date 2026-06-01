//
//  DailyCollectionOptionMenu.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI

// MARK: - DailyCollectionOptionMenu

/// 상세 화면의 수정 및 삭제 메뉴 표시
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
        .frame(width: 112)
        .glassEffect(
            .regular,
            in: RoundedRectangle(cornerRadius: 18)
        )
        //.background(.ultraThinMaterial)
        //.opacity(0.95)
        //.cornerRadius(18)
        //.shadow(radius: 8)
    }
}

// MARK: - DailyCollectionOptionMenuRow

/// 옵션 메뉴 표시
struct DailyCollectionOptionMenuRow: View {
    let title: String
    let iconName: String
    let foregroundColor: Color

    var body: some View {
        HStack(spacing: 25) {
            Text(title)

            Image(systemName: iconName)
        }
        .font(.system(size: 14))
        .foregroundColor(foregroundColor)
        .padding()
    }
}
