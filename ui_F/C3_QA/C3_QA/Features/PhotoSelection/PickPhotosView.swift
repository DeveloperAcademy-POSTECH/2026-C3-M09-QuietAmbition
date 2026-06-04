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
    
    // 1. 기존 BGImageData 대신 전체 상태를 관리할 구조체를 선언
    @State private var backgroundState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero)
    
    @State private var newBGImage: PhotosPickerItem?
    
    // 2. 배경이 선택되었는지 판별하는 기준을 backgroundState의 데이터 유무로 변경
    var isBackgrundPhotoPicked: Bool {
        backgroundState.imageData != nil
    }
    
    @State private var currentRatio: String = "1:1"
    @State private var showBasicBackgroundModal = false
    
    @State private var stickerImageDatas: [Data] = []
    @State private var newStickerImages: [PhotosPickerItem] = []
    var isStickerPhotoPicked: Bool {
        newStickerImages != []
    }
    
    @State private var stickers: [Sticker] = []
    
    let context = CIContext()
    
    @State private var showLoadingView: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    // 3. BackgroundPhotoPicker를 호출할 때 바뀐 파라미터에 맞게 값을 넣어줌
                    BackgroundPhotoPicker(
                        backgroundState: $backgroundState,
                        newImage: $newBGImage,
                        currentRatio: $currentRatio,
                        showBasicBackgroundModal: $showBasicBackgroundModal
                    )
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
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        
                        Button {
                            stickers = []
                            
                            for stickerImageData in stickerImageDatas {
                                loadImage(imageData: stickerImageData)
                            }
                            
                            showLoadingView = true
                            
                        } label: {
                            Text("하루 한 장 생성 시작하기")
                                .font(.title3.bold())
                                .frame(maxWidth: .infinity, maxHeight: 40)
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.horizontal, 34)
                        .tint(.white)
                        .foregroundStyle(isStickerPhotoPicked ? Color(hue: 0, saturation: 0, brightness: 0.15) : Color(hue: 2.4, saturation: 0.03, brightness: 0.58))
                        .disabled(newStickerImages.count != stickerImageDatas.count || !isStickerPhotoPicked)
                        .navigationDestination(isPresented: $showLoadingView) {
                            LoadingView()
//                            SegmentationTestView(stickers: $stickers)
                        }
                    }
                }
            }
        }
    }
    
    private func loadImage(imageData: Data) {
        guard var image = CIImage(data: imageData) else {
            print("Fail to create image from selected photo")
            return
        }
        
        if let orientation = image.properties["Orientation"] as? Int32, orientation != 1 {
            image = image.oriented(forExifOrientation: orientation)
        }
        
        removeBackGround(of: image)
    }
    
    private func removeBackGround(of image: CIImage) {
        let helper = SegmentationHelper()
        
        helper.removeBackGround(from: image) { outputCIImages in
            
            guard outputCIImages.count >= 2 else {
                print("Invalid segmentation result")
                return
            }
            
            let outputCIImage = outputCIImages[0]
            let outputStrokedCIImage = outputCIImages[1]
            
            guard let outputCGImage = context.createCGImage(outputCIImage, from: outputCIImage.extent) else { return }
            guard let outputStrokedCGImage = context.createCGImage(outputStrokedCIImage, from: outputStrokedCIImage.extent) else { return }
            
            let outputUIImage = UIImage(cgImage: outputCGImage)
            let outputStrokedUIImage = UIImage(cgImage: outputStrokedCGImage)
            
            DispatchQueue.main.async {
                let newSticker = Sticker(imageWithStroke: outputStrokedUIImage, imageWithoutStroke: outputUIImage, isStroke: false, score: 0.0, labels: [], category: .decoration)
                self.stickers.append(newSticker)
            }
        }
    }
}

//#Preview {
//    PickPhotosView()
//}
