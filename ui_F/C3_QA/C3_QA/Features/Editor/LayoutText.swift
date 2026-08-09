//
//  Untitled.swift
//  C3_layoutView
//
//  Created by QuietAmbition on 5/31/26.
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
            .onTapGesture {
                isDiaryTextFocused = false
            }

            // 하루 모음 수정 화면과 같은 세로 입력 필드를 사용합니다.
            // TextField가 커서 위치를 포커스 기준으로 제공해 9:16 미리보기에서도
            // 키보드가 올라오면 현재 입력 중인 문장이 보이도록 합니다.
            TextField(
                "",
                text: $diaryText,
                prompt: Text("(선택)오늘의 기록을 입력하세요")
                    .foregroundStyle(.white.opacity(0.7)),
                axis: .vertical
            )
            .font(.body)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .lineLimit(4...8)
            .scrollContentBackground(.hidden)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .frame(height: 180, alignment: .top)
            .focused($isDiaryTextFocused)
            .padding(.horizontal, 32)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Color.appBackground
                .contentShape(Rectangle())
                .onTapGesture {
                    isDiaryTextFocused = false
                }
        }
        // 하루 모음 수정 화면처럼 CTA를 키보드 위의 안전 영역에 고정합니다.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryCTAButton(title: "완성하기") {
                if dontShowDailyAlert {
                    saveDiary()
                } else {
                    showDailyAlert = true
                }
            }
            .background(Color.appBackground)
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
        //.navigationTitle("기록 작성")
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(Color.appBackground, for: .navigationBar) // [+ 추가] 앱 배경색상과 동일한 색을 사용하도록 수정
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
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
            ToolbarItem(placement: .principal) { // [+ 수정] 타이틀 폰트 크기 통일
                Text("기록 작성")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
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
