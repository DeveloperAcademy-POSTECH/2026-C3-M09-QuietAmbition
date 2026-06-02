//
//  BasicBackgroundModal.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/31/26.
//

import SwiftUI

struct BasicBackgroundModal: View {
    var body: some View {
        VStack {
            HStack {
                BasicBackgroundButton()
                    .padding(.trailing, 4)
                BasicBackgroundButton()
                    .padding(.trailing, 4)
                BasicBackgroundButton()
                
            }
            .padding(.bottom, 20)
            .padding(.top, 30)
            Button {
                
            } label: {
                Text("기본 배경 선택하기")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.white)
            .foregroundStyle(Color(hue: 0, saturation: 0, brightness: 0.15))
        }
        .padding(.horizontal, 20)
    }
}

struct BasicBackgroundButton: View {
    var body: some View {
        Button {
            
        } label: {
            RoundedRectangle(cornerRadius: 15)
                .tint(.white)
                .frame(width: .infinity, height: 112)
        }
    }
}

#Preview {
    BasicBackgroundModal()
}
