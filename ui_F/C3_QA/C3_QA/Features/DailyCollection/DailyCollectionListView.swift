//
//  DailyCollectionListView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
import SwiftData

struct DailyCollectionListView: View {
    /// SwiftData 저장, 수정, 삭제 작업에 사용하는 context
    @Environment(\.modelContext) private var modelContext

    ///SwiftData에 저장된 하루 모음 전체 조회 (최신순)
    @Query(sort: \DailyCollection.date, order: .reverse)
    private var dailyCollections: [DailyCollection]

    @State private var isShowingMonthPicker = false
    @State private var selectedYear = 2026
    @State private var selectedMonth = 5

    private var completedCollections: [DailyCollection] {
        dailyCollections.filter {
            $0.state == .completed &&
            ($0.imageName != nil || $0.imagePath != nil)
        }
    }

    /// 월 선택 Picker에서 선택 가능한 가장 이른 날짜
    private var minimumDate: Date {
        completedCollections.map { $0.date }.min() ?? Date()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
//                    DailyCollectionHeaderView(
//                        title: "하루 모음",
//                        rightIconName: "calendar"
//                    ) {
//                        isShowingMonthPicker = true
//                    }

                    DailyCollectionMonthScrollView(
                        dailyCollections: completedCollections,
                        selectedYear: selectedYear,
                        selectedMonth: selectedMonth
                    )
                }
            }
            .navigationTitle(Text("하루 모음"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingMonthPicker = true
                    } label: {
                        Image(systemName: "calendar")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(10)
                    }
                    .buttonStyle(.plain)
                }
            }
            .sheet(isPresented: $isShowingMonthPicker) {
                MonthYearPickerView(
                    selectedYear: $selectedYear,
                    selectedMonth: $selectedMonth,
                    minimumDate: minimumDate,
                    maximumDate: Date()
                )
                .presentationDetents([.height(300)])
            }
        }
        .onAppear {
            insertSampleDataIfNeeded()
        }
    }

    /// 앱 최초 실행 시 샘플 데이터를 SwiftData에 추가
    // TODO: 실제 데이터 생성 시 삭제해야 함
    private func insertSampleDataIfNeeded() {
        guard dailyCollections.isEmpty else { return }

        for item in DailyCollectionSampleData.dailyCollections {
            modelContext.insert(item)
        }

        do {
            try modelContext.save()
        } catch {
            print("샘플 데이터 저장 실패: \(error)")
        }
    }
}

#Preview {
    DailyCollectionListView()
}
