//
//  homeView.swift
//  onboardingAndHome
//
//  Created by Sunghyun Kim on 5/31/26.
//


import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var path: [AppRoute] = []
    @State private var currentImageIndex: Int = 0
    @Query(sort: \Diary.createdAt, order: .reverse)
    private var diaries: [Diary]

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        return formatter.string(from: date)
    }

    private var hasTodayDiary: Bool {
        let calendar = Calendar.current
        return diaries.contains { calendar.isDateInToday($0.createdAt) }
    }

    private func selectImagesAndDates(_ diaries: [Diary]) -> (images: [UIImage], dates: [Date]) {
        guard let latestDiary = diaries.first,
              let latestImage = UIImage(data: latestDiary.finalImageData) else {
            let fallbackImages = [UIImage(named: "reference1"),
                                  UIImage(named: "reference2"),
                                  UIImage(named: "reference3")].compactMap { $0 }
            let fallbackDates = Array(repeating: Date(), count: fallbackImages.count)
            return (fallbackImages, fallbackDates)
        }
        let pairs: [(UIImage, Date)] = diaries
            .dropFirst()
            .shuffled()
            .prefix(9)
            .sorted { $0.createdAt > $1.createdAt }
            .compactMap { diary -> (UIImage, Date)? in
                guard let img = UIImage(data: diary.finalImageData) else { return nil }
                return (img, diary.createdAt)
            }
        let images = [latestImage] + pairs.map { $0.0 }
        let dates = [latestDiary.createdAt] + pairs.map { $0.1 }
        return (images, dates)
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                let imagesAndDates = selectImagesAndDates(diaries)
                let safeDate: Date = imagesAndDates.dates.indices.contains(currentImageIndex)
                    ? imagesAndDates.dates[currentImageIndex]
                    : (imagesAndDates.dates.first ?? Date())

                // Header row: title + chevron on right
                HStack(alignment: .center) {
                    Text("지난 날들의 한 장")
                        .font(.title2)
                        .bold()
                        .foregroundStyle(.white)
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

                Text(formattedDate(safeDate))
                    .font(.body)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 45)
                    .padding(.top, 8)

                // Carousel reused from onboarding
                CarouselView(
                    images: imagesAndDates.images,
                    onIndexChange: { newIndex in
                        currentImageIndex = newIndex
                    }
                )
                .padding(.top, 20)
                
                Spacer()
                Spacer()
                
                // Bottom section
                Text(hasTodayDiary
                    ? "오늘의 하루 한 장이 완성되었어요.\n내일 또 새로운 하루를 남겨보세요."
                    : "당신의 하루를 한 장으로 만들어보세요")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)

                Button {
                    path.append(.pickPhotosView)
                } label: {
                    Text(hasTodayDiary ? "오늘의 한 장 완성" : "오늘의 하루 한 장 만들기")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity, maxHeight: 40)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 28)
                .tint(.white)
                .foregroundStyle(.black)
                .padding(.top, 8)
                .disabled(hasTodayDiary)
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
                    PickPhotosView(path: $path)
                case .loadingView(let backgroundState, let stickers):
                    LoadingView(path: $path, backgroundState: backgroundState, stickers: stickers)
                case .layoutSelectView(let backgroundState, let stickers):
                    LayoutSelect(path: $path, backgroundState: backgroundState, stickers: stickers)
                case .layoutTextView(let backgroundState, let stickers, let selectedLayoutIndex, let editedLayoutState):
                    LayoutText(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        editedLayoutState: editedLayoutState
                    )
                case .editView(let backgroundState, let stickers, let diaryText, let selectedLayoutIndex, let editedLayoutState):
                    EditView(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        editedLayoutState: editedLayoutState, diaryText: diaryText,
                        selectedLayoutIndex: selectedLayoutIndex
                    )
                case .detailView(let backgroundState, let stickers, let selectedLayoutIndex, let diaryText, let finalImage):
                    DetailView(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        diaryText: diaryText,
                        finalImage: finalImage ?? UIImage()
                    )
                }
            }
        }
    }
    
}

#Preview {
    HomeView()
}
