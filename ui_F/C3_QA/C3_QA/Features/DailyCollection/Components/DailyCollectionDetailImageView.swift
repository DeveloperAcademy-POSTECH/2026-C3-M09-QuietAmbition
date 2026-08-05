//
//  DailyCollectionDetailImageView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionDetailImageView

/// 상세 화면에서 하루 모음 이미지를 보여주는 View
/// 생성 상태에 따라 이미지, 빈 상태, 생성 중, 실패 상태를 다르게 표시
struct DailyCollectionDetailImageView: View {
    
    /// 상세 화면에 표시할 하루 모음 데이터
    let diary: Diary
    
    var body: some View {
        Group {
            /// Data 형태의 저장된 이미지를 UIImage로 변환
            if let image = UIImage(data: diary.finalImageData) {
                let isLandscape = image.size.width > image.size.height // [+ 추가] 이미지가 가로 이미지인지, 세로 이미지인지 구분
                                                                       // -> 이미지 크기를 키울지 여부 판단
                
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit() /// 이미지 크기를 실제 원본의 비율을 유지하도록 하기 위함
                    .frame(height: isLandscape ? nil : 300) // [+ 추가] 세로/정방형 이미지의 크기를 키움.
                    .clipShape(RoundedRectangle(cornerRadius: 15)) // [+ 수정] 상세 페이지의 이미지 곡률을 동일하게 적용하도록 순서 변경
                    //.frame(maxWidth: .infinity)
            } else {
                /// UIImage 변환에 실패한 경우
                DailyCollectionStateView(
                    iconName: "photo",
                    title: "이미지를 불러올 수 없어요",
                    message: "저장된 이미지 데이터를 확인해주세요"
                )
            }
        }
    }
}
