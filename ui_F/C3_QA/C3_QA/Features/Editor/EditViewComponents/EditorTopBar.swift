import SwiftUI

struct EditorTopBar: View { //취소,완료,Undo,Redo,도움말
    //@Binding var path: [AppRoute]

    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let selectedLayoutIndex: Int
    let diaryText: String
    let makeFinalImage: () -> UIImage
    let showsRevertButton: Bool // [추가] 완료/복귀 버튼 표시 판단
    let isPrimaryActionEnabled: Bool // [추가] 완료/복귀 버튼 활성화 여부
    let onCancel: () -> Void
    let onComplete: () -> Void
    let onRevert: () -> Void // [추가] 복귀 버튼을 눌렀을 때 부모인 EditView에 전달할 동작
    let onUndo: () -> Void //함수 담기
    let onRedo: () -> Void
    let onShowTip: () -> Void
    let canUndo: Bool
    let canRedo: Bool
    @Binding var completeButtonFrame: CGRect //완료&복귀 버튼 실제 위치 [주석 수정]
    @Binding var undoRedoFrame: CGRect //undo/redo 버튼 실제 위치
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("취소") {
                    onCancel()
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 3)
                .background(Color.gray.opacity(0.4))
                .cornerRadius(20)
                .foregroundColor(.white)

                Spacer()
                
                // [수정] 기존의 '완료' 버튼을 동일하게 사용하되, 조건에 따라 '완료/복귀' 버튼이 변화함
                Button {
                    if showsRevertButton {
                        onRevert() // 저장 상태와 현재 상태가 같으면 복귀 요청
                    } else {
                        onComplete() // 최초 편집이거나 새 변경 사항이 있으면 완료
                    }
                } label: {
                    Text(showsRevertButton ? "복귀" : "완료")
                        .padding(.horizontal, 15)
                        .padding(.vertical, 3)


                        // 완료 버튼은 기존과 동일한 흰색
                        .background(showsRevertButton ? Color.red : Color.white) // 복귀 버튼은 빨간색, 완료 버튼은 기존과 동일
                        .cornerRadius(20)
                        .foregroundColor(showsRevertButton ? Color.white : Color.black) // 복귀 버튼은 흰색 글씨, 완료 버튼은 기존과 동일
                        .opacity(isPrimaryActionEnabled ? 1.0 : 0.4) // [추가] 편집 내용이 없으면 흐리게 표시
                }
                .disabled(!isPrimaryActionEnabled) // [추가] 편집 내용이 없으면 누를 수 없음
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .global)
                } action: { newFrame in
                    completeButtonFrame = newFrame
                }
            }
            .padding(.top, 55)

            ZStack {
                Text("편집")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .center)

                HStack {
                    HStack(spacing: 16) {
                        Button(action: onUndo) {
                            Image(systemName: "arrow.uturn.backward")
                                .opacity(canUndo ? 1.0 : 0.3)
                        }
                        .disabled(!canUndo)

                        Button(action: onRedo) {
                            Image(systemName: "arrow.uturn.forward")
                                .opacity(canRedo ? 1.0 : 0.3)
                        }
                        .disabled(!canRedo)
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.4))
                    .cornerRadius(20)
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .global)
                    } action: { newFrame in
                        undoRedoFrame = newFrame
                    }

                    Spacer()

                    Button(action: onShowTip) {
                        Image(systemName: "questionmark")
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                            .frame(width: 36, height: 36)
                            .background(Color.gray.opacity(0.4))
                            .clipShape(Circle())
                    }
                }
            }
        }
    }
}
