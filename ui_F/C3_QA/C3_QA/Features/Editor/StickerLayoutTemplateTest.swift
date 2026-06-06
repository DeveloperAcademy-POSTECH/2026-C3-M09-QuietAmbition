import SwiftUI

struct StickerLayoutTemplateTestView: View {
    @State private var stickerCount = 3
    @State private var optionIndex = 0

    private let canvasSize = CGSize(width: 326, height: 420)

    private var subCount: Int {
        switch stickerCount {
        case 1...3: return max(stickerCount - 1, 0)
        case 4...6: return 2
        default: return 3
        }
    }

    private var decorationCount: Int {
        max(stickerCount - 1 - subCount, 0)
    }

    var body: some View {
        VStack(spacing: 16) {
            Picker("스티커 개수", selection: $stickerCount) {
                ForEach(1...9, id: \.self) { count in
                    Text("\(count)개").tag(count)
                }
            }

            Picker("레이아웃", selection: $optionIndex) {
                Text("A").tag(0)
                Text("B").tag(1)
                Text("C").tag(2)
            }
            .pickerStyle(.segmented)

            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.3))

                if let template = StickerLayoutTemplates.template(
                    stickerCount: stickerCount,
                    optionIndex: optionIndex
                ) {
                    testSticker(
                        title: "Main",
                        color: .red,
                        size: 110,
                        position: template.mainPosition
                    )

                    ForEach(
                        Array(template.subPositions.prefix(subCount).enumerated()),
                        id: \.offset
                    ) { index, position in
                        testSticker(
                            title: "S\(index + 1)",
                            color: .blue,
                            size: 72,
                            position: position
                        )
                    }

                    ForEach(
                        Array(template.decorationPositions.prefix(decorationCount).enumerated()),
                        id: \.offset
                    ) { index, position in
                        testSticker(
                            title: "D\(index + 1)",
                            color: .green,
                            size: 44,
                            position: position
                        )
                    }
                }
            }
            .frame(width: canvasSize.width, height: canvasSize.height)

            HStack(spacing: 16) {
                Label("Main", systemImage: "circle.fill")
                    .foregroundStyle(.red)
                Label("Sub", systemImage: "circle.fill")
                    .foregroundStyle(.blue)
                Label("Deco", systemImage: "circle.fill")
                    .foregroundStyle(.green)
            }
            .font(.caption)
        }
        .padding()
    }

    private func testSticker(
        title: String,
        color: Color,
        size: CGFloat,
        position: CGPoint
    ) -> some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .overlay {
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            }
            .position(
                x: position.x * canvasSize.width,
                y: position.y * canvasSize.height
            )
    }
}

#Preview {
    StickerLayoutTemplateTestView()
}
