import SwiftUI

struct EditorTopBar: View { //취소,완료,Undo,Redo,도움말
    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let selectedLayoutIndex: Int
    let diaryText: String
    let makeFinalImage: () -> UIImage
    let onUndo: () -> Void //함수 담기
    let onRedo: () -> Void
    let onShowTip: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("취소") {
                    dismiss()
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 3)
                .background(Color.gray.opacity(0.4))
                .cornerRadius(20)
                .foregroundColor(.white)

                Spacer()

                NavigationLink {
                    DetailView(
                        backgroundState: backgroundState,
                        stickers: stickers,
                        selectedLayoutIndex: selectedLayoutIndex,
                        diaryText: diaryText,
                        finalImage: makeFinalImage()
                    )
                } label: {
                    Text("완료")
                        .padding(.horizontal, 15)
                        .padding(.vertical, 3)
                        .background(Color.white)
                        .cornerRadius(20)
                        .foregroundColor(.black)
                }
            }
            .padding(.top, 25)

            ZStack {
                Text("편집")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .center)

                HStack {
                    HStack(spacing: 16) {
                        Button(action: onUndo) {
                            Image(systemName: "arrow.uturn.backward")
                        }

                        Button(action: onRedo) {
                            Image(systemName: "arrow.uturn.forward")
                        }
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.4))
                    .cornerRadius(20)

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
