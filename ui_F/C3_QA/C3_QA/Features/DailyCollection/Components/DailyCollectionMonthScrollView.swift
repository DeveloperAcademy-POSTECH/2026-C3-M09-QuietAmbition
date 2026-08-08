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
    
    // [+ 추가] 각 월 그룹이 어떤 연도에 속하는지 나타냄
    let year: Int
    
    // [+ 추가] 같은 연도 안에서 월을 최신순으로 정렬하기 위한 변수
    let month: Int

    let monthText: String /// 화면에 표시할 각 월의 이름

    let diaries: [Diary] /// 해당 월에 저장된 Diary 목록
}

// [+ 추가] 같은 연도에 속한 월 그룹을 하나로 묶는 화면용 자료형
private struct DiaryYearGroup: Identifiable {
    // 연도를 Section의 고유 ID로 사용
    let id: Int
    // 해당 연도에 포함된 월 그룹
    let monthGroups: [DiaryMonthGroup]
}

/// 하루 모음 데이터를 월별로 묶어 세로 ScrollView로 표시
/// 사용자가 선택한 연도와 월에 해당하는 섹션으로 자동 스크롤
struct DailyCollectionMonthScrollView: View {
    @Binding var path: [AppRoute]
    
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
    
    // [+ 추가] 월별 그룹을 다시 연도별로 묶음 <- 이 배열을 기준으로 연도별 Section을 만듦
    private var yearGroups: [DiaryYearGroup] {
        makeYearGroups()
    }

    /// 선택한 월에 해당하는 하루 모음이 있는지 확인
    private var hasSelectedMonthDiaries: Bool {
        monthGroups.contains { $0.id == selectedMonthKey }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                //[+ 수정] 기존의 VStack을 LazyVStack으로 변경
                LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])
                {
                    // 저장 기록이 없거나 선택한 월에 기록이 없을 때, 기존의 빈 화면을 표시
                    if diaries.isEmpty || !hasSelectedMonthDiaries {
                        DailyCollectionEmptyMonthView()
                    }
                    
                    // [+ 수정] 연도별 Section 안에 해당 연도의 월을 표시함
                    ForEach(yearGroups) { yearGroup in
                        Section {
                            ForEach(yearGroup.monthGroups) { monthGroup in
                                DailyCollectionMonthSection(
                                    path: $path,
                                    monthText: monthGroup.monthText,
                                    diaries: monthGroup.diaries,
                                    allDiaries: diaries
                                )
                                // picker에서 월을 선택했을 때 해당 월을 찾을 수 있도록 기존 id 유지
                                .id(monthGroup.id)
                                // 연도의 마지막 썸네일 아래에만 여백 추가(연도와의 여백 균형을 맞추기 위함)
                                .padding(.bottom, monthGroup.id == yearGroup.monthGroups.last?.id ? 24 : 0)
                            }
                            
                        } header: {
                            // 해당 Section의 연도 헤더, Section의 내용이 끝날 때까지 상단에 고정
                            yearHeader(year: yearGroup.id)
                        }
                    }
                }
            }
            .onChange(of: selectedYear) {
                scrollToSelectedMonth(proxy)
            }
            .onChange(of: selectedMonth) {
                scrollToSelectedMonth(proxy)
            }
        }
    }
    
    // MARK: - [+ 추가] Year Header

    // 스크롤 상단에 고정되는 연도 헤더
    private func yearHeader(year: Int) -> some View {
        HStack {
            Text(String(year))
                .font(.title)
                .bold()
                .foregroundColor(.white)
                
            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
            
        .glassEffect(.regular, in: Rectangle().inset(by: -2))
        .clipped()
        .zIndex(1)
    }
    

    // MARK: - Scrolling

    /// 선택된 연도와 월에 해당하는 섹션으로 스크롤
    /// 선택된 월에 데이터가 없으면 스크롤하지 않음
    private func scrollToSelectedMonth( _ proxy: ScrollViewProxy) {
        guard hasSelectedMonthDiaries else { return }

        withAnimation {
            proxy.scrollTo(selectedMonthKey, anchor: .top)
        }
    }

    // MARK: - Grouping

    /// 하루 모음 데이터를 월별 그룹으로 변환
    private func makeMonthGroups() -> [DiaryMonthGroup] {
        let groupedDiaries = Dictionary(grouping: diaries) {
            diary in
            makeMonthKey(from: diary.createdAt)
        }

        return groupedDiaries.compactMap { key, items in
            guard let firstDiary = items.first else {
                return nil
            }
            
            let components = Calendar.current.dateComponents (
                [.year, .month], from: firstDiary.createdAt
            )
            
            let year = components.year ?? 0
            let month = components.month ?? 0
            
            return DiaryMonthGroup(
                id: key,
                year: year,
                month: month,
                monthText: makeMonthText(from: firstDiary.createdAt),
                diaries: items.sorted { $0.createdAt > $1.createdAt
                }
            )
        }
        // [+ 수정] 연도와 월을 숫자로 비교해서 최신 기록부터 정렬
        .sorted {
            if $0.year == $1.year { return $0.month > $1.month }
            return $0.year > $1.year
        }
    }

    // [+ 추가] 월별 그룹을 연도별 그룹으로 변환
private func makeYearGroups() -> [DiaryYearGroup] {
    let groupedMonths = Dictionary(grouping: monthGroups, by: \.year)
    
    return groupedMonths.map { year, groups in
        DiaryYearGroup(id: year,monthGroups: groups.sorted { $0.month > $1.month}
        )
    }

    // 최신 연도가 목록 위쪽에 오도록 정렬
    .sorted { $0.id > $1.id} }

    // MARK: - Formatting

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
