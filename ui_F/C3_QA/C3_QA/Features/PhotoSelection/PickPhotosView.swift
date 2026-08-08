//
//  PickPhotosView.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/30/26.
//

import SwiftUI
import PhotosUI
import CoreML
import Vision

struct PickPhotosView: View {
    init(path: Binding<[AppRoute]>, selectedDate: Date = Date()) {
        self._path = path
        self.selectedDate = selectedDate
        
        let appearance = UINavigationBarAppearance()
        
        appearance.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 22, weight: .bold),
            .foregroundColor: UIColor.white
        ]
    
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    @Binding var path: [AppRoute]
    let selectedDate: Date
    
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
    
    @State private var stickerClassifier: StickerClassifier = {
        do {
            let mlModel = try DrinkClassifier(configuration: MLModelConfiguration()).model
            let vnModel = try VNCoreMLModel(for: mlModel)
            return StickerClassifier(model: vnModel)
        } catch {
            print("Failed to load DrinkClassifier: \(error)")
            return StickerClassifier(model: nil)
        }
    }()
    
    let context = CIContext()
    
    var body: some View {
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
                        .padding(.bottom, 16)
                    HStack {
                        Text("  스티커 선택")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    StickerPhotosPicker(imageDatas: $stickerImageDatas, newImages: $newStickerImages)
                }
                
            }
            .padding(.horizontal, 34)
            .padding(.top, 20)
            .padding(.bottom, isStickerPhotoPicked ? 70 : 92)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            //.navigationTitle("오늘의 사진 선택")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.appBackground)
            
            if isBackgrundPhotoPicked {
                VStack {
                    Spacer()
                    
                    if !isStickerPhotoPicked {
                        Text("스티커로 사용할 사진은 최대 9장까지 선택할 수 있어요.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    
                    PrimaryCTAButton(
                        title: "하루 한 장 생성 시작하기",
                        isEnabled: isStickerPhotoPicked && newStickerImages.count == stickerImageDatas.count
                    ) {
                        stickers = []

                        Task {
                            var collected: [Sticker] = []
                            await withTaskGroup(of: Sticker?.self) { group in
                                for imageData in stickerImageDatas {
                                    group.addTask {
                                        await makeSticker(from: imageData)
                                    }
                                }
                                for await result in group {
                                    if let sticker = result {
                                        collected.append(sticker)
                                    }
                                }
                            }

                            do {
                                let classified = try await stickerClassifier.classify(collected)
                                await MainActor.run {
                                    stickers = classified
                                    path.append(.loadingView(backgroundState: backgroundState, stickers: stickers, selectedDate: selectedDate))
                                }
                            } catch {
                                print("Failed to classify stickers: \(error)")
                                await MainActor.run {
                                    stickers = collected
                                    path.append(.loadingView(backgroundState: backgroundState, stickers: stickers, selectedDate: selectedDate))
                                }
                            }
                        }
                    }
                }
            }
        }.navigationBarTitleDisplayMode(.inline) // [+ 추가] 타이틀 폰트 크기 통일
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar{
            ToolbarItem(placement: .principal) {
                Text("오늘의 사진 선택")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
            }
        }
    }
    
    private func makeSticker(from imageData: Data) async -> Sticker? {
        guard var image = CIImage(data: imageData) else {
            print("Fail to create image from selected photo")
            return nil
        }

        if let orientation = image.properties["Orientation"] as? Int32, orientation != 1 {
            image = image.oriented(forExifOrientation: orientation)
        }

        let helper = SegmentationHelper()
        let outputCIImages: [CIImage] = await withCheckedContinuation { cont in
            helper.removeBackGround(from: image) { images in
                cont.resume(returning: images)
            }
        }

        guard outputCIImages.count >= 2 else {
            print("Invalid segmentation result")
            return nil
        }

        let outputCIImage = outputCIImages[0]
        let outputStrokedCIImage = outputCIImages[1]

        guard let outputCGImage = context.createCGImage(outputCIImage, from: outputCIImage.extent),
              let outputStrokedCGImage = context.createCGImage(outputStrokedCIImage, from: outputStrokedCIImage.extent) else {
            return nil
        }

        let outputUIImage = UIImage(cgImage: outputCGImage)
        let outputStrokedUIImage = UIImage(cgImage: outputStrokedCGImage)

        return Sticker(
            imageWithStroke: outputStrokedUIImage,
            imageWithoutStroke: outputUIImage,
            isStroke: false,
            score: 0.0,
            labels: [],
            category: .decoration
        )
    }
}

#Preview {
    PickPhotosView(path: .constant([]))
}
