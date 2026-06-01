//
//  homeView.swift
//  onboardingAndHome
//
//  Created by Sunghyun Kim on 5/31/26.
//

import SwiftUI

struct homeView: View {
    let carouselImages = ["reference1", "reference2", "reference3"]

    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        return formatter.string(from: Date())
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header row: title + date on left, chevron on right
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("지난 날들의 한 장")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                        Text(formattedDate())
                            .font(.system(size: 13))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    NavigationLink {
                        EmptyView()
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17))
                            .foregroundStyle(.white)
                            .frame(width: 50, height: 50)
                    }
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
                    .font(.system(size: 13))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                NavigationLink {
                    EmptyView()
                } label: {
                    Text("오늘의 하루 한 장 만들기")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(width: 346, height: 53)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .ignoresSafeArea(edges: .top)
            .background(Color(red: 21/255, green: 21/255, blue: 21/255))
        }
    }
}

#Preview {
    homeView()
}
