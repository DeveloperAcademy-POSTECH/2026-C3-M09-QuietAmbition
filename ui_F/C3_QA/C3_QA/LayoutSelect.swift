//
//  ContentView.swift
//  C3_layoutView
//
//  Created by unsistty on 5/30/26.
//
//
//  
//
//


import SwiftUI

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
                if (selectedLayoutIndex == 0) {
                    Image("photo1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 360, height: 480)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                
                else if (selectedLayoutIndex == 1) {
                    Image("photo2")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 360, height: 480)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                
                else if (selectedLayoutIndex == 2) {
                    Image("photo3")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 360, height: 480)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white, lineWidth: 5)
                    .frame(width: 360, height: 480)
            }
            .padding(20)
            
            // Spacer()
            
            Text("3가지 배치 중 가장 마음에 드는 사진을 선택해주세요. ")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
                .padding(.horizontal)
            
            Spacer()
            
            HStack(spacing: 30) {
                Button {
                    selectedLayoutIndex = 0
                } label: {
                    Image("photo1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 13))
                        .overlay {
                            RoundedRectangle(cornerRadius: 13)
                                .stroke(selectedLayoutIndex == 0 ? Color.white : Color.clear, lineWidth: 2)
                        }
                }
                
                Button {
                    selectedLayoutIndex = 1
                } label: {
                    Image("photo2")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 13))
                        .overlay {
                            RoundedRectangle(cornerRadius: 13)
                                .stroke(selectedLayoutIndex == 1 ? Color.white : Color.clear, lineWidth: 2)
                        }
                }
                
                Button {
                    selectedLayoutIndex = 2
                } label: {
                    Image("photo3")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 13))
                        .overlay {
                            RoundedRectangle(cornerRadius: 13)
                                .stroke(selectedLayoutIndex == 2 ? Color.white : Color.clear, lineWidth: 2)
                        }
                }
                
            }
            .padding(.horizontal)
            
            Spacer()
            
            NavigationLink {
                LayoutText(selectedImageName: selectedImageName)
            } label: {
                Text("선택하기")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.black)
                    .frame(maxWidth: 346)
                    .frame(height: 53)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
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
