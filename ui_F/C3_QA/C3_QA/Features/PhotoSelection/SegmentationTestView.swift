//
//  SegmentationTestView.swift
//  C3_QA
//
//  Created by YoonJung Kwak on 6/4/26.
//

import SwiftUI

struct SegmentationTestView: View {
    @Binding var stickers: [Sticker]
    
    var body: some View {
        ScrollView {
            Text("Segmentation Test")
            VStack {
                ForEach(stickers.indices, id: \.self) { index in
                    Image(uiImage: stickers[index].imageWithStroke)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 300)
                    Image(uiImage: stickers[index].imageWithoutStroke)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 300)
                }
            }
        }
        .background(Color(.black))
    }
}

#Preview {
    SegmentationTestView(stickers: .constant([]))
}
