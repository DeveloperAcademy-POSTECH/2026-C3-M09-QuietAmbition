//
//  MonthYearPickerView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - MonthYearPickerView

/// 연도와 월을 선택하는 Picker 화면
/// 목록 화면의 캘린더 버튼을 눌렀을 때 sheet로 표시
struct MonthYearPickerView: View {
    @Binding var selectedYear: Int
    @Binding var selectedMonth: Int

    /// 선택 가능한 가장 이른 날짜 (처음 이미지를 생성한 달)
    let minimumDate: Date
    /// 선택 가능한 가장 늦은 날짜 (최근 생성한 이미지가 있는 달)
    let maximumDate: Date

    /// Picker 화면 닫기용 dismiss
    @Environment(\.dismiss) private var dismiss

    /// Picker에 표시할 최소 연도
    private var minimumYear: Int {
        Calendar.current.component(.year, from: minimumDate)
    }


    private var maximumYear: Int {
        Calendar.current.component(.year, from: maximumDate)
    }

    /// Picker에 표시할 연도 목록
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
                .font(.title2)
                .bold()
                .padding(.top, 20)

            HStack {
                Picker("연도", selection: $selectedYear) {
                    ForEach(years, id: \.self) { year in
                        Text(String(year) + "년")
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
                    .font(.title3)
                    .bold()
                    .frame(width: 346, height: 53)
                    .background(.white) // [수정] 완료 버튼 배경색 변경
                    .foregroundStyle(.black) // [수정] 텍스트 색상 변경
                    .clipShape(RoundedRectangle(cornerRadius: 30))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    /// 연도 변경 시 선택된 월이 가능한 범위를 벗어나면 자동 보정
    private func adjustSelectedMonth() {
        guard let firstMonth = months.first,
              let lastMonth = months.last else {
            return
        }

        if selectedMonth < firstMonth {
            selectedMonth = firstMonth
        }

        if selectedMonth > lastMonth {
            selectedMonth = lastMonth
        }
    }
}
