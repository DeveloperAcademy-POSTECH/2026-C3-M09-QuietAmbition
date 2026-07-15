//
//  LayoutStickerPlacement.swift
//  C3_QA
//
//  Created by unsistty on 6/5/26.
//
import SwiftUI

struct LayoutStickerPlacement {
    let position: CGPoint
    let frameSize: CGSize
    let rotation: Angle

    init(position: CGPoint, frameSize: CGSize, rotation: Angle = .zero) {
        self.position = position
        self.frameSize = frameSize
        self.rotation = rotation
    }
}

