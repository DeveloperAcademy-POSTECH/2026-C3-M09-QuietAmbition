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
    var diaryText = ""
    var createdAt: Date
    
    init(finalImageData: Data) {
        self.id = UUID()
        self.finalImageData = finalImageData
        self.createdAt = Date()
    }
}
