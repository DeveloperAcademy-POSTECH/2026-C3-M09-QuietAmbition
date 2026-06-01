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

    /// 가장 오래된 기록의 날짜 반환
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
                .font(.system(size: 22))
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
        .padding(.bottom, 12)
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

// MARK: - DailyCollectionThumbnailView

/// 생성 완료된 하루 모음 목록 썸네일 표시
struct DailyCollectionThumbnailView: View {
    let dailyCollection: DailyCollection

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let imageName = dailyCollection.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.white.opacity(0.08)
            }

            LinearGradient(
                colors: [.clear, .black.opacity(0.8)],
                startPoint: .center,
                endPoint: .bottom
            )

            Text(dailyCollection.dayText)
                .font(.system(size: 21, weight: .semibold))
                .foregroundColor(.white)
                .padding(9)
        }
        .aspectRatio(0.82, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - MonthYearPickerView

/// 연도와 월만 선택하는 커스텀 피커
struct MonthYearPickerView: View {
    @Binding var selectedYear: Int
    @Binding var selectedMonth: Int

    let minimumDate: Date
    let maximumDate: Date

    @Environment(\.dismiss) private var dismiss

    private var minimumYear: Int {
        Calendar.current.component(.year, from: minimumDate)
    }

    private var maximumYear: Int {
        Calendar.current.component(.year, from: maximumDate)
    }

    private var years: [Int] {
        Array(minimumYear...maximumYear)
    }

    private var months: [Int] {
        let calendar = Calendar.current
        let minimumMonth = calendar.component(.month, from: minimumDate)
        let maximumMonth = calendar.component(.month, from: maximumDate)

        if selectedYear == minimumYear {
            return Array(minimumMonth...12)
        }

        if selectedYear == maximumYear {
            return Array(1...maximumMonth)
        }

        return Array(1...12)
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("연도와 월 선택")
                .font(.headline)
                .padding(.top, 20)

            HStack {
                Picker("연도", selection: $selectedYear) {
                    ForEach(years, id: \.self) { year in
                        Text(verbatim: "\(year)년")
                            .tag(year)
                    }
                }
                .pickerStyle(.wheel)

                Picker("월", selection: $selectedMonth) {
                    ForEach(months, id: \.self) { month in
                        Text("\(month)월")
                            .tag(month)
                    }
                }
                .pickerStyle(.wheel)
            }
            .onChange(of: selectedYear) {
                adjustSelectedMonth()
            }

            Button {
                dismiss()
            } label: {
                Text("완료")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    private func adjustSelectedMonth() {
        guard let firstMonth = months.first,
              let lastMonth = months.last else {
            return
        }

        selectedMonth = min(max(selectedMonth, firstMonth), lastMonth)
    }
}

// MARK: - DailyCollectionHeaderView

/// 화면 상단의 뒤로가기, 제목, 우측 아이콘 표시
struct DailyCollectionHeaderView: View {
    let title: String
    let rightIconName: String?
    let rightButtonDidTap: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }

            Spacer()

            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            if let rightIconName {
                Button {
                    rightButtonDidTap?()
                } label: {
                    Image(systemName: rightIconName)
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                }
            } else {
                Color.clear
                    .frame(width: 24, height: 24)
            }
        }
        .padding(.horizontal, 22)
        .frame(height: 58)
    }
}

#Preview {
    DailyCollectionListView()
}
