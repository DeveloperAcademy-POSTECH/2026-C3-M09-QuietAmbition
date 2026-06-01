//
//  MonthYearPickerView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI

// MARK: - MonthYearPickerView

/// 연도와 월만 선택하는 커스텀 피커
struct MonthYearPickerView: View {
    @Binding var selectedYear: Int
    @Binding var selectedMonth: Int

    // TODO: 실제 구현 단계에서는 사용자의 첫 기록 날짜를 minimumDate로 사용해야 함
    let minimumDate: Date
    
    // TODO: 실제 구현 단계에서는 현재 날짜 또는 마지막 기록 날짜를 maximumDate로 사용해야 함
    let maximumDate: Date

    @Environment(\.dismiss) private var dismiss

    /// 선택 가능한 최소 연도 반환
    private var minimumYear: Int {
        Calendar.current.component(.year, from: minimumDate)
    }

    /// 선택 가능한 최대 연도 반환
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

    /// 선택 가능한 월 범위를 벗어난 경우 월 값을 보정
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

#Preview {
    MonthYearPickerView(
        selectedYear: .constant(2025),
        selectedMonth: .constant(5),
        minimumDate: Calendar.current.date(
            from: DateComponents(year: 2025, month: 4, day: 1)
        ) ?? Date(),
        maximumDate: Date()
    )
}
