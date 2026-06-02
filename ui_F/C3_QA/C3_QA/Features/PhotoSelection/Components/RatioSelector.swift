//
//  RatioSelector.swift
//  C3_PickPhotos
//
//  Created by YoonJung Kwak on 5/30/26.
//

import SwiftUI

struct RatioSelector: View {
    @Binding var currentRatio: String
    
    var body: some View {
        HStack {
            RatioButton(currentRatio: $currentRatio, ratio: "1:1")
            RatioButton(currentRatio: $currentRatio, ratio: "3:4")
            RatioButton(currentRatio: $currentRatio, ratio: "4:3")
            RatioButton(currentRatio: $currentRatio, ratio: "9:16")
            RatioButton(currentRatio: $currentRatio, ratio: "16:9")
        }
    }
}

struct RatioButton: View {
    @Binding var currentRatio: String
    
    let ratio: String
    var isSelected: Bool {
        ratio == currentRatio
    }
    
    var body: some View {
        Button {
            currentRatio = ratio
            
        } label: {
            Text(ratio)
                .font(Font.subheadline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(isSelected ? Color(hue: 0, saturation: 0, brightness: 1, opacity: 0.6) : Color(hue: 2.4, saturation: 0.1, brightness: 0.26, opacity: 0.6))
        .foregroundStyle(isSelected ? Color.black : Color(hue: 0, saturation: 0, brightness: 0.83))
        
    }
}

#Preview {
    RatioSelector(currentRatio: .constant("1:1"))
}
