//
//  Background.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/2/26.
//

import SwiftUI
import PhotosUI

struct Background {
    enum BackgroundRatio {
        case oneByOne
        case threeByFour
        case fourByThree
        case nineBySixteen
        case sixteenByNine
    }
    var image: Image
    var croppedImage: Image
    var ratio: BackgroundRatio
}
