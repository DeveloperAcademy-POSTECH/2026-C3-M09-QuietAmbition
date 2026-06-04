//
//  SelectBackgroundPhoto.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/30/26.
//

import SwiftUI
import PhotosUI

struct BackgroundPhotoPicker: View {
    @Binding var imageData: Data?
    @Binding var newImage: PhotosPickerItem?
    @Binding var currentRatio: String
    @Binding var showBasicBackgroundModal: Bool
    
    var backgroundImageHeight: CGFloat {
        if currentRatio == "3:4" { return 420 }
        else if currentRatio == "4:3" { return 244 }
        else if currentRatio == "9:16" { return 580 }
        else if currentRatio == "16:9" { return 184 }
        else { return 326 }
    }
    
    var body: some View {
        ZStack {
            HStack {
                VStack {
                    Text("배경")
                        .padding(.horizontal, 20)
                        .padding(.top, 7)
                        .padding(.bottom, 50)
                        .background(
                            Color.white
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                        )
                    Spacer()
                }
                
                Spacer()
                
                VStack {
                    Button {
                        self.showBasicBackgroundModal = true
                    } label: {
                        Text("기본 배경")
                            .font(Font.footnote)
                    }
                    .sheet(isPresented: self.$showBasicBackgroundModal) {
                        BasicBackgroundModal(imageData: $imageData, showBasicBackgroundModal: $showBasicBackgroundModal)
                            .presentationDetents([.fraction(0.28)])
                            .presentationBackground(Color.black.opacity(0.7))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hue: 2.4, saturation: 0.1, brightness: 0.26, opacity: 0.6))
                    
                    Spacer()
                }
            }
            
            RoundedRectangle(cornerRadius: 15)
                .frame(width: .infinity, height: max(0, backgroundImageHeight + 8))
                .foregroundStyle(.white)
                .padding(.top, 36)
            
            photoPicker
                .padding(.top, 36)
            
        }
        .animation(.default, value: currentRatio)
    }
    
    private var photoPicker: some View {
        PhotosPicker(selection: $newImage) {
            Group {
                if let imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                } else {
                    Image(systemName: "plus.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(Color(hue: 0, saturation: 0, brightness: 0.88, opacity: 0.7))
                        .frame(maxWidth: 326, maxHeight: backgroundImageHeight)
                        .background(Color(hue: 0, saturation: 0, brightness: 0.08))
                }
            }
            .frame(width: 326, height: backgroundImageHeight)
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
        .onChange(of: newImage) {
            guard let newImage else { return }
            Task {
                imageData = try await newImage.loadTransferable(type: Data.self)
            }
        }
    }
}
