//
//  DetailView.swift
//  EditView
//
//  Created by yunseo on 5/31/26.
//

import SwiftUI
import Photos

struct DetailView: View {
    @Binding var path: [AppRoute]
    
    var backgroundState: BackgroundImageState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero)
    var stickers: [Sticker] = []
    var selectedLayoutIndex: Int = 0
    var diaryText: String
    var finalImage: UIImage = UIImage()
    @State private var showSavedAlert = false
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            VStack() {
                // 상단 텍스트
                Text("오늘의 하루 한 장")
                    .font(.title2)
                    .bold()
                    .foregroundColor(Color.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                // 중앙 이미지
                finalPreview
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // 본문 텍스트
                if !diaryText.isEmpty {
                    ScrollView{
                        Text(diaryText)
                            .foregroundColor(Color.white)
                            .font(.body)
                            .lineSpacing(6)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                Spacer()
                
                // 하단 버튼
                HStack {
                    Spacer()
                    VStack(spacing: 6) {
                        Button(action: {
                            UIImageWriteToSavedPhotosAlbum(finalImage, nil, nil, nil)
                            showSavedAlert = true
                        }){
                            Image(systemName: "square.and.arrow.down")
                                .font(.system(size: 22))
                                .frame(width: 62, height: 62)
                                .background(Color.gray.opacity(0.4))
                                .clipShape(Circle())
                        }
                        Text("이미지 저장")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    .alert("저장 완료", isPresented: $showSavedAlert) {
                        Button("확인", role: .cancel) {}
                    } message: {
                        Text("이미지가 사진 앨범에 저장되었습니다.")
                    }
                    
                    Spacer()
                    VStack(spacing: 6) {
                        ShareLink(item: Image(uiImage: finalImage), preview: SharePreview("오늘의 하루 한장", image: Image(uiImage: finalImage))) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 22))
                                .frame(width: 62, height: 62)
                                .background(Color.gray.opacity(0.4))
                                .clipShape(Circle())
                        }
                        Text("공유")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Button {
                        path.removeAll()
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "house.fill")
                                .font(.system(size: 22))
                                .frame(width: 62, height: 62)
                                .background(Color.white)
                                .clipShape(Circle())
                                .foregroundColor(.black)
                            
                            Text("홈으로")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.bottom)
            }
            .padding(.horizontal,16)
            .padding(.top)
        }
        .navigationBarBackButtonHidden(true)
    }

    @ViewBuilder
    private var finalPreview: some View {
//        if let finalImage {
        Image(uiImage: finalImage)
            .resizable()
            .scaledToFit()
//        } else {
//            AnyLayoutPreview(
//                backgroundState: backgroundState,
//                stickers: stickers,
//                optionIndex: selectedLayoutIndex,
//                previewWidth: min(UIScreen.main.bounds.width - 32, 326)
//            )
//        }
    }

//    private func imageToSave() -> UIImage {
//        if let finalImage {
//            return finalImage
//        }
//
//        let renderer = ImageRenderer(content:
//                                        AnyLayoutPreview(
//                                            backgroundState: backgroundState,
//                                            stickers: stickers,
//                                            optionIndex: selectedLayoutIndex,
//                                            previewWidth: min(UIScreen.main.bounds.width - 32, 326)
//                                        )
//        )
//        return renderer.uiImage ?? UIImage()
//    }
}

#Preview {
    DetailView(path: .constant([]), diaryText: "오늘의 기록입니다.")
}
