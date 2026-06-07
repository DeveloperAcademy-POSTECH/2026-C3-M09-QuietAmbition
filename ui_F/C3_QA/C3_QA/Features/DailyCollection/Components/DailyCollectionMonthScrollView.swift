//
//  DailyCollectionMonthScrollView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionMonthScrollView

/// 하루 모음 데이터를 월별로 묶어 세로 ScrollView로 표시
/// 사용자가 선택한 연도와 월에 해당하는 섹션으로 자동 스크롤
struct DailyCollectionMonthScrollView: View {
    @Binding var path: [AppRoute]
    
    /// 화면에 표시할 하루 모음 배열
    let dailyCollections: [DailyCollection]
    
    let selectedYear: Int
    let selectedMonth: Int

    /// 선택된 연도와 월을 구분하기 위한 key
    private var selectedMonthKey: String {
        "\(selectedYear)-\(selectedMonth)"
    }

    /// 하루 모음을 월별로 묶은 배열
    private var monthGroups: [DailyCollectionMonthGroup] {
        makeMonthGroups()
    }

    /// 선택한 월에 해당하는 하루 모음이 있는지 확인
    private var hasSelectedMonthCollections: Bool {
        monthGroups.contains { $0.id == selectedMonthKey }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    if !hasSelectedMonthCollections {
                        DailyCollectionEmptyMonthView()
                    }

                    ForEach(monthGroups) { group in
                        DailyCollectionMonthSection(
                            path: $path,
                            monthText: group.monthText,
                            dailyCollections: group.dailyCollections,
                            allCollections: dailyCollections
                        )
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
    private func scrollToSelectedMonth(_ proxy: ScrollViewProxy) {
        guard hasSelectedMonthCollections else { return }

        withAnimation {
            proxy.scrollTo(selectedMonthKey, anchor: .top)
        }
    }

    /// 하루 모음 데이터를 월별 그룹으로 변환
    private func makeMonthGroups() -> [DailyCollectionMonthGroup] {
        let grouped = Dictionary(grouping: dailyCollections) {
            makeMonthKey(from: $0.date)
        }

        return grouped.map { key, items in
            DailyCollectionMonthGroup(
                id: key,
                monthText: makeMonthText(from: items[0].date),
                dailyCollections: items.sorted { $0.date > $1.date }
            )
        }
        .sorted { $0.id > $1.id }
    }

    /// Date 값을 "연도-월" 형태의 key로 변환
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
