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
    @State private var carouselImages: [UIImage] = []
    @State private var carouselDates: [Date] = []
    @Query(sort: \Diary.createdAt, order: .reverse)
    private var diaries: [Diary]

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        return formatter.string(from: date)
    }

//  MARK: 하루에도 여러 장 제출할 수 있도록 수정함
    private var hasTodayDiary: Bool = false
//  MARK: 하루에 한 장만 만들게 하려면 위 코드를 주석처리하고 아래 주석을 활성화
//    private var hasTodayDiary: Bool {
//        let calendar = Calendar.current
//        return diaries.contains { calendar.isDateInToday($0.createdAt) }
//    }

    private func selectImagesAndDates(_ diaries: [Diary]) -> (images: [UIImage], dates: [Date]) {
        guard let latestDiary = diaries.first,
              let latestImage = ImageMemoryCache.shared.thumbnail(
                for: latestDiary.finalImageData,
                maxPixelSize: 900
              ) else {
            let fallbackImages = [UIImage(named: "example1"),
                                  UIImage(named: "example2"),
                                  UIImage(named: "example3")].compactMap { $0 }
            let fallbackDates = Array(repeating: Date(), count: fallbackImages.count)
            return (fallbackImages, fallbackDates)
        }
        let pairs: [(UIImage, Date)] = diaries
            .dropFirst()
            .shuffled()
            .prefix(9)
            .sorted { $0.createdAt > $1.createdAt }
            .compactMap { diary -> (UIImage, Date)? in
                guard let img = ImageMemoryCache.shared.thumbnail(
                    for: diary.finalImageData,
                    maxPixelSize: 900
                ) else { return nil }
                return (img, diary.createdAt)
            }
        let images = [latestImage] + pairs.map { $0.0 }
        let dates = [latestDiary.createdAt] + pairs.map { $0.1 }
        return (images, dates)
    }

    private func refreshCarousel() {
        let result = selectImagesAndDates(diaries)
        carouselImages = result.images
        carouselDates = result.dates
        if carouselImages.isEmpty {
            currentImageIndex = 0
        } else if currentImageIndex >= carouselImages.count {
            currentImageIndex = 0
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                let safeDate: Date = carouselDates.indices.contains(currentImageIndex)
                    ? carouselDates[currentImageIndex]
                    : (carouselDates.first ?? Date())

                // Header row: title + chevron on right
                HStack(alignment: .center) {
                    
                    Button {
                        path.append(.dailyCollectionListView)
                    } label: {
                        HStack {
                            Text("지난 날들의 한 장")
                                .font(.title2)
                                .bold()
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 17))
                                .foregroundStyle(.white)
                                .frame(width: 50, height: 50)
                        }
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
                    .padding(.top, 18)

                // Carousel reused from onboarding
                CarouselView(
                    images: carouselImages,
                    onIndexChange: { newIndex in
                        currentImageIndex = newIndex
                    }
                )
                .padding(.top, 10)
                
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
            .onAppear {
                if carouselImages.isEmpty {
                    refreshCarousel()
                }
            }
            .onChange(of: diaries.count) { _, _ in
                refreshCarousel()
            }
            .onChange(of: diaries.first?.id) { _, _ in
                refreshCarousel()
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(for: AppRoute.self) { screen in
                switch screen {
                case .dailyCollectionListView:
                    DailyCollectionListView(path: $path)
                case .dailyCollectionDetailView(let diaries, let selectedDiary):
                    DailyCollectionDetailView(
                       diaries: diaries,
                       selectedDiary: selectedDiary)
                case .pickPhotosView:
                    PickPhotosView(path: $path)
                case .loadingView(let backgroundState, let stickers):
                    LoadingView(path: $path, backgroundState: backgroundState, stickers: stickers)
                case .layoutSelectView(let backgroundState, let stickers):
                    LayoutSelect(path: $path, backgroundState: backgroundState, stickers: stickers)
                case .layoutTextView(let backgroundState, let stickers, let selectedLayoutIndex, let diaryText, let editedLayoutState):
                    LayoutText(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        diaryText: diaryText,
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
