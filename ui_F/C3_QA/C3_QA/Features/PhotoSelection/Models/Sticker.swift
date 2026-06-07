//
//  Sticker.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/2/26.
//

import SwiftUI
import PhotosUI

struct Sticker: Hashable {
    enum StickerLabel {
        case people
        case animal
        case food
        case drink
        case other
    }
    enum StickerCategory {
        case main
        case sub
        case decoration
    }
    var imageWithStroke: UIImage
    var imageWithoutStroke: UIImage
    var isStroke: Bool
    var score: Float
    var labels: Set<StickerLabel>
    var category: StickerCategory
}
