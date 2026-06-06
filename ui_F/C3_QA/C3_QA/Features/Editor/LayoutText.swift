//
//  Untitled.swift
//  C3_layoutView
//
//  Created by unsistty on 5/31/26.
//

import SwiftUI

struct LayoutText: View {
    @Environment(\.dismiss) private var dismiss
    @State private var diaryText = ""
    @FocusState private var isDiaryTextFocused: Bool

    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let selectedLayoutIndex: Int

    init(
        backgroundState: BackgroundImageState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero),
        stickers: [Sticker] = [],
        selectedLayoutIndex: Int = 0
    ) {
        self.backgroundState = backgroundState
        self.stickers = stickers
        self.selectedLayoutIndex = selectedLayoutIndex
    }

    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    Text("기록 작성")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Spacer()

                    Color.clear
                        .frame(width: 24, height: 24)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                ZStack(alignment: .topTrailing) {
                    LayoutOptionPreview(
                        backgroundState: backgroundState,
                        stickers: stickers,
                        optionIndex: selectedLayoutIndex,
                        previewWidth: isDiaryTextFocused ? 210 : 270
                    )

                    NavigationLink {
                        EditView(
                                backgroundState: .constant(backgroundState),
                                stickers: .constant(stickers),
                                diaryText: diaryText,
                                selectedLayoutIndex: selectedLayoutIndex
                            )
                    } label: {
                        Text("편집")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: 80)
                            .frame(height: 44)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Capsule())
                    }
                    .padding(.top, 16)
                    .padding(.trailing, 16)
                }
                .padding(20)

                HStack(spacing: 30) {
                    TextField(
                        "",
                        text: $diaryText,
                        prompt: Text("(선택)오늘의 기록을 입력하세요")
                            .foregroundStyle(.white)
                    )
                    .foregroundStyle(.white)
                    .focused($isDiaryTextFocused)
                }
                .padding(.horizontal, 40)

                Spacer()

                PrimaryNavigationButton(title: "완성하기") {
                    DetailView(
                        diaryText: diaryText
                        // TODO : 이 변수들 가져가시면 됩니다
//                        backgroundState: backgroundState, 배경
//                        stickers: stickers, 스티커
//                        selectedLayoutIndex: selectedLayoutIndex 사용자가 선택한 사진
                    )
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            .animation(.easeInOut(duration: 0.25), value: isDiaryTextFocused)
            .navigationBarBackButtonHidden(true)
        }
    }
}

#Preview {
    LayoutText()
}
