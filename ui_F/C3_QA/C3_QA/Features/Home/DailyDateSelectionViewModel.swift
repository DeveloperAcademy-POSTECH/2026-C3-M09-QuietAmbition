//
//  DailyDateSelectionViewModel.swift
//  C3_QA
//
//  Created by Codex on 7/11/26.
//

import Foundation
internal import Combine

final class DailyDateSelectionViewModel: ObservableObject {
    @Published var selectedDate: Date?
    @Published var selectedYear: Int {
        didSet {
            clampMonthIfNeeded()
            adjustSelectedDateIfNeeded()
            refresh()
        }
    }
    @Published var selectedMonth: Int {
        didSet {
            adjustSelectedDateIfNeeded()
            refresh()
        }
    }
    @Published private(set) var days: [DailyDateItem] = []

    private let calendar: Calendar
    private let today: Date

    init(
        calendar: Calendar = .current,
        today: Date = Date(),
        diaries: [Diary] = []
    ) {
        var configuredCalendar = calendar
        configuredCalendar.firstWeekday = 2

        let normalizedToday = configuredCalendar.startOfDay(for: today)
        let hasTodayDiary = diaries.contains { diary in
            configuredCalendar.isDate(diary.createdAt, inSameDayAs: normalizedToday)
        }

        self.calendar = configuredCalendar
        self.today = normalizedToday
        self.selectedDate = hasTodayDiary ? nil : normalizedToday
        self.selectedYear = configuredCalendar.component(.year, from: today)
        self.selectedMonth = configuredCalendar.component(.month, from: today)
        refresh()
    }

    var availableYears: [Int] {
        let currentYear = calendar.component(.year, from: today)
        return Array((currentYear - 10)...currentYear)
    }

    var availableMonths: [Int] {
        let currentYear = calendar.component(.year, from: today)
        let currentMonth = calendar.component(.month, from: today)

        if selectedYear == currentYear {
            return Array(1...currentMonth)
        }

        return Array(1...12)
    }

    var availableMonthPages: [DailyMonthPage] {
        let currentYear = calendar.component(.year, from: today)
        let startYear = currentYear - 10

        return (startYear...currentYear).flatMap { year in
            let lastMonth = year == currentYear ? calendar.component(.month, from: today) : 12
            return (1...lastMonth).map { month in
                DailyMonthPage(year: year, month: month)
            }
        }
    }

    var canMoveToNextMonth: Bool {
        canMoveMonth(by: 1)
    }

    var visibleMonthID: String {
        "\(selectedYear)-\(selectedMonth)"
    }

    func refresh() {
        days = makeDays()
    }

    func moveMonth(by value: Int) {
        guard canMoveMonth(by: value),
              let newMonth = calendar.date(byAdding: .month, value: value, to: firstDayOfVisibleMonth) else {
            return
        }

        selectedYear = calendar.component(.year, from: newMonth)
        selectedMonth = calendar.component(.month, from: newMonth)
    }

    func canMoveMonth(by value: Int) -> Bool {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: firstDayOfVisibleMonth) else {
            return false
        }

        return newMonth <= firstDayOfCurrentMonth
    }

    func daysForMonth(by value: Int) -> [DailyDateItem] {
        guard let targetMonth = calendar.date(byAdding: .month, value: value, to: firstDayOfVisibleMonth) else {
            return []
        }

        return makeDays(for: targetMonth)
    }

    func days(for page: DailyMonthPage) -> [DailyDateItem] {
        guard let firstDayOfMonth = DateComponents(calendar: calendar, year: page.year, month: page.month, day: 1).date else {
            return []
        }

        return makeDays(for: firstDayOfMonth)
    }

    func selectVisibleMonth(id: String) {
        guard let page = DailyMonthPage(id: id),
              page.year != selectedYear || page.month != selectedMonth else {
            return
        }

        selectedYear = page.year
        selectedMonth = page.month
    }

    var visibleAndAdjacentDayCounts: [Int] {
        [
            daysForMonth(by: -1).count,
            days.count,
            daysForMonth(by: 1).count
        ]
    }

    func select(_ date: Date?, in diaries: [Diary]) {
        guard let date,
              !isFuture(date),
              diary(for: date, in: diaries) == nil else {
            return
        }

        selectedDate = calendar.startOfDay(for: date)
    }

    func isSelected(_ date: Date?) -> Bool {
        guard let selectedDate, let date else { return false }
        return calendar.isDate(selectedDate, inSameDayAs: date)
    }

    func isToday(_ date: Date?) -> Bool {
        guard let date else { return false }
        return calendar.isDate(today, inSameDayAs: date)
    }

    func diary(for date: Date?, in diaries: [Diary]) -> Diary? {
        guard let date else { return nil }

        return diaries.first { diary in
            calendar.isDate(diary.createdAt, inSameDayAs: date)
        }
    }

    func isSelectionUnavailable(in diaries: [Diary]) -> Bool {
        guard let selectedDate else { return true }
        return isFuture(selectedDate) || diary(for: selectedDate, in: diaries) != nil
    }

    func invalidateSelectionIfUnavailable(in diaries: [Diary]) {
        guard let selectedDate,
              isFuture(selectedDate) || diary(for: selectedDate, in: diaries) != nil else {
            return
        }

        self.selectedDate = nil
    }

    func monthText(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.shortMonthSymbols[month - 1]
    }

    private var firstDayOfVisibleMonth: Date {
        DateComponents(calendar: calendar, year: selectedYear, month: selectedMonth, day: 1).date ?? today
    }

    private var firstDayOfCurrentMonth: Date {
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        return DateComponents(calendar: calendar, year: year, month: month, day: 1).date ?? today
    }

    private func makeDays() -> [DailyDateItem] {
        makeDays(for: firstDayOfVisibleMonth)
    }

    private func makeDays(for firstDayOfMonth: Date) -> [DailyDateItem] {
        guard let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth) else {
            return []
        }

        let year = calendar.component(.year, from: firstDayOfMonth)
        let month = calendar.component(.month, from: firstDayOfMonth)
        let leadingEmptyCount = (calendar.component(.weekday, from: firstDayOfMonth) + 5) % 7
        let emptyDays = (0..<leadingEmptyCount).map { _ in DailyDateItem(date: nil) }
        let realDays = range.compactMap { day -> DailyDateItem? in
            guard let date = DateComponents(calendar: calendar, year: year, month: month, day: day).date else {
                return nil
            }
            return DailyDateItem(date: date)
        }

        return emptyDays + realDays
    }

    private func adjustSelectedDateIfNeeded() {
        guard let selectedDate else { return }

        let selectedYearValue = calendar.component(.year, from: selectedDate)
        let selectedMonthValue = calendar.component(.month, from: selectedDate)

        guard selectedYearValue != selectedYear || selectedMonthValue != selectedMonth else {
            return
        }

        self.selectedDate = nil
    }

    private func isFuture(_ date: Date) -> Bool {
        calendar.startOfDay(for: date) > today
    }

    private func clampMonthIfNeeded() {
        guard let firstMonth = availableMonths.first,
              let lastMonth = availableMonths.last else {
            return
        }

        selectedMonth = min(max(selectedMonth, firstMonth), lastMonth)
    }
}

struct DailyMonthPage: Identifiable, Hashable {
    let year: Int
    let month: Int

    var id: String {
        "\(year)-\(month)"
    }

    init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }

    init?(id: String) {
        let parts = id.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 2 else {
            return nil
        }

        self.year = parts[0]
        self.month = parts[1]
    }
}
