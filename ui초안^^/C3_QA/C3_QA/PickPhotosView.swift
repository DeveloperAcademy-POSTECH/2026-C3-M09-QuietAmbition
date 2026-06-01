//
//  PickPhotosView.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/30/26.
//

import SwiftUI
import PhotosUI

struct PickPhotosView: View {
    init() {
        let appearance = UINavigationBarAppearance()
        
        appearance.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 22, weight: .bold),
            .foregroundColor: UIColor.white
        ]
    
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    @State private var BGImageData: Data?
    @State private var newBGImage: PhotosPickerItem?
    var isBackgrundPhotoPicked: Bool {
        newBGImage != nil
    }
    @State private var currentRatio: String = "1:1"
    @State private var showBasicBackgroundModal = false
    
    @State private var stickerImageDatas: [Data] = []
    @State private var newStickerImages: [PhotosPickerItem] = []
    var isStickerPhotoPicked: Bool {
        newStickerImages != []
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    BackgroundPhotoPicker(imageData: $BGImageData, newImage: $newBGImage, currentRatio: $currentRatio, showBasicBackgroundModal: $showBasicBackgroundModal)
                        .padding(.bottom, 4)
                    
                    if isBackgrundPhotoPicked {
                        RatioSelector(currentRatio: $currentRatio)
                            .padding(.bottom, 8)
                        StickerPhotosPicker(imageDatas: $stickerImageDatas, newImages: $newStickerImages)
                    }
                    
                }
                .padding(.horizontal, 34)
                .padding(.top, 20)
                .padding(.bottom, isStickerPhotoPicked ? 60 : 80)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationTitle(isBackgrundPhotoPicked ? "오늘의 스티커 선택" : "오늘의 배경 선택")
                .navigationBarTitleDisplayMode(.inline)
                .background(Color(hue: 0, saturation: 0, brightness: 0.08))
                
                if isBackgrundPhotoPicked {
                    VStack {
                        Spacer()
                        
                        if !isStickerPhotoPicked {
                            Text("스티커로 사용할 사진은 최대 9장까지 선택할 수 있어요.")
                                .font(.footnote)
                                .foregroundStyle(Color(hue: 0, saturation: 0, brightness: 0.45))
                        }
                        
                        NavigationLink {
                            LoadingView()
                        } label: {
                            Text("하루 한 장 생성 시작하기")
                                .font(.title3.bold())
                                .frame(maxWidth: .infinity, maxHeight: 36)
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.horizontal, 34)
                        .tint(.white)
                        .foregroundStyle(isStickerPhotoPicked ? Color(hue: 0, saturation: 0, brightness: 0.15) : Color(hue: 2.4, saturation: 0.03, brightness: 0.58))
                        .disabled(!isStickerPhotoPicked)
                    }
                }
            }
        }
    }
}

#Preview {
    PickPhotosView()
}
