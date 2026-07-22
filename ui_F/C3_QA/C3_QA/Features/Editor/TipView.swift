//
//  TipView.swift
//  C3_QA
//
//  Created by yunseo on 6/4/26.
//

import SwiftUI

struct TipView: View {
    @Binding var isPresented: Bool
    var canvasFrame: CGRect // 캔버스 실제 프레임
    var toolbarFrame: CGRect // 스티커 목록 실제 프레임
    var completeButtonFrame: CGRect // 완료 버튼 실제 프레임
    var undoRedoFrame: CGRect // undo/redo 버튼 실제 프레임
    var decorationPickerFrame: CGRect // 장식 스타일(특수효과) 피커 실제 프레임
    var stickerRowFrame: CGRect // 스티커 썸네일 목록 실제 프레임

    // canvasFrame, toolbarFrame 기준으로 구멍 뚫린 배경 만들기
    func spotlightBackground(canvasFrame: CGRect, toolbarFrame: CGRect, completeButtonFrame: CGRect, undoRedoFrame: CGRect) -> some View {
        Path { path in
            // 전체 화면을 검은 사각형으로 채우기
            path.addRect(CGRect(origin: .zero, size: UIScreen.main.bounds.size))

            // 완료 버튼 구멍 - completeButtonFrame 기준으로 정확한 위치
            path.addRoundedRect(in: completeButtonFrame, cornerSize: CGSize(width: 16, height: 20))

            // undo/redo 구멍 - undoRedoFrame 기준으로 정확한 위치
            path.addRoundedRect(in: undoRedoFrame, cornerSize: CGSize(width: 18, height: 18))

            // 캔버스 구멍 - canvasFrame 기준으로 비율(1:1, 9:16 등)에 맞게 정확한 위치/모양
            //path.addRoundedRect(in: canvasFrame, cornerSize: CGSize(width: 15, height: 15))

            // 스티커 목록 구멍 - toolbarFrame 기준으로 정확한 위치 (장식 피커+스티커 목록 전체)
            path.addRoundedRect(in: CGRect(x: toolbarFrame.minX, y: toolbarFrame.minY, width: toolbarFrame.width, height: toolbarFrame.height), cornerSize: CGSize(width: 18, height: 18))
        }
        .fill(Color.black.opacity(0.5), style: FillStyle(eoFill: true)) // eoFill: true가 겹치는 부분을 구멍으로 만든다.
        .ignoresSafeArea()
    }

    var body: some View {
        ZStack {
            // 검은 반투명 배경
            spotlightBackground(canvasFrame: canvasFrame, toolbarFrame: toolbarFrame, completeButtonFrame: completeButtonFrame, undoRedoFrame: undoRedoFrame)
                .onTapGesture {
                    isPresented = false
                }

            // 완료 버튼 설명
            VStack(spacing: 4) {
                Image(systemName: "arrow.up")
                Text("편집 결과를 저장 \n완료 화면으로 이동")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: completeButtonFrame.midX, y: completeButtonFrame.maxY + 40)

            // undo/redo 버튼 설명
            VStack(spacing: 4) {
                Image(systemName: "arrow.up")
                Text("편집을 되돌리거나\n다시 실행할 수 있어요")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: undoRedoFrame.midX, y: undoRedoFrame.maxY + 40)

            // 캔버스 설명 - canvasFrame 중앙에 표시
            VStack(spacing: 4) {
                Image(systemName: "hand.draw")
                    .font(.system(size: 44))
                Text("드래그로 이동하고 두 손가락으로\n크기와 각도를 조절할 수 있어요")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: canvasFrame.midX, y: canvasFrame.midY)

            // 특수효과 설명 - decorationPickerFrame 바로 위
            VStack(spacing: 4) {
                Text("위에서 특수효과를 선택할 수 있어요")
                    .multilineTextAlignment(.center)
                Image(systemName: "arrow.down")
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: decorationPickerFrame.midX, y: decorationPickerFrame.minY - 50)

            // 스티커 추가 설명 - 스티커 목록 아래쪽으로 내려서 표시
            VStack(spacing: 4) {
                Image(systemName: "arrow.up")
                Text("스티커를 탭해서 테두리 변경,길게 눌러 삭제·순서를 변경 할 수 있어요.")
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .font(.caption2.weight(.semibold))
            .position(x: stickerRowFrame.midX, y: stickerRowFrame.maxY + 40)
            
            // 화면 하단 닫기
            VStack {
                Spacer()
                Text("화면을 눌러 닫기")
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.bottom, 30)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        TipView(
            isPresented: .constant(true),
            canvasFrame: CGRect(x: 0, y: 150, width: 390, height: 400),
            toolbarFrame: CGRect(x: 0, y: 600, width: 390, height: 104),
            completeButtonFrame: CGRect(x: 300, y: 20, width: 80, height: 35),
            undoRedoFrame: CGRect(x: 15, y: 70, width: 90, height: 36),
            decorationPickerFrame: CGRect(x: 0, y: 600, width: 390, height: 56),
            stickerRowFrame: CGRect(x: 0, y: 668, width: 390, height: 80)
        )
    }
}
