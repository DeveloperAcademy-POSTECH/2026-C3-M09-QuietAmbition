//
//  DailyCollectionDetailView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI
import SwiftData
import UIKit

// MARK: - DailyCollectionDetailPageView

/// 하루 모음 상세 화면을 좌우 페이지 방식으로 표시
struct DailyCollectionDetailPageView: View {
    let dailyCollections: [DailyCollection]
    let selectedDailyCollection: DailyCollection

    @Environment(\.dismiss) private var dismiss

    @State private var selectedIndex = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                DailyCollectionHeaderView(
                    title: "하루 모음",
                    rightIconName: nil,
                    rightButtonDidTap: nil
                )

                TabView(selection: $selectedIndex) {
                    ForEach(dailyCollections.indices, id: \.self) { index in
                        DailyCollectionDetailView(
                            dailyCollection: dailyCollections[index],
                            deleteDidComplete: {
                                dismiss()
                            }
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            selectedIndex = dailyCollections.firstIndex {
                $0.id == selectedDailyCollection.id
            } ?? 0
        }
    }
}

// MARK: - DailyCollectionDetailView

/// 하루 모음 상세 본문만 표시
struct DailyCollectionDetailView: View {
    let dailyCollection: DailyCollection
    
    /// 삭제 완료 후 실행할 동작
    let deleteDidComplete: () -> Void

    var body: some View {
        DailyCollectionDetailScrollView(
            dailyCollection: dailyCollection,
            deleteDidComplete: deleteDidComplete
        )
    }
}


// MARK: - DailyCollectionDetailScrollView

/// 하루 모음 상세 내용 -> 스크롤링
struct DailyCollectionDetailScrollView: View {
    let dailyCollection: DailyCollection
    
    /// 삭제 완료 후 실행할 동작
    let deleteDidComplete: () -> Void

    var body: some View {
        ScrollView {
            DailyCollectionDetailBody(
                dailyCollection: dailyCollection,
                deleteDidComplete: deleteDidComplete
            )
        }
    }
}

// MARK: - DailyCollectionDetailBody

/// 날짜, 이미지, 설명문
struct DailyCollectionDetailBody: View {
    let dailyCollection: DailyCollection
    
    /// 삭제 완료 후 실행할 동작
    let deleteDidComplete: () -> Void
    
    @Environment(\.modelContext) private var modelContext
    
    @State private var isShowingOptionMenu = false
    @State private var isShowingDeleteAlert = false
    @State private var isEditingDescription = false
    @State private var editedDescription = ""
    
    var body: some View {
        VStack(spacing: 0) {
            DailyCollectionDateRow(
                dateText: dailyCollection.dateText,
                isShowingOptionMenu: $isShowingOptionMenu,
                editAction: {
                    editedDescription = dailyCollection.descriptionText ?? ""
                    isShowingOptionMenu = false
                    isEditingDescription = true
                },
                deleteAction: {
                    isShowingOptionMenu = false
                    isShowingDeleteAlert = true
                }
            )
            .zIndex(1)
            .padding(.bottom, 20)
            
            DailyCollectionDetailImageView(dailyCollection: dailyCollection)
                .zIndex(0)
            
            DailyCollectionDescriptionView(
                description: dailyCollection.descriptionText,
                editedDescription: $editedDescription,
                isEditingDescription: $isEditingDescription,
                saveAction: {
                    
                    /// 수정된 설명을 SwiftData 모델에 반영
                    dailyCollection.descriptionText = editedDescription

                    do {
                    /// 변경 사항 저장
                        try modelContext.save()
                    } catch {
                        print("설명 저장 실패: \(error)")
                    }

                    /// 수정 모드 종료
                    isEditingDescription = false
                }
            )
            .zIndex(0)
            .padding(.top, 34)
        }
        .padding(.horizontal, 32)
        .padding(.top, 28)
        .padding(.bottom, 32)
        
        /// 삭제 버튼 눌렀을 때의 alert
        .alert(
            "기록 삭제",
            isPresented: $isShowingDeleteAlert
        ) {
            Button("삭제", role: .destructive) {
                /// SwiftData에서 현재 하루 모음 데이터를 삭제
                    modelContext.delete(dailyCollection)

                    do {
                        /// 삭제 결과를 저장소에 반영
                        try modelContext.save()

                        /// 삭제 후 상위 뷰에 전달
                        deleteDidComplete()
                    } catch {
                        /// 저장 실패 시 Xcode 콘솔에 에러 출력
                        print("기록 삭제 실패: \(error)")
                    }
            }
            
            Button("취소", role: .cancel) { }
        } message: {
            Text("이 기록을 삭제하시겠습니까?")
        }
    }
}

// MARK: - DailyCollectionDateRow

/// 상세 화면의 날짜 & 더보기 버튼
struct DailyCollectionDateRow: View {
    let dateText: String

    @Binding var isShowingOptionMenu: Bool

    let editAction: () -> Void
    let deleteAction: () -> Void

    var body: some View {
        HStack {
            Text(dateText)
                .font(.subheadline)
                .italic()
                .foregroundColor(.white)

            Spacer()

            Button {
                isShowingOptionMenu.toggle()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            .overlay(alignment: .topTrailing) {
                if isShowingOptionMenu {
                    DailyCollectionOptionMenu(
                        editAction: editAction,
                        deleteAction: deleteAction
                    )
                    .offset(x: 8, y: 28)
                    .zIndex(2)
                }
            }
        }
    }
}

// MARK: - DailyCollectionDetailImageView

/// 하루 모음 상태에 따라 상세 이미지 영역을 다르게 표시
// TODO: 실제 구현 단계에서는 생성한 이미지 데이터를 불러와서 표시해야 함

struct DailyCollectionDetailImageView: View {
    let dailyCollection: DailyCollection

    var body: some View {
        switch dailyCollection.state {
        case .completed:
            if let imagePath = dailyCollection.imagePath {
                DailyCollectionFileImageView(imagePath: imagePath)

            } else if let imageName = dailyCollection.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 15))

            } else {
                DailyCollectionStateView(
                    iconName: "photo",
                    title: "이미지를 찾을 수 없어요",
                    message: "이미지 이름이나 저장 경로를 다시 확인해주세요."
                )
            }

        case .empty:
            DailyCollectionStateView(
                iconName: "photo.badge.plus",
                title: "아직 하루 모음이 없어요",
                message: "사진을 추가하면 하루 모음을 만들 수 있어요."
            )

        case .generating:
            DailyCollectionLoadingView()

        case .failed:
            DailyCollectionStateView(
                iconName: "exclamationmark.triangle",
                title: "하루 모음 생성에 실패했어요",
                message: "잠시 후 다시 시도해주세요."
            )
        }
    }
}

// MARK: - DailyCollectionFileImageView

/// 앱 저장소에 생성된 이미지 파일 표시
struct DailyCollectionFileImageView: View {
    let imagePath: String

    var body: some View {
        if let uiImage = UIImage(contentsOfFile: imagePath) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 15))
        } else {
            DailyCollectionStateView(
                iconName: "photo",
                title: "이미지를 찾을 수 없어요",
                message: "저장된 이미지 파일을 다시 확인해주세요."
            )
        }
    }
}

// MARK: - DailyCollectionDescriptionView

/// 하루 모음 설명 문구를 표시하거나 수정함
struct DailyCollectionDescriptionView: View {
    let description: String?

    @Binding var editedDescription: String
    @Binding var isEditingDescription: Bool
    
    /// 저장 버튼을 눌렀을 때 실행할 동작
    let saveAction: () -> Void

    var body: some View {
        if isEditingDescription {
            VStack(spacing: 12) {
                
                TextEditor(text: $editedDescription)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .frame(minHeight: 120)

                HStack(spacing: 12) {
                    Button {
                        editedDescription = description ?? ""
                        isEditingDescription = false
                    } label: {
                        Text("취소")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    Button {
                        /// 부모 View에서 전달받은 저장 동작 실행
                            saveAction()
                    } label: {
                        Text("저장")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            
        } else {
            if let description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 15.5))
                    .foregroundColor(.white)
                    .lineSpacing(11)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
                
            } else {
                Text("작성된 기록이 없습니다.")
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

// MARK: - DailyCollectionOptionMenu

/// 상세 화면의 수정 및 삭제 메뉴 표시
struct DailyCollectionOptionMenu: View {
    let editAction: () -> Void
    let deleteAction: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            optionButton(
                title: "수정",
                iconName: "square.and.pencil",
                foregroundColor: .black,
                action: editAction
            )

            Divider()

            optionButton(
                title: "삭제",
                iconName: "trash",
                foregroundColor: .red,
                action: deleteAction
            )
        }
        .frame(width: 118)
        .glassEffect(
            .regular,
            in: RoundedRectangle(cornerRadius: 18)
        )
    }

    private func optionButton(
        title: String,
        iconName: String,
        foregroundColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Text(title)

                Spacer()

                Image(systemName: iconName)
            }
            .font(.system(size: 14))
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 16)
            .frame(height: 48)
        }
    }
}

// MARK: - DailyCollectionStateView

/// 상세 화면에서 빈 상태 또는 실패 상태 표시
struct DailyCollectionStateView: View {
    let iconName: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.system(size: 44))

            Text(title)
                .font(.headline)

            Text(message)
                .font(.caption)
        }
        .foregroundColor(.gray)
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

// MARK: - DailyCollectionLoadingView

/// 상세 화면에서 생성 중 상태 표시
struct DailyCollectionLoadingView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()

            Text("하루 모음을 생성하는 중이에요")
                .font(.headline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}
