//
//  AppRoute.swift
//  C3_QA
//
//  Created by YoonJung Kwak on 6/7/26.
//

import Foundation
import PhotosUI

enum AppRoute: Hashable {
    case dailyCollectionListView
    case dailyCollectionDetailView(
        dailyCollections: [DailyCollection],
        selectedDailyCollection: DailyCollection
    )
    case pickPhotosView
    case loadingView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker]
    )
    case layoutSelectView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker]
    )
    case layoutTextView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        selectedLayoutIndex: Int,
        editedLayoutState: EditedLayoutState?
    )
    case editView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        diaryText: String,
        selectedLayoutIndex: Int,
        editedLayoutState: EditedLayoutState?
    )
    case detailView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        selectedLayoutIndex: Int,
        diaryText: String,
        finalImage: UIImage?
    )
}
