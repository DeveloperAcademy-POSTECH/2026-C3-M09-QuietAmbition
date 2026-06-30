import SwiftUI

struct EditorTopBar: View { //취소,완료,Undo,Redo,도움말
    //@Binding var path: [AppRoute]

    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let selectedLayoutIndex: Int
    let diaryText: String
    let makeFinalImage: () -> UIImage
    let onCancel: () -> Void
    let onComplete: () -> Void
    let onUndo: () -> Void //함수 담기
    let onRedo: () -> Void
    let onShowTip: () -> Void
    let canUndo: Bool
    let canRedo: Bool
    @Binding var completeButtonFrame: CGRect //완료 버튼 실제 위치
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

                Button {
                    onComplete()
                } label: {
                    Text("완료")
                        .padding(.horizontal, 15)
                        .padding(.vertical, 3)
                        .background(Color.white)
                        .cornerRadius(20)
                        .foregroundColor(.black)
                }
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
