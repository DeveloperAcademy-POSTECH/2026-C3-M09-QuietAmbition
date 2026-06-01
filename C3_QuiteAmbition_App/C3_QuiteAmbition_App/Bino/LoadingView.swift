//
//  ContentView.swift
//  animationPractice
//
//  Created by Bino Kim on 5/24/26.
//

import SwiftUI

struct LoadingView: View {
    @State private var isStarted = false    // 시작 버튼 클릭 여부
    @State private var isFinished = false   // 5초 애니메이션 종료 여부
    
    // 스티커 부착 상태
    @State private var showSticker1 = false
    @State private var showSticker2 = false
    @State private var showSticker3 = false
    
    // 프로그레스 바 진행률
    @State private var progress: CGFloat = 0.0
    
    var body: some View {
        ZStack {
            // 0. 앱 전체 배경색 (원하는 색상으로 변경 가능합니다)
            Color(.black)
                .ignoresSafeArea()
            
            if isFinished {
                ContentView_Main() // 메인 화면으로 전환
            } else if !isStarted {
                // 1. 초기 화면: '생성하기' 버튼만 있음
                Button(action: {
                    startAnimation()
                }) {
                    Text("생성하기")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(.vertical, 15)
                        .padding(.horizontal, 40)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.black, style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                                .background(Color.white.opacity(0.8))
                        )
                }
            } else {
                // 2. 버튼 클릭 후: 애니메이션 진행 화면
                GeometryReader { geo in
                    VStack(spacing: 30.0) {
                        Spacer()
                        
                        // 🌟 애니메이션 액자 영역 (화면 높이의 50%, 세로형 비율)
                        ZStack {
                            // 📸 수정됨: 배경 이미지가 이 박스 안의 가장 아래에 깔립니다.
                            Image("background_pic")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                // 부모 ZStack(액자)의 크기와 동일하게 맞춤
                                .frame(width: geo.size.width * 0.8, height: geo.size.height * 0.5)
                            
                            // 그 위에 스티커들 배치
                            StickerView(imageName: "sign_sticker", isStuck: showSticker1)
                                .frame(width: geo.size.width * 0.5, height: geo.size.width * 0.5)
                                .position(x: geo.size.width * 0.2, y: geo.size.height * 0.1)
                            
                            StickerView(imageName: "camera_sticker", isStuck: showSticker2)
                                .frame(width: geo.size.width * 0.4, height: geo.size.height * 0.4)
                                .position(x: geo.size.width * 0.6, y: geo.size.height * 0.25)
                            
                            StickerView(imageName: "dog_sticker", isStuck: showSticker3)
                                .frame(width: geo.size.width * 0.8, height: geo.size.height * 0.8)
                                .position(x: geo.size.width * 0.25, y: geo.size.height * 0.4)
                        }
                        .frame(width: geo.size.width * 0.8, height: geo.size.height * 0.5)
                        // 둥근 모서리로 깎고, 박스를 벗어나는 이미지 영역은 잘라냄(clipped)
                        .clipShape(RoundedRectangle(cornerRadius: 20.0))
                        // 액자 테두리 (스케치 느낌)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20.0)
                                .stroke(Color.white, style: StrokeStyle(lineWidth: 3.0/*, dash: [10.0, 5.0, 3.0]*/))
                        )
                        
                        // 진행 바
                        SketchyProgressBar(progress: progress)
                            .frame(width: geo.size.width * 0.8, height: 24.0)
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }
    
    // 애니메이션 시퀀스 실행 함수
    func startAnimation() {
        isStarted = true
        
        // 5초 동안 프로그레스 바 채우기
        withAnimation(.linear(duration: 5.5)) {
            progress = 1.0
        }
        
        // 시간별 스티커 투척 타이밍
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showSticker1 = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.75) {
            showSticker2 = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            showSticker3 = true
        }
        
        // 5초 뒤 메인 화면 전환
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            withAnimation(.easeInOut(duration: 0.5)) {
                isFinished = true
            }
        }
    }
}

// MARK: - 스티커 뷰 (밖에서 안으로 착! 붙는 느낌)
struct StickerView: View {
    let imageName: String
    var isStuck: Bool
    
    var body: some View {
        Image(imageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .shadow(color: .black.opacity(isStuck ? 0.15 : 0.3), radius: isStuck ? 2 : 20, x: isStuck ? 1 : 10, y: isStuck ? 1 : 10)
            .offset(y: isStuck ? 0 : -30)
            .opacity(isStuck ? 1.0 : 0.0)
            .rotation3DEffect(
                .degrees(isStuck ? 0 : -45),
                axis: (x: 1, y: 0, z: 0),
                anchor: .top
            )
            .scaleEffect(isStuck ? 1.0 : 1.4)
            .animation(.spring(response: 0.6, dampingFraction: 0.5), value: isStuck)
    }
}

// MARK: - 진행 바
struct SketchyProgressBar: View {
    var progress: CGFloat
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 3.0/*, dash: [8.0, 3.0, 5.0, 4.0]*/))
                    .background(Capsule().fill(Color.white.opacity(0.3)))
                Capsule()
                    .fill(Color.white.opacity(0.8))
                    .frame(width: geo.size.width * progress)
            }
        }
    }
}

// MARK: - 테스트용 메인 뷰
struct ContentView_Main: View {
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            Text("메인 화면 도착!")
                .font(.largeTitle)
        }
    }
}

//#Preview {
//    LoadingView()
//}
