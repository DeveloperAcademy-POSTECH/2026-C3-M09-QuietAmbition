//
//  DailyCollectionHeaderView.swift
//  Record_DetailView
//
//  Created by 김도현 on 6/1/26.
//

import SwiftUI
// MARK: - DailyCollectionHeaderView

/// 하루 모음 화면에서 공통으로 사용하는 상단 헤더
/// 왼쪽에는 뒤로가기 버튼, 가운데에는 제목, 오른쪽에는 선택적 아이콘 버튼을 표시
struct DailyCollectionHeaderView: View {
    let title: String
    let rightIconName: String?
    
    /// 오른쪽 버튼을 눌렀을 때 실행할 동작
    let rightButtonDidTap: (() -> Void)?

    /// 현재 화면을 닫기 위한 dismiss 환경값
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    //.font(.system(size: 17))
                    //.foregroundStyle(.white)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 50, height: 50)
            }

            Spacer()

            Text(title)
                .font(.title2)
                .bold()
                .foregroundStyle(.white)

            Spacer()

            if let rightIconName {
                Button {
                    rightButtonDidTap?()
                } label: {
                    Image(systemName: rightIconName)
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                }
            } else {
                Color.clear
                    .frame(width: 50, height: 50)
            }
        }
        .padding(.horizontal, 22)
    }
}
