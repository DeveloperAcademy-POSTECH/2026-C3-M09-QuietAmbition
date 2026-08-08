//
//  DailyCollectionDetailView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
import SwiftData
import Photos /// [추가] 이미지 저장 기능 사용을 위함

/// 선택한 썸네일의 상세 페이지를 보여주고, 좌우 스와이프로 다른 기록도 확인할 수 있음
struct DailyCollectionDetailView: View {
    @Binding var path: [AppRoute]
    
    /// 상세 화면에서 넘겨볼 전체 하루 모음 배열
    let diaries: [Diary]
    
    /// 목록에서 사용자가 선택한 하루 모음
    let selectedDiary: Diary
    
    @Environment(\.modelContext) private var modelContext
    
    /// 현재 TabView에서 선택된 페이지 index
    @State private var selectedIndex = 0
    @State private var editingDiaryID: UUID?
    @State private var isShowingOptions = false
    @State private var isOptionsTransitioning = false
    @State private var pendingOptionAction: PendingOptionAction?
    @State private var isShowingDeleteAlert = false
    @State private var isBackPending = false

    private enum PendingOptionAction {
        case edit
        case delete
    }

    private var currentDiary: Diary? {
        diaries.indices.contains(selectedIndex) ? diaries[selectedIndex] : nil
    }

    private var currentDateText: String {
        guard let currentDiary else { return "" }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: currentDiary.createdAt)
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $selectedIndex) {
                    ForEach(diaries.indices, id: \.self) { index in
                        DailyCollectionDetailContentView(
                            diary: diaries[index],
                            isSelected: selectedIndex == index, /// [추가] 현재 선택된 페이지인지 알려줌
                            isEditingDescription: editingBinding(for: diaries[index])
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }

        .onAppear {
            selectedIndex = diaries.firstIndex {
                $0.id == selectedDiary.id
            } ?? 0
        }
        .onChange(of: selectedIndex) {
            editingDiaryID = nil
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    if isOptionsTransitioning {
                        isBackPending = true
                        pendingOptionAction = nil
                        isShowingOptions = false
                    } else if !path.isEmpty {
                        path.removeLast()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                }
                .accessibilityIdentifier("dailyCollection.detailBackButton")
            }

            ToolbarItem(placement: .principal) {
                Text(currentDateText)
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isOptionsTransitioning = true
                    isShowingOptions = true
                } label: {
                    Image(systemName: "ellipsis")
                        .glassCircleToolbarIcon()
                }
                .disabled(isOptionsTransitioning)
                .accessibilityIdentifier("dailyCollection.detailOptionsButton")
                .popover(
                    isPresented: $isShowingOptions,
                    attachmentAnchor: .rect(.bounds),
                    arrowEdge: .top
                ) {
                    optionPopover
                        .presentationCompactAdaptation(.popover)
                }
            }
        }
        .alert("기록 삭제", isPresented: $isShowingDeleteAlert) {
            Button("삭제", role: .destructive) {
                deleteCurrentDiary()
            }
            Button("취소", role: .cancel) { }
        } message: {
            Text("이 기록을 삭제하시겠습니까?")
        }
    }

    private var optionPopover: some View {
        VStack(spacing: 0) {
            Button {
                selectOption(.edit)
            } label: {
                Label("수정", systemImage: "square.and.pencil")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .foregroundStyle(.white)
            }
            .tint(.white)

            Divider()

            Button(role: .destructive) {
                selectOption(.delete)
            } label: {
                Label("삭제", systemImage: "trash")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }
        }
        .frame(width: 180)
        .onDisappear {
            completeOptionDismissal()
        }
    }

    private func editingBinding(for diary: Diary) -> Binding<Bool> {
        Binding(
            get: { editingDiaryID == diary.id },
            set: { isEditing in
                if isEditing {
                    editingDiaryID = diary.id
                } else if editingDiaryID == diary.id {
                    editingDiaryID = nil
                }
            }
        )
    }

    private func selectOption(_ action: PendingOptionAction) {
        pendingOptionAction = action
        isShowingOptions = false
    }

    private func completeOptionDismissal() {
        let action = pendingOptionAction
        pendingOptionAction = nil

        DispatchQueue.main.async {
            isOptionsTransitioning = false

            if isBackPending {
                isBackPending = false
                if !path.isEmpty {
                    path.removeLast()
                }
                return
            }

            switch action {
            case .edit:
                editingDiaryID = currentDiary?.id
            case .delete:
                isShowingDeleteAlert = true
            case nil:
                break
            }
        }
    }

    private func deleteCurrentDiary() {
        guard let currentDiary else { return }
        modelContext.delete(currentDiary)

        do {
            try modelContext.save()
            if !path.isEmpty {
                path.removeLast()
            }
        } catch {
            print("기록 삭제 실패: \(error)")
        }
    }
}

// MARK: - DailyCollectionDetailContentView

/// 상세 페이지의 설명 수정 / 삭제 화면
private struct DailyCollectionDetailContentView: View {
    let diary: Diary
    
    /// [추가] 현재 보이는 화면이 사용자가 선택한 페이지가 맞는지 확인하는 값
    /// 더보기 버튼 증식 방지를 위함
    let isSelected: Bool
    @Binding var isEditingDescription: Bool

    @Environment(\.modelContext) private var modelContext

    
    /// 수정 중인 설명 텍스트 임시 저장 값
    @State private var editedDescription = ""
    
    /// [추가] 이미지 저장이 완료되었을 때 '저장 완료' Alert를 보여주기 위한 상태값
    @State private var showSavedAlert = false
    // [+ 추가] 사진 앱 저장 권한을 거부했을 때, 권한 설정 Alert를 보여주기 위한 상태값
    @State private var showSaveFailedAlert = false
    
    @FocusState private var isDescriptionFocused: Bool /// 키보드 입력 포커스를 가지고 있는지 관리하는 상태값
    
    /// [추가] UIImage로 변환해서 이미지 저장과 공유 기능에 사용
    private var finalImage: UIImage? {
        UIImage(data: diary.finalImageData)
    }
    
    /// [추가] 공유 모달에 표시되는 제목 수정
    private var sharePreviewTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일"

        return "\(formatter.string(from: diary.createdAt))의 하루 한 장"
    }
    

    var body: some View {
        
        /// 사진 영역 고정
        VStack(spacing: 20) {
            DailyCollectionDetailImageView(
                diary: diary
            )
            .padding(.horizontal, 32)
            .padding(.top, 28)
            
            .onTapGesture {
                isDescriptionFocused = false
            }
            
            DailyCollectionDescriptionView(
                description: diary.diaryText,
                editedDescription: $editedDescription,
                isEditingDescription: $isEditingDescription,
                isDescriptionFocused: $isDescriptionFocused, /// 키보드 입력 포커스 값을 수정 페이지에 넘겨줌
            )
            .padding(.horizontal, 32)
            .padding(.top, 28)/// 수정 모드일 때 아래쪽 여백을 추가
            
            // [+ 추가] 남아 있는 세로 공간을 채워 화면 구성 고정
            Spacer(minLength: 0)
            
            /// [추가] 저장된 이미지가 정상적으로 UIImage로 변환되면 이미지 저장 / 공유 버튼을 화면에 보여줌
            /// [+ 수정] 텍스트 수정 모드에서 버튼이 뜨지 않게 함.
            if !isEditingDescription, let finalImage {
                imageSaveAndShareButtons(finalImage: finalImage)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
            }
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
        
        
        ///옆쪽 배경을 눌렀을 때도 키보드가 내려감
            .background {
                Color.appBackground
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isDescriptionFocused = false
                    }
            }
        
        // [+ 수정] 취소/저장 버튼을 ScrollView 바깥으로 배치
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if isEditingDescription && isSelected {
                    HStack(spacing: 12) {
                        cancelDescriptionButton
                        saveDescriptionButton
                    }
                    // HomeView의 '하루 한 장 만들기' 버튼과 동일한 위치값
                    .padding(.horizontal, 28)
                    .padding(.top, 8)
                    .padding(.bottom, 2)
                    .background(Color.appBackground)
                }
            }
            .onChange(of: isEditingDescription) { _, isEditing in
                if isEditing {
                    editedDescription = diary.diaryText
                }
            }
        /// [추가] 이미지 저장 버튼을 누른 후, 저장 완료 Alert
            .alert("저장 완료", isPresented: $showSavedAlert) {
                Button("확인", role: .cancel) { }
            } message: {
                Text("이미지가 사진 앨범에 저장되었습니다.")
            }
        // [+ 추가] 사진 앱 접근 권한 거부 클릭 시, 권한 요청 alert
            .alert("저장 실패", isPresented: $showSaveFailedAlert) {
                Button("설정으로 이동") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("취소", role: .cancel) {}
            } message: {
                Text("사진 접근 권한이 없어 저장할 수 없어요.\n설정에서 권한을 허용해주세요.")
        }
    }
    
    // + MARK: - 취소/저장 버튼 기능
    // [+ 추가] 취소/저장 버튼은 기존 CTA와 동일한 위치에 고정
    // [+ 추가 1] 취소 버튼
    private var cancelDescriptionButton: some View {
        Button {
            cancelEditing()
        } label: {
            PrimaryCTAButtonLabel(title: "취소", style: .secondary)
        }
        .buttonStyle(PrimaryCTAButtonStyle())
    }

    // [+ 추가 2] 저장 버튼
    private var saveDescriptionButton: some View {
        Button {
            // 기존에 있던 저장 함수를 그대로 사용
            saveDescription()
        } label: {
            PrimaryCTAButtonLabel(title: "저장", style: .primary)
        }
        .buttonStyle(PrimaryCTAButtonStyle())
    }
    
    
    /// [추가] 이미지 저장 / 공유 버튼
    private func imageSaveAndShareButtons(finalImage: UIImage) -> some View {
        HStack {
            Spacer()
            
            VStack(spacing: 6) {
                Button {
                    saveImageToPhotoAlbum(finalImage)
                } label: {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 22))
                        //.foregroundStyle(.white)
                        .offset(y: -2) /// [수정] symbol이 하단으로 치우친 느낌이라 위치 수정함
                        .frame(width: 62, height: 62)
                        .background(Color.gray.opacity(0.4))
                        .clipShape(Circle())
                }
                
                Text("이미지 저장")
                    .font(.caption)
                    .foregroundStyle(.white)
            }
            
            Spacer()
            
            VStack(spacing: 6) {
                ShareLink(
                    item: Image(uiImage: finalImage),
                    preview: SharePreview(
                        sharePreviewTitle, /// [수정] 'n월 n일의 하루 한 장' 형태가 되도록 불러옴
                        image: Image(uiImage: finalImage)
                    )
                ) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 22))
                        .offset(y: -2) /// [수정] symbol이 하단으로 치우친 느낌이라 위치 수정함
                        .frame(width: 62, height: 62)
                        .background(Color.gray.opacity(0.4))
                        .clipShape(Circle())
                }
                
                Text ("공유")
                    .font(.caption)
                    .foregroundStyle(.white)
            }
            
            Spacer()
        }
    }
    
    
    /// [추가] 상세 페이지의 이미지를 사진 앱에 저장하는 함수
    /// 저장 후 showSavedAlert를 true로 바꿔서 '저장 완료' Alert가 뜨게 함

    // [+ 추가] 권한 허용/거부 시에 각각 다른 alert가 뜨도록 함
    private func saveImageToPhotoAlbum(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    PHPhotoLibrary.shared().performChanges {
                        PHAssetChangeRequest.creationRequestForAsset(from: image)
                    } completionHandler: { success, _ in
                        DispatchQueue.main.async {
                            if success {
                                showSavedAlert = true
                            } else {
                                showSaveFailedAlert = true
                            }
                        }
                    }

                default:
                    // 권한 거부, 제한됨 등의 경우
                    showSaveFailedAlert = true
                }
            }
        }
    }

    // [+ 추가 3] 취소 버튼의 동작을 DetailView로 이동
    private func cancelEditing() {
        // 키보드 내림
        isDescriptionFocused = false

        // 사용자가 수정한 내용을 버리고 기존에 저장된 텍스트로 복구
        editedDescription = diary.diaryText

        // 수정 모드 종료
        isEditingDescription = false
    }

    /// 수정된 설명을 SwiftData에 저장
    private func saveDescription() {
        diary.diaryText = editedDescription

        do {
            try modelContext.save()
            
            // [+ 추가 4] 저장이 완료되면 키보드를 내림
            isDescriptionFocused = false
            
            isEditingDescription = false
        } catch {
            print("설명 저장 실패: \(error)")
        }
    }
}
