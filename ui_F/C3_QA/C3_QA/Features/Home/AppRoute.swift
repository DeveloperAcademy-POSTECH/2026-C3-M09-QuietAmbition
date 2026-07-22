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
    case dailyDateSelectionView
    case dailyCollectionDetailView(
        diaries: [Diary],
        selectedDiary: Diary
    )
    case pickPhotosView(selectedDate: Date)
    case loadingView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        selectedDate: Date
    )
    case layoutSelectView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        selectedDate: Date
    )
    case layoutTextView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        selectedLayoutIndex: Int,
        diaryText: String,
        editedLayoutState: EditedLayoutState?,
        selectedDate: Date
    )
    case editView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        diaryText: String,
        selectedLayoutIndex: Int,
        editedLayoutState: EditedLayoutState?,
        selectedDate: Date
    )
    case detailView(
        backgroundState: BackgroundImageState,
        stickers: [Sticker],
        selectedLayoutIndex: Int,
        diaryText: String,
        finalImage: UIImage?,
        selectedDate: Date
    )
}
