//
//  StickerPhotosPicker.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/30/26.
//

import SwiftUI
import PhotosUI

struct StickerPhotosPicker: View {
    @Binding var imageDatas: [Data]
    @Binding var newImages: [PhotosPickerItem]
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            if newImages.count < 9 {
                PhotosPicker(selection: $newImages, maxSelectionCount: 9, matching: .images) {
                    Image(systemName: "plus.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(Color(hue: 0, saturation: 0, brightness: 1, opacity: 0.6))
                        .frame(width: 106, height: 106)
                        .background(Color(hue: 2.4, saturation: 0.1, brightness: 0.26, opacity: 0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                }
            }
            
            ForEach(imageDatas.indices, id: \.self) { index in
                let data = imageDatas[index]
                
                if let uiImage = ImageMemoryCache.shared.thumbnail(for: data, maxPixelSize: 240) {
                    ZStack {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 106, height: 106)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                        VStack {
                            HStack {
                                Spacer()
                                Button {
                                    if newImages.indices.contains(index) {
                                        newImages.remove(at: index)
                                    }
                                    if imageDatas.indices.contains(index) {
                                        imageDatas.remove(at: index)
                                    }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.caption2.bold())
                                        .foregroundColor(Color(hue: 0, saturation: 0, brightness: 0.31))
                                        .frame(width: 12, height: 12)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(Color(hue: 0, saturation: 0, brightness: 1, opacity: 0.6))
                                .clipShape(Circle())
                            }
                            Spacer()
                        }
                        .padding(.top, 4)
                    }
                }
            }
        }
        .onChange(of: newImages) {
            guard !newImages.isEmpty else { return }
                
            Task {
                var loadedDatas: [Data] = []
                
                for item in newImages {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        loadedDatas.append(data)
                    }
                }
                
                await MainActor.run {
                    self.imageDatas = loadedDatas
                }
            }
        }
        
        
    }
}

#Preview {
    StickerPhotosPicker(imageDatas: .constant([]), newImages: .constant([]))
}
