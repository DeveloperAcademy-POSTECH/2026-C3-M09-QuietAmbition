//
//  DetailView.swift
//  EditView
//
//  Created by yunseo on 5/31/26.
//

import SwiftUI
import Photos

struct DetailView: View {
    var diaryText: String = ""
    var selectedImageName: String = "photo1"
    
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
                ZStack {
                    LayoutPreviewImage(imageName: selectedImageName)
                    LayoutPreviewBorder()
                }
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // 본문 텍스트
                Text(diaryText.isEmpty ? "오늘의 기록을 남겨보세요." : diaryText)
                    .foregroundColor(Color.white)
                    .font(.body)
                    .lineSpacing(6)
                
                Spacer()
                
                // 하단 버튼
                HStack {
                    Spacer()
                    VStack(spacing: 6) {
                        Button(action: {
                            let renderer = ImageRenderer(content:
                                                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.gray.opacity(1))
                                .frame(width: 300, height: 400)
                            )
                            if let image = renderer.uiImage {
                                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                            }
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
                    Spacer()
                    VStack(spacing: 6) {
                        ShareLink(item: "오늘의 하루 한장") {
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
                    NavigationLink {
                        HomeView()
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
}

#Preview {
    DetailView(diaryText: "오늘의 기록입니다.", selectedImageName: "photo1")
}
