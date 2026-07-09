//
//  BasicBackgroundModal.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/31/26.
//

import SwiftUI

struct BasicBackgroundModal: View {
    @State private var currentBasicBackgroundName: String = "basicBackground1"
    @Binding var imageData: Data?
    @Binding var showBasicBackgroundModal: Bool
    
    var body: some View {
        VStack {
            HStack {
                Text("  기본 배경")
                    .font(.title3)
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    if let uiImage = UIImage(named: currentBasicBackgroundName),
                       let pngData = uiImage.pngData() {
                        self.imageData = pngData
                        showBasicBackgroundModal = false
                    }
                } label: {
                    Image(systemName: "checkmark")
                        .font(.body.bold())
                        .foregroundStyle(.black)
                        .frame(width: 24, height: 32)
                }
                .buttonStyle(.borderedProminent)
                .tint(.white.opacity(0.8))
            }
            
            HStack {
                BasicBackgroundButton(currentBasicBackgroundName: $currentBasicBackgroundName, imageName: "basicBackground1")
                    .padding(.trailing, 4)
                BasicBackgroundButton(currentBasicBackgroundName: $currentBasicBackgroundName, imageName: "basicBackground2")
                    .padding(.trailing, 4)
                BasicBackgroundButton(currentBasicBackgroundName: $currentBasicBackgroundName, imageName: "basicBackground3")
                
            }
            .padding(.top, 10)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
}

struct BasicBackgroundButton: View {
    @Binding var currentBasicBackgroundName: String
    
    let imageName: String
    var isSelected: Bool {
        currentBasicBackgroundName == imageName
    }
    var body: some View {
        Button {
            currentBasicBackgroundName = imageName
        } label: {
            ZStack {
                Image(imageName)
                    .resizable()
                    .frame(maxWidth: .infinity, maxHeight: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                RoundedRectangle(cornerRadius: 15)
                    .strokeBorder(isSelected ? Color.gray.opacity(0.8) : Color.clear, lineWidth: 4)
                    .frame(maxWidth: .infinity, maxHeight: 112)
            }
        }
    }
}

//#Preview {
//    BasicBackgroundModal(imageData: .constant(nil), showBasicBackgroundModal: .constant(true))
//}
