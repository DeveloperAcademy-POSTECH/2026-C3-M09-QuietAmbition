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
    
    /// SwiftData 저장, 수정, 삭제 작업에 사용하는 context <- 샘플 데이터 삭제
    //@Environment(\.modelContext) private var modelContext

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
            Color.black.ignoresSafeArea()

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
                //DailyCollectionMonthPicker(
                
            }
        }
        //.navigationTitle(Text("하루 모음"))
        .navigationBarTitleDisplayMode(.inline)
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
                        //guard !diaries.isEmpty else { return }
                        
                        isShowingMonthPicker = true
                        
                    } label: {
                        Image(systemName: "calendar")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(10)
                    }
                    .buttonStyle(.plain)
                    //.disabled(diaries.isEmpty)
            }
            
            
                
                //Button {
                    //isShowingMonthPicker = true
                //} label: {
                    //Image(systemName: "calendar")
                        //.font(.title3)
                        //.foregroundStyle(.white)
                        //.padding(10)
                //}
                //.buttonStyle(.plain)
                /// 저장된 기록이 없을 때, 달력 버튼 비활성화
                //.disabled(diaries.isEmpty)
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
        }
        //.onAppear {
            //insertSampleDataIfNeeded()
        //}
    }
    
    private var emptyDiaryView: some View {
        VStack(spacing: 12) {
            Spacer()
            
            Image(systemName: "photo.on.rectangle.angled")
                .font(.title2)
                .foregroundStyle(.white.opacity(0.8))
            
            Text("아직 기록이 없어요.")
                .font(.title2)
                .bold()
                .foregroundStyle(.white)
            
            Text("직접 만들어 볼까요?")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
            
            Button {
                path.append(.pickPhotosView)
            } label: {
                Text("오늘의 한 장 만들기")
                    .font(.title3)
                    .bold()
                    .foregroundStyle(.black)
                    .frame(width: 346, height: 53)
                    .background(.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 30)
                        )
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

}

#Preview {
    DailyCollectionListView(path: .constant([]))
}
