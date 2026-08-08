//
//  DailyCollectionMonthSection.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionMonthSection

/// 특정 월에 해당하는 하루 모음 썸네일 목록
/// 월 제목과 2열 Grid 썸네일을 표시
struct DailyCollectionMonthSection: View {
    @Binding var path: [AppRoute]
    
    let monthText: String
    
    /// 해당 월에 포함된 하루 모음 배열
    let diaries: [Diary]
    
    /// 상세 화면에서 좌우 스와이프를 가능하게 하기 위한 전체 하루 모음 배열
    let allDiaries: [Diary]

    /// 썸네일 Grid 열 설정
    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(monthText)
                .font(.title2)
                .bold()
                .foregroundStyle(.white)
                .padding(.horizontal, 22)

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(diaries) { diary in
                    Button {
                        path.append(
                            .dailyCollectionDetailView(
                                diaries: allDiaries,
                                selectedDiary: diary
                            )
                        )
                    } label: {
                        DailyCollectionThumbnailView(
                            diary: diary                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dailyCollection.diaryButton")
                }
            }
            .padding(.horizontal, 22)
        }
        .padding(.top, 18)
    }
}
