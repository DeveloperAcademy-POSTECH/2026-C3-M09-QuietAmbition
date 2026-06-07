//
//  homeView.swift
//  onboardingAndHome
//
//  Created by Sunghyun Kim on 5/31/26.
//


import SwiftUI

struct HomeView: View {
    @State private var path: [AppRoute] = []
    
    private let carouselImages = ["reference1", "reference2", "reference3"] // 실제 사용자 사진
    
    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        return formatter.string(from: Date())
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                // Header row: title + date on left, chevron on right
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("지난 날들의 한 장")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(.white)
                        Text(formattedDate())
                            .font(.body)
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Button {
                        path.append(.dailyCollectionListView)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17))
                            .foregroundStyle(.white)
                            .frame(width: 50, height: 50)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.leading, 45)
                .padding(.trailing, 29)
                .padding(.top, 158)
                
                // Carousel reused from onboarding
                CarouselView(images: carouselImages)
                    .padding(.top, 20)
                
                Spacer()
                Spacer()
                
                // Bottom section
                Text("당신의 하루를 한 장으로 만들어보세요")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                PrimaryNavigationButton(title: "오늘의 하루 한 장 만들기") {
                    PickPhotosView()
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .top)
            .background(Color.black)
            .navigationBarBackButtonHidden(true)
            .navigationDestination(for: AppRoute.self) { screen in
                switch screen {
                case .dailyCollectionListView:
                    DailyCollectionListView(path: $path)
                case .dailyCollectionDetailView(let dailyCollections, let selectedDailyCollection):
                    DailyCollectionDetailView(dailyCollections: dailyCollections, selectedDailyCollection: selectedDailyCollection)
                case .pickPhotosView:
                    PickPhotosView()
                case .loadingView:
                    LoadingView()
                case .layoutSelectView:
                    LayoutSelect()
                case .layoutTextView:
                    LayoutText()
                case .detailView(let backgroundState, let stickers, let selectedLayoutIndex, let diaryText, let finalImage):
                    DetailView(
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        diaryText: diaryText,
                        finalImage: finalImage
                    )
                }
            }
        }
    }
    
}

#Preview {
    HomeView()
}
