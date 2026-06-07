//
//  Untitled.swift
//  C3_layoutView
//
//  Created by unsistty on 5/31/26.
//

import SwiftUI

struct LayoutText: View {
    @Binding var path: [AppRoute]
    
    @Environment(\.dismiss) private var dismiss
    @State private var diaryText = ""
    @FocusState private var isDiaryTextFocused: Bool

// ++바뀐 부분++
//1. 변수 상태 수정함! let -> @State private var로 수정.
//2. EditView 연결 부분을 수정함!,backgroundState: .constant(backgroundState) ->  backgroundState: $backgroundState,로 수정 stickers도 똑같이 수정
//3. 완성하기 버튼에서 finalImage: nil 받아오기 추가!(detailView에서 사용함)
    
    //    let backgroundState: BackgroundImageState
    //    let stickers: [Sticker]
    //1. 수정
    @State private var backgroundState: BackgroundImageState
    @State private var stickers: [Sticker]
    let selectedLayoutIndex: Int

    init(
        path: Binding<[AppRoute]>,
        backgroundState: BackgroundImageState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero),
        stickers: [Sticker] = [],
        selectedLayoutIndex: Int = 0
    ) {
        self._path = path
        self.backgroundState = backgroundState
        self.stickers = stickers
        self.selectedLayoutIndex = selectedLayoutIndex
    }

    var body: some View {
        VStack {
            ZStack(alignment: .topTrailing) {
                AnyLayoutPreview(
                    backgroundState: backgroundState,
                    stickers: stickers,
                    optionIndex: selectedLayoutIndex,
                    previewWidth: isDiaryTextFocused ? 210 : 270
                )

                //2. 수정
                Button {
                    path.append(.editView(backgroundState: backgroundState, stickers: stickers, diaryText: diaryText, selectedLayoutIndex: selectedLayoutIndex))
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

            //3. 수정
            Button {
                path.append(.detailView(backgroundState: backgroundState, stickers: stickers, selectedLayoutIndex: selectedLayoutIndex, diaryText: diaryText, finalImage: nil))
            } label: {
                Text("완성하기")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, maxHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 28)
            .padding(.top, 8)
            .tint(.white)
            .foregroundStyle(.black)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .animation(.easeInOut(duration: 0.25), value: isDiaryTextFocused)
        .navigationTitle("기록 작성")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    LayoutText(path: .constant([]))
}
