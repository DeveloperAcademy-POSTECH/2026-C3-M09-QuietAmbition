//
//  Untitled.swift
//  C3_layoutView
//
//  Created by unsistty on 5/31/26.
//
// 화면에 오늘의 한마디 입력하는 부분 

import SwiftUI
import SwiftData

struct LayoutText: View {
    @Binding var path: [AppRoute]
    
    @Environment(\.modelContext) var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var diaryText: String
    @FocusState private var isDiaryTextFocused: Bool
    @FocusState private var textFocused: Bool

    @State private var backgroundState: BackgroundImageState
    @State private var stickers: [Sticker]
    @State private var showDailyAlert: Bool = false
    @State private var showBackAlert: Bool = false
    @AppStorage("dontShowDailyAlert") private var dontShowDailyAlert: Bool = false
    let selectedLayoutIndex: Int
    let editedLayoutState: EditedLayoutState?
    let selectedDate: Date

    init(
        path: Binding<[AppRoute]>,
        backgroundState: BackgroundImageState = BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero),
        stickers: [Sticker] = [],
        selectedLayoutIndex: Int = 0,
        diaryText: String = "",
        editedLayoutState: EditedLayoutState? = nil,
        selectedDate: Date = Date()
    ) {
        self._path = path
        self._diaryText = State(initialValue: diaryText)
        self.backgroundState = backgroundState
        self.stickers = stickers
        self.selectedLayoutIndex = selectedLayoutIndex
        self.editedLayoutState = editedLayoutState
        self.selectedDate = selectedDate
    }

    var body: some View {
        VStack {
            ZStack(alignment: .topTrailing) {
                let previewWidth: CGFloat = isDiaryTextFocused ? 210 : 270
                // 미리보기 카드(AnyLayoutPreview 등)와 동일한 높이 배수를 사용해
                // 편집본/원본 미리보기의 크기가 완전히 일치하도록 합니다.
                let previewHeightMultiplier: CGFloat = {
                    switch backgroundState.ratio {
                    case "3:4":  return 420 / 326
                    case "4:3":  return 244 / 326
                    case "9:16": return 580 / 326
                    case "16:9": return 184 / 326
                    default:     return 1
                    }
                }()
                let previewHeight: CGFloat = previewWidth * previewHeightMultiplier

                Group {
                    if let editedLayoutState {
                        EditedCanvasSnapshot(
                            backgroundState: backgroundState,
                            placedStickers: editedLayoutState.placedStickers,
                            canvasSize: editedLayoutState.canvasSize,
                            selectedLayoutIndex: selectedLayoutIndex,
                            decorationStyle: editedLayoutState.decorationStyle,
                            informationStyles: editedLayoutState.informationStyles,
                            informationPositions: editedLayoutState.informationPositions,
                            informationScales: editedLayoutState.informationScales,
                            selectedDate: selectedDate
                        )
                        .scaleEffect(previewWidth / editedLayoutState.canvasSize.width)
                        .frame(width: previewWidth, height: previewHeight)
                    } else {
                        AnyLayoutPreview(
                            backgroundState: backgroundState,
                            stickers: stickers,
                            optionIndex: selectedLayoutIndex,
                            previewWidth: previewWidth
                        )
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: isDiaryTextFocused)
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
                    .keyboardDoneButton()
            }
            .frame(maxHeight: isDiaryTextFocused ? 150 : .infinity)
            .padding(.horizontal, 40)

            Spacer()

            Button {
                if dontShowDailyAlert {
                    saveDiary()
                } else {
                    showDailyAlert = true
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
            textFocused = false
        }
        .alert("하루 한 장", isPresented: $showDailyAlert){
            Button("다시 보지 않음", role: .destructive){
                dontShowDailyAlert = true
                saveDiary()
            }
            Button("만들기"){ saveDiary() }
            Button("취소", role: .cancel) {}
        } message: {
            Text("이 날짜에는 하루 한 장을 한 번만 만들 수 있어요.\n만들고 나면 이 날짜는 다시 만들 수 없어요. 정말 만드시겠습니까?")
        }
        .navigationTitle("기록 작성")
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    // 작성한 기록이 있을 때만 경고 알럿을 띄우고,
                    // 아무것도 입력하지 않았다면 바로 뒤로 이동합니다.
                    if diaryText.isEmpty {
                        path.removeLast()
                    } else {
                        showBackAlert = true
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                }
            }
        }
        .alert("뒤로 가시겠습니까?", isPresented: $showBackAlert) {
            Button("취소", role: .cancel) {}
            Button("뒤로 가기", role: .destructive) {
                path.removeLast()
            }
        } message: {
            Text("작성한 기록이 사라집니다.")
        }
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
    
    private func saveDiary() {
        let renderedImage = completeImage()
        if let data = renderedImage.jpegData(compressionQuality: 0.8) {
            let newDiary = Diary(
                finalImageData: data,
                diaryText: diaryText,
                createdAt: selectedDate
            )
            context.insert(newDiary)
            do {
                try context.save()
                path.append(.detailView(
                    backgroundState: backgroundState,
                    stickers: stickers,
                    selectedLayoutIndex: selectedLayoutIndex,
                    diaryText: diaryText,
                    finalImage: renderedImage,
                    selectedDate: selectedDate
                ))
            } catch {
                print("디스크 저장 실패: \(error.localizedDescription)")
            }
        }
    }

    private func completeImage() -> UIImage {
        if let editedLayoutState {
            let renderer = ImageRenderer(content:
                EditedCanvasSnapshot(
                    backgroundState: backgroundState,
                    placedStickers: editedLayoutState.placedStickers,
                    canvasSize: editedLayoutState.canvasSize,
                    selectedLayoutIndex: selectedLayoutIndex,
                    decorationStyle: editedLayoutState.decorationStyle,
                    informationStyles: editedLayoutState.informationStyles,
                    informationPositions: editedLayoutState.informationPositions,
                    informationScales: editedLayoutState.informationScales,
                    selectedDate: selectedDate,
                    cornerRadius: 0,
                    showsBorder: false
                )
            )
            renderer.scale = UIScreen.main.scale
            return renderer.uiImage ?? UIImage()
        } else {
            let renderer = ImageRenderer(content:
                AnyLayoutPreview(
                    backgroundState: backgroundState,
                    stickers: stickers,
                    optionIndex: selectedLayoutIndex,
                    previewWidth: min(UIScreen.main.bounds.width - 32, 326),
                    cornerRadius: 0,
                    showsBorder: false
                )
            )
            renderer.scale = UIScreen.main.scale
            return renderer.uiImage ?? UIImage()
        }
    }
}

//#Preview {
//    LayoutText(path: .constant([]), makeFinalImage: () -> UIImage)
//}
