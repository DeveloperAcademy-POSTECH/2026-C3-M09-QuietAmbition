//
//  TipView.swift
//  C3_QA
//
//  Created by yunseo on 6/4/26.
//

import SwiftUI

struct TipView: View {
    @Binding var isPresented: Bool
    
    func spotlightBackground() -> some View {
        Path { path in
            //1. 전체 화면을 검은 사각형으로 채우기
            path.addRect(CGRect(origin: .zero, size: UIScreen.main.bounds.size))
            
            // 완료 버튼 구멍 (노치 옆으로 더 올리기)
            path.addRoundedRect(in: CGRect(x: UIScreen.main.bounds.width - 90, y: 20, width: 80, height: 35), cornerSize: CGSize(width: 16, height: 20))//x: 화면 오른쪽 끝에서 90pt. y: 위에서 20pt

            // undo/redo 구멍 (더 작게)
            path.addRoundedRect(in: CGRect(x: 15, y: 70, width: 90, height: 36), cornerSize: CGSize(width: 18, height: 18))

            // 스티커 목록 구멍
            path.addRoundedRect(in: CGRect(x: 12, y: UIScreen.main.bounds.height - 230, width: UIScreen.main.bounds.width - 24, height: 104), cornerSize: CGSize(width: 18, height: 18))
        }
        .fill(Color.black.opacity(0.7), style: FillStyle(eoFill: true)) //eoFill: true가 겹치는 부분을 구멍으로 만든다.
        .ignoresSafeArea() //Safe Area를 무시하고 화면 끝까지 채우기
    }
    
    var body: some View {
        ZStack {
            // 검은 반투명 배경
            spotlightBackground()
                .onTapGesture {
                    isPresented = false
                }
            
            //완료 버튼
            VStack(spacing: 4){
                Image(systemName: "arrow.up")
                Text("편집 결과를 저장하고 \n완료 화면으로 이동해요")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: UIScreen.main.bounds.width - 60, y: 80)
            
            //undo/redo 버튼
            VStack(spacing: 4){
                Image(systemName: "arrow.up")
                Text("편집을 되돌리거나\n다시 실행할 수 있어요")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: 60, y: 130)
            
            //캔버스 설명
            VStack(spacing: 4){
                Image(systemName: "hand.draw")
                    .font(.system(size: 44))
                Text("드래그로 이동하고 두 손가락으로\n크기와 각도를 조절할 수 있어요")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: UIScreen.main.bounds.width / 2, y: 360)
            
            //스티커 목록 설명
            VStack(spacing: 4){
                Text("탭해서 테두리를 바꾸고 길게 눌러\n삭제하거나 순서를 변경할 수 있어요")
                    .multilineTextAlignment(.center)
                Image(systemName: "arrow.down")
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: UIScreen.main.bounds.width / 2, y: 600)
            
            //화면 하단 닫기
            VStack {
                Spacer()
                Text("화면을 눌러 닫기")
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.bottom,30)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        TipView(isPresented: .constant(true))
    }
}
