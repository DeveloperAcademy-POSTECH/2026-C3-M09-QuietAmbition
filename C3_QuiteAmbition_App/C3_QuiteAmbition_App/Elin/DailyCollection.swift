//
//  DailyCollection.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import Foundation
import SwiftData

// MARK: - DailyCollectionState

enum DailyCollectionState: String, Codable {
    case completed
    case empty
    case generating
    case failed
}

// MARK: - DailyCollection

@Model
final class DailyCollection {
    var id: UUID
    var date: Date
    var dateText: String
    var dayText: String

    // 샘플 Asset 이미지용
    var imageName: String?

    // 실제 생성 이미지 파일 경로용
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
