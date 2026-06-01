//
//  DailyCollectionDetailView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI
import SwiftData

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
        VStack(spacing: 20) {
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
        }
        .padding(.horizontal, 32)
        .padding(.top, 28)
        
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
                
                // TODO: 실제 구현 단계에서 imagePath를 이용해 저장된 이미지를 불러오기
                DailyCollectionStateView(
                    iconName: "photo",
                    title: "저장된 이미지 경로가 있어요",
                    message: imagePath
                )

            } else if let imageName = dailyCollection.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 400)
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
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .lineSpacing(10)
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
