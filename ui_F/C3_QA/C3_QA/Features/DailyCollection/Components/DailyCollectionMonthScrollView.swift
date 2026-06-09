//
//  DailyCollectionMonthScrollView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionMonthScrollView

/// 같은 연도와 월에 저장된 Diary들을 하나로 묶는 화면용 자료형
private struct DiaryMonthGroup: Identifiable {
    let id: String /// ScrollView에서 각 월을 구분하는 값

    let monthText: String /// 화면에 표시할 각 월의 이름

    let diaries: [Diary] /// 해당 월에 저장된 Diary 목록
}

/// 하루 모음 데이터를 월별로 묶어 세로 ScrollView로 표시
/// 사용자가 선택한 연도와 월에 해당하는 섹션으로 자동 스크롤
struct DailyCollectionMonthScrollView: View {
    
    //@Binding var path: [AppRoute]
    
    /// 화면에 표시할 하루 모음 배열
    let diaries: [Diary]
    
    let selectedYear: Int
    let selectedMonth: Int

    /// 선택된 연도와 월을 구분하기 위한 key
    private var selectedMonthKey: String {
        "\(selectedYear)-\(selectedMonth)"
    }

    /// 하루 모음을 월별로 묶은 배열
    private var monthGroups: [DiaryMonthGroup] {
        makeMonthGroups()
    }

    /// 선택한 월에 해당하는 하루 모음이 있는지 확인
    private var hasSelectedMonthDiaries: Bool {
        monthGroups.contains { $0.id == selectedMonthKey }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    /// 저장 기록이 없거나 선택한 월에 기록이 없을 때 빈 화면 표시
                    if diaries.isEmpty || !hasSelectedMonthDiaries {
                        DailyCollectionEmptyMonthView()
                    }

                    /// 월별 그룹을 화면에 표시
                    ForEach(monthGroups) { group in
                        DailyCollectionMonthSection(
                            monthText: group.monthText,
                            diaries: group.diaries,
                            allDiaries: diaries
                        )
                        /// 자동 스크롤이 해당 월의 위치를 찾을 수 있도록 id 지정
                        .id(group.id)
                    }
                }
            }
            .onAppear {
                scrollToSelectedMonth(proxy)
            }
            .onChange(of: selectedYear) {
                scrollToSelectedMonth(proxy)
            }
            .onChange(of: selectedMonth) {
                scrollToSelectedMonth(proxy)
            }
        }
    }

    /// 선택된 연도와 월에 해당하는 섹션으로 스크롤
    /// 선택된 월에 데이터가 없으면 스크롤하지 않음
    private func scrollToSelectedMonth( _ proxy: ScrollViewProxy) {
        guard hasSelectedMonthDiaries else { return }

        withAnimation {
            proxy.scrollTo(selectedMonthKey, anchor: .top)
        }
    }

    /// 하루 모음 데이터를 월별 그룹으로 변환
    private func makeMonthGroups() -> [DiaryMonthGroup] {
        let groupedDiaries = Dictionary(grouping: diaries) {
            diary in
            makeMonthKey(from: diary.createdAt)
        }

        return groupedDiaries.map { key, items in
            DiaryMonthGroup(
                id: key,
                monthText: makeMonthText(from: items[0].createdAt),
                diaries: items.sorted { $0.createdAt > $1.createdAt }
            )
        }
        .sorted { $0.id > $1.id }
    }

    /// Date 값을 "연도-월" 형태의 문자열로 변환
    private func makeMonthKey(from date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month], from: date)

        return "\(components.year ?? 0)-\(components.month ?? 0)"
    }

    /// Date 값을 월 이름 텍스트로 변환
    private func makeMonthText(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM"

        return formatter.string(from: date)
    }
}
