//
//  DailyCollectionSampleData.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import Foundation

// MARK: - DailyCollectionSampleData

/// 화면 테스트용 샘플 데이터
// TODO: 현재는 Assets의 샘플 이미지 사용
// TODO: 실제 구현 단계 - 사용자가 생성한 데이터를 저장소에서 불러와 daily Collections 배열로 변환해야 함

struct DailyCollectionSampleData {
    static let dailyCollections: [DailyCollection] = [
        DailyCollection(
            date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 27)
                ) ?? Date(),
            dateText: "27 May 2025",
            dayText: "27",
            imageName: "sample_diary_1",
            /// imagePath: String? 으로 나중에 실제 파일 이미지 경로를 넣을 수 있는 자리만 미리 만듦
            imagePath: nil,
            descriptionText: "하노이의 작은 아지트에서. 달콤한 음료를 곁에 두고 오랜만에 사진을 잔뜩 남겼다. 예쁜 공간이 주는 편안한 공기가 좋아 한참을 머물렀던, 특별할 것 없어도 마음이 여유로워지던 기분 좋은 하루.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 21)
                ) ?? Date(),
            dateText: "21 May 2025",
            dayText: "21",
            imageName: "sample_diary_2",
            imagePath: nil,
            descriptionText: "햇살이 좋았던 오후, 좋아하는 사진들을 모아 하루를 기록했다.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 16)
                ) ?? Date(),
            dateText: "16 May 2025",
            dayText: "16",
            imageName: "sample_diary_3",
            imagePath: nil,
            descriptionText: "작은 순간들이 모여 오늘의 분위기를 만들어줬다.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 8)
                ) ?? Date(),
            dateText: "8 May 2025",
            dayText: "8",
            imageName: "sample_diary_4",
            imagePath: nil,
            descriptionText: "조용하고 편안했던 하루를 이미지로 남겼다.",
            state: .completed
        ),
        
        DailyCollection(
            date: Calendar.current.date(
                from: DateComponents(year: 2025, month: 4, day: 18)
            ) ?? Date(),
            dateText: "18 April 2025",
            dayText: "18",
            imageName: "sample_diary_5",
            imagePath: nil,
            descriptionText: "봄바람이 좋았던 4월의 하루를 기록했다.",
            state: .completed
        )
    ]
}
