//
//  SegmentationTestView.swift
//  C3_QA
//
//  Created by YoonJung Kwak on 6/4/26.
//

import SwiftUI

struct SegmentationTestView: View {
    @Binding var stickers: [Sticker]
    
    @Binding var backgroundState: BackgroundImageState
    
    var testImageHeight: CGFloat {
           if backgroundState.ratio == "3:4" { return 420 }
           else if backgroundState.ratio == "4:3" { return 244 }
           else if backgroundState.ratio == "9:16" { return 580 }
           else if backgroundState.ratio == "16:9" { return 184 }
           else { return 326 }
       }
    
    var body: some View {
        ScrollView {
            Text("Segmentation Test")
            VStack {
                ForEach(stickers.indices, id: \.self) { index in
                    Image(uiImage: stickers[index].imageWithStroke)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(height: 300)
                    Image(uiImage: stickers[index].imageWithoutStroke)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 300)
                }
            }
            .padding(50)
            VStack {
                Text("--- 배경 데이터 테스트 ---")
                    .foregroundColor(.white)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                
                Text("비율 (Ratio): \(backgroundState.ratio)")
                                Text("확대 (Scale): \(String(format: "%.2f", backgroundState.scale))")
                                Text("이동 (Offset): X \(String(format: "%.1f", backgroundState.offset.width)), Y \(String(format: "%.1f", backgroundState.offset.height))")
                
                if let imageData = backgroundState.imageData, let uiImage = UIImage(data: imageData) {
                    ZStack {
                        Color.black // 빈 공간 검은색
                        
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill) // 빈틈없이 채우기
                            .frame(width: 326, height: testImageHeight)
                            .scaleEffect(backgroundState.scale) // 사용자가 확대한 만큼!
                            .offset(backgroundState.offset)     // 사용자가 이동한 만큼!
                    }
                    .frame(width: 326, height: testImageHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                } else {
                    Text("노 이미지")
                        .foregroundColor(.red)
                }
            }
        }
        .background(Color.appBackground)
    }
}

//#Preview {
//    SegmentationTestView(stickers: .constant([]))
//}
