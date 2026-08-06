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
    
    var selectedDate: Date = Date()

    private var dailyTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일의 하루한장"
        return formatter.string(from: selectedDate)
    }
    
    @State private var showSavedAlert = false
    @State private var showSaveFailedAlert = false //사진 권한 거부 등으로 저장 실패했을 때
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            VStack() {
                // 상단 텍스트
                Text(dailyTitle)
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
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                }
                
                Spacer()
                
                // 하단 버튼
                HStack {
                    Spacer()
                    VStack(spacing: 6) {
                        Button(action: {
                            saveImageToPhotoLibrary()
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
                    .alert("저장 실패", isPresented: $showSaveFailedAlert) {
                        Button("설정으로 이동") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        Button("취소", role: .cancel) {}
                    } message: {
                        Text("사진 접근 권한이 없어 저장할 수 없어요.\n설정에서 권한을 허용해주세요.")
                    }
                    
                    Spacer()
                    VStack(spacing: 6) {
                        ShareLink(item: Image(uiImage: finalImage), preview: SharePreview(dailyTitle, image: Image(uiImage: finalImage))) {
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
            .clipShape(RoundedRectangle(cornerRadius: 15)) // [+ 추가] 모서리 곡선 적용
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

    // 사진 라이브러리에 저장 (권한 거부/실패 시 정확히 실패 알림을 띄움)
    private func saveImageToPhotoLibrary() {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    PHPhotoLibrary.shared().performChanges {
                        PHAssetChangeRequest.creationRequestForAsset(from: finalImage)
                    } completionHandler: { success, _ in
                        DispatchQueue.main.async {
                            if success {
                                showSavedAlert = true
                            } else {
                                showSaveFailedAlert = true
                            }
                        }
                    }
                default: //거부, 제한됨 등
                    showSaveFailedAlert = true
                }
            }
        }
    }
}

#Preview {
    DetailView(path: .constant([]), diaryText: "오늘의 기록입니다.")
}
