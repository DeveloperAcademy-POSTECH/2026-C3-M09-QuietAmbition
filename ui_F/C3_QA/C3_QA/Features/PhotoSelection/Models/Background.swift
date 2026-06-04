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
    // TODO: 이 croppedImage는 계산 프로퍼티로 만들어서 ratio가 정해지면 알아서 바뀌도록 하는 게 좋지 않을까요?
    var croppedImage: Image
    var ratio: BackgroundRatio
}
