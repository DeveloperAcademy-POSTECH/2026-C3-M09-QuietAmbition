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
            if let image = ImageMemoryCache.shared.image(for: diary.finalImageData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit() /// 이미지 크기를 실제 원본의 비율을 유지하도록 하기 위함
                    .frame(maxWidth: .infinity)
                    //.frame(height: 400)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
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

    
// MARK: - 샘플 이미지가 있을 때 사용했던 코드
    //var body: some View {
        //switch diary.state {
        //case .completed:
            //completedImageView

        //case .empty:
            //DailyCollectionStateView(
                //iconName: "photo.badge.plus",
                //title: "아직 하루 모음이 없어요",
                //message: "사진을 추가하면 하루 모음을 만들 수 있어요."
            //)

        //case .generating:
            //DailyCollectionLoadingView()

        //case .failed:
            //DailyCollectionStateView(
                //iconName: "exclamationmark.triangle",
                //title: "하루 모음 생성에 실패했어요",
                //message: "잠시 후 다시 시도해주세요."
            //)
        //}
    //}

    /// 생성 완료 상태일 때 표시할 이미지 영역
    /// imageName이 있으면 Assets 이미지를 표시하고, imagePath가 있으면 경로 안내를 표시
    //private var completedImageView: some View {
        //Group {
            //if let imageName = dailyCollection.imageName {
                //Image(imageName)
                    //.resizable()
                    //.scaledToFill()
                    //.frame(height: 400)
                    //.clipShape(RoundedRectangle(cornerRadius: 15))
                
            //} else if let imagePath = dailyCollection.imagePath {
                //DailyCollectionStateView(
                    //iconName: "photo",
                    //title: "저장된 이미지 경로가 있어요",
                    //message: imagePath
                //)
            //} else {
                //DailyCollectionStateView(
                    //iconName: "photo",
                    //title: "이미지를 찾을 수 없어요",
                    //message: "이미지 이름이나 저장 경로를 다시 확인해주세요."
                //)
            //}
        //}
    //}
}
