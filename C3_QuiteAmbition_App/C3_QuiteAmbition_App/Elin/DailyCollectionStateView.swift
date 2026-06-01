//
//  DailyCollectionStateView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI

// MARK: - DailyCollectionStateView

/// 상세 화면에서 빈 상태 또는 실패 상태 표시
struct DailyCollectionStateView: View {
    let iconName: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.system(size: 44))

            Text(title)
                .font(.headline)

            Text(message)
                .font(.caption)
        }
        .foregroundColor(.gray)
        .frame(maxWidth: .infinity)
        .frame(height: 395)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - DailyCollectionLoadingView

/// 상세 화면에서 생성 중 상태 표시
struct DailyCollectionLoadingView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()

            Text("하루 모음을 생성하는 중이에요")
                .font(.headline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 395)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    DailyCollectionStateView(
        iconName: "photo",
        title: "아직 하루 모음이 없어요",
        message: "사진을 추가하면 하루 모음을 만들 수 있어요."
    )
    .padding()
}
