//
//  DailyCollectionDetailView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
import SwiftData

/// 선택한 썸네일의 상세 페이지를 보여주고, 좌우 스와이프로 다른 기록도 확인할 수 있음
struct DailyCollectionDetailView: View {
    
    /// 상세 화면에서 넘겨볼 전체 하루 모음 배열
    let dailyCollections: [DailyCollection]
    
    /// 목록에서 사용자가 선택한 하루 모음
    let selectedDailyCollection: DailyCollection

    /// 상세 화면 닫기용 dismiss
    @Environment(\.dismiss) private var dismiss
    
    /// 현재 TabView에서 선택된 페이지 index
    @State private var selectedIndex = 0
    @State private var isShowingListView = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    DailyCollectionHeaderView(
                        title: "하루 모음",
                        rightIconName: nil,
                        rightButtonDidTap: nil
                    )

                    HStack {
                        Button {
                            isShowingListView = true
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 16)
                }

                TabView(selection: $selectedIndex) {
                    ForEach(dailyCollections.indices, id: \.self) { index in
                        DailyCollectionDetailContentView(
                            dailyCollection: dailyCollections[index]
                        ) {
                            isShowingListView = true
                        }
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
        .navigationDestination(isPresented: $isShowingListView) {
            DailyCollectionListView()
        }
    }
}

// MARK: - DailyCollectionDetailContentView

private struct DailyCollectionDetailContentView: View {
    let dailyCollection: DailyCollection
    
    /// 상세 페이지 삭제 완료 후 상위 화면에 알려주는 closure
    let deleteDidComplete: () -> Void

    @Environment(\.modelContext) private var modelContext

    @State private var isShowingOptionMenu = false
    @State private var isShowingDeleteAlert = false
    @State private var isEditingDescription = false
    /// 수정 중인 설명 텍스트 임시 저장 값
    @State private var editedDescription = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                DailyCollectionDateRow(
                    dateText: dailyCollection.dateText,
                    isShowingOptionMenu: $isShowingOptionMenu,
                    editAction: startEditing,
                    deleteAction: showDeleteAlert
                )
                .zIndex(1)

                DailyCollectionDetailImageView(
                    dailyCollection: dailyCollection
                )

                DailyCollectionDescriptionView(
                    description: dailyCollection.descriptionText,
                    editedDescription: $editedDescription,
                    isEditingDescription: $isEditingDescription,
                    saveAction: saveDescription
                )
            }
            .padding(.horizontal, 32)
            .padding(.top, 28)
        }
        .alert("기록 삭제", isPresented: $isShowingDeleteAlert) {
            Button("삭제", role: .destructive) {
                deleteDailyCollection()
            }

            Button("취소", role: .cancel) { }
        } message: {
            Text("이 기록을 삭제하시겠습니까?")
        }
    }

    /// 삭제 버튼을 눌렀을 때 실행
    private func startEditing() {
        editedDescription = dailyCollection.descriptionText ?? ""
        isShowingOptionMenu = false
        isEditingDescription = true
    }

    /// 옵션 메뉴를 닫고 삭제 확인 Alert 표시
    private func showDeleteAlert() {
        isShowingOptionMenu = false
        isShowingDeleteAlert = true
    }

    /// 수정된 설명을 SwiftData에 저장
    private func saveDescription() {
        dailyCollection.descriptionText = editedDescription

        do {
            try modelContext.save()
            isEditingDescription = false
        } catch {
            print("설명 저장 실패: \(error)")
        }
    }

    /// 현재 하루 모음 기록을 SwiftData에서 삭제
    private func deleteDailyCollection() {
        modelContext.delete(dailyCollection)

        do {
            try modelContext.save()
            deleteDidComplete()
        } catch {
            print("기록 삭제 실패: \(error)")
        }
    }
}

#Preview {
    DailyCollectionDetailView(
        dailyCollections: DailyCollectionSampleData.dailyCollections,
        selectedDailyCollection: DailyCollectionSampleData.dailyCollections[0]
    )
}
