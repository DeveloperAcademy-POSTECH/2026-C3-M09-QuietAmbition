//
//  ContentView.swift
//  C3_layoutView
//
//  Created by unsistty on 5/30/26.
//

import SwiftUI

struct LayoutThumbnailButton: View {
    let imageName: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(imageName)
                .resizable()
                .aspectRatio(3/4, contentMode: .fit)
                .frame(width: 90, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 13))
                .overlay {
                    RoundedRectangle(cornerRadius: 13)
                        .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
                }
        }
    }
}

struct LayoutSelect: View {
    @State private var selectedLayoutIndex = 0
    @State private var goToPickPhotosView = false
    
    private var selectedImageName: String {
        if selectedLayoutIndex == 0 {
            return "photo1"
        } else if selectedLayoutIndex == 1 {
            return "photo2"
        } else {
            return "photo3"
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                Button {
                    goToPickPhotosView = true
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                Text("레이아웃 선택")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Spacer()
                
                Color.clear
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            ZStack {
                LayoutPreviewImage(imageName: selectedImageName)
                LayoutPreviewBorder()
            }
            .padding(20)
            
            // Spacer()
            
            Text("3가지 배치 중 가장 마음에 드는 사진을 선택해주세요. ")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
                .padding(.horizontal)
            
            Spacer()
            
            HStack(spacing: 30) {
                LayoutThumbnailButton(
                    imageName: "photo1",
                    isSelected: selectedLayoutIndex == 0
                ) {
                    selectedLayoutIndex = 0
                }

                LayoutThumbnailButton(
                    imageName: "photo2",
                    isSelected: selectedLayoutIndex == 1
                ) {
                    selectedLayoutIndex = 1
                }

                LayoutThumbnailButton(
                    imageName: "photo3",
                    isSelected: selectedLayoutIndex == 2
                ) {
                    selectedLayoutIndex = 2
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            PrimaryNavigationButton(title: "선택하기") {
                LayoutText(selectedImageName: "photo1")
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .navigationDestination(isPresented: $goToPickPhotosView) {
            PickPhotosView()
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NavigationStack {
        LayoutSelect()
    }
}
