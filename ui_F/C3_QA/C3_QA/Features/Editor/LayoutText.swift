//
//  Untitled.swift
//  C3_layoutView
//
//  Created by unsistty on 5/31/26.
//

import SwiftUI
import SwiftData

struct LayoutText: View {
    @Binding var path: [AppRoute]
    
    @Environment(\.modelContext) var context
    
    @Environment(\.dismiss) private var dismiss
    @State private var diaryText = ""
    @FocusState private var isDiaryTextFocused: Bool
    @FocusState private var TextFoucsed: Bool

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
                .animation(.easeInOut(duration: 0.25), value: isDiaryTextFocused)

                //2. 수정
                Button {
                    path.append(.editView(backgroundState: backgroundState, stickers: stickers, diaryText: diaryText, selectedLayoutIndex: selectedLayoutIndex))
                } label: {
                    Text("편집")
                        .font(.system(size:13))
                        .bold()
                        .foregroundStyle(.white)
                        .frame(maxWidth: 65)
                        .frame(height: 30)
                        .background(Color.black.opacity(0.6))
                        .clipShape(Capsule())
                }
                .padding(.top, 16)
                .padding(.trailing, 16)
            }
            .padding(20)

            ZStack(alignment: .topLeading) {
                if diaryText.isEmpty {
                    Text("(선택)오늘의 기록을 입력하세요")
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.top, 8)
                        .padding(.leading, 5)
                }

                TextEditor(text: $diaryText)
                    .foregroundStyle(.white)
                    .focused($isDiaryTextFocused)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
            }
            .frame(maxHeight: isDiaryTextFocused ? 150 : .infinity)
            .padding(.horizontal, 40)

            Spacer()

            //3. 수정
            Button {
                let renderedImage = completeImage()
                
                if let data = renderedImage.jpegData(compressionQuality: 0.8) {
                    print("UIImage -> JPEG 변환 성공: \(data)")
                    
                    let newDiary = Diary(finalImageData: data, diaryText: diaryText)
                    context.insert(newDiary)
                    
                    do {
                        try context.save()
                        print("SwiftData 디스크 저장 완료")
                        
                        path.append(.detailView(backgroundState: backgroundState, stickers: stickers, selectedLayoutIndex: selectedLayoutIndex, diaryText: diaryText, finalImage: renderedImage))
                    } catch {
                        print("디스크 저장 실패: \(error.localizedDescription)")
                    }
                } else {
                    print("UIImage -> JPEG 변환 실패")
                }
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
        .onTapGesture {
            isDiaryTextFocused = false
            TextFoucsed = false // 빈 배경 클릭 시 포커스 해제
        }
        .navigationTitle("기록 작성")
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
    
    private func completeImage() -> UIImage {
        let renderer = ImageRenderer(content:
            AnyLayoutPreview(
                backgroundState: backgroundState,
                stickers: stickers,
                optionIndex: selectedLayoutIndex,
                previewWidth: min(UIScreen.main.bounds.width - 32, 326)
            )
        )
        return renderer.uiImage ?? UIImage()
    }
}

//#Preview {
//    LayoutText(path: .constant([]), makeFinalImage: () -> UIImage)
//}
