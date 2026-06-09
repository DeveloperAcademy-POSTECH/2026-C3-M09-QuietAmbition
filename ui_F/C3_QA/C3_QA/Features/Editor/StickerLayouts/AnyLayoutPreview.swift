//
//  AnyLayoutPreview.swift
//  C3_QA
//

import SwiftUI

// 편집 화면과 같은 계산 결과를 미리 보여주는 View
struct AnyLayoutPreview: View {
    let backgroundState: BackgroundImageState
    let stickers: [Sticker]
    let optionIndex: Int
    let previewWidth: CGFloat
    var cornerRadius: CGFloat = 16
    var showsBorder: Bool = true

    private var previewHeight: CGFloat {
        if usesMediumLayoutPreview {
            switch backgroundState.ratio {
            case "3:4": return previewWidth * 420 / 326
            case "4:3": return previewWidth * 244 / 326
            case "9:16": return previewWidth * 580 / 326
            case "16:9": return previewWidth * 184 / 326
            default: return previewWidth
            }
        }

        let parts = backgroundState.ratio
            .split(separator: ":")
            .compactMap { Double($0) }

        guard parts.count == 2, parts[0] != 0 else {
            return previewWidth
        }

        return previewWidth * CGFloat(parts[1] / parts[0])
    }

    private var canvasSize: CGSize {
        CGSize(width: previewWidth, height: previewHeight)
    }

    private var placedStickers: [StickerItem] {
        EditorLayoutCalculator.makeStickerItems(
            stickers: stickers,
            canvasSize: canvasSize,
            selectedLayoutIndex: optionIndex
        )
    }

    private var showsLargeScrapbookDate: Bool {
        stickers.count >= 7 && stickers.count <= 9 && optionIndex == 2
    }

    private var todayDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy\nMMMM\nd"
        return formatter.string(from: Date())
    }

    var body: some View {
        Group {
            if usesMediumLayoutPreview {
                mediumLayoutPreview
            } else {
                defaultLayoutPreview
            }
        }
        .frame(width: previewWidth, height: previewHeight)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            if showsBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white, lineWidth: previewWidth > 100 ? 5 : 2)
            }
        }
    }

    private var usesMediumLayoutPreview: Bool {
        stickers.count >= 4 && stickers.count <= 6
    }

    private var defaultLayoutPreview: some View {
        ZStack {
            Color.black
            backgroundImage
            decorations
            largeHeartOverlay

            ForEach(placedStickers.reversed()) { item in
                Image(uiImage: stickerImage(for: item.sticker))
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

            largeScrapbookDateOverlay
        }
    }

    private var mediumLayoutPreview: some View {
        ZStack {
            Color.black

            if let imageData = backgroundState.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: previewWidth, height: previewHeight)
                    .scaleEffect(backgroundState.scale)
                    .offset(scaledOffset(backgroundState.offset))
            }

            if optionIndex == 2,
               let mainPlacement = mediumLayout.main {
                Rectangle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: mainGuideFrameSize.width + 30, height: mainGuideFrameSize.height + 30)
                    .position(mainPlacement.position)
            }

            if optionIndex == 1 {
                ForEach(Array(optionTwoStarPlacements.enumerated()), id: \.offset) { _, star in
                    AnyMediumStarShape()
                        .fill(Color.white)
                        .frame(width: star.size.width, height: star.size.height)
                        .position(star.position)
                        .opacity(star.opacity)
                }
            }

            ForEach(Array(decorationStickers.prefix(mediumLayout.decoration.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                    .position(mediumLayout.decoration[index].position)
            }

            ForEach(Array(subStickers.prefix(mediumLayout.sub.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                    .position(mediumLayout.sub[index].position)
            }

            if let mainSticker = mainStickers.first,
               let mainPlacement = mediumLayout.main {
                Image(uiImage: stickerImage(for: mainSticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                    .position(mainPlacement.position)
            }
        }
    }

    private var mainStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.45, height: previewHeight * 0.45)
    }

    private var mainGuideFrameSize: CGSize {
        CGSize(
            width: mainStickerFrameSize.width + 20,
            height: mainStickerFrameSize.height + 20
        )
    }

    private var subStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.35, height: previewHeight * 0.35)
    }

    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.2, height: previewHeight * 0.2)
    }

    private var optionTwoStarPlacements: [(position: CGPoint, size: CGSize, opacity: Double)] {
        let baseScale = previewWidth / 326
        let sizes: [CGFloat] = [60, 24, 42, 18, 36, 52, 22, 34, 46, 28].map { $0 * baseScale }
        let points: [CGPoint] = [
            CGPoint(x: previewWidth * 0.10, y: previewHeight * 0.13),
            CGPoint(x: previewWidth * 0.28, y: previewHeight * 0.10),
            CGPoint(x: previewWidth * 0.18, y: previewHeight * 0.33),
            CGPoint(x: previewWidth * 0.43, y: previewHeight * 0.27),
            CGPoint(x: previewWidth * 0.34, y: previewHeight * 0.52),
            CGPoint(x: previewWidth * 0.60, y: previewHeight * 0.45),
            CGPoint(x: previewWidth * 0.50, y: previewHeight * 0.70),
            CGPoint(x: previewWidth * 0.76, y: previewHeight * 0.62),
            CGPoint(x: previewWidth * 0.68, y: previewHeight * 0.86),
            CGPoint(x: previewWidth * 0.90, y: previewHeight * 0.82)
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

    private var mainStickers: [Sticker] {
        stickers.filter { $0.category == .main }
    }

    private var subStickers: [Sticker] {
        stickers.filter { $0.category == .sub }
    }

    private var decorationStickers: [Sticker] {
        stickers.filter { $0.category == .decoration }
    }

    private var mediumLayout: LayoutPreviewResult {
        MediumLayoutPlacement.makeLayoutResult(
            mainStickers: mainStickers,
            subStickers: subStickers,
            decorationStickers: decorationStickers,
            previewWidth: previewWidth,
            previewHeight: previewHeight,
            mainStickerFrameSize: mainStickerFrameSize,
            subStickerFrameSize: subStickerFrameSize,
            decorationStickerFrameSize: decorationStickerFrameSize,
            mainGuideFrameSize: mainGuideFrameSize,
            optionIndex: optionIndex
        )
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
              optionIndex == 1 else {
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

    private func scaledOffset(_ offset: CGSize) -> CGSize {
        let scale = previewWidth / 326
        return CGSize(width: offset.width * scale, height: offset.height * scale)
    }

    private func stickerImage(for sticker: Sticker) -> UIImage {
        sticker.isStroke ? sticker.imageWithStroke : sticker.imageWithoutStroke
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
            .frame(width: previewWidth, height: previewHeight)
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
    private var decorations: some View {
        if stickers.count <= 3 && optionIndex == 0 {
            let result = SmallLayoutPlacement.placements(
                for: stickers,
                canvasSize: canvasSize,
                optionIndex: optionIndex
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

private struct AnyMediumStarShape: Shape {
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
