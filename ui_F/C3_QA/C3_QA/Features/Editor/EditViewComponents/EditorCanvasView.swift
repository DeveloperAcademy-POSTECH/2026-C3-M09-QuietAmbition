import SwiftUI

struct EditorCanvasView: View { //배경과 편집중인 스티커
    let backgroundState: BackgroundImageState //배경 이미지 정보
    let stickers: [Sticker] //원본 스티커 배열
    let selectedLayoutIndex: Int //선택된 레이아웃 번호
    @Binding var placedStickers: [StickerItem] //캔버스에 배치된 스티커
    @Binding var selectedStickerID: UUID?// 선택된 스티커 ID
    @Binding var canvasSize: CGSize //캔버스 실제 크기
    let onStickerWillChange: () -> Void //스티커 변경 직전에 호출할 함수

    var body: some View {
        GeometryReader { geometry in //실제 크기 측정
            ZStack {
                backgroundImage(size: geometry.size) //배경 이미지
                largeScrapbookDateOverlay
                decorations // 별/도트 장식
                mediumOptionTwoStars
                mediumMainGuideFrame
                largeHeartOverlay

                ForEach(placedStickers.reversed()) { item in
                    PlacedStickerView(
                        item: item,
                        placedStickers: $placedStickers,
                        selectedStickerID: $selectedStickerID,
                        canvasSize: canvasSize,
                        onWillChange: onStickerWillChange
                    )
                }
            }
            .onChange(of: geometry.size) { newSize in //크기 바뀌면 저장
                canvasSize = newSize
            }
            .onAppear { //처음 나타날 때 저장
                canvasSize = geometry.size
            }
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.white, lineWidth: 5)
            )
        }
    }

    @ViewBuilder //조건에 따라 View를 반환하거나 안해도 됨
    private func backgroundImage(size: CGSize) -> some View { //배경 이미지가 있을때만 보여주는 함수
        if let imageData = backgroundState.imageData, //if let은 값이 있으면 꺼내서 쓰기, 없으면 무시
           let uiImage = UIImage(data: imageData) { //imageData를 실제 이미지로 변환 -> 배경 이미지가 있고, ㅂ ㅕㄴ환도 성공했을 때만 실행ㄴ한다.
            backgroundPhoto(uiImage, size: size)
        }
    }

    private var showsLargeScrapbookDate: Bool {
        stickers.count >= 7 && stickers.count <= 9 && selectedLayoutIndex == 2
    }

    private var todayDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy\nMMMM\nd"
        return formatter.string(from: Date())
    }

    private func backgroundPhoto(_ uiImage: UIImage, size: CGSize) -> some View {
        Image(uiImage: uiImage)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size.width, height: size.height)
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
        guard stickers.count >= 7,
              stickers.count <= 9,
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

    private var isMediumStickerCount: Bool {
        stickers.count >= 4 && stickers.count <= 6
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
    private var decorations: some View { //별과 도트를 그린다.
        if placedStickers.count <= 3 && selectedLayoutIndex == 0 {
            let result = SmallLayoutPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: selectedLayoutIndex
            )

            ForEach(result.decorations.indices, id: \.self) { index in
                let decoration = result.decorations[index]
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
