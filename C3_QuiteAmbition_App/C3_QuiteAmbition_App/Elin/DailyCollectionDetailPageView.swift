//
//  DailyCollectionDetailPageView.swift
//  record_detailPage
//
//  Created by 김도현 on 5/31/26.
//

import SwiftUI

// MARK: - DailyCollectionDetailPageView

/// 하루 모음 상세 화면을 좌우 페이지 방식으로 표시
struct DailyCollectionDetailPageView: View {
    let dailyCollections: [DailyCollection]
    let selectedDailyCollection: DailyCollection
    
    /// 삭제 후 상세 페이지 전체를 닫고 ListView로 돌아가기 위해 사용
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedIndex = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                DailyCollectionHeaderView(
                    title: "하루 모음",
                    rightIconName: nil,
                    rightButtonDidTap: nil
                )

                TabView(selection: $selectedIndex) {
                    ForEach(dailyCollections.indices, id: \.self) { index in
                        DailyCollectionDetailView(
                            dailyCollection: dailyCollections[index],
                            /// DailyCollectionDetailView에서 삭제가 완료되면
                            /// 이 closure가 실행되고, 현재 DetailPageView가 닫힘
                            deleteDidComplete: {
                                dismiss()
                            }
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            selectedIndex = fetchSelectedIndex()
        }
    }

    /// 선택한 하루 모음의 index를 찾음
    /// - Returns: 선택한 하루 모음의 index
    private func fetchSelectedIndex() -> Int {
        dailyCollections.firstIndex { dailyCollection in
            dailyCollection.id == selectedDailyCollection.id
        } ?? 0
    }
}

#Preview {
    DailyCollectionDetailPageView(
        dailyCollections: DailyCollectionSampleData.dailyCollections,
        selectedDailyCollection: DailyCollectionSampleData.dailyCollections[0]
    )
}
