//
//  LayoutTest.swift
//  C3_QA
//
//  Created by unsistty on 6/5/26.
//

import SwiftUI

// LayoutTest는 배경 / 메인 / 서브 / 데코레이션으로 분류된 결과를 확인하는 테스트용 View입니다.
struct LayoutTest: View {
    // 이전 화면에서 선택한 배경 이미지 상태를 받아옵니다.
    // @Binding이므로 이 View 안에서 값이 바뀌면 원본 데이터에도 반영됩니다.
    @Binding var backgroundState: BackgroundImageState

    // 이전 화면에서 만들어진 스티커 배열입니다.
    // 이 배열을 Main / Sub / Decoration으로 나누어 보여줍니다.
    @Binding var stickers: [Sticker]

    // Background 영역의 고정 너비입니다.
    private let previewWidth: CGFloat = 326

    // Background 이미지 비율에 맞춰 높이를 계산합니다.
    private var previewHeight: CGFloat {
        switch backgroundState.ratio {
        case "3:4": return 420      // 세로형 3:4 비율
        case "4:3": return 244      // 가로형 4:3 비율
        case "9:16": return 580     // 긴 세로형 9:16 비율
        case "16:9": return 184     // 긴 가로형 16:9 비율
        default: return 326          // 비율 정보가 없으면 정사각형으로 표시
        }
    }

    // 테스트 레이아웃에서 사용할 스티커 크기입니다.
    private let stickerSize: CGFloat = 82

    // Main 스티커는 배경 미리보기 크기의 50% 영역 안에서 비율을 유지하며 표시합니다.
    private var mainStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.6, height: previewHeight * 0.6)
    }

    // Sub 스티커는 배경 미리보기 크기의 30% 영역 안에서 비율을 유지하며 표시합니다.
    private var subStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.35, height: previewHeight * 0.35)
    }

    // Decoration 스티커는 배경 미리보기 크기의 30% 영역 안에서 비율을 유지하며 표시합니다.
    private var decorationStickerFrameSize: CGSize {
        CGSize(width: previewWidth * 0.2, height: previewHeight * 0.2)
    }

    // 자동 배치된 스티커 하나의 정보입니다.
    private struct StickerPlacement {
        let position: CGPoint
        let frameSize: CGSize
    }

    // Main / Sub / Decoration 자동 배치 결과입니다.
    private struct AutoLayoutResult {
        let title: String
        let main: StickerPlacement?
        let sub: [StickerPlacement]
        let decoration: [StickerPlacement]
    }

    // 스티커가 배경 밖으로 나가지 않도록 중앙 좌표를 보정합니다.
    private func clampedPosition(_ position: CGPoint, frameSize: CGSize) -> CGPoint {
        let halfWidth = frameSize.width / 2
        let halfHeight = frameSize.height / 2
        let clampedX = min(max(position.x, halfWidth), previewWidth - halfWidth)
        let clampedY = min(max(position.y, halfHeight), previewHeight - halfHeight)
        return CGPoint(x: clampedX, y: clampedY)
    }

    // 배경 크기를 기준으로 스티커가 들어갈 수 있는 후보 좌표들을 만듭니다.
    private func candidatePositions(for optionIndex: Int) -> [CGPoint] {
        let centerX = previewWidth / 2
        let centerY = previewHeight / 2

        switch optionIndex {
        case 0:
            // A안: 중앙 집중형입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.18, y: centerY + previewHeight * 0.16),
                CGPoint(x: centerX + previewWidth * 0.20, y: centerY - previewHeight * 0.10),
                CGPoint(x: centerX - previewWidth * 0.20, y: centerY - previewHeight * 0.18),
                CGPoint(x: centerX + previewWidth * 0.16, y: centerY + previewHeight * 0.18),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.24)
            ]
        case 1:
            // B안: 대각선 흐름형입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.24, y: centerY + previewHeight * 0.22),
                CGPoint(x: centerX + previewWidth * 0.24, y: centerY - previewHeight * 0.18),
                CGPoint(x: centerX - previewWidth * 0.28, y: centerY - previewHeight * 0.08),
                CGPoint(x: centerX + previewWidth * 0.26, y: centerY + previewHeight * 0.10),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.30)
            ]
        default:
            // C안: 좌우 균형형입니다.
            return [
                CGPoint(x: centerX, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.28, y: centerY),
                CGPoint(x: centerX + previewWidth * 0.28, y: centerY),
                CGPoint(x: centerX - previewWidth * 0.20, y: centerY - previewHeight * 0.24),
                CGPoint(x: centerX + previewWidth * 0.20, y: centerY + previewHeight * 0.24),
                CGPoint(x: centerX, y: centerY - previewHeight * 0.30)
            ]
        }
    }

    // 두 스티커 프레임이 겹치는 면적을 계산합니다.
    private func overlapArea(_ first: StickerPlacement, _ second: StickerPlacement) -> CGFloat {
        let firstRect = CGRect(
            x: first.position.x - first.frameSize.width / 2,
            y: first.position.y - first.frameSize.height / 2,
            width: first.frameSize.width,
            height: first.frameSize.height
        )

        let secondRect = CGRect(
            x: second.position.x - second.frameSize.width / 2,
            y: second.position.y - second.frameSize.height / 2,
            width: second.frameSize.width,
            height: second.frameSize.height
        )

        let intersection = firstRect.intersection(secondRect)
        guard !intersection.isNull else { return 0 }
        return intersection.width * intersection.height
    }

    // 후보 좌표에 점수를 매깁니다. 점수가 낮을수록 좋은 배치입니다.
    private func placementScore(_ placement: StickerPlacement, placedItems: [StickerPlacement], preferCenter: Bool) -> CGFloat {
        let center = CGPoint(x: previewWidth / 2, y: previewHeight / 2)
        let distanceFromCenter = hypot(placement.position.x - center.x, placement.position.y - center.y)
        let overlapPenalty = placedItems.reduce(CGFloat.zero) { total, item in
            total + overlapArea(placement, item)
        }

        if preferCenter {
            return distanceFromCenter + overlapPenalty * 3
        } else {
            return overlapPenalty * 3 - distanceFromCenter * 0.15
        }
    }

    // 후보 좌표 중 가장 점수가 좋은 위치를 선택합니다.
    private func bestPlacement(frameSize: CGSize, placedItems: [StickerPlacement], preferCenter: Bool, optionIndex: Int) -> StickerPlacement {
        let candidates = candidatePositions(for: optionIndex).map { position in
            StickerPlacement(
                position: clampedPosition(position, frameSize: frameSize),
                frameSize: frameSize
            )
        }

        return candidates.min { first, second in
            placementScore(first, placedItems: placedItems, preferCenter: preferCenter) < placementScore(second, placedItems: placedItems, preferCenter: preferCenter)
        } ?? StickerPlacement(
            position: clampedPosition(CGPoint(x: previewWidth / 2, y: previewHeight / 2), frameSize: frameSize),
            frameSize: frameSize
        )
    }

    // Main -> Sub -> Decoration 순서로 자동 좌표를 계산합니다.
    private var autoLayoutResults: [AutoLayoutResult] {
        [0, 1, 2].map { optionIndex in
            makeAutoLayoutResult(optionIndex: optionIndex)
        }
    }

    // Main -> Sub -> Decoration 순서로 자동 좌표를 계산합니다.
    private func makeAutoLayoutResult(optionIndex: Int) -> AutoLayoutResult {
        var placedItems: [StickerPlacement] = []

        let mainPlacement: StickerPlacement?
        if !mainStickers.isEmpty {
            let placement = bestPlacement(frameSize: mainStickerFrameSize, placedItems: placedItems, preferCenter: true, optionIndex: optionIndex)
            placedItems.append(placement)
            mainPlacement = placement
        } else {
            mainPlacement = nil
        }

        let subPlacements = subStickers.prefix(2).map { _ in
            let placement = bestPlacement(frameSize: subStickerFrameSize, placedItems: placedItems, preferCenter: false, optionIndex: optionIndex)
            placedItems.append(placement)
            return placement
        }

        let decorationPlacements = decorationStickers.prefix(3).map { _ in
            let placement = bestPlacement(frameSize: decorationStickerFrameSize, placedItems: placedItems, preferCenter: false, optionIndex: optionIndex)
            placedItems.append(placement)
            return placement
        }

        return AutoLayoutResult(
            title: ["A안", "B안", "C안"][optionIndex],
            main: mainPlacement,
            sub: Array(subPlacements),
            decoration: Array(decorationPlacements)
        )
    }

    // MARK: - Main
    // Main 카테고리에 해당하는 스티커만 모읍니다.
    private var mainStickers: [Sticker] {
        stickers.filter { $0.category == .main }
    }

    private var mainStickerIndices: [Int] {
        stickers.indices.filter { stickers[$0].category == .main }
    }

    // MARK: - Sub
    // Sub 카테고리에 해당하는 스티커만 모읍니다.
    private var subStickers: [Sticker] {
        stickers.filter { $0.category == .sub }
    }

    private var subStickerIndices: [Int] {
        stickers.indices.filter { stickers[$0].category == .sub }
    }

    // MARK: - Decoration
    // Decoration 카테고리에 해당하는 스티커만 모읍니다.
    private var decorationStickers: [Sticker] {
        stickers.filter { $0.category == .decoration }
    }

    private var decorationStickerIndices: [Int] {
        stickers.indices.filter { stickers[$0].category == .decoration }
    }

    private func stickerImage(for sticker: Sticker) -> UIImage {
        sticker.isStroke ? sticker.imageWithStroke : sticker.imageWithoutStroke
    }

    var body: some View {
        // 화면 내용이 길어질 수 있으므로 스크롤 가능하게 만듭니다.
        ScrollView {
            // Background / Main / Sub / Decoration 순서로 보여줍니다.
            VStack(alignment: .leading, spacing: 24) {
                // 1. Background 영역입니다.
                backgroundPreview
                    .frame(maxWidth: .infinity)

                // 2. Main 스티커 영역입니다.
                stickerSection(title: "Main", stickerIndices: mainStickerIndices)

                // 3. Sub 스티커 영역입니다.
                stickerSection(title: "Sub", stickerIndices: subStickerIndices)

                // 4. Decoration 스티커 영역입니다.
                stickerSection(title: "Decoration", stickerIndices: decorationStickerIndices)
            }
            // 좌우 여백을 줍니다.
            .padding(.horizontal, 24)
            // 위아래 여백을 줍니다.
            .padding(.vertical, 20)
        }
        // 네비게이션 바 제목입니다.
        .navigationTitle("Layout Test")
        // 제목을 크게 띄우지 않고 작은 inline 형태로 표시합니다.
        .navigationBarTitleDisplayMode(.inline)
        // 전체 화면 배경색을 어두운 색으로 설정합니다.
        .background(Color(hue: 0, saturation: 0, brightness: 0.08))
    }

    // MARK: - Background
    // Background 이미지를 보여주는 영역입니다.
    private var backgroundPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Background 카테고리 제목입니다.
            categoryHeader(title: "Background", count: nil)

            // backgroundState 안에 이미지 데이터가 있고, UIImage로 변환 가능한 경우입니다.
            if let imageData = backgroundState.imageData,
               let uiImage = UIImage(data: imageData) {
                VStack(spacing: 20) {
                    ForEach(Array(autoLayoutResults.enumerated()), id: \.offset) { _, layout in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(layout.title)
                                .font(.headline.bold())
                                .foregroundStyle(.white)

                            layoutPreview(uiImage: uiImage, layout: layout)
                        }
                    }
                }
            } else {
                // 배경 이미지가 없는 경우 빈 상태 UI를 보여줍니다.
                emptyState("No background")
                    .frame(width: previewWidth, height: previewHeight)
            }
        }
    }

    // A안 / B안 / C안 하나를 실제로 그리는 미리보기입니다.
    private func layoutPreview(uiImage: UIImage, layout: AutoLayoutResult) -> some View {
        ZStack {
            // 이미지 뒤에 깔리는 검은색 배경입니다.
            Color.black

            // 실제 배경 이미지를 표시합니다.
            Image(uiImage: uiImage)
                .resizable()
                // 영역을 꽉 채우도록 표시합니다.
                .aspectRatio(contentMode: .fill)
                // 선택된 비율에 맞춰 미리보기 크기를 고정합니다.
                .frame(width: previewWidth, height: previewHeight)
                // 사용자가 조정한 확대/축소 값을 적용합니다.
                .scaleEffect(backgroundState.scale)
                // 사용자가 조정한 위치 이동 값을 적용합니다.
                .offset(backgroundState.offset)

            // Decoration 스티커를 가장 아래 스티커 레이어에 배치합니다.
            ForEach(Array(decorationStickers.prefix(layout.decoration.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: decorationStickerFrameSize.width, height: decorationStickerFrameSize.height)
                    .position(layout.decoration[index].position)
            }

            // Sub 스티커를 Decoration 위에 배치합니다.
            ForEach(Array(subStickers.prefix(layout.sub.count).enumerated()), id: \.offset) { index, sticker in
                Image(uiImage: stickerImage(for: sticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: subStickerFrameSize.width, height: subStickerFrameSize.height)
                    .position(layout.sub[index].position)
            }

            // Main 스티커를 가장 위 레이어에 배치합니다.
            if let mainSticker = mainStickers.first,
               let mainPlacement = layout.main {
                Image(uiImage: stickerImage(for: mainSticker))
                    .resizable()
                    .scaledToFit()
                    .frame(width: mainStickerFrameSize.width, height: mainStickerFrameSize.height)
                    .position(mainPlacement.position)
            }
        }
        // ZStack 전체 크기를 미리보기 크기로 고정합니다.
        .frame(width: previewWidth, height: previewHeight)
        // 둥근 모서리로 이미지를 잘라냅니다.
        .clipShape(RoundedRectangle(cornerRadius: 15))
        // 미리보기 영역에 얇은 테두리를 추가합니다.
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(.white.opacity(0.35), lineWidth: 1)
        }
    }

    // Main / Sub / Decoration 섹션을 공통으로 만드는 함수입니다.
    // title에는 Main, Sub, Decoration 중 하나가 들어갑니다.
    private func stickerSection(title: String, stickerIndices: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // 현재 섹션이 Main / Sub / Decoration 중 무엇인지 보여줍니다.
            categoryHeader(title: title, count: stickerIndices.count)

            // 해당 카테고리에 스티커가 없을 때 보여줄 빈 상태 UI입니다.
            if stickerIndices.isEmpty {
                emptyState("No stickers")
                    .frame(height: 96)
            } else {
                // 스티커가 있을 때는 그리드 형태로 보여줍니다.
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 12)], spacing: 12) {
                    // stickers 배열을 돌면서 스티커 미리보기 카드를 생성합니다.
                    ForEach(stickerIndices, id: \.self) { index in
                        StickerPreview(sticker: $stickers[index])
                    }
                }
            }
        }
    }

    // Background / Main / Sub / Decoration 이름을 표시하는 공통 헤더입니다.
    private func categoryHeader(title: String, count: Int?) -> some View {
        HStack(spacing: 10) {
            // Background / Main / Sub / Decoration 이름입니다.
            Text(title.uppercased())
                .font(.title3.bold())
                .foregroundStyle(.white)

            // Main / Sub / Decoration은 스티커 개수를 함께 표시합니다.
            if let count {
                Text("\(count)")
                    .font(.caption.bold())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.white)
                    .clipShape(Capsule())
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // 데이터가 없을 때 공통으로 사용하는 빈 상태 UI입니다.
    private func emptyState(_ title: String) -> some View {
        ZStack {
            // 반투명한 흰색 배경 박스입니다.
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))

            // 빈 상태 안내 문구입니다.
            Text(title)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}

// Main / Sub / Decoration에 들어가는 스티커 하나를 보여주는 View입니다.
private struct StickerPreview: View {
    // 표시할 스티커 데이터입니다.
    @Binding var sticker: Sticker

    private var image: UIImage {
        sticker.isStroke ? sticker.imageWithStroke : sticker.imageWithoutStroke
    }

    var body: some View {
        VStack(spacing: 10) {
            // 윤곽선 토글 상태에 맞는 스티커 이미지를 보여줍니다.
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: 82, height: 82)

            Toggle("윤곽선", isOn: $sticker.isStroke)
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.85))
                .toggleStyle(.switch)
                .tint(.white)
        }
        // 카드 높이를 고정합니다.
        .frame(height: 142)
        // 카드 내부 여백입니다.
        .padding(8)
        // 카드 배경색입니다.
        .background(Color.white.opacity(0.1))
        // 카드 모서리를 둥글게 만듭니다.
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// Xcode Preview용 샘플 화면입니다.
#Preview {
    NavigationStack {
        LayoutTest(
            // 배경 이미지가 없는 기본 상태를 넣어 Preview를 띄웁니다.
            backgroundState: .constant(BackgroundImageState(imageData: nil, ratio: "1:1", scale: 1.0, offset: .zero)),
            // 스티커가 없는 빈 배열을 넣어 Preview를 띄웁니다.
            stickers: .constant([])
        )
    }
}
