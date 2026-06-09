//
//  DailyCollectionThumbnailView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionThumbnailView

/// 목록 화면에서 하루 모음 1개를 보여주는 썸네일 카드
/// 이미지, 하단 그라데이션, 날짜 숫자를 표시
struct DailyCollectionThumbnailView: View {
    
    /// 썸네일에 표시할 하루 모음 데이터
    let diary: Diary
    
    /// Data 형태로 저장된 이미지를 UI 이미지로 변환
    private var savedImage: UIImage? {
        UIImage(data: diary.finalImageData)
    }
    
    /// 저장된 날짜에서 '일자'의 숫자만 추출
    private var dayText: String {
        String (
            Calendar.current.component(.day, from: diary.createdAt)
        )
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            thumbnailImage
            thumbnailGradient
            dayLabel
        }
        .frame(height: 220)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }

    /// 썸네일 이미지
    /// imageName이 있으면 Assets 이미지 표시, 없으면 기본 배경 + 사진 아이콘 표시
    @ViewBuilder
    private var thumbnailImage: some View {
        if let savedImage {
            Image(uiImage: savedImage)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Color.white.opacity(0.08)
                
                Image(systemName: "photo")
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }

    /// 날짜 텍스트 가독성을 높이기 위한 하단 그라데이션
    private var thumbnailGradient: some View {
        LinearGradient(
            colors: [.clear, .black.opacity(0.8)],
            startPoint: .center,
            endPoint: .bottom
        )
    }

    /// 썸네일 우측 하단에 표시되는 날짜 숫자
    private var dayLabel: some View {
        Text(dayText)
            .font(.headline)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .padding(10)
    }
}
