//
//  OnboardingView.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/2/26.
//

import SwiftUI
internal import Combine

struct OnboardingView: View {
    @State private var selection: Int = 0
    @State private var goHome = false
    let texts = ["하루동안 찍은 사진들을 업로드하면",
                 "자동으로 스티커를 생성하고\n사진 다이어리 이미지가 만들어져요",
                 "나의 오늘을 기억하는\n하루 한 장의 사진을 만들어 보세요"]
    let onBoardingImages: [String] = ["reference1", "reference2", "reference3"]
    
    var body: some View {
        NavigationStack {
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
                        text: self.texts[2],
                        onboardingImages: onBoardingImages,
                        goHome: $goHome
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .padding(.top, 76)
            }
            .ignoresSafeArea()
            .background(.black)
            .navigationDestination(isPresented: $goHome) {
                HomeView()
                    .navigationBarBackButtonHidden(true)
            }
        }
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
    var text: String
    var onboardingImages: [String]
    @Binding var goHome: Bool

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
            Button {
                goHome = true
            } label: {
                Text("나만의 하루 한 장 만들기")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .frame(width: 346, height: 53)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    OnboardingView()
}
