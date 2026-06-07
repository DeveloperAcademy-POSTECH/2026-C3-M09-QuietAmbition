//
//  OnboardingView.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/2/26.
//

import SwiftUI
internal import Combine

struct OnboardingView: View {
    @Binding var isFirstLaunch: Bool
    @State private var selection: Int = 0
    let texts = ["하루동안 찍은 사진들을 업로드하면",
                 "자동으로 스티커를 생성하고\n사진 다이어리 이미지가 만들어져요",
                 "나의 오늘을 기억하는\n하루 한 장의 사진을 만들어 보세요"]
    let onBoardingImages: [String] = ["reference1", "reference2", "reference3"]
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                ForEach(texts.indices, id: \.self) {
                    Circle()
                        .fill(self.selection == $0 ? Color(.systemGray6) : Color(.systemGray6).opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.top, 70)
            
            TabView(selection: $selection) {
                onboardingFirstPage(text: self.texts[0])
                    .tag(0)
                
                onboardingSecondPage(text: self.texts[1])
                    .tag(1)
                
                onboardingThirdPage(
                    isFirstLaunch: $isFirstLaunch,
                    text: self.texts[2],
                    onboardingImages: onBoardingImages
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .padding(.top, 76)
        }
        .ignoresSafeArea(edges: .top)
        .background(.black)
    }
}

struct onboardingFirstPage: View {
    var text: String
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(self.text)
                .font(.system(size: 20, weight: .semibold))
                .frame(height: 90)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            LoopingVideoView(
                videoName: "onboarding_demo",
                videoExtension: "mp4"
            )
            .frame(width: 332, height: 415)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .allowsHitTesting(false)
            .padding(.top, 33)
            Spacer()
        }
    }
}

struct onboardingSecondPage: View {
    var text: String
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(self.text)
                .font(.system(size: 20, weight: .semibold))
                .frame(height: 90)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            LoopingVideoView(
                videoName: "onboarding_demo2",
                videoExtension: "mp4"
            )
            .frame(width: 332, height: 415)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .allowsHitTesting(false)
            .padding(.top, 33)
            Spacer()
        }
    }
}

struct onboardingThirdPage: View {
    @Binding var isFirstLaunch: Bool
    var text: String
    var onboardingImages: [String]
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(self.text)
                .font(.system(size: 20, weight: .semibold))
                .frame(height: 90)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            CarouselView(images: onboardingImages)
                .padding(.top, 33)
            Spacer()
            PrimaryNavigationButton(title: "나만의 하루 한 장 만들기") {
            Button {
                isFirstLaunch = false
            } label: {
                Text("나만의 하루 한 장 만들기")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, maxHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 28)
            .tint(.white)
            .foregroundStyle(.black)
        }
    }
}

#Preview {
    NavigationStack {
        OnboardingView(isFirstLaunch: .constant(true))
    }
}
