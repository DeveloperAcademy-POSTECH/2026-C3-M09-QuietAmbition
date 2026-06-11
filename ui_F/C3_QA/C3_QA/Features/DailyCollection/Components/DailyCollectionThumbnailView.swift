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
        ImageMemoryCache.shared.thumbnail(for: diary.finalImageData, maxPixelSize: 520)
    }
    
    /// 저장된 날짜에서 '일자'의 숫자만 추출
    private var dayText: String {
        String (
            Calendar.current.component(.day, from: diary.createdAt)
        )
    }
    /// 실제 데이터 생성 시, 비율에 따라 썸네일 크기가 달라지지 않게 하기 위함
    var body: some View {
        GeometryReader { geometry in /// GeometryReader: 현재 썸네일 카드에 주어진 실제 크기를 파악함
            ZStack(alignment: .bottomTrailing) {
                thumbnailImage (
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                
                thumbnailGradient
                dayLabel
            }
            /// 셀 전체 크기를 고정 프레임으로 사용
            .frame(
                width: geometry.size.width, /// Grid가 장한 썸네일 넓이
                height: geometry.size.height /// 기존에 설정한 높이
            )
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
        /// 모든 이미지의 비율과 상관 없이 동일한 썸네일 크기
        .frame(height: 220)
    }
    
    
    /// 썸네일 이미지
    /// imageName이 있으면 Assets 이미지 표시, 없으면 기본 배경 + 사진 아이콘 표시

    @ViewBuilder /// 조건문을 사용해서 서로 다른 뷰를 반환할 수 있게 함
        private func thumbnailImage(
            width: CGFloat,
            height: CGFloat /// CGFloat: 화면 크기나 좌표를 표현할 때 사용하는 숫자 자료형
        ) -> some View {
            if let savedImage {
                Image(uiImage: savedImage)
                    .resizable()
                    /// 썸네일 영역을 빈 공간 없이 채움
                    /// 썸네일에서는 원본의 일부가 잘릴 수 있음
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                ZStack {
                    Color.white.opacity(0.08)

                    Image(systemName: "photo")
                        .foregroundStyle(.white.opacity(0.8))
                }
                .frame(width: width, height: height)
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
