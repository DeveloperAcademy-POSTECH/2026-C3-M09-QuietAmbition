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
    
    /// 현재 상세 화면을 닫고 이전 화면으로 돌아가기 위한 dismiss 환경값
    @Environment(\.dismiss) private var dismiss
    
    /// 현재 TabView에서 선택된 페이지 index
    @State private var selectedIndex = 0
    

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $selectedIndex) {
                    ForEach(dailyCollections.indices, id: \.self) { index in
                        DailyCollectionDetailContentView(
                            dailyCollection: dailyCollections[index]
                        ) {
                            dismiss()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        //.navigationTitle("하루 모음")
        //.navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedIndex = dailyCollections.firstIndex {
                $0.id == selectedDailyCollection.id
            } ?? 0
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
    
    @FocusState private var isDescriptionFocused: Bool /// 키보드 입력 포커스를 가지고 있는지 관리하는 상태값

    var body: some View {
        ScrollViewReader { proxy in ///ScrollViewReader: 텍스트 박스 위치로 화면 자동 이동
            ScrollView {
                VStack(spacing: 20) {
                    //DailyCollectionDateRow(
                    //dateText: dailyCollection.dateText,
                    //isShowingOptionMenu: $isShowingOptionMenu,
                    //editAction: startEditing,
                    //deleteAction: showDeleteAlert
                    //)
                    //.zIndex(1) /// 레이아웃 우선순위 (이미지 뒤에 메뉴가 가려지지 않게끔)
                    //.onTapGesture { /// 텍스트 박스 외에 다른 부분을 눌렀을 때 키보드가 내려가게 함.
                    //isDescriptionFocused = false
                    //}
                    
                    DailyCollectionDetailImageView(
                        dailyCollection: dailyCollection
                    )
                    .onTapGesture {
                        isDescriptionFocused = false
                    }
                    
                    DailyCollectionDescriptionView(
                        description: dailyCollection.descriptionText,
                        editedDescription: $editedDescription,
                        isEditingDescription: $isEditingDescription,
                        isDescriptionFocused: $isDescriptionFocused, /// 키보드 입력 포커스 값을 수정 페이지에 넘겨줌
                        saveAction: saveDescription
                    )
                    /// ScrollReader가 View의 위치를 찾을 수 있도록 id 값을 제공
                    .id("descriptionEditor")
                }
                .padding(.horizontal, 32)
                .padding(.top, 28)
                /// 수정 모드일 때 아래쪽 여백을 추가
                /// 키보드가 올라왔을 때 TextField와 저장/취소 버튼이 키보드에 붙거나 가려지는 것을 줄임
                .padding(.bottom, isEditingDescription ? 180 : 0)
            }
            ///옆쪽 배경을 눌렀을 때도 키보드가 내려감
            .background {
                Color.black
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isDescriptionFocused = false
                    }
            }
            
            /// isEditingDescription 값이 바뀔 때마다 실행
            /// false -> true가 되면 수정 화면 진입 시점
            .onChange(of: isEditingDescription) { _, isEditing in
                guard isEditing else { return } /// 수정 상태가 아닐 때는 자동 스크롤 비활성화
                
                /// 텍스트 필드 수정화면 반영 + 키보드가 올라온 후 자동 focus 되도록 조정
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    /// 화면 스크롤 이동을 자연스럽게 하는 애니메이션 효과
                    withAnimation(.easeInOut) {
                        proxy.scrollTo("descriptionEditor", anchor: .bottom
                        ) /// descriptionEditor id의 위치로 이동
                        /// anchor: -> 이동하는 화면의 기준을 어디로 잡을지 결정하는 값
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline) /// 내비게이션 바의 제목을 상단 중앙에 작고 고정된 형태로 표시
        
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(dailyCollection.dateText)
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
            }
            
            /// 더보기 버튼 (우측 정렬)
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        startEditing()
                    } label: {
                        Label("수정", systemImage: "square.and.pencil")
                    }
                    
                    Divider() /// 구분선
                    
                    Button(role: .destructive) { /// .destructive -> 삭제 등의 되돌릴 수 없는, 주의가 필요한 동작일 때 사용
                        showDeleteAlert()
                    } label: {
                        Label("삭제", systemImage: "trash")
                    }
                    
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
            }
        }
            
            .alert("기록 삭제", isPresented: $isShowingDeleteAlert) {
                Button("삭제", role: .destructive) { /// .destructive -> 되돌리기 어렵거나 위험한 동작을 하는 버튼
                    deleteDailyCollection()
                }
                
                Button("취소", role: .cancel) { }
            } message: {
                Text("이 기록을 삭제하시겠습니까?")
            }
        }

    /// 수정 버튼을 눌렀을 때 실행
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
