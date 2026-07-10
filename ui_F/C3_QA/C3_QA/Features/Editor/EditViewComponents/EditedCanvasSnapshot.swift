import SwiftUI

struct EditedCanvasSnapshot: View { //ImageRenderer로 최종 이미지 렌더링 할때 쓰는 View
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let placedStickers: [StickerItem] //배치된 스티커들
    let canvasSize: CGSize//캔버스 실제 크기
    let selectedLayoutIndex: Int //선택된 레이아웃 번호 0,1,2
    var starBackgroundStyle: StarBackgroundStyle = .none
    var cornerRadius: CGFloat = 15
    var showsBorder: Bool = true

    var body: some View {
        ZStack {
            Color.black //배경 이미지 없을 때 검은색
            backgroundImage
            largeScrapbookDateOverlay
            diagonalStars
            smallHearts
            bottomRightDateOverlay

            if starBackgroundStyle == .smallDecorations {
                let result = SmallLayoutPlacement.placements(
                    for: placedStickers.map { $0.sticker },
                    canvasSize: canvasSize,
                    optionIndex: 0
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
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius)) //화면 밖으로 안 삐져나오게 하려고 함.
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: 5)
            }
        }
    }

    private var showsLargeScrapbookDate: Bool {
        placedStickers.count >= 7 && placedStickers.count <= 9 && selectedLayoutIndex == 2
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

    private var smallHeartPlacements: [(position: CGPoint, size: CGFloat, rotation: Angle, opacity: Double)] {
        let baseScale = canvasSize.width / 326
        let points: [(CGFloat, CGFloat, Double)] = [
            (0.10, 0.10, -10), (0.26, 0.08, 8), (0.44, 0.12, -6), (0.62, 0.07, 12), (0.82, 0.11, -8),
            (0.17, 0.24, 10), (0.35, 0.21, -12), (0.54, 0.27, 6), (0.73, 0.22, -10), (0.91, 0.28, 8),
            (0.08, 0.42, 6), (0.28, 0.38, -8), (0.47, 0.45, 12), (0.67, 0.40, -6), (0.86, 0.47, 10),
            (0.15, 0.60, -12), (0.36, 0.56, 8), (0.56, 0.64, -10), (0.77, 0.58, 6), (0.94, 0.66, -8),
            (0.09, 0.80, 10), (0.30, 0.76, -6), (0.50, 0.84, 8), (0.70, 0.78, -12), (0.89, 0.86, 6)
        ]

        return points.enumerated().map { index, item in
            let (x, y, rotation) = item
            let size = CGFloat([11, 8, 10, 7, 9][index % 5]) * baseScale
            return (
                position: CGPoint(x: canvasSize.width * x, y: canvasSize.height * y),
                size: size,
                rotation: .degrees(rotation),
                opacity: index % 2 == 0 ? 0.82 : 0.62
            )
        }
    }

    private var todayDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy\nMMMM\nd"
        return formatter.string(from: Date())
    }

    private var bottomRightDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy. M. d"
        return formatter.string(from: Date())
    }

    @ViewBuilder
    private var diagonalStars: some View {
        if starBackgroundStyle == .diagonalStars {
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
    private var smallHearts: some View {
        if starBackgroundStyle == .smallHearts {
            ForEach(Array(smallHeartPlacements.enumerated()), id: \.offset) { _, heart in
                Image(systemName: "heart.fill")
                    .resizable()
                    .frame(width: heart.size, height: heart.size)
                    .foregroundColor(.white)
                    .rotationEffect(heart.rotation)
                    .position(heart.position)
                    .opacity(heart.opacity)
            }
        }
    }

    @ViewBuilder
    private var bottomRightDateOverlay: some View {
        if starBackgroundStyle == .todayDate {
            Text(bottomRightDateText)
                .font(.system(size: max(10, canvasSize.width * 0.04), weight: .semibold))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.45), radius: 2, x: 0, y: 1)
                .position(
                    x: canvasSize.width - max(44, canvasSize.width * 0.16),
                    y: canvasSize.height - max(22, canvasSize.width * 0.07)
                )
        }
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
