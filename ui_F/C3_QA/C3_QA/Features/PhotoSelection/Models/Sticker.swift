//
//  Sticker.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/2/26.
//

import SwiftUI
import PhotosUI

struct Sticker {
    enum StickerCategory {
        case main
        case sub
        case decoration
    }
    var imageWithStroke: UIImage
    var imageWithoutStroke: UIImage
    var isStroke: Bool
    var labels: [String]
    var category: StickerCategory
}
