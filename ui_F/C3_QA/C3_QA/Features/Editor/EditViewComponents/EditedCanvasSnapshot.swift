import SwiftUI

struct EditedCanvasSnapshot: View { //ImageRenderer로 최종 이미지 렌더링 할때 쓰는 View
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let placedStickers: [StickerItem] //배치된 스티커들
    let canvasSize: CGSize//캔버스 실제 크기
    let selectedLayoutIndex: Int //선택된 레이아웃 번호 0,1,2

    var body: some View {
        ZStack {
            Color.black //배경 이미지 없을 때 검은색

            backgroundImage
            largeScrapbookDateOverlay
            largeHeartOverlay
            mediumOptionTwoStars
            mediumMainGuideFrame

            if placedStickers.count <= 3 && selectedLayoutIndex == 0 { //1-3장이고 optionIndex 0일때만 별과 도트를 표시한다.
                let result = SmallLayoutPlacement.placements(
                    for: placedStickers.map { $0.sticker },
                    canvasSize: canvasSize,
                    optionIndex: selectedLayoutIndex
                )

                ForEach(result.decorations.indices, id: \.self) { index in //decorations 배열을 하나씩 꺼낸다.
                    let decoration = result.decorations[index] //배열 길이만큼 반복해서 별과 도트를 하나씩 그리낟.
                    if decoration.shape == .star {
                        Image(systemName: "star.fill")
                            .resizable()
                            .frame(width: decoration.size, height: decoration.size)
                            .foregroundColor(decoration.color)
                            .rotationEffect(decoration.rotation)
                            .position(decoration.position)
                    } else {
                        Circle()
                            .fill(decoration.color)
                            .frame(width: decoration.size, height: decoration.size)
                            .position(decoration.position)
                    }
                }
            }

            ForEach(placedStickers.reversed()) { item in //palcedStickers 배열을 뒤집어서 반복. 배열 앞에 있는 스티커가 화면 위에 쌓이도록 한다.
                Image(uiImage: item.sticker.isStroke ? item.sticker.imageWithStroke : item.sticker.imageWithoutStroke)// 테두리 on/off에 따라 이미지 선택
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: EditorCanvasMetrics.stickerSize(for: canvasSize),
                        height: EditorCanvasMetrics.stickerSize(for: canvasSize)
                    )
                    .scaleEffect(item.scale)
                    .rotationEffect(item.rotation)
                    .position(item.position)
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipShape(RoundedRectangle(cornerRadius: 15)) //화면 밖으로 안 삐져나오게 하려고 함.
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.white, lineWidth: 5)
        )
    }

    private var showsLargeScrapbookDate: Bool {
        placedStickers.count >= 7 && placedStickers.count <= 9 && selectedLayoutIndex == 2
    }

    private var isMediumStickerCount: Bool {
        placedStickers.count >= 4 && placedStickers.count <= 6
    }

    private var optionTwoStarPlacements: [(position: CGPoint, size: CGSize, opacity: Double)] {
        let baseScale = canvasSize.width / 326
        let sizes: [CGFloat] = [60, 24, 42, 18, 36, 52, 22, 34, 46, 28].map { $0 * baseScale }
        let points: [CGPoint] = [
            CGPoint(x: canvasSize.width * 0.10, y: canvasSize.height * 0.13),
            CGPoint(x: canvasSize.width * 0.28, y: canvasSize.height * 0.10),
            CGPoint(x: canvasSize.width * 0.18, y: canvasSize.height * 0.33),
            CGPoint(x: canvasSize.width * 0.43, y: canvasSize.height * 0.27),
            CGPoint(x: canvasSize.width * 0.34, y: canvasSize.height * 0.52),
            CGPoint(x: canvasSize.width * 0.60, y: canvasSize.height * 0.45),
            CGPoint(x: canvasSize.width * 0.50, y: canvasSize.height * 0.70),
            CGPoint(x: canvasSize.width * 0.76, y: canvasSize.height * 0.62),
            CGPoint(x: canvasSize.width * 0.68, y: canvasSize.height * 0.86),
            CGPoint(x: canvasSize.width * 0.90, y: canvasSize.height * 0.82)
        ]

        return zip(points, sizes).enumerated().map { index, item in
            let (point, size) = item
            return (
                position: point,
                size: CGSize(width: size, height: size),
                opacity: index % 2 == 0 ? 0.9 : 0.65
            )
        }
    }

    private var todayDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy\nMMMM\nd"
        return formatter.string(from: Date())
    }

    @ViewBuilder
    private var mediumOptionTwoStars: some View {
        if isMediumStickerCount && selectedLayoutIndex == 1 {
            ForEach(Array(optionTwoStarPlacements.enumerated()), id: \.offset) { _, star in
                StarShape()
                    .fill(Color.white)
                    .frame(width: star.size.width, height: star.size.height)
                    .position(star.position)
                    .opacity(star.opacity)
            }
        }
    }

    @ViewBuilder
    private var mediumMainGuideFrame: some View {
        if isMediumStickerCount && selectedLayoutIndex == 2,
           let mainPlacement = placedStickers.first(where: { $0.sticker.category == .main })
            ?? placedStickers.max(by: { $0.scale < $1.scale }) {
            let baseSize = EditorCanvasMetrics.stickerSize(for: canvasSize) * mainPlacement.scale

            Rectangle()
                .stroke(Color.white, lineWidth: 4)
                .frame(width: baseSize + 50, height: baseSize + 50)
                .position(mainPlacement.position)
        }
    }

    @ViewBuilder
    private var largeHeartOverlay: some View {
        let vertices = largeHeartVertices.map { offsetHeartVertex($0) }

        if vertices.count >= 3 {
            Path { path in
                path.move(to: vertices[0])

                for vertex in vertices.dropFirst() {
                    path.addLine(to: vertex)
                }

                path.closeSubpath()
            }
            .stroke(Color.red, lineWidth: 2)

            ForEach(vertices.indices, id: \.self) { index in
                Circle()
                    .fill(Color.red)
                    .frame(width: 10, height: 10)
                    .position(vertices[index])
            }
        }
    }

    private func offsetHeartVertex(_ point: CGPoint) -> CGPoint {
        let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
        let dx = point.x - center.x
        let dy = point.y - center.y
        let distance = max(sqrt((dx * dx) + (dy * dy)), 1)
        let offset: CGFloat = 24

        return CGPoint(
            x: point.x + (dx / distance * offset),
            y: point.y + (dy / distance * offset)
        )
    }

    private var largeHeartVertices: [CGPoint] {
        guard placedStickers.count >= 7,
              placedStickers.count <= 9,
              selectedLayoutIndex == 1 else {
            return []
        }

        let mainItem = placedStickers.first { $0.sticker.category == .main }
            ?? placedStickers.max { $0.scale < $1.scale }

        guard let mainItem else {
            return []
        }

        let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)

        return placedStickers
            .filter { $0.id != mainItem.id }
            .map(\.position)
            .sorted {
                heartAngle(for: $0, around: center) < heartAngle(for: $1, around: center)
            }
    }

    private func heartAngle(for point: CGPoint, around center: CGPoint) -> CGFloat {
        let angle = atan2(point.y - center.y, point.x - center.x)
        let startAtTop = angle + (.pi / 2)
        return startAtTop >= 0 ? startAtTop : startAtTop + (.pi * 2)
    }

    @ViewBuilder
    private var backgroundImage: some View {
        if let imageData = backgroundState.imageData,
           let uiImage = UIImage(data: imageData) {
            backgroundPhoto(uiImage)
        }
    }

    private func backgroundPhoto(_ uiImage: UIImage) -> some View {
        Image(uiImage: uiImage)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: canvasSize.width, height: canvasSize.height)
            .clipped()
    }


    @ViewBuilder
    private var largeScrapbookDateOverlay: some View {
        if showsLargeScrapbookDate {
            Text(todayDateText)
                .font(.system(size: 30, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
                .lineSpacing(2)
                .shadow(color: .black.opacity(0.55), radius: 3, x: 0, y: 1)
                .position(x: canvasSize.width / 2, y: canvasSize.height / 2)
        }
    }
}

private struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.42
        var path = Path()

        for index in 0..<10 {
            let angle = CGFloat(index) * .pi / 5 - .pi / 2
            let radius = index.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )

            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }
}
