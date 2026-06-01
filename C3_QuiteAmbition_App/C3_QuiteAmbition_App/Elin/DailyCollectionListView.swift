//
//  DailyCollectionListView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI
import SwiftData

// MARK: - DailyCollectionListView

/// 생성 완료된 하루 모음 목록 화면
struct DailyCollectionListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyCollection.date, order: .reverse)

    /// 생성 완료되었고, 이미지가 존재하는 하루 모음 반환
private var dailyCollections: [DailyCollection]

    private var completedDailyCollections: [DailyCollection] {
        dailyCollections.filter { dailyCollection in
            dailyCollection.state == .completed &&
            (dailyCollection.imageName != nil || dailyCollection.imagePath != nil)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                DailyCollectionListContent(
                    dailyCollections:   completedDailyCollections
                )
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear() {
            insertSampleDataIfNeeded()
        }
    }
    
    /// sample data 불러오기
    /// 실제 데이터 생성 기능이 생기면 이 샘플 insert 코드는 삭제하거나 개발용으로만 남겨야 함
    private func insertSampleDataIfNeeded() {
        guard dailyCollections.isEmpty else {
            return
        }

        for dailyCollection in DailyCollectionSampleData.dailyCollections {
        modelContext.insert(dailyCollection)
        }

        do {
            try modelContext.save()
        } catch {
            print("샘플 데이터 저장 실패: \(error)")
        }
    }
}

// MARK: - DailyCollectionListContent

/// 하루 모음 목록 화면의 상단바 & 목록
struct DailyCollectionListContent: View {
    let dailyCollections: [DailyCollection]

    @State private var isShowingMonthPicker = false
    @State private var selectedYear = 2025
    @State private var selectedMonth = 5

    /// 가장 최신의 날짜 반환
    private var minimumDate: Date {
        dailyCollections.map { dailyCollection in
            dailyCollection.date
        }
        .min() ?? Date()
    }

    var body: some View {
        VStack(spacing: 0) {
            DailyCollectionHeaderView(
                title: "하루 모음",
                rightIconName: "calendar",
                rightButtonDidTap: {
                    isShowingMonthPicker = true
                }
            )

            DailyCollectionScrollView(
                dailyCollections: dailyCollections,
                selectedYear: selectedYear,
                selectedMonth: selectedMonth
            )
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
}
// MARK: - DailyCollectionScrollView

/// 월별 하루 모음 목록을 스크롤 형태로 표시
struct DailyCollectionScrollView: View {
    let dailyCollections: [DailyCollection]
    let selectedYear: Int
    let selectedMonth: Int

    /// 월별로 묶은 하루 모음 반환
    private var monthGroups: [DailyCollectionMonthGroup] {
        fetchMonthGroups()
    }

    /// 선택한 연도와 월을 구분하는 key 반환
    private var selectedMonthKey: String {
        "\(selectedYear)-\(selectedMonth)"
    }

    /// 선택한 연도와 월에 해당하는 기록이 있는지 확인
    private var hasSelectedMonthCollections: Bool {
        monthGroups.contains { monthGroup in
            monthGroup.id == selectedMonthKey
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    if !hasSelectedMonthCollections {
                        DailyCollectionEmptyMonthView()
                    }

                    ForEach(monthGroups) { monthGroup in
                        DailyCollectionMonthSection(
                            monthText: monthGroup.monthText,
                            dailyCollections: monthGroup.dailyCollections,
                            allCollections: dailyCollections
                        )
                        .id(monthGroup.id)
                    }
                }
            }
            .onAppear {
                scrollToSelectedMonth(proxy: proxy)
            }
            .onChange(of: selectedYear) {
                scrollToSelectedMonth(proxy: proxy)
            }
            .onChange(of: selectedMonth) {
                scrollToSelectedMonth(proxy: proxy)
            }
        }
    }

    /// 선택한 연도와 월에 해당하는 섹션으로 스크롤.
    /// - Parameter proxy: 스크롤 위치를 이동시키는 ScrollViewProxy
    private func scrollToSelectedMonth(proxy: ScrollViewProxy) {
        guard hasSelectedMonthCollections else {
            return
        }

        withAnimation {
            proxy.scrollTo(selectedMonthKey, anchor: .top)
        }
    }

    /// 데이터를 월별 그룹으로 변환
    /// - Returns: 월별로 묶인 하루 모음 데이터 배열
    private func fetchMonthGroups() -> [DailyCollectionMonthGroup] {
        let groupedDictionary = Dictionary(grouping: dailyCollections) { dailyCollection in
            fetchMonthKey(from: dailyCollection.date)
        }

        return groupedDictionary.map { key, dailyCollections in
            DailyCollectionMonthGroup(
                id: key,
                monthText: fetchMonthText(from: dailyCollections[0].date),
                dailyCollections: dailyCollections
            )
        }
        .sorted { firstGroup, secondGroup in
            firstGroup.id > secondGroup.id
        }
    }

    private func fetchMonthKey(from date: Date) -> String {
        let components = Calendar.current.dateComponents(
            [.year, .month],
            from: date
        )

        let year = components.year ?? 0
        let month = components.month ?? 0

        return "\(year)-\(month)"
    }

    private func fetchMonthText(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM"

        return formatter.string(from: date)
    }
}
// MARK: - DailyCollectionMonthSection

/// 특정 월에 해당하는 하루 모음 목록
struct DailyCollectionMonthSection: View {
    let monthText: String
    
    let dailyCollections: [DailyCollection]
    let allCollections: [DailyCollection]

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(monthText)
                .font(.title3)
                .foregroundColor(.white)
                .padding(.horizontal, 22)

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(dailyCollections) { dailyCollection in
                    NavigationLink {
                        DailyCollectionDetailPageView(
                            dailyCollections: allCollections,
                            selectedDailyCollection: dailyCollection
                        )
                    } label: {
                        DailyCollectionThumbnailView(
                            dailyCollection: dailyCollection
                        )
                    }
                }
            }
            .padding(.horizontal, 22)
        }
        .padding(.top, 18)
    }
}

// MARK: - DailyCollectionMonthGroup

/// 월별 하루 모음 데이터를 저장
struct DailyCollectionMonthGroup: Identifiable {
    let id: String
    let monthText: String
    let dailyCollections: [DailyCollection]
}

// MARK: - DailyCollectionEmptyMonthView

/// 선택한 연도와 월에 기록이 없을 때 안내 문구 표시.
struct DailyCollectionEmptyMonthView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 42))
                .foregroundColor(.gray)

            Text("이 달에는 저장된 하루 모음이 없어요")
                .font(.headline)
                .foregroundColor(.white)

            Text("다른 연도나 월을 선택해보세요.")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
        .padding(.bottom, 80)
    }
}

#Preview {
    DailyCollectionListView()
}
