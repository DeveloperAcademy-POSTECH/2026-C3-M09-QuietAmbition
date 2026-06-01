//
//  DailyCollectionThumbnailView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI

// MARK: - DailyCollectionThumbnailView

/// 생성 완료된 하루 모음 목록 썸네일 표시
struct DailyCollectionThumbnailView: View {
    let dailyCollection: DailyCollection

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            DailyCollectionThumbnailImageView(
                imageName: dailyCollection.imageName
            )
            
            ThumbnailGradientOverlay()

            Text(dailyCollection.dayText)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(10)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - DailyCollectionThumbnailImageView

/// 하루 모음 썸네일 이미지 표시
// TODO: 실제 구현 단계에서는 imageName이 아니라 저장된 이미지 URL 또는 파일 경로를 사용해 이미지를 표시해야 함.
struct DailyCollectionThumbnailImageView: View {
    let imageName: String?

    var body: some View {
        if let imageName {
            Image(imageName)
                .resizable()
                .scaledToFill()
        }
    }
}
// MARK: - ThumbnailGradientOverlay

/// 날짜 가독성을 높이기 위한 하단 그라데이션
struct ThumbnailGradientOverlay: View {

    var body: some View {
        LinearGradient(
            colors: [
                .clear,
                .black.opacity(0.8)
            ],
            startPoint: .center,
            endPoint: .bottom
        )
    }
}


#Preview {
    DailyCollectionThumbnailView(
        dailyCollection: DailyCollection(
            date: Calendar.current.date(
                from: DateComponents(year: 2025, month: 5, day: 27)
            ) ?? Date(),
            dateText: "27 May 2025",
            dayText: "27",
            imageName: "sample_diary_1",
            imagePath: nil,
            descriptionText: nil,
            state: .completed
        )
    )
    .padding()
}
