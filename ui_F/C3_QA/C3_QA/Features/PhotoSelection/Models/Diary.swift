//
//  Diary.swift
//  C3_QA
//
//  Created by yunseo on 6/8/26.
//
import SwiftUI
import SwiftData

@Model
class Diary{
    var id: UUID
    var finalImageData: Data
    var diaryText:String
    var createdAt: Date
    
    init(finalImageData: Data, diaryText: String, createdAt: Date = Date()) {
        self.id = UUID()
        self.finalImageData = finalImageData
        self.diaryText = diaryText
        self.createdAt = createdAt
    }
    
//    MARK: 테스트용 랜덤 날짜 이니셜라이저
//    기본적으로는 하루에 한 장밖에 못 만들기 때문에 여러 장을 테스트해보고 싶을 경우에는 아래의 이니셜라이저를 사용하면 된다.
//    init(finalImageData: Data, diaryText: String) {
//        self.id = UUID()
//        self.finalImageData = finalImageData
//        self.diaryText = diaryText
//        let tenYearsInSeconds: TimeInterval = 60 * 60 * 24 * 365 * 10
//        let randomOffset = TimeInterval.random(in: 0...tenYearsInSeconds)
//        self.createdAt = Date().addingTimeInterval(-randomOffset)
//    }
}
