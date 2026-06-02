//
//  DailyCollectionStateViews.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionStateView

/// 이미지가 없거나 생성 실패 등 특정 상태를 안내하는 공통 View
struct DailyCollectionStateView: View {
    /// 상태를 나타내는 Symbol 이름
    let iconName: String
    let title: String
    /// 상태 안내 설명
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.title2)

            Text(title)
                .font(.title2)
                .bold()

            Text(message)
                .font(.caption)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white.opacity(0.8))
        .frame(maxWidth: .infinity)
        .frame(height: 395)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
// MARK: - DailyCollectionLoadingView

/// 하루 모음 생성 중 상태를 표시하는 View - 혹시라도 list view에 업로드가 느릴 때
struct DailyCollectionLoadingView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()

            Text("하루 모음을 생성하는 중이에요")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 395)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}
