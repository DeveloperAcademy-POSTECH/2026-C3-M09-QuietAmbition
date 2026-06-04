//
//  TipView.swift
//  C3_QA
//
//  Created by yunseo on 6/4/26.
//

import SwiftUI

struct TipView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false
    
    let tips: [(icon: String, title: String, description: String)] = [
        ("hand.tap", "스티커 추가", "하단 스티커를 탭하면\n이미지 위에 올라와요"),
        ("hand.draw", "위치 이동", "스티커를 드래그해서\n원하는 위치로 이동해요"),
        ("hand.point.up.left", "순서 변경", "하단 스티커를 꾹 눌러서\n드래그하면 순서를 바꿀 수 있어요"),
        ("trash", "스티커 삭제", "스티커를 꾹 누르면\n삭제할 수 있어요"),
        ("arrow.uturn.backward", "되돌리기", "실수했을 때 되돌리기\n버튼으로 이전으로 돌아가요"),
    ]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                Text("편집 도움말")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 24)
                    .padding(.bottom, 20)
                
                TabView {
                    ForEach(tips.indices, id: \.self) { i in
                        VStack(spacing: 20) {
                            Spacer()
                            
                            // 아이콘 + 원
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                    .frame(width: 100, height: 100)
                                Circle()
                                    .fill(Color.white.opacity(0.08))
                                    .frame(width: 80, height: 80)
                                Image(systemName: tips[i].icon)
                                    .font(.system(size: 36))
                                    .foregroundColor(.white)
                            }
                            .scaleEffect(appeared ? 1 : 0.5)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(Double(i) * 0.05), value: appeared)
                            
                            // 제목
                            Text(tips[i].title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            // 설명
                            Text(tips[i].description)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .lineSpacing(6)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 40)
                    }
                }
                .tabViewStyle(.page)
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            }
        }
        .onAppear {
            appeared = true
        }
    }
}

#Preview {
    TipView()
}
