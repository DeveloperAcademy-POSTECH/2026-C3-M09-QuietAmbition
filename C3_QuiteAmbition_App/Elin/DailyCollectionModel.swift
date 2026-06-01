//
//  DailyCollectionModel.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import Foundation
import SwiftData

enum DailyCollectionState: String, Codable {
    case completed
    case empty
    case generating
    case failed
} /// 하루 모음의 생성 상태

/// completed: 생성 완료
/// empty: 아직 생성된 하루 모음 없음
/// generating: 생성 중
/// failed: 생성 실패

// MARK: - DailyCollection
/// 목록 화면과 상세 화면에서 공통으로 사용

@Model
final class DailyCollection {
    var id: UUID
    var date: Date
    var dateText: String
    var dayText: String
    var imageName: String?
    /// 추후 실제 생성 이미지를 저장했을 때 사용할 파일 경로
    var imagePath: String?
    var descriptionText: String?
    var state: DailyCollectionState

    init(
        id: UUID = UUID(),
        date: Date,
        dateText: String,
        dayText: String,
        imageName: String? = nil,
        imagePath: String? = nil,
        descriptionText: String? = nil,
        state: DailyCollectionState
    ) {
        self.id = id
        self.date = date
        self.dateText = dateText
        self.dayText = dayText
        self.imageName = imageName
        self.imagePath = imagePath
        self.descriptionText = descriptionText
        self.state = state
    }
}
/// 월별로 묶기 위한 Struct
struct DailyCollectionMonthGroup: Identifiable {
    let id: String
    let monthText: String
    let dailyCollections: [DailyCollection]
}

// MARK: - Sample Data

struct DailyCollectionSampleData {
    static let dailyCollections: [DailyCollection] = [
        DailyCollection(
            date: Calendar.current.date(from: DateComponents(year: 2025, month: 5, day: 27)) ?? Date(),
            dateText: "27 May 2025",
            dayText: "27",
            imageName: "sample_diary_1",
            descriptionText: "하노이의 작은 아지트에서. 달콤한 음료를 곁에 두고 오랜만에 사진을 잔뜩 남겼다. 예쁜 공간이 주는 편안한 공기가 좋아 한참을 머물렀던, 특별할 것 없어도 마음이 여유로워지던 기분 좋은 하루.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(from: DateComponents(year: 2025, month: 5, day: 21)) ?? Date(),
            dateText: "21 May 2025",
            dayText: "21",
            imageName: "sample_diary_2",
            descriptionText: "햇살이 좋았던 오후, 좋아하는 사진들을 모아 하루를 기록했다.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(from: DateComponents(year: 2025, month: 5, day: 16)) ?? Date(),
            dateText: "16 May 2025",
            dayText: "16",
            imageName: "sample_diary_3",
            descriptionText: "작은 순간들이 모여 오늘의 분위기를 만들어줬다.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(from: DateComponents(year: 2025, month: 5, day: 8)) ?? Date(),
            dateText: "8 May 2025",
            dayText: "8",
            imageName: "sample_diary_4",
            descriptionText: "조용하고 편안했던 하루를 이미지로 남겼다.",
            state: .completed
        ),
        DailyCollection(
            date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 18)) ?? Date(),
            dateText: "18 April 2025",
            dayText: "18",
            imageName: "sample_diary_5",
            descriptionText: "봄바람이 좋았던 4월의 하루를 기록했다.",
            state: .completed
        )
    ]
}
