//
//  DetailView.swift
//  EditView
//
//  Created by yunseo on 5/31/26.
//

import SwiftUI
import Photos

struct DetailView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                VStack(alignment: .center, spacing: 26) {
                    // 상단 텍스트
                    Text("오늘의 하루 한 장")
                        .font(.title2)
                        .bold()
                        .foregroundColor(Color.white)
                        .frame(maxWidth: .infinity, alignment: .center)
                    
                    // 중앙 이미지
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.gray.opacity(1))
                        .aspectRatio(3/4, contentMode: .fit)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white, lineWidth: 5)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.bottom,16)
                    
                    
                    // 본문 텍스트
                    Text("하노이의 작은 아지트에서. 달콤한 음료를 곁에 두고 오랜만에 사진을 잔뜩 남겼다. 예쁜 공간이 주는 편안한 공기가 좋아 한참을 머물렀던, 특별할 것 없어도 마음이 여유로워지던 기분 좋은 하루.")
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
}

#Preview {
    DetailView()
}
