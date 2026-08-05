//
//  DailyDateSelectionView.swift
//  C3_QA
//
//  Created by Codex on 7/11/26.
//

import SwiftUI

struct DailyDateSelectionView: View {
    @Binding var path: [AppRoute]
    let diaries: [Diary]

    @StateObject private var viewModel: DailyDateSelectionViewModel
    @State private var scrollMonthID: String?

    private let weekdaySymbols = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
    private let calendarPageSpacing: CGFloat = 16
    private let calendarRowHeight: CGFloat = 60
    private let calendarRowSpacing: CGFloat = 20

    init(path: Binding<[AppRoute]>, diaries: [Diary]) {
        self._path = path
        self.diaries = diaries
        self._viewModel = StateObject(
            wrappedValue: DailyDateSelectionViewModel(diaries: diaries)
        )
    }

    private var diaryIDs: [UUID] {
        diaries.map(\.id)
    }

    var body: some View {
        VStack(spacing: 0) {
            monthControls
                .padding(.top, 22)

            HStack {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 34)

            GeometryReader { geometry in
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: calendarPageSpacing) {
                        ForEach(viewModel.availableMonthPages) { page in
                            calendarGrid(days: viewModel.days(for: page))
                                .frame(width: geometry.size.width)
                                .id(page.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $scrollMonthID)
            }
            .frame(height: calendarHeight)
            .padding(.top, 14)
            .clipped()
            .onAppear {
                scrollMonthID = viewModel.visibleMonthID
            }
            .onChange(of: scrollMonthID) { _, newValue in
                guard let newValue else { return }
                viewModel.selectVisibleMonth(id: newValue)
            }
            .onChange(of: viewModel.visibleMonthID) { _, newValue in
                guard scrollMonthID != newValue else { return }
                withAnimation(.easeOut(duration: 0.22)) {
                    scrollMonthID = newValue
                }
            }

            Spacer()

            PrimaryCTAButton(
                title: "날짜 선택하기",
                isEnabled: !viewModel.isSelectionUnavailable(in: diaries),
                horizontalPadding: 0
            ) {
                guard let selectedDate = viewModel.selectedDate else { return }
                path.append(.pickPhotosView(selectedDate: selectedDate))
            }
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .navigationTitle("날짜 선택")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("날짜 선택")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
            }

            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    path.removeLast()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .onAppear {
            viewModel.refresh()
            viewModel.invalidateSelectionIfUnavailable(in: diaries)
        }
        .onChange(of: diaryIDs) { _, _ in
            viewModel.invalidateSelectionIfUnavailable(in: diaries)
        }
    }

    private var monthControls: some View {
        HStack(spacing: 10) {
            Button {
                moveMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            Picker("월", selection: $viewModel.selectedMonth) {
                ForEach(viewModel.availableMonths, id: \.self) { month in
                    Text(viewModel.monthText(month))
                        .lineLimit(1)
                        .tag(month)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(width: 96, height: 30)
            .background(
                RoundedRectangle(cornerRadius: 7)
                    .stroke(.white.opacity(0.35), lineWidth: 1)
            )

            Picker("연도", selection: $viewModel.selectedYear) {
                ForEach(viewModel.availableYears, id: \.self) { year in
                    Text(String(year))
                        .lineLimit(1)
                        .tag(year)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .frame(width: 104, height: 30)
            .background(
                RoundedRectangle(cornerRadius: 7)
                    .stroke(.white.opacity(0.35), lineWidth: 1)
            )

            Button {
                moveMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canMoveToNextMonth)
            .opacity(viewModel.canMoveToNextMonth ? 1 : 0.35)
        }
    }

    private func calendarGrid(days: [DailyDateItem]) -> some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 7),
            spacing: calendarRowSpacing
        ) {
            ForEach(days) { day in
                DailyDateCell(
                    day: day,
                    diary: viewModel.diary(for: day.date, in: diaries),
                    isSelected: viewModel.isSelected(day.date),
                    isToday: viewModel.isToday(day.date)
                ) {
                    viewModel.select(day.date, in: diaries)
                }
            }
        }
    }

    private var calendarHeight: CGFloat {
        let visiblePageCounts = viewModel.visibleAndAdjacentDayCounts
        let rowCount = max(1, visiblePageCounts.map(rowCount(for:)).max() ?? 1)
        return CGFloat(rowCount) * calendarRowHeight + CGFloat(rowCount - 1) * calendarRowSpacing
    }

    private func rowCount(for dayCount: Int) -> Int {
        Int(ceil(Double(dayCount) / 7.0))
    }

    private func moveMonth(by value: Int) {
        viewModel.moveMonth(by: value)
    }
}

struct DailyDateItem: Identifiable {
    let id = UUID()
    let date: Date?
}

private struct DailyDateCell: View {
    let day: DailyDateItem
    let diary: Diary?
    let isSelected: Bool
    let isToday: Bool
    let onSelect: () -> Void

    private var calendar: Calendar {
        .current
    }

    private var isFuture: Bool {
        guard let date = day.date else { return false }
        return calendar.startOfDay(for: date) > calendar.startOfDay(for: Date())
    }

    private var dayText: String {
        guard let date = day.date else { return "" }
        return String(calendar.component(.day, from: date))
    }

    private var isAlreadyCreated: Bool {
        diary != nil
    }

    private var showsSelection: Bool {
        isSelected && !isAlreadyCreated
    }

    var body: some View {
        if day.date == nil {
            Color.clear
                .frame(height: 60)
        } else {
            Button {
                guard !isAlreadyCreated else { return }
                onSelect()
            } label: {
                GeometryReader { geometry in
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(showsSelection ? Color.white : Color.clear)

                        if let imageData = diary?.finalImageData,
                           let image = UIImage(data: imageData) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(Color.black.opacity(showsSelection ? 0.08 : 0.18))
                        }

                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(isToday ? Color.white : Color.white.opacity(0.35), lineWidth: isToday ? 1.6 : 1)

                        Text(dayText)
                            .font(.system(size: 14, weight: isToday ? .bold : .semibold))
                            .foregroundStyle(showsSelection ? .black : .white)
                            .opacity(isFuture ? 0.6 : 1)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .contentShape(RoundedRectangle(cornerRadius: 8))
                }
                .frame(height: 60)
                .opacity(isFuture ? 0.6 : 1)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .contentShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .contentShape(RoundedRectangle(cornerRadius: 8))
            .disabled(isFuture || isAlreadyCreated)
        }
    }
}

#Preview {
    NavigationStack {
        DailyDateSelectionView(path: .constant([]), diaries: [])
    }
}
