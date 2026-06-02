//
//  DailyCollectionEmptyMonthView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionEmptyMonthView

/// 선택한 연도와 월에 저장된 하루 모음이 없을 때 보여주는 안내 화면
struct DailyCollectionEmptyMonthView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 42))
                .foregroundColor(.gray)

            Text("이 달에는 저장된 하루 모음이 없어요")
                .font(.headline)
                .foregroundColor(.white)

            Text("다른 연도나 월을 선택해보세요.")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
        .padding(.bottom, 80)
    }
}
