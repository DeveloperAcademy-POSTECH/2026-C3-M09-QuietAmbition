//
//  DailyCollectionHeaderView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI

// MARK: - DailyCollectionHeaderView

/// 화면 상단의 뒤로가기, 제목, 우측 아이콘 표시
struct DailyCollectionHeaderView: View {
    let title: String
    let rightIconName: String?
    let rightButtonDidTap: (() -> Void)?
    
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }

            Spacer()

            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            DailyCollectionHeaderRightButton(
                iconName: rightIconName,
                rightButtonDidTap: rightButtonDidTap
            )
        }
        .padding(.horizontal, 22)
        .padding(.top, 18)
        .padding(.bottom, 12)
    }
}

// MARK: - DailyCollectionHeaderRightButton

/// 상단바 오른쪽 아이콘 버튼 표시
struct DailyCollectionHeaderRightButton: View {
    let iconName: String?
    let rightButtonDidTap: (() -> Void)?

    var body: some View {
        if let iconName {
            Button {
                rightButtonDidTap?()
            } label: {
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
        } else {
            Color.clear
                .frame(width: 20, height: 20)
        }
    }
}

#Preview {
    ZStack {
        Color.black

        DailyCollectionHeaderView(
            title: "하루 모음",
            rightIconName: "calendar",
            rightButtonDidTap: nil
        )
    }
}
