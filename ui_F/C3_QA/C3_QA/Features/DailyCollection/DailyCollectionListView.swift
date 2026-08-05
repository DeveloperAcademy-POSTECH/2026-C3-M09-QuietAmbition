//
//  DailyCollectionListView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
import SwiftData

struct DailyCollectionListView: View {
    @Binding var path: [AppRoute]
    

    ///SwiftData에 저장된 하루 모음 전체 조회 (최신순) -> 생성일 기준
    @Query(sort: \Diary.createdAt, order: .reverse)
    private var diaries: [Diary]

    @State private var isShowingMonthPicker = false
    /// 실제 결과물 생성 일자를 받아옴.
    @State private var selectedYear = Calendar.current.component(.year, from: Date())
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())

    /// 월 선택 Picker에서 선택 가능한 가장 오래된 날짜
    private var minimumDate: Date {
        diaries.map(\.createdAt).min() ?? Date()
    }
    
    /// 월 선택 Picker에서 선택 가능한 가장 최신 날짜
    private var maximumDate: Date {
        diaries.map(\.createdAt).max() ?? Date()
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                if diaries.isEmpty {
                    emptyDiaryView
                } else {
                    DailyCollectionMonthScrollView(
                        diaries: diaries,
                        selectedYear: selectedYear,
                        selectedMonth: selectedMonth
                    )
                }
                
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        
        // [+ 추가] 네비게이션 바의 배경을 화면과 같은 색으로 지정 + 리스트가 네비게이션 바 뒤로 비치지 않게 함
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        // [+ 추가] 스크롤 위치와 상관없이 네비게이션 바 배경을 항상 표시 + 스크롤 시 투명한 상태 x
        .toolbarBackground(.visible, for: .navigationBar)
        // [+ 추가] 어두운 배경에서 시스템 요소가 밝은 색상으로 표시되도록 설정
        .toolbarColorScheme(.dark, for: .navigationBar)
        
        
        .toolbar {
            
            ToolbarItem(placement: .principal) {
                Text("하루 모음")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
            }
            /// 기록이 없을 때는 아예 달력 아이콘이 안 뜨게 함.
            if !diaries.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingMonthPicker = true
                    } label: {
                        /// 툴바가 뒤로가기 버튼과 같은 44pt 원을 직접 그려주므로
                        /// 여기서는 아이콘 크기만 다른 화면과 맞춘다.
                        Image(systemName: "calendar")
                            .glassCircleToolbarIcon()
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingMonthPicker) {
            MonthYearPickerView(
                selectedYear: $selectedYear,
                selectedMonth: $selectedMonth,
                minimumDate: minimumDate,
                maximumDate: maximumDate
            )
            .presentationDetents([.height(300)])
            .presentationBackground(Color.appBackground)
        }
    }
    
    private var emptyDiaryView: some View {
        VStack(spacing: 12) {
            Spacer()
            
            Image(systemName: "photo.on.rectangle.angled")
                .font(.title2)
                .foregroundStyle(.white.opacity(0.8))
            
            Text("아직 기록이 없어요")
                .font(.title2)
                .bold()
                .foregroundStyle(.white)
            
            Text("직접 만들어 볼까요?")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
            
            PrimaryCTAButton(title: "하루 한 장 만들기") {
                path.append(.dailyDateSelectionView)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

}

#Preview {
    DailyCollectionListView(path: .constant([]))
}
