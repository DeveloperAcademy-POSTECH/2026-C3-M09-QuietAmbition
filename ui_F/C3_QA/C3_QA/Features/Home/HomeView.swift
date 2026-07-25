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
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: date).uppercased()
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
              let latestImage = UIImage(data: latestDiary.finalImageData) else {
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
                guard let img = UIImage(data: diary.finalImageData) else { return nil }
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

    private var diaryRefreshKey: [UUID] {
        diaries.map(\.id)
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                let safeDate: Date = carouselDates.indices.contains(currentImageIndex)
                    ? carouselDates[currentImageIndex]
                    : (carouselDates.first ?? Date())

                // Top-right action buttons (Figma: 44x44 circles, y=70, trailing 28, spacing 10)
                HStack(spacing: 10) {
                    Spacer()
                    Button {
                        path.append(.dailyCollectionListView)
                    } label: {
                        Image(systemName: "photo.stack.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(.white))
                    }
                    .buttonStyle(.plain)

                    Menu {
                        Link(
                            "개인정보처리방침",
                            destination: URL(string: "https://app.notion.com/p/387087623cac80cbb85cc9f188a682f9?source=copy_link")!
                        )
                        Link(
                            "피드백",
                            destination: URL(string: "mailto:quietambition26@gmail.com")!
                        )
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(.white))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.trailing, 28)
                .padding(.top, 70)

                // Date (Figma: Archivo Black 40pt, y=188, h=41, centered)
                Text(formattedDate(safeDate))
                    .font(Font.custom("ArchivoBlack-Regular", size: 40))
                    .kerning(0.4)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .frame(height: 41)
                    .padding(.top, 74)

                // Carousel reused from onboarding
                CarouselView(
                    images: carouselImages,
                    onIndexChange: { newIndex in
                        currentImageIndex = newIndex
                    }
                )
                .padding(.top, 17)
                
                Spacer()
                Spacer()
                
                // Bottom section
//                Text(hasTodayDiary
//                    ? "오늘의 하루 한 장이 완성되었어요.\n내일 또 새로운 하루를 남겨보세요."
//                    : "당신의 하루를 한 장으로 만들어보세요")
//                    .font(.caption)
//                    .foregroundStyle(.white.opacity(0.8))
//                    .multilineTextAlignment(.center)

                Button {
                    path.append(.dailyDateSelectionView)
                } label: {
                    Text(hasTodayDiary ? "오늘의 한 장 완성" : "하루 한 장 만들기")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity, maxHeight: 40)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 28)
                .tint(.white)
                .foregroundStyle(.black)
                .padding(.top, 8)
                .disabled(hasTodayDiary)
                .padding(.bottom, 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .top)
            .background(Color(red: 21/255, green: 21/255, blue: 21/255))
            .onAppear {
                if carouselImages.isEmpty {
                    refreshCarousel()
                }
            }
            .onChange(of: diaryRefreshKey) { _, _ in
                refreshCarousel()
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(for: AppRoute.self) { screen in
                switch screen {
                case .dailyCollectionListView:
                    DailyCollectionListView(path: $path)
                case .dailyDateSelectionView:
                    DailyDateSelectionView(path: $path, diaries: diaries)
                case .dailyCollectionDetailView(let diaries, let selectedDiary):
                    DailyCollectionDetailView(
                       diaries: diaries,
                       selectedDiary: selectedDiary)
                case .pickPhotosView(let selectedDate):
                    PickPhotosView(path: $path, selectedDate: selectedDate)
                case .loadingView(let backgroundState, let stickers, let selectedDate):
                    LoadingView(path: $path, backgroundState: backgroundState, stickers: stickers, selectedDate: selectedDate)
                case .layoutSelectView(let backgroundState, let stickers, let selectedDate):
                    LayoutSelect(path: $path, backgroundState: backgroundState, stickers: stickers, selectedDate: selectedDate)
                case .layoutTextView(let backgroundState, let stickers, let selectedLayoutIndex, let diaryText, let editedLayoutState, let selectedDate):
                    LayoutText(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        diaryText: diaryText,
                        editedLayoutState: editedLayoutState,
                        selectedDate: selectedDate
                    )
                case .editView(let backgroundState, let stickers, let diaryText, let selectedLayoutIndex, let editedLayoutState, let selectedDate):
                    EditView(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        editedLayoutState: editedLayoutState, diaryText: diaryText,
                        selectedLayoutIndex: selectedLayoutIndex,
                        selectedDate: selectedDate
                    )
                case .detailView(let backgroundState, let stickers, let selectedLayoutIndex, let diaryText, let finalImage, let selectedDate):
                    DetailView(
                        path: $path,
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        diaryText: diaryText,
                        finalImage: finalImage ?? UIImage(),
                        selectedDate: selectedDate
                    )
                }
            }
        }
    }
    
}

#Preview {
    HomeView()
}
